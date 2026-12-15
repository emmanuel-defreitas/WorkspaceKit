// Renders every cuelume cue in every theme to `<theme>-<cue>.wav`, with cuelume's own
// offline renderer (its scripts/sound.mjs). cuelume has no audio files: its cues are
// synthesis code, so this is how ActionKit gets them as files. Needs Node 23.2 or later.
//
//   git clone https://github.com/danielwh2/cuelume.git /tmp/cuelume
//   node Packages/ActionKit/Scripts/render-cuelume-sounds.mjs /tmp/cuelume \
//     Packages/ActionKit/Sources/ActionKit/Resources/Sounds
//
// It writes a `dist` folder inside the cuelume checkout, and nothing else outside the
// output folder.
import { mkdirSync, readdirSync, readFileSync, writeFileSync, statSync } from "node:fs";
import { stripTypeScriptTypes } from "node:module";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const [repo, out] = process.argv.slice(2).map((p) => resolve(p));

// What `npm run build` would do, without npm: the sources with their types removed.
function build(from, to) {
  mkdirSync(to, { recursive: true });
  for (const name of readdirSync(from)) {
    const source = join(from, name);
    if (statSync(source).isDirectory()) build(source, join(to, name));
    else if (name.endsWith(".ts")) {
      writeFileSync(join(to, name.replace(/\.ts$/, ".js")), stripTypeScriptTypes(readFileSync(source, "utf8")));
    }
  }
}
build(join(repo, "src"), join(repo, "dist"));

const { THEMES, SR, stereo, wav } = await import(pathToFileURL(join(repo, "scripts/sound.mjs")).href);

// The renderer leaves room for the whole reverb tail; cut what's below -80 dB at the end.
function trimmed([left, right]) {
  let last = 0;
  for (let i = 0; i < left.length; i++) if (Math.abs(left[i]) > 1e-4 || Math.abs(right[i]) > 1e-4) last = i;
  const end = Math.min(left.length, last + Math.round(0.02 * SR));
  return [left.slice(0, end), right.slice(0, end)];
}

mkdirSync(out, { recursive: true });
let count = 0, peak = 0;
for (const theme of Object.keys(THEMES)) {
  for (const cue of Object.keys(THEMES[theme])) {
    const take = trimmed(stereo(theme, cue));
    for (const channel of take) for (const v of channel) peak = Math.max(peak, Math.abs(v));
    wav(join(out, `${theme}-${cue}.wav`), [take], 0);
    count++;
  }
}
console.log(`wrote ${count} cues, themes: ${Object.keys(THEMES).join(", ")}, cues: ${Object.keys(THEMES.default).join(", ")}, peak ${peak.toFixed(3)}`);
