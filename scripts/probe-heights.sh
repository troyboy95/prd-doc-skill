#!/bin/bash
# Report the natural height of every .page in a PRD, against the 1056px print budget.
# In print each .page is height:100vh and overflow is CLIPPED SILENTLY, so this must
# pass before any PDF is exported.
# Usage: probe-heights.sh /path/to/doc.html
set -euo pipefail
SRC="${1:?usage: probe-heights.sh <file.html>}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHROME="$("$HERE/find-chrome.sh")"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp "$SRC" "$TMP/probe.html"
cat >> "$TMP/probe.html" <<'JS'
<script>
var out=[];document.querySelectorAll(".page").forEach(function(p,i){
  p.style.minHeight="0px";p.style.height="auto";
  var h=p.getBoundingClientRect().height;
  out.push("p"+i+"="+h.toFixed(1)+(h>1056?" OVER":""));
});
document.title=out.join(" | ");
</script>
JS
"$CHROME" --headless --disable-gpu --dump-dom "file://$TMP/probe.html" 2>/dev/null \
  | grep -o '<title>[^<]*</title>' | sed 's|</*title>||g'
