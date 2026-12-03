# Changelog

Versions: MINOR for new features, PATCH for fixes and tweaks. The version shown in the game's bottom-right corner comes from `js/version.js`.



## 0.119.1 — 2026-12-03
- **3D star map: the view turns up and down through about 170°**, from 85° below the galactic plane to 85° above it (it was about 5° to 86° above), so you can look at the galaxy from underneath as well.

## 0.119.0 — 2026-12-03
- **Godot port: Cycles run on their own.** A Cycle is now 4 **sub-cycles** of 4 seconds (`DATA.clock`). The top bar shows one little bar per sub-cycle: finished ones stay lit, the running one blinks once a second, the rest are dark. **▶ Play / Pause** (Space) starts and stops time; **End Cycle** (Enter) still ends the Cycle at once, letting its remaining sub-cycles pass.
- **The game is paused when it loads**, and pauses itself when the window loses focus or the browser tab is hidden (you resume it yourself). Time also stands still during the tutorial, while a dialog is open, during a battle, before a difficulty is chosen and after the game is over.
- **Construction is timed in sub-cycles**: it finishes on the sub-cycle it began, whole Cycles later (started on Cycle 3 · 2, 3 Cycles to build: ready on Cycle 6 · 2). Construction sites, colonies and system projects show "ready on Cycle 6 · 2". Production, fleet and probe travel, research and the xenos still move once per full Cycle.
- Saves from before keep working: they get sub-cycle 1, and a construction site with *n* Cycles to go finishes as the Cycle *n* from now begins. Imported saves now get the same load fixes as saved ones.
- The tutorial explains the clock in this version (a `godot` text on the Cycles step and the battle step, which the browser game ignores), and its numbers ({repair}, {build} …) are now filled in, as in the browser game.
- The browser game in `js/` is unchanged.

## 0.118.1 — 2026-12-03
- **3D star map: height lines can be switched off, and are off by default.** The lines from every star down to the galactic plane looked like hyperlanes to new systems. A **Height lines** toggle in the map's top-right corner shows them; the choice is remembered.
- **One dust grain per planet**: each charted star's light now falls on as many grains as the system has planets, on their orbits (hot worlds close, frozen ones far out) and sized by planet size, instead of a cloud of 28 that looked like planets.
- The tutorial's 3D Star Map text mentions both.

## 0.118.0 — 2026-12-03
- **Godot port: a three-dimensional galaxy.** New games make the galaxy a thick disc: systems lie up to 140 units above or below the galactic plane (`DATA.galaxy.depth`), and distances, danger and hyperlanes are measured in 3D. So that the map isn't sparser to travel, extra lanes reach a little farther in 3D (`extraLane3d`: 130 instead of 95; ~2.9 lanes per system and ~9 jumps to an alien home, as in a flat galaxy, over 20 generated galaxies each), and lanes may not pass within 14 units of each other (`laneClearance`) instead of not crossing.
- **The 3D star map** (`scenes/star_map/star_map_3d.tscn`): every star is a light source in its class colour (an OmniLight3D) that lights the dust around it, with a glowing core and halo, and it **flickers by its size**: dwarfs twinkle fast, giants breathe slowly and deeply, hypergiants heave; pulsars blink, black holes glow faintly. Hyperlanes, routes, owner rings, guards, trading posts, threats and the selection are drawn as on the 2D map, and a thin line drops from every star to the galactic plane to show its height. Drag to move, right-drag or Shift+drag to turn, wheel or pinch to zoom, click a star to select it.
- **Older saves keep their flat galaxy and the 2D star map**, and it keeps growing flat; the 3D map starts with the next new game. Nothing in the save needs converting (a 3D galaxy is marked by `galaxy.depth` and a `z` on every system).
- The tutorial's Star Map step has its own text for the 3D map (`text3d`). The browser game in `js/` is unchanged.

## 0.117.0 — 2026-12-03
- **Godot port: the Hangar's fleets are the home view.** The game opens on the Hangar (Fleets tab) beside the star map, and goes back there after the tutorial and after a battle.
- **Overview and Statistics use the whole window**: the star map is hidden on those two screens and comes back on every other one.
- The Fleets tab's info line now wraps, so the Hangar fits beside the map.

## 0.116.0 — 2026-12-03
- **Godot port: the solar system map is back, and it is where the Colonies are.** The browser game's solar system map (`js/sysmap.js`: the star's edge, planets to scale on their orbits, colony brackets, orbital stations, the trading post, habitability pips, guards at the jump point; pulsars, black holes, white dwarfs and hypergiants drawn specially) is ported as `scenes/star_map/system_map_view.tscn`.
- **Star Map and Colonies are two screens again, sharing the selected system.** Select a system on the galaxy map: the **Star Map** panel shows it (star, owner, route, raids, survey, guards and defenses, attack, trade), without the planet list. Click **Colonies** (in the navigation or the panel): the solar system map of that system takes the galaxy's place on the left, with a ✦ Star Map button to go back, and the panel lists its planets: your colonies with buildings and construction per layer and yields, free worlds with Settle or a colony expedition, the system's projects, and a row of buttons to each system you hold. Clicking a planet on the map highlights and scrolls to its card (and clicking a card marks the planet on the map).
- Replaces 0.115.0's combined "Systems" screen. The tutorial's Star Map and Colonies steps open their own screens again.

## 0.115.0 — 2026-12-03
- **Godot port: the star map is always on screen.** The window is now the navigation, the galaxy map (it fills the space that's left) and the open screen in a panel beside it, which can be dragged wider. Each screen has its own panel width. Clicking a system on the map opens it; opening a system from anywhere else (a trading post's system button, the list of your systems) selects it on the map and centres the view on it.
- **Colonies and the system view are one screen, "Systems"** (`scenes/screens/system.tscn`). It shows the selected system as the map's side panel did (star, owner, route, raids, survey, guards, attack, trade, projects, planets), and its planet cards now also list a colony's buildings and construction per layer, as the Colonies screen did. A row of buttons at the top jumps to each system you hold, with its colony count. The tutorial's Star Map and Colonies steps open this screen. The browser game in `js/` is unchanged.

## 0.114.0 — 2026-12-03
- **Godot port: the UI is made of scenes.** Every part of the window is now a scene you can open and edit in the Godot editor: the main window (`godot/scenes/main.tscn`), the top bar, navigation, toasts, tutorial panel and dialog layer (`scenes/shell/`), each screen (`scenes/screens/`, the Hangar's six tabs in `scenes/screens/hangar/`), the Star Map with its galaxy view and system panel (`scenes/star_map/`), every dialog (`scenes/dialogs/`) and the repeated pieces: planet, colony, building, technology, fleet, ship, battle unit, trading post, officer and achievement cards (`scenes/components/`).
- **The look is a theme resource**, `godot/theme/voyager.tres` (fonts, buttons, panels and card styles, label and bar styles), set as the project theme instead of being built in code.
- **The old `main.gd` is split up** by job: `main.gd` now only starts the game; `ui.gd` (autoload `UI`) holds the open screen, the selection and the dialog/toast entry points; `game_flow.gd` runs the start of a game, game over and battle reports; each scene has its own script next to the others of its kind in `scripts/ui/`. The UI test now also loads and instantiates every scene.

## 0.113.0 — 2026-12-03
- **Godot 4.7 port** in `godot/`: the whole game rewritten in GDScript, so it can run as a Godot project and be exported as a web app. The rules are a line-by-line port of the JS modules (one autoload per module: State, Galaxy, Colonies, Economy, Research, Ships, Missions, Explore, Trade, Battle, AI, Achievements, Officers, Game). The content is not copied by hand: `tools/godot/export_data.js` turns `js/data.js` into `godot/data/data.json`, so `js/data.js` stays the one place for game content.
- The UI is built in code with Godot controls: top bar (stores, net per Cycle, capacities, rationing, breakdown tooltips, End Cycle, Space/Enter), navigation, and the Overview, Star Map (pan/zoom, system panel: survey, colonize, settle, attack), Colonies, Buildings (best spot, Auto, per-colony build/upgrade/demolish, system projects), Research, Hangar (shipyard, forge, blueprints, fleets and lanes, officers, armory, ship details with weapon fitting, auto scrap, graveyard), Battle (choosing defenders, lanes, targeting, fire/restore/move/officer/Auto/Resolve/Retreat, report), Trade, Statistics chart, Achievements, Chronicle and Settings (save export/import, new game, sound) screens, plus the difficulty picker, commander editor and the tutorial.
- Pixel art is generated as in the browser: planets, stars, ship sprites recoloured from the grey templates, building icons; officer portraits are a simplified renderer of the same face specs.
- Not ported yet: music, the ship's voice, the synthesised sound effects (the recorded ones play), the full face renderer, tester mode, the Bot Lab and Combat Lab, and the tutorial's practice battle. The browser game in `js/` is unchanged.

## 0.112.0 — 2026-12-02
- **Blueprints.** A ship of yours that is destroyed or scrapped leaves a blueprint of its rarity 75 % of the time; every enemy ship destroyed in battle 10 % (paid out when the battle ends). In the new **Blueprints** panel in the Hangar (under the Shipyard), **2 blueprints build a ship of exactly that rarity** (you still pay for the hull, `DATA.blueprints.payHull`), and blueprints **trade up**: 5 Normal = 1 Strong, 50 = 1 Epic, 100 = 1 Legendary, 1000 = 1 Omega, and between the better ones at the same rates (10 Strong = 1 Epic, 2 Epic = 1 Legendary, 10 Legendary = 1 Omega). Tester mode starts with some of each.
- **Auto scrap for weapons**: a new Hangar panel melts down spare armory weapons by rarity (up to Legendary), size and kind (physical, energy, special) for 30 % of the forge's price each; with Auto on, matching weapons from the forge and battle salvage are melted down as they arrive. Fitted, Omega and bought weapons are never scrapped.
- The **battle report** now lists the blueprints recovered (from your losses and the enemy's), and auto-scrapped salvage is marked.
- Smoke test: blueprints trade up and build, weapons scrap.
## 0.111.0 — 2026-12-02
- **Omega ships in raids are rare again.** A raid's rarities are fitted to its power, and Omega was both the escorts' cap and the fallback, so about half the raids at 300 power and every raid from ~500 brought one. Now rarities are fitted from Normal to Legendary only (escorts at most Epic), leftover power goes into upgrading the commonest ships, and Omega only comes from a rare roll: one Omega ship in 0.01 % of raids per Cycle past Cycle 60, up to 1.5 % (Cycle 160: 1 %). `DATA.raidOmega`.
- Raids lost real strength with their Omega escorts (playtest, 10 games each, 200 Cycles: Commander defences won 39 % → 57 %), so mixed raids are now built to 96 % of the planned power instead of 88 % (`DATA.raidScale.mixed`): Commander back at 41 %, Learning 80 % (71 % before).

## 0.110.3 — 2026-12-02
- Added .gitignore for python venv and added fish script for running smoke test locally.

## 0.110.2 — 2026-12-02
- Modified weapon damage from 1.5 -> 1 and 0.5 -> 0.8 for the "strong" and "weak" weapon type for each defense

## 0.110.1 — 2026-12-02
- Removed song "Iron Psalm" it did not match the overall tone of the game.

## 0.110.0 — 2026-12-02
- **Planetary Defenses on the Star Map.** Systems with Bastions or Defense Platforms show **⛨ ▲n ◆m** under their name (Bastion levels, Platform levels; gold for yours, red for alien systems). The system panel and the map's hover card list the levels and what the Planetary Defenses card fields: shields, hull and the average damage of the Bastion Battery and Orbital Lance.
- The Bastion and Defense Platform descriptions said "+25 / +15 garrison"; that value hasn't been used for a long time. They now say what they do: a Bastion gives the Planetary Defenses +30 hull and a stronger Bastion Battery (physical) per level, a Platform +18 shields and a stronger Orbital Lance (energy). The raid tutorial step says so too.

## 0.109.3 — 2026-12-02
- Added the voice file for the "Research completed!" line (`assets/voice/research.mp3`).

## 0.109.2 — 2026-12-02
- Fix: after ships changed lanes, the target arrow often pointed at where a ship used to be. The arrow was measured while the moved ships were still sliding over from their old lanes (and wasn't redrawn afterwards); it now uses where each card ends up. The targeting itself was right (the ◎ marker showed it); only the arrow was off. Checked with 40 forced moves on both sides: the arrow was wrong after 14 of them before, after none now.

## 0.109.1 — 2026-12-02
- Battle: a planned move (◀ ▶ or drag and drop, before **Confirm**) now shows the row exactly as it will be: the moving ship stands in its new lane and the ships making room in theirs, level with the rest (no longer slightly raised or nudged aside), dashed gold with a "lane 2 → 3" tag, sliding into place as you change the plan. The target marker and arrow already point at the ship it will aim at from there.

## 0.109.0 — 2026-12-02
- **Battles are easier to follow.** After every action the board now pauses before the next enemy ship (or yours on Auto) acts: 1.7 s after a shot, 2 s after a move, 2.3 s after a special weapon (before: one action every 0.65 s). A ship that fires lunges towards the other side, glows (red for the enemy, gold for yours) and shows the weapon it fires; ships that change lanes slide from their old lane into the new one and glow, and the moving ship shows **⇄ LANE n**. Resolve instantly is unchanged.
- **Drag and drop in battle:** the drop slots between your ships are now exactly the size of a ship card, and the cards no longer shrink while you drag; if the row gets too wide it scrolls sideways (automatically while you drag near its edge), with the dragged card staying in place.
- Fix: when an Assistant line ended (or its sound file was missing) while you clicked something in Settings, the screen redrew mid-click and the click was lost (e.g. **Tracks** didn't open). The redraw now waits for the click to finish.

## 0.108.2 — 2026-12-02
- Fix: the game didn't load (a stray `}` in `js/voicelines.js` from 0.108.1).
- Fix: the "Research completed!" line played every Cycle, cutting off any other line; it now plays only when research finishes.

## 0.108.1 — 2026-12-02
- New Assistant voice line for finished research (trigger `research`, replacing the research sound effect).

## 0.108.0 — 2026-12-02
- **Trading posts sell weapons.** New service **⚙ Weapons**: 3–4 single rolled weapons per post, delivered to the armory (fit them in a ship's details). Never Normal, rolled much rarer than ships (Epic or better about a third of the time, half at an Arms Dealer), and about 40 % are ✦ special weapons (Overdrive, EMP, Virus, Interceptor). Prices 0.3–4 Crypto Shards by rarity and size, ×1.5 for a special.
- **New post kind: Arms Dealer**, whose speciality is weapons (prices ×1.1).
- **Every trading post now offers exactly two services**: its speciality and one other (1–3 before). Posts in old saves keep their speciality and their first other service.
- New achievement **Gunrunner** (buy a weapon, ♃ 0.25). The bot lab's bots buy special weapons when they have shards to spare.

## 0.107.0 — 2026-12-02
- **Four new music tracks**, made with the same live Web Audio engine. Normal rotation: **Dead Star Liturgy** (slow brass chorale in open fifths, tolling bell, a distant choir answering, timpani) and **The Long Watch** (cold string arpeggio, a slightly flat music-box lullaby, creaking hull, a heartbeat when raids near). Battle (⚔): **Void Breach** (168 BPM: breach alarms, galloping crushed riff, blast beats, a diminished lead spiralling down) and **Steel Psalm** (92 BPM war march: crushed bass, hammered steel, a choir and brass hymn). Fights now rotate through all four battle tracks. Loudness matched to the existing tracks; the new battle tracks cost about as much to play as Plasma Burns (≈77 audio nodes/s, less with Light audio).

## 0.106.3 — 2026-12-02
- Fix: on desktop the Settings → Music tile hid its **Tracks** button (so no track could be picked), because tiles had a fixed 150 px height and v0.106 added two rows. Tiles now grow with their content on every screen size, and the Music tile is more compact: Tracks sits next to Next, Battle music and Light audio share a row (their explanations moved into hover cards). The smoke test now checks that no Settings tile cuts off its content and that the track list opens.

## 0.106.2 — 2026-12-02
- New Assistant voice line: `assets/voice/battle_control.mp3`.

## 0.106.1 — 2026-12-02
- **Less processing for the music (crackling on phones).** New **Light audio** setting (Settings → Music: Auto / On / Off; Auto = on for phones and tablets): all sound runs at 24 kHz instead of 44.1–48 kHz (half the work for every note), the reverb is mono with a 3-second tail instead of stereo 5.5 s, choir notes use two voices instead of three, and battle-track notes one oscillator without doubled fifths. Switching rebuilds the audio context; music keeps playing. Measured with the whole soundtrack (20 s of each of the eight tracks): 37.3 s of rendering work on a phone before, 5.6 s now, about a sixth (Plasma Burns 0.58× → 0.09× of real time).
- On every device: notes share their send gains (each note used to make two), and the battle synths share their distortion and bit-crush chains (`Music.bus`), which halves the battle tracks' audio nodes (Plasma Burns 160 → 78 per second). With a fixed random seed, the older tracks render exactly as before in full mode; both battle tracks were levelled back to their previous loudness.

## 0.106.0 — 2026-12-02
- **Battle music.** When a fight starts, the music cuts to a battle track at the next bar (the two take turns), and when it is over it goes back to the track it interrupted. Settings → Music has a **⚔ Battle music** on/off switch; battle tracks carry a ⚔ tag in the track list and can be played by hand. Battle tracks are left out of the normal rotation.
- **Plasma Burns** (new battle track, 150 BPM, E Phrygian): chugging distorted, bit-crushed riffs over a double kick, a half-time breakdown of crushed power chords, a dissonant square lead, and a break of static under a siren. Inspired by Andrew Hulshult's industrial-metal shooter scores (an original piece, not a cover).
- **Iron Mire** (new battle track, 104 BPM, D with a flat fifth): hammered pipes, a crushed saw bass over a sub, a hydraulic hiss at each phrase, diminished stabs and low warning beeps. Inspired by Frank Klepacki's industrial RTS scores (also original).
- The music engine gained hard synths for these: `M.crush` (detuned saws and squares through soft clipping and a bit-depth staircase, with a filter sweep), `M.kick`, `M.snare`, `M.hat`, `M.sub`, `M.beep` and `M.clank`. Both tracks sit within ~1 dB of Iron Tide's loudness and never clip.

## 0.105.0 — 2026-12-02
- **Interceptor Missile**, a fourth special weapon (Strong or better, recharge 2). It covers one ship of your own side: press it, then pick the ship from a row of buttons, each showing the shot it would stop ("stops ≈23"). The ship gets a **⛊ Intercept** banner, and the next hit on it is shot down and does no damage ("an interceptor shoots it down"), then the cover is used up. It stops weapon hits only. The computer covers its ship under the heaviest fire. It rolls like the other specials, and the tester armory has one in every size. Combat Lab: ~50 % for the fleet that carries it, so a tactical choice like the others.
- **Special weapons never miss.** The Virus SLCM (the only one that rolled to hit) now always hacks its target; Combat Lab ~55 % for its fleet (was ~53 %).
- The buff/debuff system gained a `block` modifier (stop the next hit, then expire).
- Rules of engagement, the tutorial's damage step, combat.md (§2.4 and §4.9) and the concept (§7.2) are updated.
- Playtest (5 games, 150 Cycles), raid defences won: Learning 16/19 (84 %), Commander 23/46 (50 %), in line with v0.104 (76 % and 44 % over 10 games). Smoke test: 120 ok.

## 0.104.0 — 2026-12-02
- **Legends are offered again.** `DATA.trade.legendChance` and `legendPrice` went missing in v0.89.1 (with a tutorial edit), so trading posts never offered one of the ten Legend officers. Restored: a post that recruits offers a Legend 25 % of the time, for 3 Crypto Shards × its prices.
- **Raids bring Large ships.** A raid of 400 power or more now always includes a Large ship (`DATA.raidScale.largeFrom`), so the Small-beats-Large counter has something to hit: at 500 power about a fifth of a raid's ships are Large (before, none until ~700).
- **The Virus SLCM is guided:** it seeks the most dangerous enemy that isn't hacked yet (the best expected shot), in any lane and without the across-lanes penalty, and recharges in 2 turns (was 3). The battle button names its target. Combat Lab (1,200 battles): ~53 % for the fleet that carries it, up from ~45 % when it could only hit the ship opposite.
- **Officer abilities use the buff/debuff system.** Smoke and Mirrors (☁ Blinded), Coordinated Strike (⚔ Coordinated), Brace for Impact (⛨ Braced), Mark the Prey (◎ Marked), Evasive Pattern (↯ Evasive), Sermon of Fire (✝ Fervor) and Gravity Snare (⌖ Snared) now put an effect on the ships they touch, with a banner on each card. Effects can last a number of the ship's turns, until the round ends, or the whole battle, and can change evasion and speed as well as damage and hit chance. Battle cards show evasion and speed with effects included. Combat Lab: officer win rates unchanged (64–85 %).
- **The bot uses the late-game systems:** it picks its research between levels (cheapest first; once raids are near, the path to Advanced Ship Fabrication at half price), hires officers at trading posts when it has shards to spare and gives each a fleet, and fits special weapons from the armory. Fixed along the way: the bot's research never left the first project it was given, because a finished level's overflow started the next one before the bot looked. The bot now spreads its research and makes far more of it (about 54 per Cycle at Cycle 150, was 7). Bot Lab and `playtest.py` show a **Late game** row (Fabrication level, officers and hired, ships with a special weapon).
- **Smoke test** (`tools/smoke/smoke.py`, see its README): opens the game headless on 1920×1080, 1366×768 and two phone sizes, and checks every screen, a battle (fire, a confirmed move, Auto, Resolve, a raid defence), the Hangar (readable fleet cards, ship panel, scrap warning, weapon swap), five Cycles, save and reload, and both labs. It fails on a script error or broken layout and exits 1. 120 checks, about two minutes. It would have caught the v0.98 phone Hangar.
- Found by the smoke test: on laptops (1366 px) Small ship cards in a fleet were 63 px wide. Between 821 and 1400 px the ship panel is now a drawer over the right edge while a ship is selected (✕ closes it), and the fleets get the full width.
- Medium hulls (measured, not changed): in a round robin of six typical full fleets a pure-Medium fleet averages ~35 %, the same as pure Small and Large-heavy fleets; its 100 % loss to Large is the size triangle. Raising Medium shields and hull by 20 % / 35 % lifts it to ~39 % / ~44 %.
- Playtest (10 games each, 150 Cycles), raid defences won, v0.103 → v0.104: Learning 25/34 → 35/46 (74 → 76 %), Commander 32/88 → 37/84 (36 → 44 %).

## 0.103.0 — 2026-12-02
- **Advanced Ship Fabrication**, a late-game research project with no level cap. It needs Plasma Weave 3 and Bone-grown Hulls 3, costs 100 Research for the first level and ×1.15 per level after (405 at level 10, ~1,640 at level 20), and keeps going until you pick another project. Each level makes Strong-or-better hulls 5 % more likely, linearly (×1.5 at 10 levels, ×2 at 20), on top of the pity bonus. It affects shipyard builds only.
- Research can now have prerequisites (`req`; a locked project shows "🔒 Requires …" and can't be picked) and unlimited levels (`max: Infinity`; shown as ∞ and "level N").
- The shipyard's rarity odds now follow the roll exactly, including past 100 % for the better rarities, and show a line for the Fabrication bonus. Checked against 40,000 rolls.
- Fix: loading a save capped every research level at 10, which would have cut unlimited projects back.
- Tutorial (Research step) and concept §6.6 updated.

## 0.102.4 — 2026-12-02
- **Battle: drag and drop reworked.** While you drag the acting ship, your row opens a full card-sized drop slot between the ships, one for every lane it can move to ("⇄ lane 3"; the ship you drag fades). Dropping it only plans the move, exactly like the ◀ ▶ arrows: the ships that would make room slide aside and the same **⇄ Confirm** button (or Cancel) appears below. Before, a drop moved the ship at once, and you had to aim at another card.

## 0.102.3 — 2026-12-02
- **Scrapping destroys a ship's weapons** (they used to go to the armory). The game says so everywhere you scrap: the ship panel's button reads "Scrap · weapons lost", the confirmation lists the weapons in red ("⚠ Its weapons are destroyed with it") and suggests swapping out any you want to keep, Auto scrap's text and its count ("· 7 weapons lost") and its confirmation warn too, and the Chronicle line says the weapons went with the ship. The armory now fills from wrecks, the Weapon Forge and weapons swapped out of ships. The tutorial and the docs are updated.
- Tester mode: a new tester game's armory holds every weapon model (all ten guns and the three specials) once for each hull size, at the lowest rarity that rolls it, so any ship can try any weapon.

## 0.102.2 — 2026-12-02
- **Hangar screen on phones reworked.** Since v0.98 a fleet was a 10-slot grid that squeezed its ship cards into slivers on narrow screens (the old phone layout no longer applied). Now, up to 820 px wide:
  - A fleet is a list of lanes: one compact row per ship (picture, size, rarity, name, shield and hull bars), the free space as one row ("＋ 3 slots free", or "7 ships: full") and the officer as a row.
  - Tapping a ship opens its panel as a sheet over the bottom of the screen with a ✕, instead of far down below the Armory.
  - The Shipyard's hull tiles are compact (no type previews).
- Wide screens are unchanged, except that the first free slot of a fleet now says how much room is left.

## 0.102.1 — 2026-12-02
- Tester mode: a new tester game has special weapons to try: the Ash Lance's Epic Frigate carries a Virus SLCM, and a Slipspace Overdrive (Large) and an EMP Shock (Medium) wait in the armory.

## 0.102.0 — 2026-12-02
- **Special weapons**, a third weapon type (✦, violet). They do no damage but have an effect:
  - **Slipspace Overdrive** (Epic or better, once): this ship and the ship it targets are both destroyed. Never misses. Its button in battle is red and names both ships.
  - **EMP Shock** (Strong or better, once per battle): every ship in the battle, on both sides, loses all its shields.
  - **Virus SLCM** (Strong or better, recharge 3, 85 % accuracy): the target is **☣ Hacked**: it skips its next 2 turns and takes +25 % damage meanwhile.
  - They roll like other weapons (about 3 % of new Strong ships carry one, 6 % of Epic or better), from the Forge and from wrecks too. A ship carries at most one, never in its first slot, and refitting can't add a second. Xeno and pirate ships get them as well. The computer fires one only when it pays (Overdrive to trade up, EMP when the enemy has more shields, Virus on a ship not already hacked).
- **Buffs and debuffs in battle** (`DATA.battleEffects`, `Battle.addEffect` / `hasEffect` / `effectMult` / `tickEffects`): an effect lasts some of the ship's own turns and can make it skip turns or change the damage it deals or takes or its hit chance. Each shows as a banner on the card (like the maintenance stamp) with the turns left, plus a floating label when it strikes. Hacked is the first; new ones are a line of data.
- Weapons with limited uses per battle (`uses`, shown as ×1 on the chip; "used" once spent; `Battle.ready`).
- Combat Lab: a **Special weapons** test (one special on one ship of a six-ship fleet against the same fleet without it). Today each is about break-even (Overdrive ~50 %, EMP ~46 %, Virus ~45 %, from 400–800 battles each), so specials are tactical rather than straight upgrades. The Lab's other tests leave specials out, so they keep measuring the guns.
- Rules of engagement, the tutorial's damage step, combat.md (§2.4 Special weapons, §4.9 Buffs and debuffs) and the concept (§7.2) explain them.
- Playtest (4 games, 150 Cycles), raid defences won: Learning 11/16, Commander 11/32 (v0.101: 11/16, 14/38).

## 0.101.0 — 2026-12-02
- **Tester mode covers the recent systems.** A new tester game now has the Combat AI researched as well as the Economy AI. It has four Orbital Shipyards (a yard replaces another orbit building if no slot is free) for the Home Guard and three test fleets that show the fleet space rules: Ash Lance (mixed, 9 of 10 slots), Grey Vigil (full, 10 slots) and Needle Swarm (7 Small, the ship limit). It also gets two more officers (one a Legend) leading fleets, two Strong-or-better ships in the Graveyard, the Normal-hull pity one short of its guarantee, two construction sites for the "In construction" list, and a raid on its way built like real raids (`AI.composeRaid`, was a fixed team of three). Capacities are topped up last, so the Combat AI's Compute no longer makes it ration. Regenerate the tester game (Settings → New galaxy in tester mode) to get it.
- **Combat Lab:** two new tests. **Round robin** fights six typical full fleets against each other and shows a win-rate table with each fleet's average (today: pure fleets ~33–35 %, mixed fleets ~65 %). **Custom** lets you build both fleets (hull sizes in lane order within 10 slots and 7 ships, rarity, weapon kind, an officer for side A).
- **Bot Lab / playtest bot:** the bot builds towards a mixed fleet of 3 Small, 2 Medium and 1 Large (`Bot.fleetMix`; it used to build Large first whenever Rare Minerals piled up). A new **Combat** table per difficulty, also printed by `playtest.py`, splits the raid defences by how strong the raid was against the defending fleet (weaker / about even / stronger / no fleet at home), with rounds per battle, hull sizes on both sides and the bot's ships per size at the end. First reading: raids up to Cycle 150 bring Small and Medium ships but no Large.
- Fix: `Ships.slotsUsed` counted size letters as 2 slots each (only the Combat Lab's fleet builder passed letters).
- Playtest (4 games, 150 Cycles), raid defences won: Learning 11/16, Commander 14/38 (within the range of earlier runs).

## 0.100.0 — 2026-12-02
- **Seven lanes, not ten.** A fleet still has 10 slots of space but holds at most **7 ships** (`DATA.fleetMax`), and a **Large ship now takes 3 slots** (was 2). A full fleet is five Medium, three Large and a Small, seven Small, or a mix such as two Large and four Small. Battles have five to seven lanes a side.
- **Small ships rebalanced for it:** a quarter more shields and hull (Scout 10/13, Fighter 13/18, Heavy Fighter 18/25) and 12 base weapon damage (was 10), on top of v0.99's ×1.2 hit chance. Ships already built keep their rolled stats.
- Why Large went to 3 slots: with Large at 2 and a 7-ship cap, Large-heavy fleets beat everything (Combat Lab round-robin of six fleets: 4 Small + 3 Large averaged 85 %, 5 Large 78 %, 7 Small 8 %). At 3 slots with the Small buff every fleet averages 34–68 %, and the triangle holds for full fleets: 7 Small beat 3 Large + 1 Small 90 %, 3 Large + 1 Small beat 5 Medium 100 %, 5 Medium beat 7 Small 96 %; mixed fleets beat each other about evenly (45–58 %).
- Raids, garrisons and pirate bands stay within one fleet (10 slots, 7 ships); raids already on their way are trimmed to fit when they arrive.
- Saves: a fleet over the new limits keeps the ships that fit, in order; the rest go to the hangar (which can end up over its capacity until you make room).
- Hangar screen: a fleet at 7 ships shows its free slots dimmed ("7 ships: full"); the fleet rule is spelled out from the settings everywhere it is explained. Combat Lab: the Size triangle test uses full 7-ship fleets and mixed fleets, and the Lab can now test any list of hull sizes.
- docs/combat.md §1.1: the size table had out-of-date base weapon damage (5 / 10 / 18 instead of 10 / 12 / 14); it now shows 12 / 12 / 14, accuracy and fleet slots.
- Playtest (150 Cycles), raid defences won, v0.99 → v0.100: Learning 12/13 → 22/34 (8 games) and 5/8 (4 games), Commander 17/31 → 19/34. Learning looks a little harder now; worth a bigger Bot Lab run before tuning raids.

## 0.99.0 — 2026-12-02
- **Small ships are more accurate:** ×1.2 hit chance on every shot (`DATA.sizes.S.accuracy`, a new per-size setting; Medium and Large 1). That also softens flanking for them: across lanes they keep ×0.6 of the hit chance instead of ×0.5, which matters for a swarm of ten facing five big ships. The turn prompt, the shipyard tiles, the Rules of engagement, the tutorial and combat.md §4.4 say so.
- Combat Lab (400 battles each, Strong ships), before → after: 10 Small vs 5 Large 69 % → 86 % (draws 7 % → 2 %), 10 Small vs 5 Medium 4 % → 12 % (Medium still counters Small), 10 Small vs a mixed five 59 % → 75 %, 5 Small vs 2 Large 78 % → 87 %.
- Playtest (4 games each, 150 Cycles), raid defences won v0.98 → v0.99: Learning 11/13 → 12/13, Commander 11/36 → 17/31 (raids bring Small pairs too, so both sides gain; worth watching on Commander).

## 0.98.0 — 2026-12-02
- **Fleet space.** A fleet now has **10 slots** (`DATA.fleetSlots`) instead of 5 ships: a Small ship takes 1, a Medium or Large ship 2 (`DATA.sizes[size].slots`, tunable per size). So a fleet is five big ships as before, ten Small ones, or a mix. Small ships were weak only because each took a whole place in a five-ship fleet; at equal space the size triangle now holds (Combat Lab, 300 battles each, Strong ships): 10 Small beat 5 Large 64 % (25 % draws; was 1 % with 5 Small), 5 Large beat 5 Medium 100 %, 5 Medium beat 10 Small 97 %; 10 Small beat a mixed five 56 %.
- **Hangar screen:** each fleet is a row of 10 slots; a card is as wide as the space it takes, free slots are drop targets, and a coloured space bar shows what the fleet holds. Moving ships checks the space.
- **Battle screen:** one lane per ship, five or more a side (up to ten, plus Planetary Defenses); with more than five lanes the cards and the turn order get more compact. It fits on 1920×1080 and 1366×768 without scrolling.
- **The xenos use it too:** raids fill two-slot places with one Medium/Large ship or a pair of Small ones (up to nine ships, never over 10 slots); garrisons are measured in slots (a full fleet at home, 4 or 6 slots elsewhere). Raid strength, the threat level and the Fleet power statistic use the strongest fleet your ships could form in 10 slots.
- Combat Lab: the Size triangle test compares full fleets first; Raids vs fleets also tests a swarm of ten Small ships.
- Playtest (4 games each, 150 Cycles), raid defences won before → after: Learning 10/14 → 11/13, Commander 13/33 → 11/36 (no real change).

## 0.97.0 — 2026-12-02
- **Combat Lab** (tester mode, new menu entry ⚔): fights hundreds of battles between generated fleets with the real battle engine, both sides on Auto, without touching the tester game (no research bonuses, rewards, losses or sounds). Six tests: Size triangle, Rarity ladder, Numbers, Weapon kinds, Officers, Raids vs fleets; 50–500 battles per matchup (about 1 s per 600 battles). Each run shows side A's win rate per matchup (▲▼ against the previous run of the same test), draws, rounds, survivors, hull left, fleet power and officer ability use, plus damage per shot, kills and survival by hull size, weapon kind, rarity and ship type. The last 12 runs are kept in the browser.
- First readings (100–250 battles each, Strong ships): the size triangle holds at equal power (5 Small beat 2 Large 84 %, 3 Large beat 5 Medium 99 %, 3 Medium beat 5 Small 100 %); one rarity step wins 87–95 %; physical beats energy (Large 25 % for energy, 19 % draws); every officer wins 59–81 % on a mirrored fleet (Spymaster strongest, Line Admiral weakest); players' fleets beat raids built for their power 67–79 %.

## 0.96.1 — 2026-12-02
- **Raids bring mixed fleets.** A raid's hull sizes used to follow its power alone, so every raid above ~400 power (around Cycle 40 on) was all Large ships. Now a raid of three or more ships always brings smaller escorts (a Medium and a Small in a full fleet), and the rest pick among the sizes that can carry their share, new sizes first. Measured over 200 raids each: at 700 power 26 % Small / 43 % Medium / 31 % Large (was 100 % Large), at 1000+ 20 / 20 / 60 %.
- Mixed raids fight better for their power, so they are built to 88 % of it (`DATA.raidScale.mixed`). Playtest (4 games each, 150 Cycles), raid defences won before → mixed without the discount → final: Learning 11/14 → 8/12 → 10/14, Commander 14/34 → 9/30 → 19/41.
- Garrisons lean a little more to Medium hulls after Cycle 30.

## 0.96.0 — 2026-12-02
- **The Atmosphere Skimmer is split in two** orbital gatherers, each with its own icon: the **Mining Fleet** (Rare Minerals, +2 × planet rating × size per level, 50 Metals) and the **Atmospheric Collector** (Organics, +1.5 × planet rating × size per level, 45 Metals). The skimmer gave both from one slot; now an orbit slot gives one or the other.
- Saves: every skimmer becomes whichever of the two its planet yields more of (Organics on a tie), with its levels and any building site.

## 0.95.0 — 2026-12-02
- **New research: Combat AI** (one level, 60 Research, *Systems*). **Auto** and **Resolve instantly** in battle need it; until then they read *needs Combat AI* and you fight turn by turn. Once researched it **runs on 2 Compute per fleet** with ships (`DATA.combatAI`), shown in the Compute hover card next to the Economy AI. The tutorial's practice fight and the playtest bot always have both buttons.
- **One fleet per Orbital Shipyard** (`DATA.fleetsPerYard`): you can form as many fleets as you have shipyards (at least one). Fleets you already have are kept; *New fleet* is disabled at the limit and the Hangar shows "Fleets: 2 of 3". The Relief Fleet ignores the limit. The bot raises a shipyard on a new colony when ships wait and no fleet can be formed; tester games get three yards.
- Tutorial: the fleets, Research and battle steps mention the changes.
- Playtest (3 games each, 150 Cycles): Learning 3/3, colonies at C100 31–45, defences won 11/13; Commander 3/3, C100 24–47, defences won 17/29.

## 0.94.2 — 2026-12-02
- Ship names and battle-win voice lines (your changes).

## 0.94.0 — 2026-12-02
- **New research: Economy AI** (one level, 60 Research), in a new *Systems* section on the Research screen. **Auto** building on the Buildings screen now needs it; until then the Auto buttons read *needs Economy AI*. Once researched, the Economy AI **runs on Compute**: 5, +1 for every 3 colonies you hold (`DATA.econAI`). It counts like a building's Compute draw (too little Compute rations production) and shows in the Compute hover card. Tester games start with it.
- Tutorial: the Buildings and Research steps mention it.

## 0.93.0 — 2026-12-02
- **More Metals.** Gathering is data now (`DATA.gather`): a colony yields rating × size × (base + per-level × levels). Metals: base 1.5, +2.5 per mining rig level (was 1, +2). Organics: +1.5 per level (was +2), they piled up. Rare Minerals unchanged. Building descriptions show the new numbers.
- **The bot tracks the economy.** Per material: net per Cycle at Cycles 50 / 100 / 200, share of all output, share of Cycles with a low stock, builds it held back, stock at the end. Shown as an *Economy* table on every Bot Lab card (with ▲▼ against the last run) and printed by `playtest.py`. The bot also builds Chemical Plants when Chemicals run low (they pay a quarter of the upkeep), and skips the commander editor.
- Playtest (3 games each, 150 Cycles), before → after: Metals net per Cycle at C50 Learning 43 → 52, Commander 40 → 49; at C100 98 → 135 and 68 → 165. Chemicals low-stock Cycles 9–16 % → 4–7 %. Colonies at C100 Learning 16–23 → 23–50, Commander 9–17 → 16–37. All games survived; Commander defences won 6/26 → 18/26.

## 0.92.1 — 2026-12-02
- Hover cards (and the resource cards on the top bar) now sit **below and to the right of the cursor** and follow it as it moves; at the right or bottom edge of the screen they flip to the left or above. With the keyboard they still sit under the focused element.

## 0.92.0 — 2026-12-01
- **In construction** list at the top of the Buildings screen: every construction site and system project, soonest first, with the level it is going to, where it is, a progress bar, the Cycles left and *Open*. A colony's own view shows just its sites.
- **Hover cards everywhere.** Every hover text in the game is now shown as a hover card in the style of the resource cards on the top bar, instead of the browser's plain tooltip: a heading (taken from a short first sentence such as "Small: beats Large"), the text, and a list when the text has several " · " parts. It sits below the element, or above when there's no room, and disappears on leaving, clicking or scrolling. Reusable for new code: `UI.hint(text, heading)` gives the attributes; plain `title="…"` attributes are converted automatically.
- Tutorial: the Buildings step mentions the list.

## 0.91.0 — 2026-12-01
- **Far more face options** (63 → 139), in the commander editor, the Face Workshop and random officers. New backgrounds: grid, planet, bridge, embers, rays, stripes. Outfits: jumpsuit, pilot harness, noble ruff, cloak, vest, labcoat, fur mantle. Heads: round, heart, wide, slim, heavy. Eyes: small, sleepy, sideways, tired, glowing, mismatched. Brows: arched, angry, thin, bushy, split. Noses: small, upturned, beak, broken. Mouths: smile, grin, thin, pout, wide, sneer, shout. Hair: buzz, receding, fringe, shaggy, spiky, curly, sidecut, topknot, ponytail, dreads, wavy, afro. Beards: chinstrap, mutton chops, long, braided, soul patch, handlebar. Headgear: beret, crown, bandana, headset, goggles, tricorn, wide brim, skull implant, horns. Marks: mole, war paint, burn, nose ring, piercings, glowing veins, tear lines, blush, sigil.
- **Random officers:** rare, eye-catching parts (crown, horns, glowing or mismatched eyes, …) are re-rolled most of the time, and marks are rarer (6 % each, rare ones 2 %, at most three), so faces don't get cluttered with 139 options.
- **Fix: random faces had broken colours.** Their clothing, eye, glow and background colours were hsl() strings that the face shader couldn't read (shading came out wrong and the editor's colour pickers showed black). They are hex now, and older saves are read correctly (`Faces.norm`).

## 0.90.1 — 2026-12-01
- **The side menu no longer collapses on its own** (it used to close 10 seconds after the cursor left it). Only ☰ opens or closes it, and the choice is remembered in this browser.

## 0.90.0 — 2026-12-01
- **Make your commander.** Right after choosing the difficulty of a new game you give your commander a name and build a portrait from the face parts: tabs for head, eyes, brows, nose, mouth, hair, beard, headgear, outfit, marks, background and colours (every tile shows your face with that choice), with random name and random face. *Begin the voyage* starts the game.
- The **Overview** shows your commander's portrait and name at the top of *The Last Covenant*, with an *Edit* button. Older saves show *Create your commander* there. Tester games get a random commander.
- Typing in a text field no longer triggers End Cycle on Space/Enter.
- Tutorial: the first and last steps mention the commander.

## 0.89.2 — 2026-12-01
- **Colony prices depend only on habitability and distance.** Settling another planet no longer gets 20 % dearer for every planet you hold (it reached hundreds of resources). Settling (60 Metals, 20 Electronics, 10 Chemicals) and colony expeditions (60 / 25 / 15) now both cost their base × the planet's habitability factor (×0.8 … ×1.5) × +10 % per hyperlane hop from the capital's system (at most ×2), plus the difficulty's prices for settling (`DATA.colonyDistance`).
- Playtest bot (3 games each, 150 Cycles): Learning 3/3, colonies at C50 6–8, C100 13–25; Commander 3/3, C50 2–7, C100 7–12, defences won 11/31.

## 0.89.1 — 2026-12-01
- Tutorial texts shortened (Buildings, Hangar: fleets). `DATA.trade.legendChance` / `legendPrice` removed, so trading posts no longer offer Legends.

## 0.89.0 — 2026-12-01
- **Ten legendary officers** (`Officers.legends`), each with a hand-made name, title, story and portrait, a fixed type and passives at the top of the rolled ranges: Admiral Maren Thorne (Iron Warden), Commodore Kaz Okonkwo-Vell (Gunnery Master), Sister Ilvane (War Chaplain), Dax Merrow (Ace Pilot), Nyx Arden (Spymaster), Halcyon Rusk (Chief Engineer), Ottoline Vask (Huntmaster), Grigor Baal (Marine Commander), Veyra of the Deep (Void Warden) and Tamsin Rook (Strike Leader). A trading post that recruits offers a legend instead of a rolled officer 25 % of the time when it restocks, for 3 Crypto Shards × its prices; each legend can join a game once. Legend cards carry a gold *Legend* tag.
- Tutorial: the fleets step mentions Legends.

## 0.88.0 — 2026-12-01
- **Five more ship designs per type** (twenty-one each, 45 new sprites). Scout: periscope, twin-dish, gyro, comet, spider. Fighter: Y-wing, boomerang, diamond, tri-blade, pod racer. Heavy: cross gunship, siege gun, armadillo, catamaran bomber, flying fortress. Corvette: hatchet, searchlight, scorpion, double-decker, rotary. Frigate: comb, trimaran, pod string, bulwark, harpooner. Gunboat: howitzer, flak tower, broadside barge, drill, beam emitter. Destroyer: harrier, tower bridge, keel blade, chain, sunburst. Battleship: castle, twin lance, step pyramid, hammerhead dreadnought, skyscraper. Carrier: box kite, ventral hangar, fan, arcology, twin towers.
- **frigate_15 redesigned:** the curved "sickle" is now a **pagoda**, three tapering decks stacked up, each with a flared roof and a turret. Ships that rolled it keep their design slot and simply look new.

## 0.87.0 — 2026-12-01
- **Rarity pity:** every Normal hull from the shipyard in a row makes better rarities more likely (+25 % of their odds each: after 4 Normals in a row about 46 % Strong-or-better instead of 23 %), and after 9 Normals in a row the next hull is at least Strong. A better hull resets it. The Shipyard shows the current odds and a pity line. Over 2,000 test builds: longest Normal streak 9, 32 % Strong or better.
- **Relief fleet:** the first time every ship you have is destroyed (in battle or lost on a mission, not by scrapping), a Relief Fleet arrives at home: two Small, two Medium, one Large, one of them Strong. Once per game; the battle report and the Chronicle announce it.
- Both on every difficulty (`DATA.pity`); saves get the counters. Tutorial: the Shipyard step mentions both.

## 0.86.2 — 2026-12-01
- **The battle screen fits a 1920×1080 desktop without a scrollbar.** After every render the board shrinks in steps until it fits (`UI.fitBattle`): smaller ship pictures first, then tighter cards and gaps, then the ship type, stats and finally the weapon lists are hidden. With five ships a side, three weapons each and the officer, a 1920 browser between 870 and 1080 px tall keeps everything but the type line; it used to overflow by up to 80 px. Very small windows (e.g. 1366×650) still scroll inside the board.

## 0.86.1 — 2026-12-01
- **A colony's buildings open on the Buildings screen.** Clicking a colony on the Colonies screen (or *Open* next to a building on the Buildings screen) shows that colony on the Buildings screen, in the same style as the empire-wide list: the colony's header (planet, slot meters) and labelled facts, then a panel per layer with one row per building (icon, name and level, effect, cost, then Upgrade/Build and Demolish, always the same size, at the right) and *Construct new* below. ◂ Colonies goes back, *All buildings* shows the empire-wide list (as does the menu), ◂ Previous / Next ▸ steps through your colonies. Colonies no longer expand inline; each card says *Buildings ▸*.
- Tutorial: the Colonies step says where a colony opens.

## 0.86.0 — 2026-12-01
- **Graveyard (Learning only):** a destroyed ship of Strong or rarer quality, in battle or lost on a mission, is laid in the Graveyard with its weapons (the newest 20 are kept). The Hangar's new Graveyard panel revives it for what it first cost (its hull price when built, or the Crypto Shards paid at a trading post; the starting fleet costs a hull at today's prices). It comes back as it was, with full hull, and joins a fleet with room or the hangar. **Let rest** removes it. The battle report and the Chronicle name the ships that went to the Graveyard. This fulfils the Learning card's promise (now "Destroyed Strong+ ships can be revived").
- Ships now remember what they cost (`ship.paid`); saves get an empty Graveyard.
- Tutorial: the "after the fight" step mentions the Graveyard.

## 0.85.4 — 2026-12-01
- **Colonies screen reworked, with more room.** Each colony is a roomier card: a bigger planet, the name with its class on its own line, and Surface / Orbit slot meters (used/total with a bar) on the right. Below, labelled lines: Habitability, Produces, Refining uses (no longer squeezed into brackets) and Buildings. An opened colony shows its planet facts as labelled lines (planet, resources, building costs, capacity here), then the two layers side by side with wider building cards: name, level and effect on the left; cost, any warning and the Upgrade/Build and Demolish buttons (always the same size, right-aligned) on the right. Unsettled planets use the same layout with the Settle button on the right. Narrow screens stack it.

## 0.85.3 — 2026-12-01
- **Buildings screen reworked.** Its rows shared a class name (`brow`) with the battle board's lanes, which had since become a flex row, so an opened building put its details beside the header and the Auto buttons drifted. The rows are now `bldrow`: every Auto button is the same size at the right edge; an opened row lists each colony and each place to build as where · level or cost · buttons, with Open, Demolish, Build and Upgrade all one size and right-aligned. On narrow screens the location goes on its own line.

## 0.85.2 — 2026-12-01
- **Bot Lab results are readable:** one card per difficulty, in plain words. A coloured verdict (green: survived every game; amber: survived but lost most raid defences; red: games lost), then colonies at Cycle 50 / 100 / 200 / 300 as an average with the range across games, the first raid, raid defences won with a bar, colonies lost per game, attacks, ships, xeno systems and trades at the end. ▲▼ show the change since the previous run of the same difficulty (green better, red worse); *Each game* opens the games one by one. Milestones past the run's length are left out, and a short "how to read it" line sits above the runs.
- Concept: starlight of O-type stars ×2, B-type ×1.5, the Red Hypergiant ×3 (v0.85.1).

## 0.85.1 — 2026-12-01
- Balancing: more starlight from O-type Blue Giants (×2, was ×1.6), B-type stars (×1.5, was ×1.4) and the Red Hypergiant (×3, was ×2).

## 0.85.0 — 2026-12-01
- **Officer types:** every officer now has a type, shown on its card, which sets its ★ ability and one of its two passives. **Ten new types and abilities**, on top of the three existing ones (Line Admiral · Hold the Line, Trickster · Smoke and Mirrors, Augur · Prophecy of Ruin):
  - Gunnery Master · **Full Broadside**: the active ship's weapons recharge at once, next shot +50 % damage.
  - Chief Engineer · **Emergency Repairs**: every ship regains 20 % of max hull.
  - Strike Leader · **Coordinated Strike**: +40 % damage for your ships until the round ends.
  - Ace Pilot · **Evasive Pattern**: +12 evasion for the rest of the battle.
  - Spymaster · **Jam Fire Control**: every enemy ship loses its next shot.
  - Huntmaster · **Mark the Prey**: the target takes +35 % damage for the rest of the battle.
  - Iron Warden · **Brace for Impact**: your ships take half damage until the round ends.
  - War Chaplain · **Sermon of Fire**: +15 % damage for the rest of the battle; fatigued ships shake it off.
  - Marine Commander · **Boarding Party**: the target loses 25 % of its max hull, through its shields.
  - Void Warden · **Gravity Snare**: the target loses all evasion and 3 speed.
- New passives: shields, speed for every ship, damage for Small or Medium ships, physical-weapon damage.
- Auto and Resolve instantly use each new ability when it fits. New games and trading posts roll from all thirteen types; existing officers keep theirs.

## 0.84.2 — 2026-12-01
- **Playtest bot spends better.** It had spent its 500 starting Metals in the first five Cycles and then never had the 60 Metals for a colony expedition (two of three Learning games stuck at 3 colonies). Now it keeps the next expedition's Metals plus a small float in store (a float of 40 Metals otherwise, so the refineries don't stall), builds an extra Fabrication Center and prefers Large hulls when Rare Minerals pile up, and trades surpluses for the scarcest resource at open trading posts (up to three lots per Cycle).
- Playtest output shows trades and final stores per game.
- Playtest bot (4 games each, current balance): Learning 4/4, colonies at Cycle 50: 6–10, Cycle 100: 10–26, raid defences won 16/20; Commander 4/4, Cycle 50: 6–11, Cycle 100: 14–27, defences won 28/51 (old bot, before: 8/37).
- docs/combat.md: weapon base damage per size is now 10 / 12 / 14 (v0.84.1).

## 0.84.1 — 2026-12-01
- Balancing: weapon base damage by hull size Small 10, Medium 12, Large 14 (was 5 / 10 / 18): small ships hit much harder.

## 0.84.0 — 2026-12-01
- **Battle salvage:** a victory now also yields half the hull cost of every enemy ship destroyed (`DATA.battleSalvage` = 0.5 × the build cost of its size at this game's prices). A Small wreck gives 15 Metals and 3 Electronics, a Medium 35/10/5 Chemicals, a Large 80 Metals, 20 Rare, 25 Electronics, 15 Chemicals. Retreats, stalemates and defeats salvage nothing.
- **Battle report:** when a battle ends, a popover sums up the resources gained (salvage, Crypto Shards, weapons), enemy ships destroyed, your losses and who is in maintenance. Achievement popovers wait until it is closed; the next queued battle waits too.
- Tutorial: the "after the fight" step mentions salvage and the report.

## 0.83.0 — 2026-12-01
- **Five new ship designs per type** (sixteen each, 45 new sprites). Scout: halo probe, dragonfly, pathfinder, arrow, seed pod. Fighter: warbird delta, ring-wing, gull-wing, hornet, spearhead. Heavy: flying wing, pod gunship, hammerhead bomber, dropship, missile truck. Corvette: needle gunship, ring-drive, manta, sawback, hunter. Frigate: escort carrier, cruciform, tower frigate, sickle, lantern. Gunboat: quad cannon, siege tower, shield wall, gatling, lance battery. Destroyer: serpent, split blade, cruiser, coil lance, reaver. Battleship: sponson dreadnought, crown, twin deck, anvil, star fortress. Carrier: silo carrier, swept-wing carrier, honeycomb, trident carrier, dome. New ships roll from all sixteen; existing ships keep their look.
- **Fix: loading a save crashed** after away progress was removed (v0.82.5 left a call to the deleted `State.applyOffline` in `js/main.js`, and the Overview's Capacities panel still described offline production as "undefined%"). Both are gone.
- Concept updated for the recent balance commits: no away progress, starting stores 100 Rare Minerals and 1 Crypto Shard, Chemical Plant level 2 at the capital.

## 0.82.2 — 2026-12-01
- **Colony expeditions cost by planet** (they were a flat fee for every planet): 60 Metals, 25 Electronics, 15 Chemicals for a Barren world, ×0.8 for Natural Life Support, ×0.9 Habitable, ×1.25 Hazardous, ×1.5 Extremely Hazardous. Each Send colonists button shows its own price; a turned-back expedition refunds half of what it actually cost.
- **Starting Metals 500** (was 300).
- Playtest bot: saves the first expedition's Electronics from the start, keeps some Rare Minerals for its refineries, and doesn't survey when that would eat the savings (with 500 Metals it had been spending its Rare and Electronics on buildings and surveys and never expanded).
- Playtest bot (4 games each): Learning 4/4, colonies at Cycle 50: 4–6; Commander 4/4, 3–5.

## 0.82.1 — 2026-12-01
- **Weapons have rarity groups** (`from` in `DATA.weaponModels`): a ship, forged weapon or wreck only rolls models of its rarity group or below. Autocannon, Heavy Autocannon, Pulse Laser and Heavy Pulse Laser: every rarity. Torpedo and Plasma Cannon: Strong or better. Missle Rack and Phase Gun: Epic or better. **MAC Battery and Glassing Lance: Legendary or Omega only.** Xeno and pirate ships follow the same groups. A weapon's tooltip names its group.
- Playtest bot (4 games each): Learning 4/4 (defences won 19/24, was 13/22), Commander 4/4 (was 3/4; defences 20/56, was 18/50).

## 0.82.0 — 2026-12-01
- **The Shipyard is part of the Hangar.** The Shipyard menu entry is gone; the Hangar screen now opens with a **Shipyard** panel (lay down a Small, Medium or Large hull, the rarity rates, and the Weapon Forge), followed by the fleets, the hangar, Auto scrap, the officers and the armory. New ships are unveiled on the splash and appear right below in their fleet or the hangar.
- The system panel's "Shipyard" button is now "Hangar"; the tutorial's Shipyard step opens the Hangar.

## 0.81.0 — 2026-12-01
- **Bot Lab** (tester mode only, a new menu entry): run whole games with the playtest bot inside the game to check balance. Pick the difficulties (Learning, Adaptive, Commander), games each (1–10) and Cycles (50–300), then ▶ Run; a progress overlay shows each game and can be cancelled. The games run in memory: the tester game is saved first and comes back untouched.
- Each run is listed (newest first, the last 12 kept in this browser, with the version number) per difficulty: games survived (and lost at which Cycle), colonies at Cycles 50, 100 and 200, the first raid of each game, defences and attacks won, colonies lost to raids, average ships and any errors. Compare runs before and after a change.
- **One bot:** the bot moved from `tools/playtest/playtest.py` into `js/botlab.js`; the headless script now drives that same file, so both always play alike.

## 0.80.5 — 2026-12-01
- **Fixed: saves didn't load.** Since 0.80.2 new games were saved as version 85 but loading still expected 15, so every reload started a new galaxy (and Import refused every save). The save version is now one constant, `State.saveVersion` (85), used for saving, loading and import.
- **Documentation brought up to date with the game, and `docs/concept.md` is now the source of truth.** The concept was rewritten system by system (galaxy, planets, economy, ships, maintenance, officers, combat, enemies and pirates, trade, difficulty including Adaptive, achievements, interface, audio, art, tester mode, saves), with the open questions gathered in one list. `docs/combat.md` now covers the new weapons, Restore's cooldown, maintenance, pirates, battle shards and the current raid numbers; the README, the playtest bot's notes and `CLAUDE.md` follow.
- The concept lists two places where the difficulty cards promise more than the rules do (Learning: "Destroyed ships can be renewed", "Cheaper prices"; Commander: "Standard prices" at ×1.25) as open.

## 0.80.2 – 0.80.4 — 2026-11-30
- **Weapons renamed and two new heavy weapons:** Heavy Autocannon (was Mass Driver), Torpedo (was Railgun), Missle Rack (was Torpedo Rack), Heavy Pulse Laser (was Ion Lance), Plasma Cannon (was Plasma Projector), Phase Gun (was Particle Beam); new **MAC Battery** (physical) and **Glassing Lance** (energy): ×5 damage, 8 turns to recharge, 95 % accuracy, rare (roll weight 0.5).
- **Commander raids eased:** cooldown 8 Cycles (was 6), strength ×1.10 of your threat (was ×1.15).
- Save key `voyager_save` (was `voyager_save_v15`) and save version 85, so earlier saves start a new game.

## 0.80.1 — 2026-11-30
- **Restore has a 3-turn cooldown:** after a ship restores, it can't restore again for its next 3 turns (it can still fire or move). The button shows "recharging 3 / 2 / 1"; this applies to the xenos and pirates too. Rules of engagement and the tutorial say so (`DATA.restore.cd`).

## 0.80.0 — 2026-11-30
- **Adaptive difficulty is playable.** It starts like Learning (grace until you've founded 3 colonies, rare and small raids, xenos growing slowly) and hardens toward Commander as your empire grows: at 15 colonies besides your capital, raid chance, cooldown and strength, the xenos' income and aggression and the maintenance time match Commander. Prices stay standard and achievements stay off. Settings shows how far it has hardened ("Hardened 53 % toward Commander, 8 of 15 colonies").
- **Won battles pay Crypto Shards:** 0.02 plus 0.01 for every enemy ship destroyed (e.g. +0.07 for a five-ship fleet), shown in the victory line and the Chronicle.
- **Trading posts on the planet:** the planet that hosts a post shows ⚖ in the Solar System view (greyed while the xenos hold the system) and "⚖ Black Market" (or Exchange Hub / Independent Station) in the planet list.

## 0.79.2 — 2026-11-29
- **Exchange stock:** every material-exchange offer (including selling for Crypto Shards) can be taken **5 times**, then it's sold out until the post's next stock (every 12 Cycles). Each row shows how many are left; the buttons are ×1 and ×all-that's-left.

## 0.79.1 — 2026-11-29
- **Achievement popover:** an unlock now opens a popover in the middle of the screen (big icon, name, what it was for, the shard reward, "n of 29 unlocked") instead of the small banner. Several unlocks at once come one after another (Next ▸); "All achievements" jumps to the Achievements screen.

## 0.79.0 — 2026-11-29
- **Achievements.** 29 achievements across expansion, exploration, war, the fleet, the economy, trade and survival, e.g. First Foothold, Edge of the Shroud, Raid Breaker, Warlord's End, Silence the Choir, Not One Lost, Omega, Cage the Sun, Black Marketeer, The Long Watch.
  - Earned only on **Commander**, never in tester mode. Unlocks are kept in this browser across games.
  - Each pays a small Crypto Shard reward (0.25–3) into the game where it's earned.
  - New **Achievements** screen in the menu (after Statistics): every achievement with its reward, the date and Cycle it was earned, or a progress bar.
  - A banner and a sound when one unlocks; it's also written to the Chronicle.
  - The starting fleet's Epic ship doesn't count for the ship-rarity achievements.
- New stats behind them: raids repelled, pirate bands and Warlord fleets destroyed, systems taken per alien empire, flawless battles, deals, ship contracts bought, officers hired.

## 0.78.0 — 2026-11-28
- **Lower Crypto Shard prices**, in line with a Finance District's 0.05 per Cycle: ship contracts from about 0.2 (Normal, small) to 1.2 × size (Epic) and 3 × size (Legendary); officers 0.8–2 shards.
- **Ship contracts instead of ships on display:** a post offers 2–3 contracts such as "Epic · Medium hull, 1 in stock". The ship is built when you buy it (random type of that size, rolled stats and weapons). Stock is limited, smaller for better rarities, and renews with the post.
- **Full material exchange:** a post with the exchange trades every gathered material for every other gathered one (Metals, Rare Minerals, Organics), every crafted one for the other (Electronics, Chemicals), and **buys all five for Crypto Shards** (fair value: 400 Metals per shard). Every deal still takes a cut.
- Posts from 0.76 get the new stock when the game loads.

## 0.77.0 — 2026-11-28
- **Pirates replace the Lurkers.** The dens guarding unclaimed systems are now pirate bands of regular ships (any hull type, with salvageable weapons and their own rust-and-red livery), not monsters.
- **They scale with the distance from your home system:** 2–3 ships nearby, up to a full fleet of five far out; medium hulls join from 0.6 of the way to the alien empires, large hulls from 1.25; rarities improve the farther out. The band's name shows it: Pirate Raiders, Corsair Band, Reaver Fleet, Pirate Warlord. Average power runs from about 75 close to home to about 450 at twice the alien distance (`DATA.pirates`).
- Existing saves: every Lurker den becomes a pirate band of the same distance when the game loads.

## 0.76.0 — 2026-11-28
- **Trading posts.** Charting a new system has an 18 % chance to reveal a trading post on one of its planets (never in the home system or one held by the xenos): a **Black Market**, an **Exchange Hub** or an **Independent Station**, each with its own name (e.g. "Black Market – Rustgate"). Each post offers 1–3 services, always including its kind's speciality:
  - **Ships for Crypto Shards** (2–3 hulls of any type; price by rarity and size). Black Markets stock better rarities at higher prices.
  - **Material exchange**: three offers swapping 50 of one material for another, always at a loss (Exchange Hubs 10–25 %, others 20–45 %). Trade ×1 or ×5.
  - **Officers for Crypto Shards**: one rolled officer for hire (Independent Stations are cheapest); hired officers join your roster for the Hangar.
- Stock (ships, rates, the officer) renews every 12 Cycles. You trade remotely, as long as the xenos don't hold the post's system.
- New **Trade** screen in the menu (after Shipyard) listing every post you found; posts show **⚖** on the Star Map and in the system panel with a Trade button; discoveries and deals go to the Chronicle.
- Tester mode starts with a post that has all three services next door, and 60 Crypto Shards.

## 0.75.2 — 2026-11-28
- **Settings:** one tile per row (up to 900 px wide, all the same height); the track list and colour pickers still open right under their tile. Volume sliders keep a sensible width.

## 0.75.1 — 2026-11-28
- **Maintenance is per ship now, not per fleet.** After a battle each surviving ship is in maintenance for 4 Cycles plus 1 for every 25 % of its *own* hull it lost (up to 7; Learning −1, Commander +1, always 4–7). A ship in maintenance can fight, fatigued (−25 % damage, shields start at 50 %). Swap in rested ships from the hangar to field a fresh fleet.
- **"⚙ MAINTENANCE · n" stamp** across every ship card in maintenance (Hangar, fleets, battle), like the "DESTROYED" stamp on wrecks; hover it for the details.
- The officer's ability is no longer blocked by maintenance.
- Hangar fleet rows say "⚙ 2 of 4 in maintenance"; Defend buttons count the fatigued ships and list the most rested fleets first; Attack buttons count ships that would still be in maintenance on arrival; the battle log and Chronicle list each ship's Cycles.
- Saves with a fleet in maintenance pass it on to that fleet's ships.

## 0.75.0 — 2026-11-28
- **Settings screen reworked** into a grid of tiles of one size: Music, Assistant, Sound effects, Fleet colours, Difficulty, Save, Tutorial, Tester mode and New galaxy.
- **Music tracks are a collapsible list:** "Tracks (6) ▾" in the Music tile opens them as a full-width drawer under that row. The tile shows what is playing and Next.
- **Fleet colours are collapsible:** the tile shows the preview ships, Reset and "Edit colours ▾", which opens the six colour pickers in a drawer.
- Export keeps the save text in its box after the screen redraws. On phones the tiles stack in one column.

## 0.74.3 — 2026-11-28
- **Longer maintenance:** a fleet is now in maintenance for **4 to 7 Cycles** after a battle (was 1 to 4): 4, plus 1 for every 25 % of its total hull lost, up to 7. Learning takes one Cycle off and Commander adds one, but never below 4 or above 7 (Learning 4–6, Commander 5–7).

## 0.74.2 — 2026-11-28
- **Battle screen:** the officer's card now stands **beside** your lanes, outside them, under an "Officer" label, still exactly the size of a ship card. The lanes no longer have a sixth column for it.
- **Fleet power is shown inside the power bar** at the top: yours on the left, the enemy's on the right (the "fleet power" lines under the fleet names are gone).
- **Battle actions align to the left:** the turn prompt, weapon buttons and Restore / move row.

## 0.74.1 — 2026-11-28
- **Battle screen: the officer is now a card as big as the ship cards**, at the end of your row (the enemy row keeps an empty cell there so the lanes stay opposite). It shows the portrait, rank, name, passives and the ★ ability button; on smaller screens rank and passives are hidden. Click the portrait for the officer's details.

## 0.74.0 — 2026-11-28
- **In maintenance:** after every battle the fleet is in maintenance for 1 Cycle plus 1 for every 25 % of its total hull it lost (destroyed ships count fully), up to 4; one Cycle less on Learning, one more on Commander (`DATA.maintenance`). A fleet in maintenance can still fight, but **fatigued**: −25 % damage, shields start at 50 %, and its officer's ability is unavailable. Your strongest fleet can no longer answer every raid at full strength.
- Shown in the Hangar ("⚙ in maintenance · 2 Cycles"), on the Defend buttons (rested fleets listed first), on Attack buttons when the fleet would still be in maintenance on arrival, in the battle log and Chronicle, in the Rules of engagement and in the tutorial's battle step. Maintenance runs down while the game is closed.
- **Renamed "Maintenance" to "Upkeep"** for the per-Cycle cost of ships (ship stats, Hangar, Overview, hover cards, research and tutorial texts), so "maintenance" only means the post-battle state.
- Playtest bot: defends with rested fleets first.

## 0.73.1 — 2026-11-28
- **One officer at the start:** a new game rolls a single officer (random name, portrait, passives and ability), who leads the Home Guard. Saves from before keep their officers.

## 0.73.0 — 2026-11-28
- **Random starting fleet:** every new game rolls the Home Guard's ships: two small, one medium and one large of random types (Scout, Fighter or Heavy Fighter; Corvette, Frigate or Gunboat; Destroyer, Battleship or Carrier). One of the four, at random, is an Epic card.
- **Random officers:** every new game rolls three new officers (js/officers.js): name, rank, title, story and a portrait from the face generator, two passives with rolled values, and one ability each (Hold the Line, Smoke and Mirrors, Prophecy of Ruin, one per officer). The first leads the Home Guard. Names, ranks and titles never repeat within a game.
- Saves from before this version keep Kroll, Sable and Iszra (now `DATA.officerPresets`, also used by the Face Workshop).

## 0.72.0 — 2026-11-28
- **Rationing warning:** a Build or Upgrade button that would push Power, Infrastructure or Compute over its cap now says so, e.g. "⚠ rations to 92 % while building" (the construction site's draw) or "⚠ rations production to 80 %" (once the new level is online). Shown only when it makes rationing worse than now. System projects too.
- **Statistics: compare metrics.** Toggle up to five metrics at once, each line in its own colour. New empire metrics next to the resources: Fleet power, Raid strength, Colonies and Fleet upkeep (recorded from this version on). **Compare** presets (Gathered, Refined, Fleet vs raids, Metals vs upkeep, Growth). **Scale:** Shared axis, or Each own so lines of very different size can be compared by shape. Hover the chart for every value at that Cycle. The summary is now a table per metric (latest, average, highest, lowest, change).

## 0.71.2 — 2026-11-28
- **Fixed a soft-lock: Power, Infrastructure and Compute no longer block building.** With a capacity exactly full (e.g. 14 / 14 Power) nothing could be built, not even the plant that would add more. Now you can always build; going over a cap rations all production until you add capacity. The same goes for System projects.
- **Start:** Metals 800 → 300, and the capital's Power Plant starts at level 3 (was 2).

## 0.71.1 — 2026-11-28
- **Raids ignore the starting fleet for the first 25 Cycles** (`DATA.raidScale.starterGrace`). The Home Guard's starting ships are left out of your strength, so the first raids stay small; after Cycle 25 the raid strength catches up gradually.
- **The capital starts with a level 2 Planetary mining rig** (was level 1). The Power Plant already started at level 2.

## 0.71.0 — 2026-11-28
- **New starting fleet:** the Home Guard now starts with two small ships (a Scout and a Fighter), a medium Frigate and a large **Epic Destroyer** (was a Scout, two Fighters and a Heavy Fighter, all Normal).
- **Bigger starting stores** to carry the larger fleet's maintenance (about 14 Metals and 3.5 Chemicals per Cycle) while the economy grows: Metals 120 → 800, Organics 40 → 150, Chemicals 35 → 200.
- Raids scale with your fleet's strength, so the first raids are now stronger too.

## 0.70.1 — 2026-11-28
- **Tester mode starts at Cycle 50.** The generated test game now simulates 50 Cycles before it opens (production, missions, research, raids and battles, fought out on the spot), so the Statistics screen has history from the start. The stores are refilled after the simulation and the raid is fresh for you to try.

## 0.70.0 — 2026-11-28
- **Statistics screen** (nav, between Hangar and Chronicle). Every Cycle you end is recorded (the net change per Cycle after upkeep, and the stockpiles), up to 400 Cycles. The screen draws one resource as a line chart: pick the metric (Metals, Rare Minerals, Organics, Electronics, Chemicals, Crypto Shards, Research), show it **Per Cycle** or as the **Stockpile**, and look back over the last 25, last 100 or all Cycles. Below the chart: latest, average, highest, lowest and the change over the range.
- **Tutorial:** a new step after the Hangar explains the Statistics screen.
- Cycles that pass while the game is closed are not recorded (the Chronicle still logs them).

## 0.69.4 — 2026-11-28
- **Removed the "While You Were Gone" popup.** Away progress still applies (the same gains, and the Chronicle still records them); it just no longer opens a window on return.

## 0.69.3 — 2026-11-28
- **Buildings menu: all Auto buttons the same size** (128 × 40). They varied with the number of costs on the button and with "no room" text.

## 0.69.2 — 2026-11-28
- **Faces: features moved up, a real chin.** Eyes sit a little above the middle of the head, the nose ends a third of the way to the chin and the mouth about 60 % of the way, so there is a chin below the mouth (the mouth used to sit on the chin line). `Faces.F.noseY` is new.
- **Better faces:** softer, more frontal light with less dither on skin (no hard split down the middle); cheekbones, the hollow below them, temples and a lit chin; the jaw casts a shadow on the neck; a clearer nose (lit bridge, shadow side, the shadow it casts, wings, nostrils); smile folds from the nose to the mouth corners; ears with a lit rim, a hollow and a lobe, set a little further out.
- The goatee is shorter and fuller (it reached down to the collar).

## 0.69.1 — 2026-11-28
- **Portrait fixes.** Bigger heads (about 10 % wider and taller; the nose and mouth move with the head's size), a wider neck with wider collars and gorget to match, and smaller eyes (normal, wide and narrow, with smaller irises).
- **The cap sits on the head:** its crown now follows the skull down to a band across the forehead, with the peak and its shadow below.
- **New cyberjaw:** a shaded metal plate along the right jaw, from the chin up to a glowing hinge under the ear, with a seam where it meets the skin, vents and rivets (was a box over the lower right of the face).

## 0.69.0 — 2026-11-28
- **Portraits at 80×72** (were 32×32). `js/faces.js` was redrawn at the new size with four tones per material (deep shadow, shadow, base, light) and lighting from the upper left, dithered between tones so faces and cloth shade smoothly. Faces now have almond eyes with irises, pupils and catch-lights, lids and creases, shaped brows, a lit nose bridge with nostrils, two-tone lips, ears, eye sockets and cheekbones, textured hair (combed, stubble, strands), rounded shoulders and more detailed outfits (epaulettes with fringe, medal ribbons, lapels, embroidered robes, plate armour). Background details get no outline. Same parts, same spec format: the three officers keep their looks.
- Portraits show at 80×72 (1:1) in the Hangar officer slot and on officer cards, 40×36 in battle, smaller on phones (scaled smoothly below 1:1).
- **Face Workshop reworked** (`tools/faces/index.html`): a large preview with the in-game sizes, a tab per part with clickable picture tiles (your current face with that option, zoomed in on the part: eyes, nose, mouth…), marks as toggle tiles, colour cards with the four tones and preset swatches, undo, ← → to step through options, ↑ ↓ to change tab, R for a random face. On phones the pickers come right after the preview.

## 0.68.2 — 2026-11-28
- **Battle warning no longer repeats.** When several battles come in one Cycle (two raids, or a raid and an attack), the Assistant warns once at the first; the ones queued behind it start silently. (The Cycle had moved on by the time the second battle started, so it spoke again.)
- **One voice line at a time.** A new line now stops the one playing (the battle warning used to talk over a construction or new-colony line from the same End Cycle).
- **Battles hold for 2 s before the first shot** (`DATA.battleStartMs`), so the warning, the music swell and the first hits don't all land at once. Your own actions aren't held.

## 0.68.1 — 2026-11-28
- **Recorded battle sounds.** A hit on the hull plays `assets/sfx/hull.mp3`, a hit the shields take plays `shield.mp3`, and a miss or evasion plays `evade.mp3`. Each keeps the random ±6 % pitch so repeated hits don't sound identical.
- `js/sfx.js`: a file now falls back to the synthesised sound of the same name unless it names another `fallback`. File buffers are kept apart from recipe buffers, and recipes replaced by a file are no longer rendered up front (only if the file fails).

## 0.68.0 — 2026-11-28
- **Sound effects can be recorded files.** `Sfx.files` in `js/sfx.js` maps a sound name to a file (mp3 or anything the browser plays), with its own gain and a synthesised fallback. Files are fetched and decoded once in the background and then played like the synthesised sounds; when a file can't be fetched (missing, or the game opened from disk) it plays through a plain audio element, and failing that, the fallback recipe plays.
- End Cycle now plays `assets/sfx/cycle.mp3` instead of the synthesised lever (which stays as its fallback).

## 0.67.1 — 2026-11-28
- **Officer slot moved in the Hangar.** Each fleet's officer now sits in its own card after the fleet's five ship lanes (was in the fleet header), as tall as the ship cards, with portrait, rank, name, ★ ability and passives. ✕ relieves the officer; an empty slot reads ＋ Officer. On phones it is a compact sixth column. The tutorial's Hangar step says so.

## 0.67.0 — 2026-11-27
- **Modular, more detailed portraits.** Faces are now built from parts by a new `js/faces.js` at 32×32 (was hand-drawn 16×16): background (plain, banner, stars, halo), outfit (uniform, admiral, coat, robe, armor), head (oval, square, long, gaunt), eyes (normal, narrow, wide, closed, cyber), brows, nose, mouth, hair (bald, short, crop, slick, bun, long, mohawk, braids), beard, headgear (hood, cap, helmet, circlet, visor) and any number of marks (scar, eyepatch, bandage, third eye, tattoo, wrinkles, cyber jaw, monocle, earring, freckles, visor). Shapes shade themselves (light from the upper left, three tones per colour), and the figure gets an outline.
  - The three officers were redone as face specs (`face:` in `DATA.officers`): Kroll with her bun, scar and admiral's braid on a red banner; Sable hooded with a cyan visor; Iszra bald, blindfolded, with a third eye and glowing tattoos.
  - **Face Workshop** (`tools/faces/index.html`): menus for every part, mark checkboxes and colour pickers, previews at four sizes, random faces and colours, a gallery of 24 random faces, and a spec to copy into `js/data.js`. New parts added to `Faces.parts` show up there automatically.
  - Portraits are shown at whole multiples of 32 px (64 on cards, 32 in chips) so the pixels stay crisp.

## 0.66.0 — 2026-11-27
- **Officers:** a new kind of card that leads a fleet. Each officer has passive bonuses for the fleet's ships in battle and one ★ ability, usable once per battle on your turn without using the ship's turn. Auto and "Resolve instantly" use it when it fits.
  - **Admiral Vashti Kroll, The Iron Matron:** +10 % hull, +12 % damage for Large ships. ★ Hold the Line: every ship regains 30 % of its max shields.
  - **Commander Oren Sable, Ghost of Tharsis:** +6 evasion, +2 speed for Small ships. ★ Smoke and Mirrors: until the round ends, enemy shots have half their hit chance.
  - **Fleet Augur Iszra, The Blind Seer:** +5 % hit chance, +12 % energy weapon damage. ★ Prophecy of Ruin: the active ship's target loses all its shields.
  - Hangar: an officer slot in every fleet's header (＋ Officer opens a picker; ⇄ change, ✕ relieve; not while the fleet is away) and an Officers panel with every card. Each officer has a 16×16 pixel portrait.
  - Battle: the officer sits next to your fleet's name with the ★ ability button (it glows when ready); the defense setup lists each fleet's officer; a short horn call plays when the ability is used.
  - Every game starts with all three officers; the Home Guard starts under Kroll. Existing saves get all three, and their first fleet gets Kroll.
  - Tutorial (Hangar and Your turn steps) and Rules of engagement mention officers.

## 0.65.0 — 2026-11-27
- **A Rare deposit next to home.** Every new game puts one fixed Rare deposit in a system adjacent to the starting system: an average Scorched Rock labelled "Rare deposit", Rare rating 5 (the best in the game), with a stable crust (Barren, habitability 3) so Core Drills can be built on its surface. Electronics no longer starve for lack of Rare Minerals when the home system is poor in them.
  - Deposits are a general mechanism (`p.deposit`, `DATA.deposits`): +2 to that resource's rating. Rating dots now show up to 5.
  - Playtest (5 games each, 200 Cycles): no game stuck any more (the weakest Commander game reached 12 colonies by Cycle 200; before, one stayed at 1). Learning colonies at Cycle 200: 13–49 → 28–93.
  - Tutorial: the Star Map step points to the deposit as a good early colony.
  - Existing saves keep their galaxy; the deposit appears in new games.

## 0.64.1 — 2026-11-27
- **Chemicals at the start fixed.** Fleet maintenance now costs a quarter as much in Chemicals as in Metals (was half; `DATA.upkeep.chemShare`), and a new game starts with 35 Chemicals (was 20). At the start Chemicals now run at about +1 per Cycle instead of about 0 (measured over 12 new games), so the first colony expeditions no longer stall.
  - Playtest (5 games each, 200 Cycles), colonies at Cycle 50 / 100: Learning 5–7 / 8–19 → 5–9 / 10–24; Commander 2–4 / 2–9 → 6–8 / 10–17 (one game an outlier, stuck on Rare Minerals after losing its fleet).
  - Ship details, the Hangar summary, the Overview and the tutorial show the new share.

## 0.64.0 — 2026-11-27
- **More sound effects**, synthesised like the others (`js/sfx.js`), all under the Sound effects switch and volume in Settings:
  - Battle: hits on shields (an electric crackle) and on hull (a metallic knock), misses (a whistle), ships destroyed (a boom with crackling debris), Restore (a rising hum), and a brass chord for victory or a sinking one for defeat. Pitch varies a little per shot. "Resolve instantly" skips the shot-by-shot sounds and plays only the result.
  - Weapon Forge: a grinding press, steam and a clang; Epic and better add the dark rare chord.
  - Research complete: a data chime (once per Cycle, however many levels finished).
  - Construction starting (buildings, upgrades and system projects): a pneumatic ratchet.
  - Ordinary buttons: a quiet tick (actions with their own sound skip it).

## 0.63.0 — 2026-11-27
- **Five new ship designs for every class** (45 in all, eleven per class now). A new ship rolls one at random; ships you already have keep their look.
  - Scout: stiletto (forked prongs around a glowing sensor), moth (glass sails), kite (diamond sail with a beaded tail), courier (drop tanks and a dish), tri-fin needle with a long lance.
  - Fighter: talon (forward-swept wings with claws), twin boom, bat-wing, box-wing, scythe (drooping blade wings).
  - Heavy: hammer bomber (open bomb bay, four engines), beetle (armoured shell, mandible guns), tri-hull, rotary gunship, manta bomber.
  - Corvette: shark (dorsal fin and gills), trident, rail corvette (a railgun through coil rings), blockade runner (six engines), raptor.
  - Frigate: ring frigate, arch catamaran, monitor (one huge twin turret), sail frigate, spear with turret outriggers.
  - Gunboat: fortress, mortar boat, flak hedgehog, twin cannon, crab (claw arms holding its guns).
  - Destroyer: sword (crossguard wings, pommel engine), torpedo lancer, stealth wedge with glowing slits, twin spine, ram.
  - Battleship: citadel (stepped ziggurat), spinal lance, monolith (black slab with glowing seams), trident dreadnought, ark with a habitat ring.
  - Carrier: angled deck, hangar wheel, manta carrier, tiered decks, hive.

## 0.62.0 — 2026-11-27
- **System projects:** a new building slot at star-system level. Every system you hold has one project slot, shown on the Colonies screen under the system's star (`DATA.systemProjects`, `DATA.systemSlots`).
  - **Dyson Sphere:** +80 Power × the star's starlight for the whole empire (a G-type star gives 80, a blue giant 128, the hypergiant 160, a black hole 16). Costs 2,500 Metals, 600 Rare Minerals, 900 Electronics, 400 Chemicals and 2 Crypto Shards (× difficulty prices) and takes 12 Cycles; the site draws 3 Power and 3 Infrastructure like any other.
  - It shows in the Power hover card, the construction list and the Chronicle. If xenos take the system, a half-built project is lost and a finished one goes dark until you retake it.
- Tutorial: the Colonies step mentions system projects.

## 0.61.0 — 2026-11-27
- **New research tree.** All old projects (big one-off bonuses and the endless Doctrines) are gone. 15 new projects each give a small bonus and can be researched up to 10 times; level n costs base × 1.35^(n−1) (Advanced Mineral Scanning: 20 → 298 Research).
  - Economy: Advanced Mineral Scanning (+5 % Metals), Deep Lattice Drilling (+5 % Rare Minerals), Bio-Vat Cultures (+5 % Organics), Microfabrication (+5 % Electronics), Reagent Catalysis (+5 % Chemicals), Reactor Litanies (+4 % Power), Ration Protocols (+4 % Infrastructure), Cold Logic Engines (+4 % Compute), Ossuary Indexing (+5 % Research), Austerity Rites (−3 % ship maintenance).
  - War: Plasma Weave (+3 % weapon damage), Bone-grown Hulls (+3 % shields and hull), Targeting Augurs (+2 % hit chance), Martyr Walls (+6 % Planetary Defenses), Field Reliquaries (+10 % repair speed at home).
  - A project continues level after level until it reaches 10, then the cheapest unfinished one is picked. The Research screen shows level pips, the bonus per level and the total so far, grouped into Economy and War.
  - Saves from before this version start the new tree from nothing (a Chronicle entry says so). Tutorial text updated.
- **Raid strength follows the player** (`DATA.raidScale`). A threat level tracks the power of your 5 strongest ships: it catches up quickly when you grow, eases back slowly when you lose ships, and creeps up only 0.2 % per Cycle on its own. Raids are built to that level × 0.9 (Learning) or × 1.15 (Commander), ±15 %. The old growth by Cycle number and Commander's extra raid ship are gone.
  - Playtest, 5 games each, 200 Cycles: raid defences won on Learning 4/30 → 16/38, on Commander 1/63 → 36/74; Commander survival 4/5 → 5/5. With the smaller research bonuses the bot expands more slowly (Learning colonies at Cycle 100: 14–26 → 8–19).
- Cleanups: the tutorial description in `docs/concept.md` is up to date (17 steps, practice battle, lock, difficulty afterwards); combat and concept docs describe the new raids and research.

## 0.60.2 — 2026-11-27
- **Battle: weapons as one list.** Each weapon is a full-width row: the weapon on the left, expected shield and hull damage, hit chance and ★/▽ on the right. Restore and the move hint share one line below the list.
  - The turn prompt is shorter and names hit penalties once ("across lanes ×0.5 hit, small target ×0.6 hit") instead of on every weapon.
- Battle layout: the two ship rows no longer overlap on short windows (they could before, even with one weapon); the controls never shrink under the turn order; if space runs out, the board scrolls. With three weapons on screens up to 860 px high, ship art and spacing get a little tighter.
- Fixed: Restore could show unrounded numbers ("+8.700000000000003 sh").
- The sample button in Rules of engagement matches the new rows.

## 0.60.1 — 2026-11-27
- Tutorial on phones: when a step points at something in the lower half of the screen (like the weapon buttons in "Your turn"), the panel moves to the top so you can still use it.

## 0.60.0 — 2026-11-27
- **Rules of engagement is now a pop-up** (the ⚖ button under the battle log; Esc or Close shuts it, and the battle pauses while it is open). It has four parts:
  - **Size triangle:** a diagram of Small → Large → Medium → Small with the ×1.5 advantage on each arrow, plus the ×0.7 penalty and same-size ×1.
  - **Who shoots whom:** a diagram of five enemy lanes numbered in targeting order (opposite, right, left, two right, two left) with arrows from your ship; the across-lane and Large-vs-Small hit penalties.
  - **Shields, hull and damage types:** physical and energy multipliers as a table, how shields and hull work, and the three actions (fire, Restore, move).
  - **Reading a weapon button:** a sample button and ship card with numbered markers explaining damage type, rarity edge, name, base damage, recharge, expected shield and hull damage, hit chance, ★/▽, speed and evasion.
- Tutorial: the last battle step points to the new button.

## 0.59.0 — 2026-11-27
- **The tour comes first, then the difficulty.** A new game opens with the tutorial; the difficulty picker appears when it ends (Begin) or is skipped. Replaying the tour from Settings doesn't ask again. Closing the page before the difficulty is picked restarts the tour on the next visit.
  - The Raids step explains both rules (Learning: after 3 colonies; Commander: from Cycle 25), since the difficulty isn't chosen yet.
- **The game is locked during the tour.** You can look around (every screen, the map, selecting things), change audio settings and use the tutorial; building, buying ships, research, missions, scrapping, fleet changes, hangar drag and drop and End Cycle (button and Space) are blocked. Trying one shakes the tutorial panel with "The game is paused during the tutorial. Finish or skip it to start playing." The practice battle stays playable on its steps.
- Tutorial texts mention the lock and that the difficulty is chosen afterwards.

## 0.58.0 — 2026-11-27
- **Tutorial: raids and a practice battle.** The single Battle step is replaced by six steps (17 in all):
  - **Raids** (Overview, with a staged raid in Threats & Missions): when raids start on this difficulty, how they are spotted, and that they hit outlying colonies first.
  - **A raid arrives**: the defense setup screen (pick a fleet, Planetary Defenses, what losing costs).
  - **The battlefield**, **Damage**, **Your turn**, **Auto, and after the fight**: a live practice battle against three Chorus raiders, explaining lanes, targeting, turn order, shields and hull, physical and energy weapons, the size triangle, Fire / Restore / Move, Auto / Resolve / Retreat, and repairs and losses afterwards. You can play it.
  - The practice runs in a throwaway copy of the game: it is never saved, End Cycle does nothing, and the real game comes back unchanged on the next step, Back to an earlier step, Skip or Begin. The panel is tagged "Practice · nothing here counts".
- Tutorial panel: it can be folded to its header (click the header), sits beside what it explains on these steps, and keeps its scroll position while a battle animates (it no longer rebuilds on every redraw). On phones the text scrolls and the buttons stay in view.
- The Hangar step no longer repeats the raid rule (the Raids step has it).

## 0.57.0 — 2026-11-27
- **Commander retuned after a playtest** (the bot lost all 5 games by Cycle 50–78 and never got past the capital):
  - Raids from Cycle 25 (was 12).
  - Prices ×1.25 (was ×1.5), and colony expeditions are no longer more expensive (`exempt: ['colonize']` in `DATA.difficulty`).
- **Raids go for outlying colonies first** (all difficulties): the capital system is only targeted when it is the only Covenant system a raid can reach.
- **Playtest bot** in `tools/playtest/playtest.py`: plays whole games in a headless browser with the real game code and reports survival, expansion, raids and battles per difficulty (see `tools/playtest/README.md`).
- Retest, 5 games each, 200 Cycles: Learning 5/5 survived (colonies at C100: 12–22, first raid C34–89, about 7 raids per game); Commander 5/5 survived (colonies at C100: 4–14, first raid C30–36, about 15 raids per game, a colony lost to almost every raid).

## 0.56.1 — 2026-11-27
- Difficulty picker: Commander comes first, then Adaptive, then Learning.
- Commander's description now says "all prices are 50% higher" (it read as if things cost half as much).

## 0.56.0 — 2026-11-27
- **Difficulty selection** when a new game starts (`DATA.difficulty`). It can't be changed later; Settings and the game over screen show it.
  - **Learning:** the game as it was: a grace period until 3 colonies besides the capital, rare small raids, normal prices, no achievements.
  - **Adaptive:** shown greyed out ("Coming later"): will start easy and harden toward Commander as the empire grows.
  - **Commander:** no grace period, raids possible from Cycle 12 (chance 6 % × aggression per empire per Cycle, 6-Cycle cooldown, +1 ship per raid); xeno ore income ×1.4, +1 to their ship rolls, 100 starting ore; **every resource price ×1.5** (buildings, settling, probes, expeditions, hulls, forge; refunds scale with it). Later achievements can only be unlocked here (`State.achievementsAllowed()`).
  - The picker can't be dismissed; closing the page before picking asks again on the next visit. The tutorial and the greeting start after the pick.
  - Saves from before this version count as Learning (no save reset needed).
- Tutorial and Overview describe the raid rule of the chosen difficulty.

## 0.55.0 — 2026-11-27
- **New-ship splash.** Laying down a hull now opens a full-screen reveal of the new ship:
  - The hull is "printed" from the bottom up behind a scan line, in a flash of its rarity colour, then bobs gently.
  - The rarity name lands in big letters; Epic, Legendary and Omega get slowly turning light rays (Omega's name glitches).
  - Below it: name, type, hull size, Q roll, shield, hull, speed, evasion, maintenance and weapons, and where the ship went (fleet, hangar or auto scrap).
  - Buttons: Show in Hangar (opens the Hangar with the ship selected), Build another of the same size, Close. Space, Enter, Esc or a click on the dark backdrop also close it.
  - Sound: a fabricator whine, a clamp letting go and two confirm tones; Epic and better add a dark shimmering chord (lower for Omega).
  - Assistant subtitles move to the top edge while the splash is open, so they don't cover its buttons.
- Tutorial: the Shipyard step mentions the reveal.

## 0.54.1 — 2026-11-27
- The End Cycle lever is now one heavy industrial "ka-CHUNK": a brief low swing straight into a deep thud and a dull knock of thick steel, with the latch biting inside the same hit and a short concrete-hall tail. The ratchet clatter and the mains hum are gone.

## 0.54.0 — 2026-11-27
- **Sound effects**, synthesised in the browser like the music (new `js/sfx.js`, no audio files).
  - End Cycle: a heavy power-plant lever (ratchet, slam and a surge of mains hum; replaced in 0.54.1).
  - Clicking a star on the Star Map: a short digital chirp, with a slight random pitch so repeated clicks don't sound identical.
  - Settings: a new "Sound effects" row with On/Off and a volume slider (releasing the slider plays a sample).
  - Each sound is rendered once into a buffer and then replayed, so it costs almost nothing and doesn't crackle on phones.

## 0.53.0 — 2026-11-27
- **Ship maintenance is much more expensive, and it scales with how good the ship is.**
  - Formula: type maintenance × 3, × the rarity multiplier^1.5, × (roll quality)², × a personal random factor (about ±12 %).
  - Averages in Metals per Cycle (plus half as much Chemicals): Normal Fighter 0.9 (Omega 2.9), Normal Frigate 3.0 (Omega 9.8), Normal Battleship 7.8 (Omega 25).
  - The weakest and best rolls of the same ship differ by about ×2.
  - Tuned in `DATA.upkeep`.
- Existing ships get their maintenance re-rolled once with the new formula.
- The ship panel shows maintenance in Metals and Chemicals.
- Tutorial updated: the Hangar step mentions maintenance.

## 0.52.5 — 2026-11-27
- Audio: music and the Assistant now ask the browser for large audio buffers (`latencyHint: 'playback'`). Audio starts a fraction of a second later, but phones get more slack, which should stop the crunchy, crackling sound there.

## 0.52.4 — 2026-11-27
- Battle: the target arrow carries the size multiplier on a small tag: **×1.5 ★** in green when the attacker's size beats the target's, **×0.7 ▽** in red when it's the other way round, a grey ×1 otherwise.

## 0.52.3 — 2026-11-27
- **Hangar screen fixed on phones and small tablets.** It no longer runs wider than the screen.
  - Each fleet's five lanes fit the width as a grid, and the hangar is a tight grid.
  - On phones the cards are compact: size, picture, short name, shield and hull bars.
  - Sort and Auto-scrap buttons wrap, and tapping a ship scrolls to its panel below.
  - Desktop is unchanged.

## 0.52.2 — 2026-11-27
- **Battle screen fixed on phones and small tablets.** The two rows of ships no longer collapse on top of each other and the Auto / Resolve / Retreat buttons.
  - Cards are compact on phones: size badge, picture, shield and hull bars. The prompt names the acting ship and its target.
  - The swap arrows are smaller, and the turn order is one strip you can swipe.
  - The battle log and rules sit below.
  - Desktop is unchanged.

## 0.52.1 — 2026-11-27
- Phones: the resource bar stacks into a compact grid (about 4 per row) under the buttons instead of one long row you had to scroll sideways, so everything is visible at once.

## 0.52.0 — 2026-11-27
- **Assistant: two new triggers wired up**, for the new lines `construction` ("Construction completed!") and `new_colony` ("New colony established, congratulations!").
  - **construction** plays when a building is finished or upgraded: once per Cycle however many finish, and not for work that finished while the game was closed.
  - **colony** plays when a colony expedition founds a colony or you settle a planet.
- **The `return`, `combat`, `construction` and `colony` triggers now speak only about one time in three** (a new per-trigger `chance` setting, 0.33), so the Assistant doesn't nag.

## 0.51.1 — 2026-11-27
- New voice lines (version bumped by hand).

## 0.51.0 — 2026-11-27
- **Construction takes time.** Every build or upgrade is paid up front and takes **3 Cycles**.
  - Meanwhile the construction site draws **3 Power and 3 Infrastructure**, and the building can't be upgraded again or demolished. An upgrade keeps working at its old level until it is done.
  - Sites show in the colony (with a progress bar and the Cycles left), on the Buildings screen and in a new **Construction** panel on the Overview.
  - They finish while you are away and are lost if the system falls.
  - Tuned in `DATA.construction`.
- **Producers and consumers in the hover cards.**
  - Each resource's card lists what produces it per colony and what consumes it: refining inputs, fleet maintenance, the research project.
  - Each capacity's card lists what each colony provides and what uses it, by building type plus construction sites.
- Tutorial updated: the Buildings step explains the construction time, and the resources step mentions the new lists.

## 0.50.0 — 2026-11-27
- **Battle: hit effects.** A hit on shields flares a cyan energy shell around the card; a hit on the hull throws an orange burst of pixel sparks (and the card shakes). A shot that breaks through shows both.
- **Battle: damage numbers.** They float up like MISS: shield damage in blue, hull damage in orange (e.g. −2 −5), readable for about 2 seconds.
- The old hit flash (which tinted the whole card) is now just the shake, so the new colours read cleanly.

## 0.49.0 — 2026-11-27
- **Three new designs for every ship type** (six per type now). New ships roll one of the six; existing ships keep theirs. Like the others, they are grey templates painted in each faction's colours.
  - **Scout:** ring-wing probe, outrigger skiff, lantern drone (a cut gem with a glowing eye).
  - **Fighter:** crescent wing, canard dart, tri-engine skimmer.
  - **Heavy Fighter:** armoured brick gunship, trident, carapace beetle.
  - **Corvette:** stepped ziggurat, sensor catamaran, tusker.
  - **Frigate:** container hauler, radiator-sail frigate, warp-ring frigate.
  - **Gunboat:** twin rails, turtle shell, missile barge.
  - **Destroyer:** outrigger trident, nacelle stiletto, monolith (a black slab with a glowing seam).
  - **Battleship:** corner-tower fortress, broadside hammer, ring-cannon.
  - **Carrier:** flat-top with an island, saucer mothership, drone tree.

## 0.48.1 — 2026-11-27
- New icons: Metals ⬡, Crypto Shards ♃, Power ⏻, Infrastructure ⇄, Compute ⋇ (everywhere they appear, including building effects and costs).
- Top bar: Research now comes after the capacities (after Compute), behind its own divider.

## 0.48.0 — 2026-11-27
- **No more random events when a system is charted.** Systems no longer hide anomalies (and the "Strange signals here" hint is gone). The event texts and dialog stay in the code, unused.
- **Auto scrap in the Hangar.** Filter by rarity (up to Normal, Strong, Epic or Legendary; Omega is never scrapped), hull size, roll quality (below 90 / 100 / 110) and where (hangar only, or also fleets at home).
  - The panel shows how many ships match and what you get back; **Scrap N ships** asks for confirmation, then breaks them all up with one Chronicle line. Weapons go to the armory.
  - **⟳ Auto** (off by default) scraps new ships that match as they leave the slipway; the shipyard reveal says so.
  - The filter is saved with the game.
- Tutorial updated: the Hangar step mentions Auto scrap.

## 0.47.0 — 2026-11-27
- **New resource: Crypto Shards ◈**, an interstellar crypto currency that will be used for trade. It comes in tiny amounts, so it is shown with two decimals: in the top bar, its hover card, the Overview, colony yields and offline progress.
- **New building: Finance District** (surface). +0.05 Crypto Shards per level per Cycle.
  - Costs 80 Metals, 30 Electronics and 15 Rare Minerals.
  - Uses 2 Power, 2 Infrastructure and 1 Compute.
  - Has its own pixel icon; listed under *Research, finance, ships & defense*.
- **Shipyards no longer make ships cheaper** (it broke the economy). Hull prices are fixed; shipyard levels only add hangar space.
- Tutorial updated: the resources step introduces Crypto Shards.
- **New save format:** old saves start a new game.

## 0.46.1 — 2026-11-27
- Battle: Omega ships no longer pulse on the board (a steady red glow instead), so the active ship stands out. They still pulse in the hangar and shipyard.

## 0.46.0 — 2026-11-27
- **Battle: Planetary Defenses can move** (and be pushed aside) like any ship, by drag and drop or with ◀ ▶.
- **Battle: no holes in a row.** Ships can only move within their row, so the lanes stay packed. Wrecks keep their place, and rows that had gaps are closed up.
- **Battle: wrecks stay visible.** Destroyed ships remain on the board, clearer than before and stamped **✕ DESTROYED**.
- **Battle: move preview.** While you drag a ship over a lane (or pick one with ◀ ▶), the ships that would make room slide aside, opening a gap where it will land; the dragged card fades.
- **Battle: MISS (and + RESTORED) stay up for about 2 seconds** and no longer vanish when the screen updates (`DATA.battleFxMs`).

## 0.45.0 — 2026-11-27
- **All hull sizes from the start.** The *Medium Hulls* and *Capital Hulls* research is gone. Medium and Large ships (and weapons at the forge) can be built right away.
- **Limited hangar space.** Each Orbital Shipyard holds 10 ships that are in no fleet, plus 2 for every level above 1; all shipyards add up.
  - When the hangar is full, a new ship can only be built if a fleet at home has room, and ships can't be moved out of fleets into it.
  - The hangar shows used / free space.
- **Fleets screen renamed Hangar.**
- **Sort the hangar** by newest, hull, rarity, power, type or name.
- **Drag and drop.** Drag a ship onto a fleet slot to put it in that lane (the others move along; within a fleet this reorders), or into the hangar to take it out of its fleet. Clicking still works, for touch screens.
- Tutorial updated: the research and shipyard steps no longer mention hull research, and the fleets step became *Hangar and fleets* (drag and drop, hangar space, sorting).

## 0.44.0 — 2026-11-26
- **Colony expeditions go to a planet you choose.**
  - In a charted, unclaimed, unguarded system, every planet in the system panel (Star Map and Solar System screens) has a **Send colonists** button. The colony is founded on that planet when the expedition arrives; before, it went to the "best" planet.
  - The Settle section points you to the planet list, and the targeted planet shows when the colonists arrive.
  - One expedition per system at a time; the rest of the system is settled from the new colony as before.
- Tutorial updated: the expand step explains choosing the planet.

## 0.43.0 — 2026-11-26
- **Void Shards removed.** The resource is gone from the top bar, the Overview and the save, along with every source:
  - survey bonus, battle victories, captured worlds, destroyed empires;
  - pulsars and black holes;
  - the +1 every 5 Cycles;
  - the *Void Listening* technology;
  - offline progress.
- **Weapon Forge** now costs **25 Rare Minerals + 15 Electronics** (was 15 Shards).
- Events that gave Shards now give something else: *A Voice in the Static → Listen* gives +25 Research (unless the archivists go blind); *Survivors → Take them in* gives +15 Research; *Seal it away* gives nothing.
- **New save format:** old saves start a new game.

## 0.42.0 — 2026-11-26
- **First-time greeting.** A new game (first visit, new galaxy, Begin anew) is greeted with "Wake up, Commander, all systems operational." (`wake_up`, new trigger `first`) instead of "Welcome back". Until `assets/voice/wake_up.mp3` exists, only the transmission text shows.
- **Battle: the fleet-power bar is at the top of the board.**
- **Battle: moving pushes ships aside.** A ship moved to another lane is inserted there and the ships in between slide one lane towards the gap it left, like reordering a list. Before, it traded places with the ship in that lane. Planetary Defenses can't be pushed. The confirm button says how many ships make room.
- **Battle: misses show.** A missed shot flashes **MISS** over the target, which sidesteps.
- **Battle: new action Restore (⟲).** Instead of firing, a ship regains 25 % of its max shields and 10 % of its max hull (`DATA.restore`); the button shows how much. Enemies and Auto use it when a badly hurt ship has no good shot (about once per battle).
- Tutorial updated: the battle step explains moving and Restore.

## 0.41.0 — 2026-11-26
- **The tutorial opens with every new game:** a fresh browser, *Abandon and start a new galaxy* in Settings, or *Begin anew* after a loss. Tester mode never starts it.
- **The battle screen fits the 95 % screen height.**
  - The battle log and the rules (folded away) moved into a column beside the board. The two rows of ships share the rest of the height.
  - On shorter screens the ship cards get more compact: smaller pictures, and the weapon list and type line hidden. The acting ship's weapons are always in the controls.
  - Checked at 1920×1080 and 1366×768 with no scrolling.
- **Game over screen.**
  - When the last colony falls, the game shows *The Covenant Ends* with the stats of the run and a **Begin anew** button.
  - *Look at the ruins* lets you browse; a ☠ *Fallen* menu entry leads back, and End Cycle stays locked.
  - The screen survives a reload.
- **Hover cards on the top bar.** Pointing at (or tapping) a resource or capacity shows a card with its icon, name, kind and description, plus the stock and change per Cycle, or used / available with a bar for capacities. This replaces the plain browser tooltip.
- Tutorial updated: the resources step mentions the hover cards.

## 0.40.0 — 2026-11-26
- **Grace period before raids.** The xenos leave you alone until you have founded 3 colonies besides your capital. The Overview's *Threats & Missions* panel shows your progress (for example 1/3). When the grace period ends, the Chronicle and the Assistant warn you.
- **Raids are rarer.** Half the chance per Cycle (2.5 % × aggression) and a 12-Cycle wait for each empire after it launches a raid. In tests that is about one raid every 50 Cycles instead of every 20. Tuned in `DATA.raids`.
- Tutorial updated: the Fleets step explains the grace period.

## 0.39.0 — 2026-11-26
- **End Cycle is locked during combat.** The button is greyed out while a battle waits for your choice or is being fought (Space / Enter takes you to the battle).
- **No Continue button after a battle.**
  - The result stays on the battle screen. Ending the Cycle or opening another screen puts the battle away.
  - If more battles are queued, the next one starts on its own a few seconds after the result.
- **Electronics icon is now ⍯.**
- **Building descriptions in icons.** On the Buildings screen and in each colony's panel, effects are built from the game data, for example `+2 ▣ × planet rating`, `2 ▣ + 0.5 ◇ → 2 ⍯`, `+6 ϟ`. Hovering a colony's building shows the full text. Shipyards, Bastions and Defense Platforms keep a short text.
- Tutorial updated: the battle step explains that End Cycle is locked during a fight.

## 0.38.0 — 2026-11-26
- **Auto-cycle removed.** The ▶ AUTO button and the auto-cycle speed setting are gone; Cycles only advance when you press *End Cycle* (or Space / Enter). Offline progress while the game is closed is unchanged. Battle *Auto* and building *Auto* stay.
- **The log strip at the bottom of every screen is gone.** Events are listed only in the **Chronicle** menu, which gives every screen more room.
- Tutorial updated: the Cycles step no longer mentions Auto and explains that time only moves when you end the Cycle; the last step points to the Chronicle in the menu.

## 0.37.1 — 2026-11-26
- Removed three test screenshots that were committed by mistake.

## 0.37.0 — 2026-11-26
- **Star Map and Solar System are now separate screens.** The new **◉ Solar System** menu entry shows the selected system's star and planets, much larger.
  - **Star Map:** the map fills the screen, with the system panel (missions, planets) beside it.
  - **Getting there:** double-click a charted system on the Star Map or press **Open solar system** in its panel; **✦ Star Map** goes back.
  - **Phones:** the panel sits below the map and the old map tabs are gone.
- **The game uses at most 95 % of the screen height.** The bottom 5 % stays empty; the version label, tutorial panel and Assistant subtitles move up with it.
- The tutorial's Star Map step mentions the new screen.

## 0.36.0 — 2026-11-26
- **Tutorial.** The first game in a browser opens a 12-step guided tour. It covers the goal, resources and capacities, Cycles and Auto, the Star Map, surveys and colony expeditions, colonies, buildings (going wide, demolishing), research, the shipyard and rarities, fleets and raids, and battles.
- Each step opens the screen it talks about and outlines the element with a pulsing gold border. The game stays playable underneath, so you can try things as you go.
- **Skip tutorial** ends it at any time; **Settings → Replay tutorial** shows it again. It is remembered per browser, not per save, and tester mode never starts it.
- The steps live in `DATA.tutorial`, and the costs in the text come from the live data.

## 0.35.1 — 2026-11-26
- The game moved to https://voyager.playle.io/ (new GitHub Pages custom domain); README and notes updated.

## 0.35.0 — 2026-11-26
- **Demolish buildings.** A red ✕ next to *Upgrade* on a colony, and next to each colony in a building's list on the Buildings screen, tears the building down. That covers all levels and frees the slot.
- **Refund:** you get back **25 % of everything invested**, which is the price of every level paid at that colony, rounded down. The confirm dialog shows the refund and the total invested.
- **Shortage warning:** demolishing a Power Plant, Solar Array, Habitat or Datacenter is allowed even if it leaves a capacity short (useful for swapping buildings in a full layer). The dialog warns which capacity runs short and how far production drops.
- Garrisons shrink to the new maximum when a Bastion or Defense Platform goes.

## 0.34.1 — 2026-11-26
- **Phones: Star Map / Solar System tabs are back.** On screens up to 820 px wide, two tabs at the top of the map screen switch between the star map and the selected system's solar system; the system panel (missions, planets) stays below both. Double-tapping a charted system opens its Solar System tab. The tab is greyed out for uncharted systems. Desktop is unchanged.
- On phones the star map is shorter (about 60 % of the screen), so the page can still be scrolled past it, and the hint text talks about taps instead of hovering.

## 0.34.0 — 2026-11-26
- **The galaxy has no edge.** It is generated in chunks as you explore: every system you chart or own grows the map around it, so you can expand in any direction. All systems stay connected by hyperlanes.
- **The Star Map is a camera.** Drag to pan, scroll or pinch to zoom, and use the buttons for zoom, home (⌂) and the selected system (◎). A **minimap** in the corner shows everything charted and your view; click it to jump there. The map remembers where you were looking.
- **Readable names.** The map is still pixel art, but system names, `?` markers and raid warnings are drawn on top at full resolution in a larger font with a dark outline. Labels never overlap: your systems, alien systems and the selected one get priority. Zoomed far out, only owned and selected systems are named, and planets are hidden.
- Endless starfield with seamless dithered nebulae and a little parallax.
- Monster lairs grow more common the farther from home. The two alien empires start 520–680 units away in different directions, each reachable by hyperlane.
- Tuned in `DATA.galaxy`.
- **New save format:** old saves start a new game.

## 0.33.0 — 2026-11-26
- **Building costs rise with level.** Each level costs 15 % of the base price more up to level 5 (1×, 1.15×, 1.3×, 1.45×, 1.6×); from level 6 every level doubles (3.2×, 6.4×, 12.8×, …), on top of the colony's habitability multiplier. Expanding wide is now the way to grow; very tall buildings get very expensive.
- Prices show their level multiplier (×1.45); it turns red past level 5. **Auto** already compares output per cost, so it now spreads buildings across colonies by itself.
- Tuned in `DATA.levelCost` (`perLevel`, `softCap`, `expBase`).
- In bot tests over 150 Cycles, buildings now top out around level 6 instead of 27, and income grows with the number of colonies instead of running away.

## 0.32.0 — 2026-11-26
- **Two more designs for every ship type** (three each). A new ship rolls one of its type's designs and keeps it, so fleets look varied:
  - Scout: sensor picket with a dish and antenna ring · needle probe with solar panels
  - Fighter: four wings in an X · forward-swept interceptor with twin tails
  - Heavy Fighter: torpedo bomber · twin-boom gunship
  - Corvette: arrowhead with a dorsal fin · hammerhead
  - Frigate: spinal frigate with a habitat ring and reactor · twin-hulled frigate
  - Gunboat: spinal cannon with capacitor coils · weapons block with radiator wings
  - Destroyer: dagger with dorsal and ventral fins · lance with missile wings
  - Battleship: cathedral with spires and buttresses · wedge dreadnought
  - Carrier: twin-hull carrier · hive carrier lined with launch bays
- Like all ship art they are grey templates (`assets/ships/<type>_2.png`, `_3.png`) coloured in the game, so every design works in every faction's colours and in your own fleet colours.
- Ships from older saves keep the first design.

## 0.31.0 — 2026-11-26
Battle screen:
- **Fleet power** of each side, live (living ships, current shields and hull), with a bar comparing the two.
- **Target arrow**: an animated arrow floats between the rows from the acting ship to its target (gold on your turn, red on the enemy's).
- **Turn order** is now a bar pinned to the bottom of the screen, with the acting ship marked ▶ and ships that already acted dimmed.
- **Swap with any ship**, not just a neighbour: drag the acting ship onto another of your lanes, or use the little ◀ ▶ arrows on its card to pick a lane and press Confirm. The enemy and Auto also consider every lane.

## 0.30.1 — 2026-11-26
- The admin test game is now called **tester mode**: open it with `#tester` (the old `#admin` link still works and switches to `#tester`) or Settings → *Open tester mode*. The top bar shows "TESTER". The file is `js/tester.js`.
- The tester game now saves under its own new name, so an earlier admin test game is not picked up; a fresh one is generated.

## 0.30.0 — 2026-11-26
- **Big guns can't track small ships.** Weapons on Large ships have −40 % hit chance against Small ships (`DATA.largeVsSmallHit = 0.6`). Together with the size advantage, Small ships are now the answer to capital ships. Applies to every side, Leviathans included. The weapon buttons note "(small target)".
- `docs/combat.md` updated.

## 0.29.0 — 2026-11-26
- **Swap formation in battle.** Instead of firing, a ship can trade lanes with its neighbour on the left or right, or step into an empty lane. It uses the ship's turn. The buttons sit under the weapons and say who it would swap with.
- Enemies and Auto swap too, when it clearly improves the matchups for both ships (and never back and forth). Planetary Defenses stay put.
- `docs/combat.md` updated.

## 0.28.0 — 2026-11-26
- **Colourless ship sprites, coloured in the game.** Each ship type is now one grey template (13 images instead of 66). Every grey level stands for a material and a shade, and the game paints the sprites on the fly from `DATA.shipPalettes` in `js/data.js`: one base colour each for hull, metal, trim, glass, engines and engine glow, with the shades worked out automatically. Changing a faction's look is now a one-line edit.
- **Fleet colours** in Settings: pick your own hull, metal, trim, glass and engine colours with a live preview; every card repaints at once. Saved in this browser; Reset restores the Covenant's bone and rust.
- Only the front view is used now; the rear view is gone (your ships in battle use the same view as the cards).
- The templates are embedded in `js/shipsprites.js` (generated), so recolouring also works when the game is opened straight from disk.

## 0.27.0 — 2026-11-26
- **New ship graphics.** Every ship is now a detailed sprite in a 3/4 view (about 50 to 120 px), rendered from a small 3D model: Scout, Fighter, Heavy Fighter, Corvette, Frigate, Gunboat, Destroyer, Battleship, Carrier, the Planetary Defenses station, and the Lurker, Maw and Leviathan. All share one scale, so bigger hulls look bigger.
- **Faction colours**: the Covenant in bone and rust, the Chorus in pale green chitin with toxic green trim, the Iron Remnant in iron grey with blood orange; monsters in flesh, bone and sinew.
- **Facing**: cards show the front view; in battle your ships are seen from behind, flying up toward the enemy line, while enemies face you.
- The sprites are PNGs in `assets/ships/`, generated by `tools/shipart/render.py` (Python with numpy and Pillow). Cards have a taller picture area.

## 0.26.0 — 2026-11-26
- **Lanes and automatic targeting.** Each side stands in five lanes, set by fleet order. Every ship shoots the enemy directly opposite; if that lane is empty, the nearest one to its right, then left, then two right, two left, and so on. Shots at a ship that isn't directly opposite have **half the hit chance**.
- In battle you now only choose the **weapon**: the target is marked ◎, and each weapon button shows the expected damage and hit chance against it. The enemy (and Auto) picks the best weapon for its target.
- Fleets screen: slots are labelled Lane 1–5, and ◀ ▶ in a ship's panel moves it within its fleet.
- `docs/combat.md` updated (lanes, targeting, hit formula, formation tips).

## 0.25.0 — 2026-11-26
- New voice trigger **`combat`**: at the start of every battle (attacks and raid defenses) the Assistant says one of the combat lines at random ("Warning! Hostile forces inbound!", "Commander! Give them hell!" …).
- Combat lines are shown as a **red alert transmission** ("▲ AI Assistant · Alert", pulsing red border) instead of the normal blue. Any trigger or line can use this look with `style: 'danger'` in `js/voicelines.js`.

## 0.24.0 — 2026-11-26
**Old saves start a new game** (save format v12).
- **No fixed ship stats.** Every stat (shield, hull, speed, evasion) and every weapon's damage is rolled from a normal distribution around the type's average (spread 15 %, 20 % for evasion), so every ship is different, Normal ones included. Rarity shifts the average up, and rarities overlap: a lucky Normal can beat an unlucky Strong.
- Each card shows **Q**, how well the ship rolled compared with an average ship of its type and rarity (100 = average). Maintenance scales with it.
- **Colony Ark removed.** A **colony expedition** settles a charted, unclaimed system for a flat fee (60 Metals, 25 Electronics, 15 Chemicals); half is refunded if the target was taken before it arrives.
- **Scouts no longer explore.** A **survey probe** charts a system for a flat fee (20 Metals, 5 Electronics). Scouts remain as a fast Small combat ship.
- You start with one fleet: Home Guard (a Scout, two Fighters and a Heavy Fighter).
- New ships get a name no other ship of yours carries.
- `docs/combat.md` updated.

## 0.23.1 — 2026-11-26
- New `docs/combat.md`: the combat mechanics in full (sizes, types, rarities, weapons, turn order, hit and damage formulas, defenses, rewards, enemies, maintenance).

## 0.23.0 — 2026-11-26
New fleet and combat system. **Old saves start a new game** (save format v11).
- **Ship cards.** Ships come in three sizes that beat each other like rock-paper-scissors (Small > Large > Medium > Small), with three types each: Scout, Fighter, Heavy Fighter · Corvette, Frigate, Gunboat · Destroyer, Battleship, Carrier. Stats: shield, hull, speed (turn order), maneuverability (evasion), 1–3 weapon slots, maintenance.
- **Building is a gacha.** Choose a size at the Shipyard and pay; type, rarity, stats and weapons are rolled: Normal 76.9 %, Strong 20 %, Epic 2 %, Legendary 1 %, Omega 0.1 %. Medium and Large hulls are unlocked by research (Medium Hulls, Capital Hulls).
- **Weapons**: physical (strong vs hull, weak vs shields) or energy (the reverse), with damage, accuracy and recharge times. Swap them on the Fleets screen; spare weapons wait in the armory (from scrapped ships, wrecks after victories, and the new Weapon Forge for 15 Shards).
- **Global fleets.** The Fleets screen shows every fleet (up to 5 ships), the hangar and the armory. Fleets no longer move on the map: from a system on the Star Map you send them to **explore** (needs a Scout) or **attack**; the Colony Ark is built at the Shipyard and sent to settle. Missions take Cycles by distance.
- **Turn-based card battles.** Your cards face the enemy's; each round every ship acts once, fastest first: pick a weapon, then a target (with a damage and hit-chance preview). Auto, Resolve instantly and Retreat are always there. Losses are permanent; hull damage is repaired at home.
- **Alien raids** show up as threats with a countdown. When one arrives you pick a fleet to defend; Bastions and Defense Platforms fight as a Planetary Defenses card (the capital always has one). Monster lairs and alien worlds are guarded by ship cards.
- **Maintenance**: each ship costs Metals (plus half as much Chemicals) per Cycle.
- **Removed**: the Void Signals gacha, leaders, relics, blueprints and the Archive screen.
- The admin test game now also has fleets of every rarity, spare weapons, Arks and an incoming raid.

## 0.22.0 — 2026-11-26
- Three new dark, unsettling music tracks (Settings → Playlist):
  - **The Hollow Choir**: B Locrian. A drone grinding against a ghost a semitone above, a choir in semitone clusters, wind through empty decks, a wail sliding down, distant metal.
  - **Signal from Below**: F Phrygian. Geiger crackle and radio sweeps, a music-box motif played slightly out of tune with notes that go missing, strings a tritone apart, a heartbeat that skips.
  - **Groaning Hull**: C# Phrygian dominant. Bending metal groans, struck-metal stress hits, brass in grinding minor seconds, a thin whistle that never settles, and a collapse section with rising wind.
- New music instruments: `noise` (wind/static sweeps), `glide` (sliding moans), `metal` (struck metal), `crackle` (static ticks).

## 0.21.1 — 2026-11-26
- The star map is wider and less tall (480×210 instead of 400×250, same area), so the full-width map and its hint fit on a 1920×1080 screen without scrolling. On very short windows it is capped to the window height. New galaxies space their systems for the new shape; existing saves keep their layout, slightly squeezed vertically.

## 0.21.0 — 2026-11-26
- **Star Map screen reworked**: the star map fills the full width. Hovering a system shows a summary card (star, owner and garrison, planets with habitability and colony marks, fleets, strange signals). Clicking selects it; its **Solar System** map and the full system panel (planets, settling, fleets) now sit below the star map instead of the Chronicle, which is hidden on this screen. Double-click scrolls down to it. Esc clears the fleet, planet or system selection. The old Star Map / Solar System tabs are gone.
- The hover card is mouse-only; on touch screens a tap simply selects the system.
- **Side menu** collapses on its own 10 seconds after the cursor leaves it (☰ opens it again).

## 0.20.0 — 2026-11-26
- **Building icons**: a 12×12 pixel icon for each of the 15 buildings (in `js/sprites.js`, `Sprites.building`), shown on the Buildings screen, in each colony's build lists, in the Overview building summary and as chips on the Colonies screen.
- **Buildings screen condensed**: one line per building (icon, name, total level, a one-line description, Auto button with its cost). Hover Auto to see where it will build; click a row for the colony list and "Build at".
- **Colonies screen** now lists every colony in every system on one page, home system first. Each colony is a compact row (planet, habitability, output, slots and its buildings as icons with levels); click it to open its build panel. Unsettled planets of a held system sit under a fold. Jump buttons at the top scroll to a system, and "Open" on the Buildings screen opens that exact colony.

## 0.19.0 — 2026-11-26
- A new game now starts with only the home system charted and only the capital settled; neighbouring systems show as "?". The Red Hypergiant is still placed close to home (among the 10 nearest systems), waiting to be found.
- **Admin test game**: a separate save slot for testing, opened from Settings or with `#admin` at the end of the address. It generates the capital plus 3 extra colonies (two at home, one in a neighbouring system) with random buildings at levels 1–4, the 10 nearest systems charted, capacity buildings raised so nothing is rationed, and 1,500 of every resource (500 Shards). The top bar shows "ADMIN TEST". Your real save is never touched; "Back to the real game" returns to it, and "Regenerate the test game" rolls a new one.

## 0.18.1 — 2026-11-26
- Assistant: lines sharing a trigger (e.g. `return`) are now picked purely at random. Before, the no-repeat rule made two lines strictly alternate; it now applies only to `random` announcements (`noRepeat` option).
- The Test button plays any voice line at random.
- New lines: "Hey, are you still here?" and "Commander, Make sure you stay hydrated".

## 0.18.0 — 2026-11-26
- New **Buildings** screen: every building type in one empire-wide list, grouped (Gathering, Refining, Power/habitation/compute, Research/ships/defense), with total levels and the number of colonies.
- **Auto** builds or upgrades where it produces the most for its cost (best planet rating for gatherers, starlight for solar, planet bonuses for capacities; ties prefer upgrading an existing building). The button shows where it will build and the cost.
- **Choose colony** lists every colony with that building and every spot it can go, with cost, output and a ★ on the Auto pick.
- Overview has a Buildings panel: click a building to see which colonies it is on.
- Building costs are now flat: base cost × the colony's habitability multiplier, no increase per level.
- Mobile: the top bar fits phone screens (buttons on one row, resources in a scrollable row); panels no longer overflow narrow screens.

## 0.17.0 — 2026-11-26
- Star pictures: every star class has a pixel-art portrait in the same style as the planets (glowing disc with convection cells and a darker edge, sized by class; tiny white dwarf; pulsar with beams; black hole with its accretion disc; the hypergiant fills the frame).
- Shown in the system panel, on the Colonies screen and in exploration events.

## 0.16.0 — 2026-11-26
- New Assistant trigger `random`: a ship announcement at a random moment every 5–30 minutes while you play. It never repeats the same line twice in a row, waits while the tab is hidden, and keeps at least a minute from other lines.
- New announcements: "Attention! Colonel Gagarin, please report to Medbay!" and "Attention! Rear admiral Shepard, your keycard was found in engineering!"
- The Assistant now waits for the player's first click before any line (browsers block sound until then).

## 0.15.5 — 2026-11-26
- Assistant voice files now play exactly as recorded: removed the game's extra distortion, radio filter, stutters, dropouts and static (the robotic effect is in the mp3s).
- Caption for `slipspace.mp3`: "Slipspace rupture detected!"

## 0.15.4 — 2026-11-26
- The game is now served at https://voyager.weidmann.cloud/ (GitHub Pages custom domain); README and notes updated.

## 0.15.3 — 2026-11-26
- Fix: the voice could stay silent, for example when the game was opened straight from disk, where browsers block loading the file for the effects chain. Lines now fall back to plain playback (no live effects) when the effects path can't load them, and a failed file is retried after 30 seconds instead of never.
- The voice shares the music's audio channel when music is playing.
- Settings: "Computer voice" is now "Assistant"; Test plays `slipspace.mp3`; each voice file shows whether it plays with effects, plainly, or not at all.

## 0.15.2 — 2026-11-26
- First recorded voice line: `welcome_back.mp3` ("Welcome back, Commander.").
- `assets/voice/README.md` documents how the voice is made: text-to-speech.online with "Sonia - GB", then Audacity echo (0.3 s, decay 0.4) and a duplicated track pitched −3 %.

## 0.15.1 — 2026-11-26
- Voice: a missing voice file is only looked for once per session (less console noise). Reload after adding a file.

## 0.15.0 — 2026-11-26
- The ship's computer voice now plays mp3 files instead of the browser's built-in speech, so it works the same in every browser.
- Each line's file is `assets/voice/<line id>.mp3` (e.g. `welcome_back.mp3`). The game adds radio filtering, light distortion, stutters, dropouts and static live.
- Lines without a file yet are shown as on-screen transmissions only; Settings lists which files are missing.
- `assets/voice/README.md` lists the lines to record and how.

## 0.14.2 — 2026-11-26
- Fix: in browsers that block speech (Brave, Firefox with fingerprinting resistance), the voice played only noises. The game now detects this, keeps the static short, and shows the line as an on-screen transmission instead.
- Voice lines appear as glitching on-screen transmissions ("◆ SHIP AI") in every browser; Subtitles can be turned off in Settings.
- Settings explains when the browser has no usable voice.

## 0.14.1 — 2026-11-26
- Playable online through GitHub Pages: https://jokerf4ce.github.io/voyager/ (deploys on every push to `main`).
- Added `.nojekyll` so GitHub serves the files as they are.

## 0.14.0 — 2026-11-26
- Ship's computer voice: a British female voice says "Welcome back, Commander." when you start playing and when you return after more than 5 minutes away.
- Glitch effect: stuttered word fragments, small pitch slips, static, clicks and digital squelches, with the music ducked while she speaks.
- Reusable system: lines and triggers in `js/voicelines.js`; call `Voice.trigger('name')` from the game. Lines can also use recorded audio files, which get real distortion and stutter.
- Voice on/off, volume and a Test button in Settings.

## 0.13.0 — 2026-11-26
- Music playlist: several tracks that play in order, on shuffle or on repeat, with a track list, Play buttons and Next track in Settings. Choices are remembered.
- The existing piece is now the track "Cathedral of Ash" (unchanged).
- New track "Cold Drift": slow pads, distant FM bells and a faint choir, for exploring.
- New track "Iron Tide": a driving drum ostinato, low brass, pulsing strings and a choir, for war.
- New instruments: bell and low brass.
- Recorded tracks are supported: add `{ id, name, src: 'assets/music/file.mp3' }` to `js/tracks.js`.

## 0.12.0 — 2026-11-26
- Music: an original generative soundtrack synthesised live in the browser. A monk choir chants over a low drone, with slow strings and war drums that swell during battles. Inspired by the mood of Halo's choral scores; no audio files.
- Music on/off button (♪) in the top bar, and a volume slider in Settings; both are remembered.
- Fix: the first click after loading no longer gets lost.
- Top bar fits on one row at 1400 px and wider.

## 0.11.1 — 2026-11-26
- Polymers renamed to Electronics (⌁). The Polymer Refinery is now the Electronics Foundry, and Catalytic Cracking is now Microfabrication.
- Old saves start a new game.

## 0.11.0 — 2026-11-26
- New resource system. Gathered: Metals, Rare Minerals, Organics. Refined: Polymers (Metals + Rare), Chemicals (Organics + Rare).
- Power, Compute and Infrastructure are capacities. Research is made by Research Labs.
- Each planet class has its own yields for the gathered resources, scaled by planet size; dwarfs and stellar remnants are rich in Rare Minerals.
- New buildings: Bio-Harvester, Atmosphere Skimmer, Chemical Plant, Solar Array, Research Lab. The Fusion Core is now a Fusion Reactor (Power).
- The capital starts with the whole production chain running.
- Old saves start a new game.

## 0.10.0 — 2026-11-26
- Version display in the bottom-right corner of the screen, and this changelog.

## 0.9.1 — 2026-11-26
- Fix: stars and planets on the maps could not be clicked in short or wide windows (letterboxed canvas).
- Map tabs stay on one line so the map no longer jumps when the selection changes.

## 0.9.0 — 2026-11-26
- Rare special systems: White Dwarfs, Pulsars and Black Holes, with their own art and bonuses.
- Small planets are drawn at least 8 px across on the solar system map.

## 0.8.0 — 2026-11-26
- The 10 systems nearest home are charted at the start.
- New Red Hypergiant star class, placed once near the start.
- Star surfaces get convection and starspot texture.

## 0.7.1 — 2026-11-26
- Solar system map drawn to scale: real radius ratios between stars and planets.

## 0.7.0 — 2026-11-26
- Solar system map: one system with its star, planets on orbits, colonies and fleets.
- Planets ordered hot to frozen outward from the star.

## 0.6.0 — 2026-11-26
- Star classes O, B, A, F, G, K, M with effects on planets, Infrastructure and habitability.

## 0.5.0 — 2026-11-26
- Planets classified by size, composition and temperature (eight classes).
- Extremely Hazardous planets have no buildable surface.
- The capital is a Large Terran World with Natural Life Support.

## 0.4.2 — 2026-11-26
- Habitability cost multipliers per layer (surface/orbit): 7.5/2.5, 5/2, 4/1, 2.5/1, 1/1.

## 0.4.1 — 2026-11-26
- Habitability levels renamed: Extremely Hazardous, Hazardous, Barren, Habitable, Natural Life Support.

## 0.4.0 — 2026-11-26
- Planet habitability 1–5 that changes building costs.

## 0.3.0 — 2026-11-26
- Several planets per system, each with a surface and an orbit building layer.

## 0.2.0 — 2026-11-25
- New resources: Metal, Rare Minerals, Polymers, Compute, Infrastructure (capacity).

## 0.1.0 — 2026-11-25
- First playable proof of concept.
