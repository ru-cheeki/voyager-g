# Voyager — Godot 4.7 port

The browser game (`js/`, `index.html`) rewritten in GDScript for Godot 4.7, with its UI built from Godot controls. It runs in the editor, on the desktop, and as a web export.

## Run it

1. Install Godot 4.7 (the standard build; no .NET needed).
2. Open `godot/project.godot` in the editor (Import → select the file) and press Play (F5).

The game saves itself every Cycle and every 10 seconds to `user://voyager_save.save` (Settings → Export/Import moves a save between machines). Achievements are kept in `user://achievements.save`.

## Export it for the web

In the editor: Project → Export → **Web** (the preset is in `export_presets.cfg`) → Export Project. Install the export templates first (Editor → Manage Export Templates). From the command line:

```
GODOT=/path/to/godot ./godot/build.sh
```

This writes `godot/build/web/` (index.html, .wasm, .pck …). Serve that folder over HTTP (e.g. `python3 -m http.server` inside it). The preset is single-threaded, so it runs on plain static hosting such as GitHub Pages without special headers. `build/` is not committed.

## Game content

All content still lives in `js/data.js`. After changing it, run

```
node tools/godot/export_data.js
```

which writes `godot/data/data.json`, the file the Godot game loads (functions are dropped and `Infinity` becomes `1e18`). If you add new symbols as icons, rebuild the icon font with `python3 tools/godot/subset_symbols.py`.

## Layout

```
project.godot          settings and the autoloads (one per JS module, in load order)
scenes/main.tscn       the game window
scripts/core/          the rules, ported from js/: db (loads data.json), util, log, audio, planets, state,
                       officers, galaxy, colonies, economy, research, ships, missions, explore, trade,
                       achievements, battle, ai, game (turn loop, battle ticker, autosave)
scripts/ui/            the UI: main (window, top bar, navigation, dialogs, tutorial), screens, hangar,
                       battle_view, starmap (custom-drawn map), art (procedural pixel art), kit (helpers)
assets/ships/          the grey ship sprite templates (recoloured per faction at runtime)
assets/sfx/            recorded sound effects
assets/fonts/          VT323 and Silkscreen (OFL) and an icon subset of GNU Unifont (see assets/fonts/README.md)
data/data.json         game content, generated from js/data.js
tests/                 headless tests (below)
```

The game state `G` is the same dictionary shape as the JS game's, so the GDScript reads like the JS it came from: `G.res.metal`, `D.buildings[key].cost`. The UI rebuilds the current screen whenever `Game.changed` fires.

## Tests

```
godot --headless --path godot res://tests/sim.tscn -- 150      # rules only: a bot plays 150 Cycles, then save/load
godot --headless --path godot res://tests/ui_test.tscn -- 60   # builds every screen, tab and dialog while a bot plays
xvfb-run godot --path godot res://tests/shots.tscn -- /tmp/out # screenshots of a few screens
```

## Not ported yet

Music (`js/music.js`), the ship's voice (`js/voice.js`), the synthesised sound effects (the recorded ones in `assets/sfx` play), the full face renderer (`js/faces.js`; portraits use a simpler renderer of the same face specs), tester mode, the Bot Lab and Combat Lab, and the tutorial's practice battle (its battle steps are shown as text). The game logic is a straight port, so 3D models, environments and new UI can be added on top of the same `G` and module functions.
