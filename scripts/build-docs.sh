#!/bin/bash
# Build the four public products, then combine them into a single static site.
set -euo pipefail
cd "$(dirname "$0")/.."

base="${DOCC_BASE_PATH:-WorkspaceKit}"
work=$(mktemp -d "${TMPDIR:-/tmp}/workspace-docs.XXXXXX")
trap 'rm -rf "$work"' EXIT
swift package dump-symbol-graph --skip-synthesized-members --emit-extension-block-symbols
graphs=.build/out/symbolgraph
if [[ ! -d "$graphs" ]]; then graphs=.build/symbol-graphs; fi

archives=()
for module in WorkspaceKit WorkspaceCore WorkspaceUI ActionKit; do
    mkdir "$work/$module"
    cp "$graphs/$module.symbols.json" "$graphs/$module"@*.symbols.json "$work/$module/"
    archive="$work/$module.doccarchive"
    xcrun docc convert "Sources/$module/$module.docc" \
        --additional-symbol-graph-dir "$work/$module" \
        --fallback-display-name "$module" \
        --fallback-bundle-identifier "co.exegia.$module" \
        --hosting-base-path "$base" --transform-for-static-hosting \
        --warnings-as-errors --output-dir "$archive"
    archives+=("$archive")
done

xcrun docc merge "${archives[@]}" --synthesized-landing-page-name WorkspaceKit \
    --output-path "$work/site.doccarchive"
site=.build/documentation/WorkspaceKit.doccarchive
mkdir -p .build/documentation
rm -rf "$site"
mv "$work/site.doccarchive" "$site"
# GitHub Pages serves the repository root before DocC's documentation route.
cat > "$site/index.html" <<'HTML'
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>WorkspaceKit documentation</title>
<meta http-equiv="refresh" content="0; url=documentation/"></head>
<body><a href="documentation/">Browse WorkspaceKit documentation</a></body></html>
HTML
touch "$site/.nojekyll"
echo "Built $site"
