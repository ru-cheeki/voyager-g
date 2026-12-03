#!/bin/sh
# Voyager — export the Godot web build to godot/build/web. GODOT: path to the Godot 4.7 editor binary.
set -e
cd "$(dirname "$0")"
node ../tools/godot/export_data.js
mkdir -p build/web
"${GODOT:-godot}" --headless --path . --export-release "Web" build/web/index.html
