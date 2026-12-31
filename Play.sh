#!/bin/sh
set -eu
cd "$(dirname "$0")"
exec ./godot-runtime --main-pack Starling.pck "$@"
