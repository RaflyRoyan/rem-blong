#!/usr/bin/env bash
# Refresh the class cache, then run every test. Set GODOT if it is not on PATH.
set -euo pipefail
cd "$(dirname "$0")"
godot=${GODOT:-godot}
"$godot" --headless --path . --import >/dev/null 2>&1 || true
exec "$godot" --headless --path . -s tests/run_tests.gd
