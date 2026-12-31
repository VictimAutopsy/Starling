#!/usr/bin/env bash
# Run from the repository root. Keep artifacts and test saves outside the project.
set -euo pipefail
out=$(realpath -m "${1:?Specify a new output directory}")
[[ "$out" != "$PWD" && "$out" != "$PWD/"* ]]
mkdir "$out"
export HOME="$out/home"
mkdir "$HOME"
godot --version | grep -F '4.7.2.stable'
godot --headless --import >"$out/import.log" 2>&1
godot --headless --export-pack Linux "$out/Starling.pck" >"$out/export.log" 2>&1
test -s "$out/Starling.pck"
check() {
    local log="$out/$1.log"
    shift
    if ! timeout 150 godot --headless --main-pack "$out/Starling.pck" --quit-after 160 "$@" >"$log" 2>&1 ||
       ! grep -q 'COMPLETE' "$log" || grep -Eq 'ERROR:|Assertion failed' "$log"; then
        cat "$log"
        exit 1
    fi
    grep COMPLETE "$log"
}
for test in site_test stride_test visual_checks port_test quit_test; do
    check "$test" --script "res://tools/$test.gd" -- deck
done
for suite in flight voyage wild relay; do
    check "$suite" -- test deck "$suite"
done
(cd "$out" && sha256sum Starling.pck > Starling.pck.sha256)
