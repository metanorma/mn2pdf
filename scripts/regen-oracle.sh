#!/usr/bin/env bash
# Regenerate the frozen parity oracle artifacts from the Java/Saxon/FOP
# reference build. REFERENCE MAINTENANCE ONLY: the production backend and
# CI tests never invoke Java; they compare against the committed files under
# oracle/corpus/<flavor>/.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
version="${MN2PDF_JAR_VERSION:-2.85}"
jar="$repo/target/mn2pdf-${version}.jar"

if [ ! -f "$jar" ]; then
  echo "missing Java reference jar $jar — run \`make java-reference\` first" >&2
  exit 1
fi

for flavor in evs oiml iala; do
  dir="$repo/oracle/corpus/$flavor"
  if [ ! -d "$dir" ]; then
    echo "skipping $flavor: no frozen corpus inputs at $dir" >&2
    continue
  fi
  tmp="$(mktemp -d)"
  echo "== regenerating $flavor oracle"
  java -Xss5m -Xmx2048m -jar "$jar" \
    --xml-file "$dir/document.presentation.xml" \
    --xsl-file "$dir/stylesheet.xsl" \
    --pdf-file "$tmp/reference.pdf"
  java -Xss5m -Xmx2048m -jar "$jar" \
    --xml-file "$dir/document.presentation.xml" \
    --xsl-file "$dir/stylesheet.xsl" \
    --pdf-file "$tmp/reference.fo.pdf" \
    --debug --skip-pdf-generation
  cp "$tmp/reference.pdf" "$dir/reference.pdf"
  cp "$tmp/reference.fo.pdf.fo.xml" "$dir/reference.fo"
  rm -rf "$tmp"
done

python3 - "$repo/oracle/corpus" <<'PY'
import hashlib, json, sys
from pathlib import Path
root = Path(sys.argv[1])
for flavor in ("evs", "oiml", "iala"):
    d = root / flavor
    if not (d / "oracle.json").exists():
        continue
    meta = json.loads((d / "oracle.json").read_text())
    for name in ("document.presentation.xml", "stylesheet.xsl", "reference.pdf", "reference.fo"):
        meta.setdefault("sha256", {})[name] = hashlib.sha256((d / name).read_bytes()).hexdigest()
    (d / "oracle.json").write_text(json.dumps(meta, indent=2, sort_keys=True) + "\n")
PY
echo "oracle regenerated — review the git diff, re-run the Rust parity gates, and commit"
