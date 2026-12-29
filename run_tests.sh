#!/usr/bin/env bash
# Refresh the class cache, then run every test in four parts at once.
# Set GODOT if it is not on PATH.
set -euo pipefail
cd "$(dirname "$0")"
godot=${GODOT:-godot}
parts=4
"$godot" --headless --path . --import >/dev/null 2>&1 || true
pids=()
for ((i = 0; i < parts; i++)); do
	"$godot" --headless --path . -s tests/run_tests.gd -- "$i" "$parts" &
	pids+=($!)
done
status=0
for pid in "${pids[@]}"; do
	wait "$pid" || status=1
done
[ "$status" = 0 ] && echo "ALL PARTS PASSED" || echo "SOME TESTS FAILED"
exit "$status"
