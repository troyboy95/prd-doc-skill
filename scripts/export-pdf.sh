#!/bin/bash
# Render a PRD to PDF at letter size with no browser header/footer.
# Usage: export-pdf.sh /path/to/doc.html /path/to/out.pdf
set -euo pipefail
SRC="${1:?usage: export-pdf.sh <in.html> <out.pdf>}"
OUT="${2:?usage: export-pdf.sh <in.html> <out.pdf>}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHROME="$("$HERE/find-chrome.sh")"
"$CHROME" --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$OUT" "file://$SRC" 2>&1 | grep -i written || true

PY="python3"
command -v "$PY" >/dev/null 2>&1 || PY="python"
"$PY" - "$OUT" <<'PY_EOF'
import re,sys
d=open(sys.argv[1],'rb').read()
print('pdf pages:', len(re.findall(rb'/Type\s*/Page[^s]', d)))
PY_EOF
