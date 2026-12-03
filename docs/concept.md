# Voyager — Concept

> **This document is the source of truth for Voyager's design** (since v0.80.5). It describes the game as it is meant
> to be. When the code and this document disagree, one of them is wrong: either fix the code, or change this document
> on purpose, in the same change. Every change that alters a rule, a number the player sees, or a system updates the
> matching section here.
>
> Status marks: **Decided** (built, or agreed and to be built as written), **Open** (still to decide).
> Exact numbers live in `js/data.js`; this document names the data object so the two can be checked against each
> other. The full combat rules are in [combat.md](combat.md), which follows this document.
> The history of every change is in [CHANGELOG.md](../CHANGELOG.md).

Version at the time of writing: **v0.112.0**.

---

## 1. Pitch

**Decided.** A grimdark, pixel-art 4X space game for the browser. You lead the Last Covenant, the frozen faithful
of a colony Ark, through a dying galaxy full of hostile aliens. You explore, expand, exploit and exterminate one
turn (a *Cycle*) at a time. Ships are cards rolled from a
gacha-like shipyard, and fleets fight turn-based card battles.

## 2. Pillars

**Decided.**

| | |
|---|---|
| Players | Single player against AI empires |
| Pace | Turn-based, with incremental production and a gacha-style shipyard; nothing happens while the game is closed |
| Scope | All four X's: explore, expand, exploit, exterminate |
| Interface | Mostly menu-driven, plus a Star Map and a Solar System map |
| Technology | Plain HTML, JavaScript and CSS, no build step; images and generated pixel art |
| Tone | Grimdark, with aliens |
| Look | Pixel art inspired by *Graveyard Keeper* and *Quasimorph* |

## 3. Core loop

**Decided.**

1. **Cycle.** You give orders (build, research, send probes, colonists and fleets, trade, refit), then press
   **End Cycle** (or Space/Enter). Production, construction, missions, research, the xenos and raids then advance
   one step. In the browser game Cycles only advance when you end them; there is no auto-cycle.
   **Godot port: Cycles run on their own** (`DATA.clock`). A Cycle is 4 sub-cycles of 4 seconds (16 s); the top bar
   shows one little bar per sub-cycle (finished ones lit, the running one blinking once a second). The game starts
   paused and pauses itself when the window loses focus or the tab is hidden; Play/Pause (Space) and End Cycle
   (Enter, the remaining sub-cycles pass at once) stay. Time stands still during the tutorial, dialogs and battles.
   Production, missions and travel, research and the xenos still move once per full Cycle; **construction** finishes
   on the sub-cycle it began, whole Cycles later (started on Cycle 3 · 2 with 3 Cycles to build: ready on Cycle 6 · 2).
2. **No away progress** (removed v0.82.5): nothing is produced while the game is closed; a game only moves when you
   end a Cycle.
3. **Incremental growth.** Production grows wide (more colonies) rather than tall: building levels get steeply more
   expensive after level 5 (§6.3), research adds small stacking percentages (§6.6).
4. **Gacha.** Building a ship rolls its type, rarity, stats and weapons; the Weapon Forge rolls weapons. Trading posts
   sell ship contracts and officers for Crypto Shards. No real money, ever.

**Open:** how a run ends (§17).

## 4. The galaxy and exploration

### 4.1 Endless galaxy — **Decided**
- The galaxy has no edge. It is generated in square chunks (`DATA.galaxy`: 160 units, 4–6 systems each). Whenever a
  system is charted or owned, the chunks around it are generated. Every new system links to its nearest older one;
  extra hyperlanes are added where they don't cross.
- **Start:** only the home system is charted and only the capital is settled; neighbours show as "?".
- The two alien empires start 520–680 units away in different directions, with a corridor of chunks to each.
- **Danger** = distance from home ÷ the nearer alien distance. It scales pirate dens (§10.3).
- **3D galaxy (Godot port):** new games make the galaxy a disc 280 units thick (`DATA.galaxy.depth`: systems lie up to
  140 above or below the plane). Distances, danger and lanes are measured in 3D; extra lanes reach 130 units
  (`extraLane3d`, so a system has about as many lanes as in a flat galaxy: ~2.9) and may not pass within 14 units of
  another lane (`laneClearance`). The map is drawn in 3D: every star is a light that flickers by its size, lighting one dust grain per planet; height
  lines down to the galactic plane can be switched on. Saves with a
  flat galaxy keep it and its 2D map. The browser game's galaxy stays flat.
- A **Red Hypergiant** is placed 2–3 jumps from home at the start, for show; it never appears at random.

### 4.2 Stars — **Decided**
Morgan–Keenan classes. The home system is always a G star.

| Class | Star | Planets | Temperatures lean | Starlight (Power) | Habitability |
|---|---|---|---|---|---|
| O | Blue giant | 1–3 | strongly hot | ×2 | −1 |
| B | Blue-white | 2–4 | hot | ×1.5 | −1 |
| A | White | 2–5 | hot | ×1.25 | — |
| F | Yellow-white | 2–5 | hot/temperate | ×1.1 | — |
| G | Yellow dwarf | 2–5 | temperate | ×1.0 | — |
| K | Orange dwarf | 2–5 | cool/temperate | ×0.9 | — |
| M | Red dwarf | 1–4 | strongly frozen | ×0.75 | — |

Starlight multiplies Power in the system (colony base Power, Solar Arrays, a Dyson Sphere).

Rare stellar remnants: **White Dwarf** (1–3 mostly frozen planets, starlight ×0.4, habitability −1, Rare Minerals
×1.5), **Pulsar** (1–2, ×0.3, −2, Rare ×1.5, Compute ×2), **Black Hole** (1–2, ×0.2, −2, Rare ×1.5, Compute ×2.5).
The **Red Hypergiant** has starlight ×3 and habitability −2. Exact values: `DATA.starClasses`.

### 4.3 Maps — **Decided**
- **Star Map:** a pan/zoom view (drag, wheel, pinch; zoom, home and selected-system buttons; a minimap). Pixel art is
  drawn into a low-resolution buffer and scaled up (3 screen px per art pixel, 2 on phones); names and markers are
  drawn on top at full resolution without overlapping. It shows systems, hyperlanes, guards, your missions (gold),
  incoming raids (red "! RAID") and trading posts (⚖). Hovering shows a summary card; clicking selects; double-click
  or *Open solar system* opens the Solar System screen.
- **Solar System:** one system, sizes to real radius ratios (only the edge of a big star fits; small worlds at least
  8 px; pulsars and black holes enlarged; distances compressed). Planets are numbered outward; hot worlds orbit
  closest. It shows colonies, orbital stations, any guard at the jump point, and ⚖ on a trading post's planet.
- Both maps have the selected system's panel on the right (missions, trading post, planets, settling); on phones it
  moves below the map.

### 4.4 Exploring — **Decided**
- A **survey probe** (20 Metals, 5 Electronics) charts an uncharted system next to known space. It travels one Cycle
  per hyperlane hop from your nearest system.
- Charting a system triggers no random event (removed in v0.48; the event texts and dialog remain unused in the code).
- Charting may reveal a **pirate den** (§10.3) or a **trading post** (§11).

## 5. Planets and colonies

### 5.1 Planet classes — **Decided**
Every planet is defined by three factors (`DATA.planetSizes`, `DATA.compositions`, `DATA.temperatures`):
- **Size:** Giant (gas only), Large, Average, Dwarf. Slots (surface/orbit): Giant 0/5, Large 5/4, Average 4/3,
  Dwarf 2/2. Yields ×1.5 for giant and large, ×1 average, ×0.6 dwarf. Dwarfs are one habitability step worse and get
  +1 Rare (exposed cores).
- **Composition:** Gas (giants only), Ice/Water (×1.3 Infrastructure), Silicate (rocky).
- **Temperature:** Frozen (×1.5 Compute), Temperate (Silicate and Ice/Water only, ×1.2 Infrastructure), Hot
  (×1.3 Power).

That gives eight classes with these gathered-resource ratings (0–3):

| Planet class | Metals | Rare | Organics | Habitability |
|---|---|---|---|---|
| Terran World | 2 | 1 | 3 | 4–5 (rare) |
| Ocean World | 1 | 0 | 3 | 3–4 |
| Ice World | 0 | 1 | 2 | 2–3 |
| Steam World | 0 | 2 | 1 | 1–2 |
| Frozen Rock | 3 | 1 | 0 | 2–3 |
| Scorched Rock | 2 | 3 | 0 | 1–2 |
| Cold Gas Giant | 0 | 0 | 2 | 1 |
| Hot Gas Giant | 0 | 1 | 1 | 1 |

A building can't be built where its resource is rated 0.

### 5.2 Habitability — **Decided**
Habitability 1–5 multiplies building costs per layer (`DATA.habitability`). Extremely Hazardous planets (1) have no
buildable surface.

| Habitability | Surface | Orbit |
|---|---|---|
| 1 Extremely Hazardous | — (no surface) | ×2.5 |
| 2 Hazardous | ×5 | ×2 |
| 3 Barren | ×4 | ×1 |
| 4 Habitable | ×2.5 | ×1 |
| 5 Natural Life Support | ×1 | ×1 |

### 5.3 Colonies — **Decided**
- A system is owned as a whole. The first colony in a system needs a **colony expedition** to a planet you choose in
  a charted, unclaimed, unguarded system. If the target was taken or guarded meanwhile, the colonists turn back and
  half of what was paid is refunded.
- Further planets in a system you hold are **settled** directly.
- **Colony prices depend only on habitability and distance** (decided v0.89.2): a colony expedition costs 60 Metals,
  25 Electronics, 15 Chemicals, settling a planet 60 Metals, 20 Electronics, 10 Chemicals (× the difficulty's
  prices), each × the planet's **habitability factor** (×0.8 Natural Life Support, ×0.9 Habitable, ×1 Barren, ×1.25
  Hazardous, ×1.5 Extremely Hazardous; `DATA.colonize.hab`) × a **distance factor**: +10 % for every hyperlane hop
  from the capital's system, at most ×2 (`DATA.colonyDistance`). How many planets you already hold doesn't matter
  (it used to: ×1.2 per planet owned).
- **The capital** is a Large Terran World with Natural Life Support. It starts with the whole chain running: mining
  rig (level 2), Bio-Harvester, Fabrication Center, Habitat, Power Plant (level 3), Shipyard, Research Lab,
  Datacenter and Chemical Plant (level 2).
- **Fixed deposits** (`DATA.deposits`): every new game places one **Rare deposit** (+2 Rare rating) on a stable
  Scorched Rock (habitability 3) in a system next to home, so a poor start can still afford Electronics.

## 6. Economy

### 6.1 Resources — **Decided**

| Resource | Kind | Made by | Used for |
|---|---|---|---|
| **Metals** ⬡ | gathered | Planetary mining rigs on rocky worlds | almost everything; Electronics input; ship upkeep |
| **Rare Minerals** ◇ | gathered | Core Drills, Mining Fleets | advanced buildings and ships; refining input |
| **Organics** ❦ | gathered | Bio-Harvesters, Atmospheric Collectors | Chemicals input |
| **Electronics** ⍯ | refined | Fabrication Center: 2 Metals + 0.5 Rare → 2 | advanced buildings, ships, probes, settling |
| **Chemicals** ⚗ | refined | Chemical Plant: 2 Organics + 0.5 Rare → 2 | reactors, labs, defenses, ships, settling; ¼ of ship upkeep |
| **Crypto Shards** ♃ | currency | Finance Districts (+0.05 per level per Cycle), won battles, achievements, selling materials | ship contracts, weapons, officers, the Dyson Sphere |
| **Research** ✎ | points | Research Labs (+2 each), capital +1 | research projects |

A colony gathers **rating × size × (base + per-level yield × levels of its gathering buildings)** per Cycle
(`DATA.gather`, v0.93): Metals base 1.5, +2.5 per level; Rare Minerals base 1, +2 per level; Organics base 1, +1.5
per level. Metals gather fastest because almost everything costs them (before v0.93 all three were 1 + 2 per level,
and the playtest bot found Metals blocking most builds while Organics and Rare piled up).

### 6.2 Capacities and rationing — **Decided**
- **Power** ⏻ (colony base 2 × starlight, Power Plants +6, Solar Arrays +4 × starlight; hot worlds ×1.3), **Infrastructure** ⇄
  (colony base 5, Habitats +5, Habitat Rings +6) and **Compute** ⋇ (Datacenters +4) are not stockpiled: buildings
  provide and draw them.
- **Capacities never block building** (decided v0.71.2; a full cap used to block every build, a soft-lock). Usage may
  go over a cap; then **all production is rationed** to the worst cap ÷ usage, never below 25 % (`DATA.minEfficiency`).
- A Build or Upgrade button that would ration (or ration more) says so: "⚠ rations to 92 % while building" or
  "⚠ rations production to 80 %".

### 6.3 Buildings — **Decided**
Managed in one empire-wide list (Buildings screen), not colony by colony. Each building type shows its total level
and its colonies; you build at a colony you pick, or with **Auto**, which picks the best output per cost (Auto needs the
Economy AI research, §6.6). Every row has its Auto button at the right edge, all the same size;
an opened row lists each colony and each place to build as where · level or cost · buttons, the buttons one size
and right-aligned. Each
planet layer has slots; a slot holds one building type, levelled without limit (`DATA.buildings`).

| Building | Layer | Effect |
|---|---|---|
| Planetary mining rig | surface | Metals (+2.5 × rating × size per level) |
| Core Drill | surface | Rare Minerals (+2 × rating × size per level) |
| Bio-Harvester | surface | Organics (+1.5 × rating × size per level) |
| Mining Fleet | orbit | Rare Minerals (+2 × rating × size per level) |
| Atmospheric Collector | orbit | Organics (+1.5 × rating × size per level) |
| Fabrication Center | both | 2 Metals + 0.5 Rare → 2 Electronics |
| Chemical Plant | both | 2 Organics + 0.5 Rare → 2 Chemicals |
| Power Plant | both | +6 Power |
| Solar Array | orbit | +4 Power × starlight |
| Habitat | surface | +5 Infrastructure |
| Habitat Ring | orbit | +6 Infrastructure |
| Datacenter | both | +4 Compute |
| Research Lab | both | +2 Research |
| Orbital Shipyard | orbit | builds ships; hangar space |
| Finance District | surface | +0.05 Crypto Shards |
| Bastion | surface | Planetary Defenses: +30 hull and a stronger Bastion Battery per level |
| Defense Platform | orbit | Planetary Defenses: +18 shields and a stronger Orbital Lance per level |

- **Planetary Defenses** (docs/combat.md §4.8): a system's Bastion and Defense Platform levels (over all its colonies)
  make one Medium card that joins every battle there. Since v0.110 the Star Map shows them under the system's name
  (**⛨ ▲2 ◆1** = Bastion levels, Platform levels; gold for yours, red for alien systems), and the system panel and the
  map's hover card list the levels, shields, hull and average gun damage. (The old "garrison" value, +25 per Bastion and
  +15 per Platform, is no longer used by anything.)
- **Costs:** base × layer habitability × level multiplier × difficulty prices. Up to level 5 each level costs 15 % of
  the base more; from level 6 every level doubles (`DATA.levelCost`). This rewards expanding wide.
- **Construction:** every build or upgrade takes **3 Cycles**, paid up front; the site draws 3 Power and
  3 Infrastructure meanwhile; an upgrade keeps working at its old level. Sites are lost if the
  system falls (`DATA.construction`).
- **Demolishing** frees the slot and returns 25 % of everything invested (`DATA.demolishRefund`).

### 6.4 System projects — **Decided**
Every system you hold has one **system project** slot (`DATA.systemSlots`, `DATA.systemProjects`), found on the
Colonies screen under the system's star.
- **Dyson Sphere:** +80 Power × the star's starlight for the whole empire. Costs 2,500 Metals, 600 Rare Minerals,
  900 Electronics, 400 Chemicals and 2 Crypto Shards (× difficulty prices), takes 12 Cycles. If xenos take the
  system, a half-built project is lost; a finished one goes dark until you retake it.

**Open:** more projects (a stellar forge, a listening array, a shipyard ring), drawing the sphere on the map.

### 6.5 Settling and probes
See §4.4 and §5.3. Survey probes cost a flat fee; colony expeditions and settling cost by the planet's habitability and its distance from the capital (§5.3). Colony
expeditions are exempt from the difficulty price multiplier.

### 6.6 Research — **Decided**
15 small stacking projects and two unlocks (`DATA.techs`), each project up to 10 levels (`DATA.techMax`); level n costs base × 1.35^(n−1).
A project continues level after level; when complete, the cheapest unfinished one is picked.
- Economy (10): +5 % Metals, Rare Minerals, Organics, Electronics, Chemicals and Research; +4 % Power,
  Infrastructure and Compute; −3 % ship upkeep.
- Military (5): +3 % weapon damage, +3 % shields and hull, +2 % hit chance, +6 % Planetary Defenses, +10 % repair
  speed.
- **Advanced Ship Fabrication** (late game, v0.103): needs Plasma Weave 3 and Bone-grown Hulls 3 (`req`; locked
  projects show what they need). It has **no level cap** (`max: Infinity`): 100 Research for the first level, ×1.15
  per level after (level 10 costs 405, level 20 about 1,640), and it keeps going until another project is picked.
  Each level makes Strong-or-better hulls **5 % more likely, linear** (10 levels ×1.5, 20 levels ×2), added to the
  pity bias (`Ships.buildBias`). The better rarities are filled from Omega down, so once their odds pass 100 %
  Normal hulls stop and the commoner better rarities give way (at 20 levels: 40 % Strong, 4 % Epic, 2 % Legendary,
  0.2 % Omega; Normal 54 %). It affects shipyard builds only, not forged weapons or trade contracts. The shipyard
  shows the current odds and a line for the bonus.
- **Systems** (one-time unlocks, v0.94): **Economy AI** (60 Research, one level). **Auto** building on the Buildings
  screen needs it (until then the Auto buttons read *needs Economy AI*). Once researched it **runs on Compute**:
  5, +1 for every 3 colonies (planets) you hold (`DATA.econAI`), counted like a building's draw, so too little
  Compute rations production. The Compute hover card lists it. Tester games have it.
- **Combat AI** (60 Research, one level, v0.95): **Auto** and **Resolve instantly** in battle need it (until then the
  buttons read *needs Combat AI*; the tutorial's practice fight and the playtest bot always have them). Once
  researched it runs on **2 Compute per fleet** with ships (`DATA.combatAI`).

## 7. Ships and fleets

### 7.1 Ships are cards — **Decided**
You choose and pay for a **hull size**; the type, rarity, stats, design and weapons are rolled. Full numbers:
[combat.md §1–2](combat.md).
- **Sizes** beat each other like rock-paper-scissors: **Small beats Large, Large beats Medium, Medium beats Small**
  (×1.5 damage; ×0.7 the other way). Large ships hit Small ones at ×0.6 (big guns can't track them).
- **Types:** Small: Scout, Fighter, Heavy Fighter. Medium: Corvette, Frigate, Gunboat. Large: Destroyer, Battleship,
  Carrier. Types differ only in average stats.
- **Stats:** shield, hull, speed (turn order), evasion, weapon slots (1–3) and upkeep. Every stat is rolled from a
  normal distribution around the type's average, so every ship differs.
- **Rarity:** Normal 76.9 % (×1), Strong 20 % (×1.2), Epic 2 % (×1.45, +1 slot), Legendary 1 % (×1.75, +1 slot),
  Omega 0.1 % (×2.2, +1 slot) (`DATA.shipRarities`). Shipyard odds rise with the rarity pity (§7.6).
- **Upkeep** (Metals per Cycle, plus a quarter as much in Chemicals) grows steeply with rarity and roll quality
  (`DATA.upkeep`). If you can't pay, stores bottom out at 0 and no ship repairs. Upkeep is always called *Upkeep*;
  *maintenance* only means the post-battle state (§7.4).
- Every build is revealed on a full-screen **new-ship splash** (sprite, rarity, rolls, weapons, where it went).

### 7.2 Weapons — **Decided**
Rolled with the ship (one per slot, at the ship's rarity) and swappable in the Hangar. **Physical** weapons do ×1.5 to
hull and ×0.5 to shields; **energy** the reverse. Heavier models hit harder, recharge longer and are rarer
(`DATA.weaponModels`). **Every model has a rarity group** (`from`, decided v0.82.1): only a ship, forged weapon or
wreck of that rarity or better can roll it; within what a rarity allows, the weight sets how common a model is.

| Physical | Energy | Damage | Recharge | Accuracy | Rolls on |
|---|---|---|---|---|---|
| Autocannon | Pulse Laser | ×1.0 | 0 | 95 / 100 % | every rarity |
| Heavy Autocannon | Heavy Pulse Laser | ×1.6 | 1 | 85 / 90 % | every rarity |
| Torpedo | Plasma Cannon | ×2.4 | 2 | 80 / 80 % | Strong or better |
| Missle Rack | Phase Gun | ×3.4 | 3 | 70 / 75 % | Epic or better |
| MAC Battery | Glassing Lance | ×5.0 | 8 | 95 / 95 % | Legendary or Omega |

This applies to every side: xeno and pirate ships follow the same groups.

**Special weapons** (v0.102, ✦, combat.md §2.4) do no damage but have an effect: **Slipspace Overdrive** (this ship
and its target are both destroyed; once; Epic or better), **EMP Shock** (every ship in the battle loses its shields;
once per battle; Strong or better) and **Virus SLCM** (guided since v0.104: it seeks the most dangerous enemy not yet
hacked, in any lane, which is ☣ **Hacked**: it skips its next 2 turns and takes +25 % damage; recharge 2; Strong or
better) and **Interceptor Missile** (v0.105: covers one of your own ships, which you pick: the next hit on it is shot
down; recharge 2; Strong or better). **Special weapons never miss** (v0.105). A ship carries at most one, never in its first slot. Effects such as Hacked are **buffs and debuffs**
(`DATA.battleEffects`): they last some of the ship's turns, the round or the battle, and show as a banner on its
card; since v0.104 the officer abilities with a lasting effect (Smoke and Mirrors, Coordinated Strike, Brace for
Impact, Mark the Prey, Evasive Pattern, Sermon of Fire, Gravity Snare) use the same system.

Weapons come from: the ship roll; swapping one out of a ship (it goes to the armory). **Scrapping** a ship gives 30 % of
its hull cost back but **destroys its weapons** (since v0.102.3; before, they went to the armory), so swap out a weapon
to keep it first;
**wrecks** (30 % chance per destroyed enemy ship, pirates included); the **Weapon Forge** (25 Rare Minerals +
15 Electronics, rarity rolled like a ship's). **Auto scrap** in the Hangar scraps ships matching a filter, optionally
as they leave the slipway. **Auto scrap: weapons** (v0.112) melts down spare armory weapons matching a filter (rarity up
to Legendary, size, kind: physical / energy / special; never Omega, never fitted weapons) for 30 % of the forge's price
each; with Auto on, matching weapons from the forge and battle salvage are melted down as they arrive (bought weapons
are always kept). `G.weaponScrap`.

### 7.2.1 Blueprints — **Decided** (v0.112)
`DATA.blueprints`, `G.blueprints` (a count per rarity), the **Blueprints** panel in the Hangar under the Shipyard.
- **Getting them:** a ship of yours that is **destroyed or scrapped** (by hand, Auto scrap or Auto on build) leaves a
  blueprint of its rarity **75 %** of the time; every **enemy ship destroyed** in a battle (not monsters, not
  Planetary Defenses) **10 %**, paid out when the battle ends, win or lose. The battle report lists them.
- **Building:** **2 blueprints** of a rarity build a ship of **exactly that rarity** (Small, Medium or Large; type,
  stats and weapons rolled). The hull's normal price is paid too (`payHull`), so scrapping cheap hulls doesn't turn
  into free ships. Blueprint builds don't count for the rarity pity and are never auto-scrapped.
- **Trading up** at fixed values (Normal 1, Strong 5, Epic 50, Legendary 100, Omega 1000): 5 Normal = 1 Strong,
  50 Normal = 1 Epic, 100 Normal = 1 Legendary, 1000 Normal = 1 Omega; 10 Strong = 1 Epic, 2 Epic = 1 Legendary,
  10 Legendary = 1 Omega, and so on (value of the target / value of the source).

### 7.3 Fleets and the Hangar — **Decided**
- **One screen for ships:** the **Hangar** (decided v0.82; there is no separate Shipyard screen) opens with the
  **Shipyard** panel (build a hull, the rarity rates, the Weapon Forge), then **Blueprints** (v0.112), the fleets, the
  hangar, Auto scrap, Auto scrap: weapons, the officers and the armory. On wide screens a fleet is a row of 10 slots and the selected ship's panel sits on the
  right; on phones (v0.102.2) a fleet is a list of lanes, one compact row per ship (picture, size, rarity, name, bars),
  the free space one row and the officer one row, and the selected ship opens as a sheet over the bottom of the
  screen (✕ closes it).
- **One fleet per Orbital Shipyard** (v0.95, `DATA.fleetsPerYard`): you can form as many fleets as you have
  shipyards (at least one); three yards, three fleets. Fleets you already have are kept when you have more than
  that, but no new one can be formed until you build another yard. The Relief Fleet (§7.6) ignores the limit.
- **Fleets are global.** The Hangar lists every fleet (**10 slots** of space and at most **7 ships**, one side of a battle; Small ships take 1, Medium 2, Large 3, so seven Small, five Medium, three Large and a Small, or a mix; v0.98, v0.100), the
  hangar (ships in no fleet: 10 per Orbital Shipyard, +2 per level above 1, all shipyards added) and the armory.
  Ships move by drag and drop; the hangar sorts by newest, hull, rarity, power, type or name.
- **No map positions.** Fleets aren't stationed anywhere (deliberately: stationing gets tedious as the empire grows).
  They defend any system against a raid, and are sent to **attack** a pirate den or alien system from the Star Map;
  a mission takes one Cycle per hyperlane hop each way, can be recalled on the way out, and the fleet can't be
  changed while away.
- **Repairs:** fleets at home repair 20 % of max hull per Cycle while upkeep is paid. Shields recharge after every
  battle. Destroyed ships are gone for good, except on Learning (§7.5).
- **Starting fleet** (the Home Guard): two small, one medium and one large ship of random types; one of the four, at
  random, is Epic. For the first 25 Cycles the starting ships don't count toward raid strength
  (`DATA.raidScale.starterGrace`). Starting stores: 500 Metals, 100 Rare, 150 Organics, 30 Electronics,
  200 Chemicals, 1 Crypto Shard.

### 7.4 In maintenance — **Decided**
To stop the strongest fleet from answering every fight, **every surviving ship** is *in maintenance* after a battle
for **4 Cycles, +1 for every 25 % of its own hull it lost, up to 7**. Learning takes one off, Commander adds one,
Adaptive moves between them, always within 4–7 (`DATA.maintenance`).
- A ship in maintenance can still fight, **fatigued**: −25 % damage, shields start at 50 %.
- Its card carries an amber "⚙ MAINTENANCE · n" stamp everywhere (Hangar, fleets, battle). Fleet rows say
  "⚙ 2 of 4 in maintenance"; Defend buttons list the most rested fleets first and count fatigued ships; Attack buttons
  count ships still in maintenance on arrival. Swap rested ships in from the hangar to field a fresh fleet.
- It counts down every Cycle, also while the game is closed.

### 7.5 The Graveyard (Learning only) — **Decided**
- On **Learning**, a destroyed ship of **Strong or rarer** quality (`DATA.graveyard.minRarity`) is laid in the
  **Graveyard** with its weapons, in a battle or lost on a mission. The newest 20 are kept (`DATA.graveyard.max`).
- In the Hangar's Graveyard panel it can be **revived for what it first cost**: the hull price paid when it was built
  (stored as `ship.paid`), or the Crypto Shards paid at a trading post; ships without a record (the starting fleet,
  ships from before v0.86) cost a hull of their size at today's prices. Reviving needs an Orbital Shipyard and room
  in a fleet at home or the hangar. The ship comes back as it was (stats, weapons, name, look) with full hull and
  out of maintenance. **Let rest** removes it from the Graveyard.
- The battle report and the Chronicle say which ships went to the Graveyard. Adaptive and Commander have no
  Graveyard (`DATA.difficulty.learning.graveyard`).

### 7.6 Pity — **Decided** (v0.87, `DATA.pity`, every difficulty)
- **Rarity pity:** every Normal hull from the shipyard in a row adds **+0.25** to the bias toward better rarities
  (Strong-or-better odds ×1.25, ×1.5, … : after 4 Normals in a row about 46 % instead of 23 %). After **9 Normals in
  a row the next hull is at least Strong** (`hard: 10`). Any Strong-or-better hull resets the count (`G.pity.normals`).
  The Shipyard panel shows the current odds and a pity line while the count runs. Only shipyard builds count;
  trading-post ships, the forge and the xenos are not affected. Over 2,000 test builds the longest Normal streak was
  9 and 32 % of hulls were Strong or better (23 % without pity).
- **Relief fleet:** the first time **every ship you have is destroyed** (in battle or lost on a mission; scrapping
  doesn't count), a **Relief Fleet** of five hulls arrives at home: two Small, two Medium, one Large, one of them
  Strong, the rest Normal (`relief`, `reliefStrong`). **Once per game** (`G.pity.reliefUsed`). The battle report and
  the Chronicle announce it.

## 8. Officers

### 8.1 Rules — **Decided**
- An officer leads one fleet (`fleet.officer`; one fleet per officer; not while the fleet is away).
- **Officer types** (v0.85, `Officers.types`): every officer has a type, which sets its ability and one of its two
  passives (the other is random). Thirteen types:

  | Type | ★ Ability (once per battle) | Signature passive |
  |---|---|---|
  | Line Admiral | **Hold the Line**: every ship regains 30 % of max shields | +1–2 speed, every ship |
  | Trickster | **Smoke and Mirrors**: enemy shots have half their hit chance until the round ends | +4–8 evasion |
  | Augur | **Prophecy of Ruin**: the active ship's target loses all its shields | +10–15 % energy damage |
  | Gunnery Master | **Full Broadside**: the active ship's weapons recharge at once; its next shot does +50 % | +10–15 % physical damage |
  | Chief Engineer | **Emergency Repairs**: every ship regains 20 % of max hull | +8–14 % hull |
  | Strike Leader | **Coordinated Strike**: your ships do +40 % damage until the round ends | +10–16 % damage, Medium ships |
  | Ace Pilot | **Evasive Pattern**: +12 evasion for your ships for the rest of the battle (max 75) | +1–3 speed, Small ships |
  | Spymaster | **Jam Fire Control**: every enemy weapon gets 2 turns of recharge, so each enemy loses its next shot | +4–7 % hit chance |
  | Huntmaster | **Mark the Prey**: the active ship's target takes +35 % damage for the rest of the battle | +10–16 % damage, Large ships |
  | Iron Warden | **Brace for Impact**: your ships take half damage until the round ends | +10–18 % shields |
  | War Chaplain | **Sermon of Fire**: +15 % damage for the rest of the battle; ships in maintenance lose the damage fatigue | +12–18 % damage, Small ships |
  | Marine Commander | **Boarding Party**: the active ship's target loses 25 % of its max hull, shields or not (can destroy it) | +8–14 % hull |
  | Void Warden | **Gravity Snare**: the active ship's target loses all evasion and 3 speed for the rest of the battle | +4–7 % hit chance |

- **Passives** (two per officer) apply to the fleet's ships for the whole battle, not to Planetary Defenses: hull,
  shields, evasion, hit chance or speed for all ships; damage for Small, Medium or Large ships; energy- or
  physical-weapon damage.
- **The ability** is used once per battle on your turn without using the ship's turn. Auto and Resolve instantly use
  it when it fits. Ships in maintenance don't block it.
- In battle the officer is a card the size of a ship card, standing **beside** your lanes (not in them), with the
  portrait, passives and the ★ ability button.

### 8.2 Getting officers — **Decided**
- Officers are **rolled per game** (`js/officers.js`, stored in `G.officerDefs`): name, rank, title, type, story,
  portrait, two passives with rolled values (the type's and a random one), the type's ability. No two officers of a
  game share a name, rank or title; the first officers of a game have different types. Officers from before v0.85
  have no type field; their type is read from their ability.
- A new game starts with **one officer**, who leads the Home Guard.
- More are **hired at trading posts** (§11) for Crypto Shards.
- **Legends** (v0.89, `Officers.legends`): ten hand-made officers with their own name, title, story and portrait, a
  fixed type and passives at the top of the rolled ranges. When a post that recruits restocks, it offers a legend
  instead of a rolled officer 25 % of the time (`DATA.trade.legendChance`), for 3 Crypto Shards × the post's prices
  (`legendPrice`). (These two settings went missing in v0.89.1, so no Legend was offered until v0.104 restored them.) Each legend can join a game only once. Their cards carry a gold *Legend* tag.

  | Legend | Type | Passives |
  |---|---|---|
  | Admiral Maren Thorne, The Unbroken Wall | Iron Warden | +18 % shields, +14 % hull |
  | Commodore Kaz Okonkwo-Vell, The Thunder Choir | Gunnery Master | +15 % physical damage, +7 % hit chance |
  | Fleet Augur Sister Ilvane, The Red Hymnal | War Chaplain | +18 % Small-ship damage, +2 speed |
  | Wing Commander Dax Merrow, The Laughing Comet | Ace Pilot | +3 Small-ship speed, +8 evasion |
  | Lord Captain Nyx Arden, The Cartographer of Lies | Spymaster | +7 % hit chance, +7 evasion |
  | Captain Halcyon Rusk, The Patient Wrench | Chief Engineer | +14 % hull, +15 % shields |
  | Vice Admiral Ottoline Vask, The Hound of Tessaly | Huntmaster | +16 % Large-ship damage, +6 % hit chance |
  | Commander Grigor Baal, The Anchor | Marine Commander | +14 % hull, +15 % Medium-ship damage |
  | Fleet Marshal Veyra of the Deep, The Drowned Star | Void Warden | +7 % hit chance, +15 % energy damage |
  | Admiral Tamsin Rook, The Old Clock | Strike Leader | +16 % Medium-ship damage, +2 speed |
- Saves from before v0.73 keep the three hand-made officers (`DATA.officerPresets`: Kroll, Sable, Iszra), which the
  Face Workshop also uses.

**Open:** officer levels or traits earned in battle, enemy officers, losing an officer.

### 8.3 Portraits — **Decided**
Faces are built by `js/faces.js` at 80×72 from parts (background, outfit, head, eyes, brows, nose, mouth, hair,
beard, headgear, any number of marks) and colours, shaded with four dithered tones per colour and a dark outline.
The **Face Workshop** (`tools/faces/index.html`) builds faces from picture tiles and copies the spec.
- **Parts** (v0.91, 139 options): 11 backgrounds (plain, banner, stars, halo, grid, planet, bridge, embers, rays,
  stripes, none), 12 outfits (uniform, admiral, coat, robe, armor, jumpsuit, pilot, noble, cloak, vest, labcoat, fur),
  9 heads, 11 eyes (incl. glowing and mismatched), 10 brows, 8 noses, 12 mouths, 20 hair styles (incl. ponytail,
  dreads, wavy, afro, drawn partly behind the head: `Faces.backStyles`), 11 beards, 15 headgear (incl. beret, crown,
  bandana, headset, goggles, tricorn, wide brim, implant, horns) and 20 stackable marks.
- **Random faces** (`Officers.face`) use every part; eye-catching ones (`Faces.rare`: crown, horns, glowing and
  mismatched eyes, sigil, veins, tear lines, afro, striped background) are re-rolled 75 % of the time, and each mark
  has a 6 % chance (rare ones 2 %), at most three. Colours are #rrggbb (`Faces.norm` reads older hsl() colours).

### 8.4 Your commander — **Decided** (v0.90)
- Right after a new game's difficulty is picked, you **make your commander**: a **name** (up to 24 characters, or a
  random one) and a **portrait** from the same face parts, in an editor like the Face Workshop: tabs for every part
  slot (each tile shows your face with that choice; marks stack) and Colours (swatches or any colour), plus random
  name and random face. *Begin the voyage* starts the game; an empty name becomes "The Commander".
- The portrait and name stand at the top of the **Overview** (*The Last Covenant*), with the difficulty and Cycle and
  an *Edit* button that reopens the editor. Stored as `G.commander = { name, face }` (`js/commander.js`); saves from
  before v0.90 show *Create your commander* there instead. Tester games get a random commander.

## 9. Combat (summary)

**Decided.** The full rules are in [combat.md](combat.md).
- Turn-based card battles: both sides' cards face each other in **lanes**, one per ship (five to seven); each round every ship acts once,
  fastest first. Targeting is automatic (opposite, then right, left, two right…); across lanes the hit chance halves. Small ships hit ×1.2 as often, so they flank better (×0.6 across lanes).
- On its turn a ship **fires** one ready weapon, **moves** to another lane (ships in between slide over), or
  **Restores** (regains 25 % of max shields and 10 % of max hull; then **3 of its turns to recharge**).
- **Auto** and **Resolve instantly** need the **Combat AI** research (§6.6; free in the tutorial's practice fight and
  for the bot); **Retreat** is always available. A battle ends when one side is gone, or after
  25 rounds (an attack withdraws, a defense holds).
- A battle waits 2 seconds before the first shot, so the warning and music go first. Several battles in one Cycle
  queue up.
- **A win pays Crypto Shards:** 0.02 + 0.01 per enemy ship destroyed (`DATA.battleShards`), plus salvage: **half the
  hull cost** of every enemy ship destroyed (its size's build cost at this game's prices, `DATA.battleSalvage`), and
  sometimes weapons. Retreats, stalemates and defeats salvage nothing.
- **Battle report:** when a battle ends, a small popover sums up the resources gained, enemy ships destroyed, your
  losses and who went into maintenance (not in the tutorial's practice fight or Bot Lab runs).
- **A defense lost** means the system falls to the raiders.

**Open:** abilities per ship type (Carriers launching fighters, Scouts spotting), boarding or capturing ships, fleet
formations.

## 10. Enemies

### 10.1 Alien empires — **Decided**
**The Chorus** (a hive that sings across the void; energy weapons, aggression 1.0) and the **Iron Remnant** (ancient
war-machines of a dead empire; physical weapons, aggression 0.8) expand, build and attack (`js/ai.js`). Their worlds
are guarded by garrisons plus Planetary Defenses; their ships get bigger hulls and better rarities as the Cycles pass.
Taking a system captures it (each building there loses one level). An empire with no systems left is extinguished.
**Winning and losing:** when both empires are extinguished the game is won (a victory message; End Cycle locks).
When your last system falls the game is lost (§14.2, Game over).

### 10.2 Raids — **Decided**
- Raids appear as threats with a countdown (at least 2 Cycles), shown on the Star Map and the Overview. When one
  arrives you pick a fleet to defend (or none); the system's Bastions and Defense Platforms always fight as one
  **Planetary Defenses** card (the capital always has one). Raids go for outlying colonies first; the capital is only
  targeted when it's the only system a raid can reach.
- **When:** each empire rolls its chance × aggression every Cycle, at most one raid underway per empire, then waits a
  cooldown (per difficulty, §12).
- **How strong:** raids follow you. A **threat level** tracks the power of the strongest fleet your ships could form (10 slots), catching up 15 %
  of the gap per Cycle when you grow and easing back 2 % when you lose ships, plus a 0.2 % creep per Cycle. Each raid
  is built to threat × the difficulty's strength ±15 %, never below 55 (`DATA.raidScale`).
- **What it brings** (v0.96.1, `AI.composeRaid`): two to five places with **mixed hull sizes**, within one fleet's space (10 slots, 7 ships); a place holds one Medium or Large ship or, since v0.98, a pair of Small ones. A raid of three or
  more always brings smaller escorts (a Medium and a Small in a full fleet, one of them otherwise); every other ship
  picks among the sizes whose rarities can reach its share of the power, sizes the raid doesn't have yet first.
  Because a mixed raid can't be countered by one hull size, it is built to 96 % of the planned power
  (`DATA.raidScale.mixed`; 88 % before v0.111, when raids still had Omega escorts). Before, a raid's sizes followed its power alone, so every raid above ~400 power was all
  Large ships. Since v0.104 a raid of **400 power or more always brings a Large ship** (`DATA.raidScale.largeFrom`;
  its share is raised so it can be a Normal hull), so the Small-beats-Large counter has something to hit: at 500
  power about a fifth of the ships are Large (before, none until ~700).
- **Rarities in raids** (v0.111): each ship's rarity is the one whose stat multiplier fits its share of the power, from
  Normal up to **Legendary**; escorts stop at **Epic**. Power still missing after that (a large raid hits the Legendary
  ceiling) is spent on upgrades, commonest ship first, one rarity at a time. **Omega** is never fitted: a raid brings one
  Omega ship only by a rare roll, **0.01 % per Cycle past Cycle 60, up to 1.5 %** (Cycle 160: 1 %; `DATA.raidOmega`).
  Before, Omega was both the escorts' cap and the fallback, so about half the raids at 300 power and every raid from
  ~500 had one. Garrisons roll Small, Medium or Large (no Large before Cycle 60, then about 30 %).

### 10.3 Pirates — **Decided**
Pirate dens guard some unclaimed systems from danger 0.3 outward (22 % chance, up to 40 %, `DATA.galaxy.lair*`).
Pirates are **regular ships** (any hull type, normal weapons, rust-and-red livery) and scale with the distance from
home (`DATA.pirates`):

| Danger | Band | Ships | Average power |
|---|---|---|---|
| near | Pirate Raiders | 2–3 small | ~75 |
| 0.6 | Pirate Raiders | ~2.5, mediums appear | ~150 |
| 1.0 | Corsair Band | ~3.5 | ~220 |
| 1.5 | Reaver Fleet | ~4.5, larges from 1.25 | ~410 |
| 2.0 | Pirate Warlord | 5 | ~450 |

Pirates don't move; they fight only when attacked. Beating a den clears the system for settling.

**Open:** pirates raiding outer colonies; pirates near trading posts.

## 11. Trade

**Decided.** `js/trade.js`, `DATA.trade`, posts in `G.trade`.
- **Where:** charting a new system has an 18 % chance to reveal a **trading post** on one of its planets (never the
  home system, never a xeno-held system). Kinds: **Black Market**, **Exchange Hub**, **Independent Station**, **Arms Dealer** (v0.108), each with
  a name ("Black Market – Rustgate"). Trade is remote (no fleet travel) while the xenos don't hold the system.
- **Services:** exactly **two** per post (v0.108; 1–3 before): the kind's speciality and one other at random. Saves
  from before keep the speciality and their first other service.

| Kind | Speciality | Character |
|---|---|---|
| Black Market | ship contracts | better rarities, prices ×1.15, exchange loss 25–45 % |
| Exchange Hub | material exchange | exchange loss 10–25 % |
| Independent Station | officers | prices ×0.9, exchange loss 20–40 % |
| Arms Dealer | weapons | much rarer weapons (bias 15), prices ×1.1, exchange loss 20–40 % |

- **Ship contracts:** 2–3 contracts per post, each a rarity and hull size with a small stock ("Epic · Medium hull,
  1 in stock", fewer for better rarities). The ship is built when bought (random type of that size). Price in Crypto
  Shards: Normal 0.2, Strong 0.5, Epic 1.2, Legendary 3, Omega 8, × size (S ×1, M ×1.5, L ×2.2), ±10 %.
- **Material exchange:** every gathered material for every other gathered one (Metals, Rare Minerals, Organics),
  Electronics for Chemicals and back, and **every material for Crypto Shards** (fair value 400 Metals per shard). Each
  deal is 50 units and always takes a cut; **each offer can be taken 5 times** per stock.
- **Officers:** one rolled officer for hire at 0.8–2 shards.
- **Weapons** (v0.108): 3–4 single rolled weapons, one of each, delivered to the **armory** (fit them in a ship's
  details, same hull size). Never Normal: rarity rolled with bias 8 (Arms Dealer 15; ships use 0–3) and at least Strong; **40 % are
  ✦ special weapons** (Overdrive, EMP, Virus, Interceptor by their weights, rarity raised to the lowest that rolls
  them). Price: Strong 0.3, Epic 0.7, Legendary 1.6, Omega 4, × size (S ×0.8, M ×1, L ×1.3), × 1.5 for a special,
  × the post's prices, ±10 %. Achievement *Gunrunner*: buy one.
- **Stock** (contracts, rates, weapons, the officer) renews every **12 Cycles**.
- Prices are sized to the shard economy: one Finance District mines 0.05 per Cycle.
- Shown on the **Trade** screen, as ⚖ on the Star Map and on the post's planet, and in the system panel.

## 12. Difficulty

**Decided.** Picked when a new game starts, after the tutorial; it can't be changed (`DATA.difficulty`, `G.difficulty`).

| | Learning | Adaptive | Commander |
|---|---|---|---|
| Raids begin | after 3 colonies besides the capital | after 3 colonies | from Cycle 25 |
| Raid chance × aggression | 2.5 % | 2.5 % → 6 % | 6 % |
| Raid cooldown | 12 Cycles | 12 → 8 | 8 Cycles |
| Raid strength | ×0.9 of your threat | ×0.9 → ×1.10 | ×1.10 |
| Xeno income / ship rolls | ×1 / +0 | ×1 → ×1.4 / +0 → +1 | ×1.4 / +1 |
| Xeno starting ore | 40 | 40 | 100 |
| Maintenance time | −1 Cycle | −1 → +1 | +1 Cycle |
| Prices | ×1 | ×1 | ×1.25 (colony expeditions excepted) |
| Achievements | no | no | **yes** |
| Graveyard (§7.5) | **yes** | no | no |

- **Adaptive** moves linearly from Learning to Commander values by **colonies founded besides the capital**,
  arriving at 15 (`adapt.colonies`). Settings shows how far it has hardened.
- Commander is "the way the game is meant to be played".

**Open** (the difficulty cards promise more than the rules do):
- The Learning card says "Cheaper prices" and the Commander card "Standard prices"; in the rules Learning is ×1 and
  Commander ×1.25. Either the cards or the prices should change.

## 13. Achievements

**Decided.** `js/achievements.js`.
- Earned **only on Commander**, never in tester mode. Unlocks are kept in the browser across games
  (`localStorage voyager-achievements`), so a new galaxy doesn't take them away.
- Each pays a small Crypto Shard reward (0–3) into the game where it's earned.
- An unlock opens a **popover** (icon, name, reason, reward, "n of 29"); several come one after another. The
  **Achievements** screen shows all of them with progress bars or the Cycle and date earned.
- **30 achievements:** First Foothold, Spreading Rot (10 colonies), Dominion (25), Empire of Ash (50); Cartographer
  (10 systems), Into the Dark (50), Edge of the Shroud (chart at danger ≥ 1.5); Blooded, Veteran Fleet (25 wins),
  Raid Breaker (10 raids repelled), Den Cleaner, Warlord's End, Silence the Choir, Rust to Rust, Not One Lost (beat
  five ships without a loss); Epic Hull, Legend of the Void, Omega, Armada (20 ships) (the starting fleet's Epic
  doesn't count); Industrialist (100 Metals per Cycle), Hoarder (10,000 Metals), Shard Baron (10 shards), Cage the Sun
  (Dyson Sphere), Archivist (20 research levels); First Deal, Black Marketeer, Gunrunner, Hired Gun; Endure (Cycle 100), The Long
  Watch (Cycle 300).

## 14. Interface

### 14.1 Layout — **Decided**
A top bar with the resources and capacities (hover or tap for a card with producers and consumers), the Cycle counter
and **End Cycle**; a side menu (only ☰ opens or closes it; the choice is kept in the browser); the screen in the centre. The whole
game uses at most **95 % of the screen height**; new screens must fit. The version shows in the bottom-right corner.

**Menu:** Overview, Battle, Star Map, Solar System, Buildings, Colonies, Research, Trade, Hangar,
Statistics, Achievements, Chronicle, Settings; in tester mode also Bot Lab and Combat Lab.

### 14.2 Screens — **Decided**
- **Overview:** your commander (portrait, name, *Edit*; §8.4), empire summary, construction sites, raids and battle
  reports.
- **Battle:** the board (enemy lanes, your lanes, the officer beside them), fleet power inside the bar at the top,
  actions aligned left, the log and rules beside the board; *Rules of engagement* opens as a popover. The board
  never scrolls on a desktop screen: after every render it shrinks in steps (`UI.fitBattle`: smaller ship pictures,
  tighter cards, then the ship type, stats and weapon list hidden) until it fits; a 1920×1080 browser keeps the
  weapon lists.
- **Buildings:** at the top, **In construction**: every construction site and system project, soonest first, with
  its progress bar, Cycles left and *Open* (a colony's own view lists only its sites). Then one row per building type, its Auto button the same size at the right edge; opened rows list
  where it stands and where it can go, buttons one size and right-aligned (§6.3).
- **Colonies:** per system (star, system projects), one card per colony: planet, name and class, Surface/Orbit slot
  meters; labelled lines for habitability, output, refinery inputs and buildings. **Clicking a colony opens its
  buildings on the Buildings screen** (also from a building's *Open* button): the colony's header and labelled facts,
  then a panel per layer with rows like the empire-wide list (icon, name and level, effect, cost, Upgrade/Build and
  Demolish of one size at the right; *Construct new* below). ◂ Colonies goes back, *All buildings* shows the
  empire-wide list, ◂ Previous / Next ▸ steps through your colonies.
- **Statistics:** every Cycle is recorded (net change and stockpile per resource; fleet power, raid strength,
  colonies, fleet upkeep), up to 400 Cycles (`G.history`). Up to five metrics are drawn as lines, on a shared axis or
  each on its own scale; Compare presets; hover for every value at a Cycle; a summary table.
- **Chronicle:** the event log, only on its own screen.
- **Settings:** a column of equal tiles (Music with a collapsible track list, Assistant, Sound effects, Fleet colours
  with collapsible colour pickers, Difficulty, Save with export/import, Tutorial, Tester mode, New galaxy).
- **Game over:** when the last colony falls, a full screen shows the run's stats with *Begin anew*; *Look at the
  ruins* lets you browse with End Cycle locked.

### 14.3 Tutorial — **Decided**
A guided tour (`DATA.tutorial`, 18 steps) opens with every new real game (never in tester mode). A panel explains one
thing at a time, opens its screen and outlines the element in gold. It covers resources, Cycles, the maps, exploring
and expanding, colonies, buildings, research, the shipyard, the Hangar, Statistics, raids and a playable practice
battle (in a sandbox copy of the game that is never saved). The Shipyard and fleets steps both open the Hangar. The game is locked while it runs; the difficulty picker
follows. It can be skipped and replayed from Settings.

**Rule:** whenever a game system changes, update the tutorial in the same change.

**Open:** the tutorial has no step for Trade or Achievements yet.

## 15. Audio

**Decided.**
- **Music** is generated live with Web Audio (`js/music.js`, tracks in `js/tracks.js`), inspired by Halo's choral
  scores; eight tracks in a playlist (in order, shuffle, repeat one): Cathedral of Ash, Cold Drift, Iron Tide, The
  Hollow Choir, Signal from Below, Groaning Hull, Dead Star Liturgy, The Long Watch. It swells during battles.
  (v0.107) **Dead Star Liturgy** (52 BPM, G Aeolian): a low brass chorale in open fifths, a tolling bell, a distant
  choir answering each chord and timpani rolls at phrase ends. **The Long Watch** (64 BPM, A Aeolian): a slow string
  arpeggio, a slightly flat music-box lullaby, creaking hull glides and struck metal; a soft heartbeat when raids near. Recorded tracks can be added alongside.
- **Battle music** (v0.106): four battle tracks (two since v0.107) (`combat: true`), left out of the normal rotation. When a fight starts
  (a battle being set up or fought) the music cuts to one at the next bar, taking turns between them, and when the
  fight is over it returns to the track it interrupted (`Music.checkFight`; the labs' simulated battles don't
  count). Settings → Music: **⚔ Battle music** on/off; battle tracks carry a ⚔ tag in the track list and can be
  played by hand too. **Plasma Burns** (150 BPM, E Phrygian): chugging distorted, bit-crushed riffs with a double
  kick, a half-time breakdown of crushed chords, a dissonant square lead, a break of static and a siren; inspired by
  Andrew Hulshult's fast industrial-metal shooter scores. **Iron Mire** (104 BPM, D with a flat fifth): hammered
  pipes, a crushed saw bass over a sub, a hydraulic hiss each phrase, diminished stabs and low warning beeps;
  inspired by Frank Klepacki's industrial RTS scores. (v0.107) **Void Breach** (168 BPM, D Locrian): a breach-alarm
  intro, a galloping crushed riff with a tritone on top, blast beats over held crushed chords and a diminished lead
  spiralling down a semitone each bar. **Steel Psalm** (92 BPM, C harmonic minor): a war march (kick on every beat,
  dotted snare, hammered steel) under a crushed bass, with a choir and brass hymn over it and crushed brass stabs.
  All four are original compositions. The engine gained hard synths
  for them: `M.crush` (detuned saws/squares through soft clipping and a bit-depth staircase), `M.kick`, `M.snare`,
  `M.hat`, `M.sub`, `M.beep` and `M.clank`.
- **Light audio** (v0.106.1, against crackling on phones): Settings → Music → *Light audio: Auto / On / Off*. Auto
  turns it on for phones and tablets (narrow or touch screens). The shared audio context (music, sound effects and
  the Assistant) runs at **24 kHz** instead of 44.1–48 kHz, the reverb is mono with a 3-second tail (5.5 s, stereo
  otherwise), choir notes use two voices instead of three, and battle-track notes one oscillator and no doubled
  fifths. Measured: rendering all eight tracks costs about a sixth of what it did on a phone (5.6 s instead of 37.3 s
  for 20 s of each). Everywhere, notes share their send gains, and the battle synths share their distortion chains
  (`Music.bus`, one per sound and level), so far fewer audio nodes are made per second.
- **Sound effects** (`js/sfx.js`) are synthesised and cached; any effect can be replaced by a recorded file
  (`Sfx.files`, with the synthesised one as fallback): End Cycle (`cycle.mp3`), hull, shield and miss hits
  (`hull.mp3`, `shield.mp3`, `evade.mp3`). Synthesised: star click, new ship (dark chord for Epic+), battle shots,
  destruction, Restore, victory and defeat, the forge, research, construction, button ticks, achievement unlocks.
- **The Assistant**, the ship's computer voice: a glitching British female voice recorded as mp3
  (`assets/voice/<line id>.mp3`), lines and triggers in `js/voicelines.js`, shown as "SHIP AI" transmissions with
  optional subtitles; battle warnings in red. Only one line plays at a time.

**Open:** more situations for music (for example a raid incoming, or victory); more voice triggers.

## 16. Art

**Decided.**
- Inspired by *Graveyard Keeper* and *Quasimorph*: a limited, desaturated palette (deep blacks, rust, sickly greens,
  bone white) with sharp accents for danger and rarity; low-resolution art scaled up with `image-rendering: pixelated`.
- **Ship sprites:** a 3/4 view rendered from small low-poly models (`tools/shipart/render.py`): flat shading, panel
  lines, dark outline, rim light, dithered engine glow; one shared scale. Each type has **twenty-one designs**; a ship
  rolls one and keeps it. The templates are embedded in `js/shipsprites.js` as data URIs (one file, works from
  `file://`, and the pixels can be read for recolouring without a tainted canvas). Sprites are grey templates painted on the fly from `DATA.shipPalettes`: the Covenant
  (bone/rust/cyan, or your own colours from Settings), the Chorus, the Iron Remnant, pirates (rust/red).
- **Planets, stars, icons** are generated in code; **portraits** see §8.3.

## 17. Open questions

1. **How does a run end?** Today: won by extinguishing both empires, lost with the last system. Open: other
   victories (a Dyson Sphere, survival), an endless mode, a prestige reset with permanent bonuses.
2. Who exactly is the Covenant, and what happened to the galaxy? (Current setting: the Last Covenant's Ark, the
   Chorus and the Iron Remnant.)
3. Officer growth, enemy officers (§8). Ship-type abilities, boarding, formations (§9).
4. More system projects (§6.4). Pirate raids (§10.3).
5. The Learning/Commander card promises (§12). Tutorial steps for Trade and Achievements (§14.3).
6. A diplomacy screen with the xenos.

## 18. Technical

**Decided.**
- **Hover text** (v0.92): every hover text is a hover card in the style of the top bar's resource cards (`#hint`,
  `UI.showHint`), never the browser's own tooltip. Cards (these and the
  resource cards) sit **below and to the right of the cursor** and follow it, flipping left or up at the screen's
  edges (`UI.placeAtCursor`); with the keyboard they sit under the element. New code writes `${UI.hint('text', 'Heading')}` into a tag; plain
  `title="…"` attributes are converted on the first hover. A short first sentence ("Name: …") becomes the heading,
  text with three or more " · " parts becomes a list.
- `index.html` loads the scripts in order; one file per system in `js/`; all game content as data in `js/data.js`;
  `css/style.css`; `assets/` for recorded audio and ship sprites. No server or build step; published with GitHub
  Pages from `main` (https://voyager.playle.io/), so all paths stay relative.
- **Saves** go to `localStorage` under `DATA.config.saveKey` (`voyager_save`; tester mode adds `_tester`), with
  export/import in Settings. The save format version is `State.saveVersion` (85): a save of another version starts a
  new game instead of breaking. New fields are added with defaults and load migrations where possible, so the version
  only changes when that isn't enough.
- **Tester mode** (Settings, or `#tester` in the address): its own save slot. It simulates **50 Cycles** before
  opening (production, missions, research, raids, battles fought out on the spot), with 3 extra colonies holding
  random buildings, 10 systems charted, a trading post with all three services next door, 1,500 of each material and
  60 Crypto Shards. Since v0.101 it also covers the recent systems: Economy AI and Combat AI researched (Auto building,
  battle Auto and Resolve instantly), four Orbital Shipyards for the Home Guard and three test fleets that show the
  fleet space rules (a mixed fleet with room left, a full one of 10 slots, a 7-ship Small swarm at the limit), ships
  of every rarity in the hangar, two more officers (one a Legend) leading fleets, a Virus SLCM on the Ash Lance, an armory with every weapon model in every hull size (v0.102.3, to swap in), two ships in the Graveyard, the
  Normal-hull pity one short of its guarantee, two construction sites, a raid on its way built like real raids
  (`AI.composeRaid`), and capacities topped up last so nothing rations. It never earns achievements and never touches
  the real save.
- **Playtest bot** (`js/botlab.js`): a scripted player that expands steadily, balances its economy, builds a fleet
  once raids are near, defends with its most rested fleet, attacks weak targets and fights on auto. It runs two ways:
  headless with `tools/playtest/playtest.py`, and in the game as the **Bot Lab** (tester mode only): pick
  difficulties, games and Cycles, run them in memory (the tester game is saved first and restored), and compare the
  results with earlier runs (the last 12 are kept in the browser, with their version). Results are a card per
  difficulty in plain words: a verdict (green: all games survived; amber: survived but under 40 % of raid defences
  won; red: games lost), colonies at Cycle 50/100/200/300 as an average with the range, first raid, raid defences
  won (with a bar), colonies lost, attacks, ships, xeno systems and trades at the end; an **Economy** table per
  material (net per Cycle at Cycle 50/100/200, share of all output, share of Cycles its stock was low, builds it
  blocked per game, stock at the end; the same numbers print in `playtest.py`); ▲▼ marks the change since the
  previous run of the same difficulty; *Each game* lists the games one by one; a **Combat** table (v0.101) splits the
  raid defences by how strong the raid was against the defending fleet (weaker / about even / stronger / no fleet at
  home, won of fought), with rounds per battle, hull sizes on both sides and the bot's ships per size at the end (the
  same line prints in `playtest.py`). The bot builds towards a mixed fleet of 3 Small, 2 Medium and 1 Large
  (`Bot.fleetMix`). Since v0.104 it also uses the late-game systems: it picks research between levels (cheapest
  first; once raids are near, the path to Advanced Ship Fabrication at half price), hires officers at trading posts
  when shards are spare and gives each a fleet, and fits special weapons from the armory; a **Late game** row shows
  the Fabrication level, officers (hired) and ships with a special weapon. Balance changes are checked with it
  before and after.
- **Smoke test** (`tools/smoke/smoke.py`, v0.104): opens the game headless on a desktop, a laptop and two phone sizes
  and clicks through every screen, a battle (fire, a confirmed move, Auto, Resolve, a raid defence), the Hangar
  (readable fleet cards, the ship panel, the scrap warning, a weapon swap), five Cycles, a save and reload and both
  labs, failing on any script error or broken layout. Run it before a push.
- **Combat Lab** (`js/combatlab.js`, tester mode only): fights many battles between generated fleets with the real
  battle engine, both sides on Auto, to measure and balance combat. Nothing in the game changes: no research bonuses
  on either side, no rewards, losses, sounds or reports. Tests: **Size triangle** (full fleets of 10 slots and 7 ships, then mixed
  fleets, then mirrors), **Round robin** (six typical full fleets each against every other, shown as a table of win
  rates with each fleet's average), **Custom** (build both fleets: hull sizes in lane order within the fleet limits,
  rarity, weapon kind, an officer for side A), **Rarity ladder** (mixed fleets one rarity apart), **Numbers** (fewer rarer
  ships against more common ones), **Weapon kinds** (energy against physical), **Officers** (each officer type on the
  same fleet against none) and **Raids vs fleets** (a fleet against a raid composed for its power, as the xenos do);
  50–500 battles per matchup. Results per matchup: side A's win rate (with a bar and ▲▼ against the previous run of the
  same test), draws, rounds, ships left on each side, A's hull left, fleet power, and for officers how often the
  ability was used; plus damage per shot, kills per 100 shots and survival by hull size, weapon kind, rarity and ship
  type. The last 12 runs are kept in the browser, with their version.
