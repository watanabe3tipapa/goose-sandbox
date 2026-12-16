#!/usr/bin/env bash
# Verify the Goose mdcheck companion against Markdown / Quarto (.qmd)
# / MDV (.mdv) fixtures and an Editor-generated .qmd export.
#
# Usage: GOOSE=/path/to/goose GooseEditor/tools/verify.sh
# Requires: bash, python3, node (for the Editor model export check).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

GOOSE_BIN="${GOOSE:-}"
if [ -z "$GOOSE_BIN" ]; then
  GOOSE_BIN="$(command -v goose || true)"
fi
if [ -z "$GOOSE_BIN" ] || [ ! -x "$GOOSE_BIN" ]; then
  echo "error: Goose compiler not found. Set GOOSE=/path/to/goose." >&2
  exit 1
fi
command -v python3 >/dev/null || { echo "error: python3 not found." >&2; exit 1; }
command -v node >/dev/null || { echo "error: node not found (needed to generate the Editor export)." >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

run_ok() {
  local input="$1" name="$2"
  "$GOOSE_BIN" run GooseEditor/tools/mdcheck.goose -- --in "$input" --out "$TMP/$name.json" >/dev/null
  echo "ok (exit 0): $input -> $name.json"
}

run_ok GooseEditor/tools/fixtures/sample.md sample
run_ok GooseEditor/tools/fixtures/sample.mdv sample-mdv
run_ok GooseEditor/tools/fixtures/sample.qmd sample-qmd
run_ok GooseEditor/tools/fixtures/frontmatter.mdv frontmatter

# Editor-generated Quarto export (documentToQuarto) as a compatibility input.
node -e '
const m = require("./GooseEditor/editor/lib/model.js");
const doc = m.parseMarkdown("# 週報サンプル\n\n本文です。\n\n- 項目1\n");
process.stdout.write(m.documentToQuarto(doc, { title: "週報サンプル", author: "Goose Editor", date: "2026-12-16" }));
' > "$TMP/editor-export.qmd"
run_ok "$TMP/editor-export.qmd" editor-export

# Broken fixture must fail with an unclosed-fence issue (report still written).
set +e
"$GOOSE_BIN" run GooseEditor/tools/mdcheck.goose -- --in GooseEditor/tools/fixtures/broken.md --out "$TMP/broken.json" >/dev/null 2>&1
broken_status=$?
set -e
if [ "$broken_status" -eq 0 ]; then
  echo "error: broken.md unexpectedly passed" >&2
  exit 1
fi
echo "ok (exit nonzero): broken.md -> broken.json"

python3 - "$TMP" <<'PY'
import json
import sys
from pathlib import Path

tmp = Path(sys.argv[1])


def load(name):
    return json.loads((tmp / f"{name}.json").read_text())


sample = load("sample")
assert sample["title"] == "週報サンプル", sample
assert [o["level"] for o in sample["outline"]] == [1, 2]
assert sample["statistics"]["fence_delimiters"] == 2
assert sample["statistics"]["lists"] == 2
assert sample["statistics"]["front_matter"] is False
assert sample["issues"] == []

broken = load("broken")
assert broken["issues"] == [{"kind": "unclosed-fence", "line": 5}], broken

mdv = load("sample-mdv")
assert mdv["statistics"]["front_matter"] is True, mdv
assert mdv["statistics"]["containers"] == 1, mdv
assert mdv["statistics"]["headings"] == 2, mdv  # heading-like line inside ```chart fence excluded
assert mdv["title"] == "Q1 Results", mdv
assert mdv["issues"] == []

qmd = load("sample-qmd")
assert qmd["statistics"]["front_matter"] is True
assert qmd["title"] == "週報サンプル"
assert qmd["issues"] == []

fm = load("frontmatter")
assert fm["title"] == "Front Matter Title", fm
assert fm["outline"] == []

exported = load("editor-export")
assert exported["statistics"]["front_matter"] is True
assert exported["title"] == "週報サンプル"
assert exported["statistics"]["headings"] == 1

print("mdcheck compatibility assertions OK")
PY

echo "mdcheck verify OK ($("$GOOSE_BIN" version))"
