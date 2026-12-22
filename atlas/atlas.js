// Use Studio's exported Swift handlers and state with browser-native pane content.
// Keep the iframe and textareas mounted while the tile geometry changes.
const $ = selector => document.querySelector(selector)
const main = $('main')
const workspace = $('#workspace')
const panes = [...workspace.querySelectorAll('section')]
const compact = matchMedia('(max-width: 880px), (max-height: 540px)')
const preview = $('#preview')
const icons = ['notes', 'image', 'web', 'edit']
const actions = new Map()
const photos = []
const title = index => panes[index].ariaLabel
const icon = name => '<svg aria-hidden="true"><use href="#' + name + '"/></svg>'
const run = name => actions.get(name)()
let swift
const active = () => Number(swift.__ms_get_selected())
const zoomed = () => Boolean(swift.__ms_get_zoomed())
const writing = () => Boolean(swift.__ms_get_writing())

function bindView(node) {
  const children = node.children ?? []
  if (node.kind === 'Button') {
    actions.set(node.args[0].value, swift['__ms_handler_' + node.handlerId])
  }
  if (children[0]?.kind === 'Image') {
    photos.push({ file: children[0].args[0].value, name: children[1].args[0].value })
  }
  children.forEach(bindView)
  if (node.elseBranch) bindView(node.elseBranch)
}

function showPhoto(action) {
  if (action) run(action)
  const index = Number(swift.__ms_get_photo())
  const { file, name } = photos[index]
  $('#photo').src = 'Atlas/' + file + '.jpg'
  $('#photo').alt = name
  $('figcaption b').textContent = name
  $('figcaption small').textContent = 'NASA · ' + (index + 1) + ' / ' + photos.length
}

function select(index) {
  if (active() === index) return
  run(title(index))
  layout()
}

function toggleZoom(index) {
  select(index)
  run('Zoom')
  layout()
}

function split(axis, first, second) {
  return { axis, first, second, fraction: .5 }
}
let tree = split('x', 0, split('y', 1, 2))
let beforeScratch = 0

function remove(node, index) {
  if (Number.isInteger(node)) return node
  if (node.first === index || node.second === index) node.bar?.remove()
  if (node.first === index) return node.second
  if (node.second === index) return node.first
  node.first = remove(node.first, index)
  node.second = remove(node.second, index)
  return node
}

function insert(node, target, index, axis, before) {
  if (node === target) return before ? split(axis, index, target) : split(axis, target, index)
  if (Number.isInteger(node)) return node
  node.first = insert(node.first, target, index, axis, before)
  node.second = insert(node.second, target, index, axis, before)
  return node
}

function openScratch() {
  if (!writing()) {
    beforeScratch = active()
    if (zoomed()) run('Zoom')
    run('Split')
    tree = insert(tree, beforeScratch, 3, 'y', false)
  }
  select(3)
  $('#scratch').focus()
}

function closeScratch() {
  tree = remove(tree, 3)
  run('Split')
  run(title(beforeScratch))
  layout()
}

function position(element, {x, y, width, height}) {
  Object.assign(element.style, { left: x + 'px', top: y + 'px', width: width + 'px', height: height + 'px' })
}

const gap = 10
const size = axis => axis === 'x' ? 'width' : 'height'
const minimum = (node, axis) => {
  if (Number.isInteger(node)) return axis === 'x' ? 158 : 110
  const a = minimum(node.first, axis), b = minimum(node.second, axis)
  return node.axis === axis ? a + b + gap : Math.max(a, b)
}

function tile(node, rect, visible) {
  if (Number.isInteger(node)) {
    visible.add(node)
    position(panes[node], rect)
    return
  }
  const {axis, first, second} = node
  const dimension = size(axis)
  const length = rect[dimension] - gap
  const low = minimum(first, axis), high = length - minimum(second, axis)
  const offset = Math.round(Math.max(low, Math.min(high, length * node.fraction)))
  const start = rect[axis] + offset
  const bar = node.bar ??= makeDivider(node)
  bar.hidden = false
  bar.setAttribute('aria-valuenow', Math.round(100 * offset / length))
  node.bounds = { length, offset, low, high }
  position(bar, { ...rect, [axis]: start, [dimension]: gap })
  tile(first, { ...rect, [dimension]: offset }, visible)
  tile(second, { ...rect, [axis]: start + gap, [dimension]: length - offset }, visible)
}

function makeDivider(node) {
  const bar = document.createElement('div')
  bar.className = 'divider'
  bar.tabIndex = 0
  bar.setAttribute('role', 'separator')
  bar.setAttribute('aria-label', 'Resize panes')
  bar.setAttribute('aria-orientation', node.axis === 'x' ? 'vertical' : 'horizontal')
  function resize(offset) {
    const {length, low, high} = node.bounds
    node.fraction = Math.max(low, Math.min(high, offset)) / length
    layout()
  }
  bar.onkeydown = event => {
    const delta = {ArrowLeft: -20, ArrowUp: -20, ArrowRight: 20, ArrowDown: 20}[event.key]
    if (delta) {
      event.preventDefault()
      resize(node.bounds.offset + delta)
    }
  }
  bar.onpointerdown = event => {
    const {offset} = node.bounds
    track(event, point => resize(offset + point[node.axis] - event[node.axis]))
  }
  workspace.append(bar)
  return bar
}

function layout() {
  main.classList.toggle('collapsed', !swift.__ms_get_sidebar())
  const width = workspace.clientWidth, height = workspace.clientHeight
  const single = compact.matches || zoomed() || width < minimum(tree,'x') || height < minimum(tree,'y')
  const visible = new Set()
  for (const bar of workspace.querySelectorAll('.divider')) bar.hidden = true
  tile(single ? active() : tree, {x: 0, y: 0, width, height}, visible)
  panes.forEach((pane, i) => {
    pane.hidden = !visible.has(i)
    pane.classList.toggle('active', i === active())
    const tab = $('nav').children[i]
    tab.hidden = i === 3 && !writing()
    tab.setAttribute('aria-pressed', i === active())
    const button = pane.querySelector('.zoom')
    button.title = zoomed() ? 'Restore layout' : 'Zoom pane'
    button.setAttribute('aria-label', button.title)
    button.querySelector('use').setAttribute('href', zoomed() ? '#restore' : '#expand')
  })
  $('#toggle').setAttribute('aria-expanded', Boolean(swift.__ms_get_sidebar()))
  $('#add').title = writing() ? 'Focus scratchpad' : 'Open scratchpad below the active pane (⇧⌘D)'
  fitNotes()
}

function fitNotes() {
  if (panes[0].hidden) return
  const draft = $('#draft')
  const scroll = draft.parentElement.scrollTop
  draft.style.height = 'auto'
  draft.style.height = draft.scrollHeight + 'px'
  draft.parentElement.scrollTop = scroll
}

function track(event, move, commit = () => {}) {
  if (event.button !== 0 || !event.isPrimary) return
  const el = event.currentTarget
  el.setPointerCapture(event.pointerId)
  workspace.classList.add('dragging')
  el.onpointermove = move
  el.onlostpointercapture = () => {
    el.onpointermove = el.onpointerup = el.onlostpointercapture = null
    workspace.classList.remove('dragging')
    preview.hidden = true
  }
  el.onpointerup = commit
}

function dragTitle(event, index) {
  if (compact.matches || zoomed() || event.target.closest('button')) return
  let drop
  track(event, point => {
    drop = null
    preview.hidden = true
    const rect = workspace.getBoundingClientRect()
    for (const [i, pane] of panes.entries()) {
      if (pane.hidden || i === index) continue
      const box = pane.getBoundingClientRect()
      const x = (point.x - box.left) / box.width, y = (point.y - box.top) / box.height
      if (x < 0 || x > 1 || y < 0 || y > 1) continue
      const axis = Math.abs(x - .5) > Math.abs(y - .5) ? 'x' : 'y'
      const before = (axis === 'x' ? x : y) < .5
      const bounds = {x: box.left - rect.left, y: box.top - rect.top, width: box.width, height: box.height}
      const dim = size(axis)
      bounds[dim] = (bounds[dim] - gap) / 2
      if (!before) bounds[axis] += bounds[dim] + gap
      position(preview, bounds)
      preview.hidden = false
      drop = {target: i, axis, before}
    }
  }, () => {
    if (!drop) return
    tree = insert(remove(tree, index), drop.target, index, drop.axis, drop.before)
    layout()
  })
}

function mountPane(pane, i) {
  const tab = document.createElement('button')
  tab.innerHTML = icon(icons[i]) + title(i)
  tab.onclick = () => select(i)
  $('nav').append(tab)
  const bar = document.createElement('div')
  bar.className = 'bar'
  bar.innerHTML = icon(icons[i]) + '<span>' + title(i) + '</span><button class="zoom">' + icon('expand') + '</button>'
  bar.onpointerdown = event => dragTitle(event, i)
  bar.ondblclick = event => {
    if (!compact.matches && !event.target.closest('button')) toggleZoom(i)
  }
  bar.querySelector('button').onclick = () => toggleZoom(i)
  if (i === 3) {
    const close = document.createElement('button')
    close.ariaLabel = close.title = 'Close scratchpad'
    close.innerHTML = icon('close')
    close.onclick = closeScratch
    bar.append(close)
  }
  pane.prepend(bar)
  pane.addEventListener('pointerdown', () => select(i), true)
  pane.onfocusin = () => select(i)
}

async function start() {
  const [runtime, ui] = await Promise.all([window.bootMiniSwiftApp(), fetch('./ui.json').then(r => r.json())])
  swift = runtime.app.exports
  const state = runtime.handle.getState()
  runtime.handle.unmount()
  $('#app').remove()
  bindView(ui.views.find(view => view.name === 'ContentView').body)
  for (const [selector, field] of [['#draft', 'notes'], ['#scratch', 'scratch']]) {
    const editor = $(selector)
    editor.value = state[field]
    editor.oninput = () => {
      runtime.handle.setState({ [field]: editor.value })
      if (field === 'notes') fitNotes()
    }
  }
  panes.forEach(mountPane)
  $('#toggle').onclick = () => { run('Sidebar'); layout() }
  $('#add').onclick = openScratch
  for (const button of document.querySelectorAll('figure button')) {
    button.onclick = () => showPhoto(button.ariaLabel)
  }
  $('figure').onpointerdown = event => {
    if (event.target.closest('button')) return
    track(event, () => {}, end => {
      const dx = end.x - event.x
      if (Math.abs(dx) > Math.max(32, Math.abs(end.y - event.y))) showPhoto(dx < 0 ? 'Next photo' : 'Previous photo')
    })
  }
  function shortcut(event) {
    if (event.shiftKey && (event.metaKey || event.ctrlKey) && event.code === 'KeyD') {
      event.preventDefault()
      openScratch()
    } else if (event.key === 'Escape' && zoomed()) {
      toggleZoom(active())
    } else if (active() === 1 && ['ArrowRight', 'ArrowLeft'].includes(event.key)) {
      showPhoto(event.key === 'ArrowRight' ? 'Next photo' : 'Previous photo')
    }
  }
  document.addEventListener('keydown', shortcut)
  function connectGuide() {
    const guide = $('iframe').contentDocument
    guide.addEventListener('pointerdown', () => select(2))
    guide.addEventListener('keydown', shortcut)
  }
  $('iframe').onload = connectGuide
  connectGuide()
  showPhoto()
  $('#loading').remove()
  main.hidden = false
  layout()
  new ResizeObserver(layout).observe(workspace)
  compact.addEventListener('change', layout)
}

start().catch(error => {
  console.error(error)
  main.hidden = true
  document.body.insertAdjacentHTML('beforeend', '<p>Could not open Lunar Atlas. <a href="./">Retry</a> or <a href="../documentation/workspacekit/lunaratlas/">open the guide</a>.</p>')
  $('#loading')?.remove()
})
