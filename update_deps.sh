#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
version=${1:?Usage: ./update_deps.sh <version>}
actual=$(sed -n 's/^version = "\([^"]*\)"$/\1/p' vendor/rabbit-tea/moon.mod)
if [ "$version" != "$actual" ]; then
  echo "Check out Rabbit Tea $version in vendor/rabbit-tea first." >&2
  exit 1
fi

python3 - "$version" <<'PY'
from pathlib import Path
import re
import sys

for manifest in Path.cwd().glob("*/moon.mod"):
    source = manifest.read_text()
    updated = re.sub(r'(?<=Yoorkin/rabbit-tea@)[^"]+', sys.argv[1], source)
    manifest.write_text(updated)
PY
