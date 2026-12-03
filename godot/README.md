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
project.godot          settings, the theme and the autoloads (one per JS module, in load order, then UI)
theme/voyager.tres     the look: fonts (VT323 with the icon font as fallback), buttons, panels, card/label/bar styles
scenes/main.tscn       the game window: top bar, navigation, the screens, toasts, tutorial, dialogs
scenes/shell/          top bar (and its stat chip), navigation, toasts, tutorial panel, dialog layer
scenes/screens/        one scene per screen; the Hangar's tabs in screens/hangar/
scenes/star_map/       the galaxy maps (3D: star_map_3d with a star_light per star; 2D for flat galaxies from older
                       saves), the solar system map and the system panel of the Star Map screen
scenes/dialogs/        dialog contents: difficulty, commander, new ship, ship details, battle report, game over, …
scenes/components/     repeated pieces the screens fill in: planet, building, tech, fleet, ship, battle unit,
                       trading post, officer, achievement, log row …
scripts/core/          the rules, ported from js/: db (loads data.json), util, log, audio, planets, state,
                       officers, galaxy, colonies, economy, research, ships, missions, explore, trade,
                       achievements, battle, ai, game (turn loop, battle ticker, autosave)
scripts/ui/            main.gd (starts the game), ui.gd (autoload UI: open screen, selection, dialogs, toasts),
                       game_flow.gd (start of a game, game over, reports), art.gd (procedural pixel art),
                       kit.gd / txt.gd (small node and text helpers), and one script per scene in folders that
                       mirror scenes/ (shell, screens, star_map, dialogs, components)
assets/ships/          the grey ship sprite templates (recoloured per faction at runtime)
assets/sfx/            recorded sound effects
assets/fonts/          VT323 and Silkscreen (OFL) and an icon subset of GNU Unifont (see assets/fonts/README.md)
data/data.json         game content, generated from js/data.js
tests/                 headless tests (below)
```

The game state `G` is the same dictionary shape as the JS game's, so the GDScript reads like the JS it came from: `G.res.metal`, `D.buildings[key].cost`.

**How the UI fits together.** `main.tscn` puts the navigation on the left and the `Workspace` (`shell/workspace.gd`) beside it: the map area, always visible, and `ScreenHost` with the open screen. The map area shows the galaxy, or on the Colonies screen the solar system map of the selected system. Every screen is a child of `ScreenHost`, named after its id (`overview`, `map`, `colonies`, `fleets` …); `UI.go("map", id)` shows one (for `map` and `colonies` the argument selects a system, read back with `UI.system_id()`). The galaxy map is the 3D one when `Galaxy.is_3d()` (new games), else the 2D one. The workspace gives each screen its panel width (`WIDTH`); the screens in `FULL` (Overview, Statistics) take the whole width and hide the map. The game opens on `UI.DEFAULT_SCREEN`, the Hangar's fleets. Time runs in `Clock` (`scripts/ui/clock.gd`): every 4 s it calls `Game.sub_tick()`; after the last sub-cycle `Game` ends the Cycle. `Game.end_cycle()` (the button, and the tests) lets the remaining sub-cycles pass at once. When the game changes (`Game.changed`), `UI` emits `redraw` once per frame, and the open screen's `refresh()` updates its nodes from `G`. The fixed parts of a screen live in its scene and are reached by unique name (`%Name`); lists are filled with component scenes (`show_…()` sets one up). Dialogs are content scenes with a small `open()` (`ShipDialog.open(id)`), shown by the dialog layer. To restyle, edit the theme; to rearrange a screen, edit its scene in the editor.

## Tests

```
godot --headless --path godot res://tests/sim.tscn -- 150      # rules only: a bot plays 150 Cycles, then save/load
godot --headless --path godot res://tests/ui_test.tscn -- 60   # builds every screen, tab and dialog while a bot plays
xvfb-run godot --path godot res://tests/shots.tscn -- /tmp/out # screenshots of a few screens
```

## Not ported yet

Music (`js/music.js`), the ship's voice (`js/voice.js`), the synthesised sound effects (the recorded ones in `assets/sfx` play), the full face renderer (`js/faces.js`; portraits use a simpler renderer of the same face specs), tester mode, the Bot Lab and Combat Lab, and the tutorial's practice battle (its battle steps are shown as text). The game logic is a straight port, so 3D models, environments and new UI can be added on top of the same `G` and module functions.
