// Voyager — static game data. All content lives here so it can be tweaked without touching logic.

const DATA = {};

// Stockpiled resources.
//   gathered: Metals, Rare Minerals, Organics (from planets; see DATA.planetClasses yields)
//   refined:  Electronics (Metals + Rare Minerals), Chemicals (Organics + Rare Minerals). Only spent on building.
//   Research points (made by Research Labs) and Crypto Shards (made by Finance Districts; for trade later).
// decimals: how many decimals the amount is shown with (Crypto Shards come in tiny amounts).
DATA.resources = {
  metal: { name: 'Metals', icon: '⬡', color: '#a8a8b0', kind: 'gathered', desc: 'Mined from rocky worlds. Hulls, walls, everything.' },
  rare: { name: 'Rare Minerals', icon: '◇', color: '#60c0a0', kind: 'gathered', desc: 'Heavy elements from hot worlds, dwarfs and dead stars.' },
  organics: { name: 'Organics', icon: '❦', color: '#9ab050', kind: 'gathered', desc: 'Biomass, hydrocarbons and frozen volatiles from living worlds, ice and gas giants.' },
  electronics: { name: 'Electronics', icon: '⍯', color: '#d08a50', kind: 'refined', desc: 'Circuits and components made from Metals and Rare Minerals. Advanced construction.' },
  chemicals: { name: 'Chemicals', icon: '⚗', color: '#d0c060', kind: 'refined', desc: 'Converted from Organics and Rare Minerals. Fuel, explosives, reagents.' },
  crypto: { name: 'Crypto Shards', icon: '♃', color: '#e080d0', kind: 'currency', decimals: 2, desc: 'An interstellar crypto currency, mined by Finance Districts. Scarce by design: it will be used for trade.' },
  research: { name: 'Research', icon: '✎', color: '#70c0c8', kind: 'points', desc: 'Made by Research Labs. Spent on technology.' },
};

// Capacities: not stockpiled. Buildings provide them and buildings/ships use them.
// Building past a cap is allowed: while usage is over any cap, all production is rationed (cap / used).
//   Power:          used by almost every building.
//   Infrastructure: life support, meals and bunks for colony workers and ship crews.
//   Compute:        needed by Research Labs, Defense Platforms and advanced warships.
DATA.capacities = {
  power: { name: 'Power', icon: '⏻', color: '#e0d070', base: 2, desc: 'Electricity from reactors and starlight. Every building draws it.' },
  infra: { name: 'Infrastructure', icon: '⇄', color: '#d8c070', base: 5, desc: 'Life support, meals and bunks for workers and ship crews.' },
  compute: { name: 'Compute', icon: '⋇', color: '#70c0c8', base: 0, desc: 'Cogitator capacity for labs, defense grids and advanced warships.' },
};
DATA.minEfficiency = 0.25;

// Habitability 1–5: 1 Extremely Hazardous (Venus, Jupiter) … 5 Natural Life Support (old Earth).
// surface / orbit multiply the cost of building on that layer. Settling uses the surface rate
// (the orbit rate for planets without a surface).
DATA.habitability = {
  1: { name: 'Extremely Hazardous', surface: 7.5, orbit: 2.5, color: '#c04030' },
  2: { name: 'Hazardous', surface: 5, orbit: 2, color: '#c07030' },
  3: { name: 'Barren', surface: 4, orbit: 1, color: '#c0a040' },
  4: { name: 'Habitable', surface: 2.5, orbit: 1, color: '#90b050' },
  5: { name: 'Natural Life Support', surface: 1, orbit: 1, color: '#50c070' },
};

// Stars use the Morgan–Keenan stellar classification (main sequence O B A F G K M).
// weight: how common (real galaxies are ~75% M dwarfs; flattened here for play).
// planets: [min, max] planets in the system. temps: bias on planet temperature rolls.
// solar: Power multiplier for every planet in the system (starlight for solar arrays).
// habMod: added to planet habitability (hard radiation around hot giants).
// radius: in solar radii (typical main-sequence values), used to draw the solar system map to scale.
DATA.starClasses = {
  O: { name: 'O-type Blue Giant', color: '#9bb0ff', size: 3, radius: 10, weight: 1, planets: [1, 3], temps: { hot: 3, temperate: 0.4, frozen: 0.5 }, solar: 2, habMod: -1, desc: 'Searing, short-lived and drowned in radiation. Hot worlds; little can live here.' },
  B: { name: 'B-type Blue-White Star', color: '#aabfff', size: 3, radius: 5, weight: 2, planets: [2, 4], temps: { hot: 2.5, temperate: 0.6, frozen: 0.6 }, solar: 1.5, habMod: -1, desc: 'Violent and luminous. Its planets are scoured by ultraviolet light.' },
  A: { name: 'A-type White Star', color: '#cad7ff', size: 2, radius: 1.8, weight: 3, planets: [2, 5], temps: { hot: 1.8, temperate: 1, frozen: 0.8 }, solar: 1.25, habMod: 0, desc: 'Bright and fast-burning. Strong starlight for power.' },
  F: { name: 'F-type Yellow-White Star', color: '#f8f7ff', size: 2, radius: 1.3, weight: 4, planets: [2, 5], temps: { hot: 1.3, temperate: 1.3, frozen: 0.9 }, solar: 1.1, habMod: 0, desc: 'A little hotter than the old Sun. Good odds for temperate worlds.' },
  G: { name: 'G-type Yellow Dwarf', color: '#fff4c8', size: 2, radius: 1.0, weight: 5, planets: [2, 5], temps: { hot: 1, temperate: 2, frozen: 1 }, solar: 1.0, habMod: 0, desc: 'Like the Sun the Covenant fled. The best chance of a living world.' },
  K: { name: 'K-type Orange Dwarf', color: '#ffd2a1', size: 1, radius: 0.75, weight: 6, planets: [2, 5], temps: { hot: 0.8, temperate: 1.3, frozen: 1.4 }, solar: 0.9, habMod: 0, desc: 'Calm and long-lived. Cooler worlds, steady light.' },
  // Not main sequence: a luminosity class 0 red hypergiant (like VY Canis Majoris). Never rolled randomly;
  // the galaxy places one near the start for show.
  H: { name: 'Red Hypergiant', color: '#ff5a32', size: 4, radius: 1400, weight: 0, planets: [1, 3], temps: { hot: 3, temperate: 0.2, frozen: 1 }, solar: 3, habMod: -2, desc: 'A dying star wider than the orbit of Jupiter, shedding its own skin into the dark. Its light is overwhelming; nothing living belongs here.' },
  // Stellar remnants: rare special systems. kind picks how they are drawn. mult: extra planet bonuses
  // (all remnants are rich in Rare Minerals).
  D: { kind: 'dwarf', name: 'White Dwarf', color: '#e8f0ff', size: 1, radius: 0.012, weight: 0.8, planets: [1, 3], temps: { hot: 0.3, temperate: 0.2, frozen: 3 }, solar: 0.4, habMod: -1, mult: { rare: 1.5 }, desc: 'The cooling corpse of a star, no bigger than a world. Its old planets are scorched cinders rich in heavy elements.' },
  N: { kind: 'pulsar', name: 'Pulsar', color: '#a0e0ff', size: 1, radius: 0.00002, weight: 0.5, planets: [1, 2], temps: { hot: 0.2, temperate: 0.1, frozen: 3 }, solar: 0.3, habMod: -2, mult: { rare: 1.5, compute: 2 }, desc: 'A spinning neutron star sweeping beams of hard radiation across its system, faster than a heartbeat. Its ticking is perfect; cogitators sync to it.' },
  X: { kind: 'blackhole', name: 'Black Hole', color: '#ff9a40', size: 1, radius: 0.00004, weight: 0.3, planets: [1, 2], temps: { hot: 0.2, temperate: 0.1, frozen: 3 }, solar: 0.2, habMod: -2, mult: { rare: 1.5, compute: 2.5 }, desc: 'A wound in space ringed by burning gas. Time runs slow near the edge. The Void Signals are loudest here.' },
  M: { name: 'M-type Red Dwarf', color: '#ff9a60', size: 1, radius: 0.35, weight: 8, planets: [1, 4], temps: { hot: 0.8, temperate: 0.5, frozen: 2.2 }, solar: 0.75, habMod: 0, desc: 'The most common star. Dim, flaring and cold. Most of its worlds are frozen.' },
};

// Planets are classified by three factors: composition, size and temperature.
//   size: giant (gas only), large, average, dwarf
//   composition: gas, ice/water, silicate (earth-like)
//   temperature: frozen, temperate (silicate and ice/water only), hot
// slots = how many different buildings fit on each layer (levels are unlimited).
// An Extremely Hazardous (habitability 1) planet has no buildable surface.
// radius: range in Earth radii, used to draw the solar system map to scale
// (giants: Neptune-sized to bloated hot Jupiters; large: super-Earths; dwarf: Mars-sized and smaller).
// yield: multiplies gathered resources. rareBonus: dwarfs' exposed cores add to the Rare Minerals rating.
DATA.planetSizes = {
  giant: { name: 'Giant', slots: { surface: 0, orbit: 5 }, sprite: 32, radius: [3.9, 12], yield: 1.5 },
  large: { name: 'Large', slots: { surface: 5, orbit: 4 }, sprite: 30, radius: [1.4, 2.2], yield: 1.5 },
  average: { name: 'Average', slots: { surface: 4, orbit: 3 }, sprite: 24, radius: [0.8, 1.25], yield: 1 },
  dwarf: { name: 'Dwarf', slots: { surface: 2, orbit: 2 }, sprite: 16, radius: [0.3, 0.6], habMod: -1, rareBonus: 1, yield: 0.6 },
};
DATA.solarRadiusInEarths = 109;

// Composition and temperature now only shape the capacities a planet is good for.
DATA.compositions = {
  gas: { name: 'Gas', sizes: ['giant'], temps: ['frozen', 'hot'], mult: {} },
  water: { name: 'Ice/Water', sizes: ['large', 'average', 'dwarf'], temps: ['frozen', 'temperate', 'hot'], mult: { infra: 1.3 } },
  silicate: { name: 'Silicate', sizes: ['large', 'average', 'dwarf'], temps: ['frozen', 'temperate', 'hot'], mult: {} },
};

DATA.temperatures = {
  frozen: { name: 'Frozen', mult: { compute: 1.5 } }, // free cooling for cogitators
  temperate: { name: 'Temperate', mult: { infra: 1.2 } },
  hot: { name: 'Hot', mult: { power: 1.3 } },   // geothermal and strong starlight
};

// Planet classes: one per composition + temperature. hab = habitability roll [min, max] before size.
// weight = how often it appears. yields = rating 0–3 for each gathered resource
// (a colony gathers rating × size yield per Cycle, each gathering building level adds 2 × that).
DATA.planetClasses = {
  gas_frozen: { name: 'Cold Gas Giant', hab: [1, 1], weight: 3, yields: { metal: 0, rare: 0, organics: 2 }, palette: ['#141a28', '#28384e', '#4a6478', '#90b0c0'] },
  gas_hot: { name: 'Hot Gas Giant', hab: [1, 1], weight: 2, yields: { metal: 0, rare: 1, organics: 1 }, palette: ['#2a1410', '#5a2a1a', '#a0502a', '#e0a060'] },
  water_frozen: { name: 'Ice World', hab: [2, 3], weight: 5, yields: { metal: 0, rare: 1, organics: 2 }, palette: ['#1a2430', '#3a5060', '#6a8a98', '#c8dce4'] },
  water_temperate: { name: 'Ocean World', hab: [3, 4], weight: 3, yields: { metal: 1, rare: 0, organics: 3 }, palette: ['#0a1420', '#14304a', '#2a5a78', '#70a0b8'] },
  water_hot: { name: 'Steam World', hab: [1, 2], weight: 2, yields: { metal: 0, rare: 2, organics: 1 }, palette: ['#1a1a20', '#3a3a48', '#70707e', '#b0b0b8'] },
  silicate_frozen: { name: 'Frozen Rock', hab: [2, 3], weight: 5, yields: { metal: 3, rare: 1, organics: 0 }, palette: ['#18181c', '#34343c', '#5e5e68', '#a0a0a8'] },
  silicate_temperate: { name: 'Terran World', hab: [4, 5], weight: 2, yields: { metal: 2, rare: 1, organics: 3 }, palette: ['#0e1a0e', '#24401e', '#4a6a2a', '#8a9a50'] },
  silicate_hot: { name: 'Scorched Rock', hab: [1, 2], weight: 4, yields: { metal: 2, rare: 3, organics: 0 }, palette: ['#200a06', '#5a1a0a', '#a0400a', '#f0a040'] },
};

DATA.layers = { surface: 'Surface', orbit: 'Orbit' };

// Buildings. layers: where they can be built (a building allowed in both layers is built separately in each).
// Cost is flat: the base cost × the colony's habitability multiplier (surface or orbit). cap: capacity per level,
// positive = uses, negative = provides. gathers: which gathered resource the building extracts.
DATA.buildings = {
  // gathering
  mine: { name: 'Planetary mining rig', layers: ['surface'], gathers: 'metal', desc: 'Mines Metals (+2.5 × planet rating × size per level)', cost: { metal: 30 }, cap: { power: 1, infra: 1 } },
  drill: { name: 'Core Drill', layers: ['surface'], gathers: 'rare', desc: 'Drills Rare Minerals (+2 × planet rating × size per level)', cost: { metal: 45 }, cap: { power: 1, infra: 1 } },
  harvester: { name: 'Bio-Harvester', layers: ['surface'], gathers: 'organics', desc: 'Harvests Organics (+1.5 × planet rating × size per level)', cost: { metal: 35 }, cap: { power: 1, infra: 1 } },
  // orbit gatherers (v0.96: the Atmosphere Skimmer, which gave both, became these two)
  miningfleet: { name: 'Mining Fleet', layers: ['orbit'], gathers: 'rare', desc: 'Prospector craft strip Rare Minerals from the moons and rings (+2 × planet rating × size per level)', cost: { metal: 50 }, cap: { power: 1, infra: 1 } },
  collector: { name: 'Atmospheric Collector', layers: ['orbit'], gathers: 'organics', desc: 'Scoops Organics from the atmosphere below (+1.5 × planet rating × size per level)', cost: { metal: 45 }, cap: { power: 1, infra: 1 } },
  // refining
  refinery: { name: 'Fabrication Center', layers: ['surface', 'orbit'], desc: 'Turns 2 Metals + 0.5 Rare into 2 Electronics', cost: { metal: 50, rare: 10 }, cap: { power: 2, infra: 1 }, refines: { out: 'electronics', in: { metal: 2, rare: 0.5 }, amount: 2 } },
  chemplant: { name: 'Chemical Plant', layers: ['surface', 'orbit'], desc: 'Turns 2 Organics + 0.5 Rare into 2 Chemicals', cost: { metal: 45, rare: 10 }, cap: { power: 2, infra: 1 }, refines: { out: 'chemicals', in: { organics: 2, rare: 0.5 }, amount: 2 } },
  // capacities
  fusion: { name: 'Power Plant', layers: ['surface', 'orbit'], desc: '+6 Power', cost: { metal: 60, rare: 15, chemicals: 10 }, cap: { power: -6 } },
  solar: { name: 'Solar Array', layers: ['orbit'], desc: '+4 Power × the star\'s light', cost: { metal: 40, electronics: 10 }, cap: { power: -4 }, solar: true },
  dome: { name: 'Habitat', layers: ['surface'], desc: '+5 Infrastructure (meals, air, bunks)', cost: { metal: 30, electronics: 10 }, cap: { infra: -5, power: 1 } },
  ring: { name: 'Habitat Ring', layers: ['orbit'], desc: '+6 Infrastructure', cost: { metal: 35, electronics: 15 }, cap: { infra: -6, power: 1 } },
  cogitator: { name: 'Datacenter', layers: ['surface', 'orbit'], desc: '+4 Compute', cost: { metal: 40, electronics: 15, rare: 10 }, cap: { compute: -4, power: 2 } },
  // research, ships, defense
  lab: { name: 'Research Lab', layers: ['surface', 'orbit'], desc: '+2 Research', cost: { metal: 40, electronics: 10, chemicals: 5 }, cap: { power: 1, infra: 1, compute: 2 } },
  shipyard: { name: 'Orbital Shipyard', layers: ['orbit'], desc: 'Builds ships. Holds 10 ships in its hangar, +2 for every level after 1', cost: { metal: 60, electronics: 10 }, cap: { power: 2, infra: 1 } },
  finance: { name: 'Finance District', layers: ['surface'], desc: '+0.05 Crypto Shards', crypto: 0.05, cost: { metal: 80, electronics: 30, rare: 15 }, cap: { power: 2, infra: 2, compute: 1 } },
  bastion: { name: 'Bastion', layers: ['surface'], desc: 'Planetary Defenses: +30 hull and a stronger Bastion Battery (▲ physical) per level', cost: { metal: 50, chemicals: 10 }, cap: { power: 1 } },
  platform: { name: 'Defense Platform', layers: ['orbit'], desc: 'Planetary Defenses: +18 shields and a stronger Orbital Lance (◆ energy) per level', cost: { metal: 60, electronics: 10, chemicals: 10 }, cap: { power: 2, compute: 1 } },
};

// Settling another planet in a system you already hold (no expedition needed). Grows with planets owned.
// Gathering (v0.93): a colony yields rating × size × (base + perLevel × levels of its gathering buildings) per Cycle.
// Metals are needed for almost everything, so they gather fastest (it was 1 + 2 × levels for all three).
DATA.gather = { metal: { base: 1.5, perLevel: 2.5 }, rare: { base: 1, perLevel: 2 }, organics: { base: 1, perLevel: 1.5 } };
DATA.settleCost = { metal: 60, electronics: 20, chemicals: 10 };
// Colony prices (v0.89.1): settling a planet and a colony expedition both cost their base × the planet's
// habitability factor (DATA.colonize.hab) × a distance factor: +perHop for every hyperlane hop from the capital's
// system, at most max. How many planets you already hold doesn't matter.
DATA.colonyDistance = { perHop: 0.1, max: 2 };

// ---------------------------------------------------------------------------------------------
// Ships are cards: every build rolls a type (within the size you chose), a rarity, stats and weapons.
// Sizes beat each other like rock-paper-scissors: Small beats Large, Large beats Medium, Medium beats Small.
DATA.sizes = {
  S: { name: 'Small',   beats: 'L', req: null, cost: { metal: 30, electronics: 6 }, weaponDmg: 12, slots: 1, accuracy: 1.2 },
  M: { name: 'Medium',  beats: 'S', req: null, cost: { metal: 70, electronics: 20, chemicals: 10 }, weaponDmg: 12, slots: 2, accuracy: 1 },
  L: { name: 'Large',   beats: 'M', req: null, cost: { metal: 160, rare: 40, electronics: 50, chemicals: 30 }, weaponDmg: 14, slots: 3, accuracy: 1 },
};
DATA.sizeAdvantage = 1.5;    // damage multiplier against the size you beat
DATA.sizeDisadvantage = 0.7; // ... and against the size that beats you
// Battles are fought in lanes: each ship shoots the ship opposite, else the nearest one by this order of
// lane offsets (right, left, two right, two left, …). Shots at a ship that isn't opposite hit less often.
DATA.targetOrder = [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8, -8, 9, -9, 10, -10];
DATA.offLaneHit = 0.5;       // hit chance multiplier when the target is not in the opposite lane
// Big guns can't track small ships: hit chance multiplier when a Large ship fires at a Small one.
DATA.largeVsSmallHit = 0.6;

// There are no fixed stats: every ship rolls each stat from a normal distribution. The numbers below are the
// averages (means) of a Normal-rarity ship; DATA.statSpread sets how far a roll usually lands from it.
// shield and hull are life points (shield first); speed sets turn order; maneuver is the chance to evade (%);
// slots = weapon slots (1–3, fixed per type); upkeep = base Metals per Cycle (plus a quarter of that in Chemicals, DATA.upkeep.chemShare), before
// DATA.upkeep (scale, rarity, roll quality, randomness).
DATA.shipTypes = {
  scout: { name: 'Scout', size: 'S', shield: 10, hull: 13, speed: 9, maneuver: 30, slots: 1, upkeep: 0.2, desc: 'Fast and fragile: acts first, dodges often.' },
  fighter: { name: 'Fighter', size: 'S', shield: 13, hull: 18, speed: 8, maneuver: 25, slots: 1, upkeep: 0.3, desc: 'Cheap, quick, hard to hit.' },
  heavy: { name: 'Heavy Fighter', size: 'S', shield: 18, hull: 25, speed: 6, maneuver: 18, slots: 2, upkeep: 0.5, desc: 'A fighter with a second gun and more armour.' },
  corvette: { name: 'Corvette', size: 'M', shield: 25, hull: 30, speed: 6, maneuver: 12, slots: 2, upkeep: 0.8, desc: 'Fast for a line ship.' },
  frigate: { name: 'Frigate', size: 'M', shield: 35, hull: 40, speed: 5, maneuver: 8, slots: 2, upkeep: 1.0, desc: 'Solid all-round warship.' },
  gunboat: { name: 'Gunboat', size: 'M', shield: 25, hull: 45, speed: 4, maneuver: 6, slots: 3, upkeep: 1.2, desc: 'Slow, but carries three guns.' },
  destroyer: { name: 'Destroyer', size: 'L', shield: 60, hull: 70, speed: 4, maneuver: 4, slots: 3, upkeep: 2.0, desc: 'The quickest of the capital ships.' },
  battleship: { name: 'Battleship', size: 'L', shield: 80, hull: 110, speed: 2, maneuver: 2, slots: 3, upkeep: 2.6, desc: 'A cathedral of war. Slow to turn, slower to die.' },
  carrier: { name: 'Carrier', size: 'L', shield: 70, hull: 90, speed: 3, maneuver: 3, slots: 2, upkeep: 2.2, desc: 'A mothership; its hangars are still dark.' },
  // monsters: never built, only met
  lurker: { name: 'Lurker', size: 'S', shield: 0, hull: 26, speed: 7, maneuver: 22, slots: 1, upkeep: 0, monster: true, desc: 'Something from the dark.' },
  maw: { name: 'Maw', size: 'M', shield: 0, hull: 70, speed: 4, maneuver: 8, slots: 2, upkeep: 0, monster: true, desc: 'All teeth, no eyes.' },
  leviathan: { name: 'Leviathan', size: 'L', shield: 20, hull: 160, speed: 2, maneuver: 1, slots: 3, upkeep: 0, monster: true, desc: 'It has been asleep between the stars for a very long time.' },
  // a colony's Bastions and Defense Platforms fight as one card
  defense: { name: 'Planetary Defenses', size: 'M', shield: 20, hull: 30, speed: 3, maneuver: 0, slots: 2, upkeep: 0, structure: true, desc: 'Bastions and Defense Platforms of the system.' },
};

// Spread of the normal distribution: standard deviation as a share of the mean (15 % = about two in three ships
// land within ±15 % of the average, almost all within ±45 %).
DATA.statSpread = { shield: 0.15, hull: 0.15, speed: 0.15, maneuver: 0.2, dmg: 0.15 };

// Rarity of a ship (and of a forged weapon). mult shifts the mean of every stat roll and of weapon damage.
// Ship upkeep (Metals per Cycle, plus chemShare × that in Chemicals): the type's upkeep × scale, × the rarity's
// stat multiplier ^ rarityExp, × the ship's quality (its roll, 1 = average) ^ qualityExp, × a personal random
// factor (normal, sd `spread`, kept within ±30 %). Better ships cost much more to keep flying.
DATA.upkeep = { scale: 3, rarityExp: 1.5, qualityExp: 2, spread: 0.12, chemShare: 0.25 }; // chemShare: Chemicals per Metal of upkeep (v0.65; was 0.5)
DATA.shipRarities = {
  normal:    { name: 'Normal',    rate: 0.769,  mult: 1.0,  color: '#a3a3a3' },
  strong:    { name: 'Strong',    rate: 0.20,   mult: 1.2,  color: '#4059ac' },
  epic:      { name: 'Epic',      rate: 0.02,   mult: 1.45, color: '#a060d0',   extraSlot: true },
  legendary: { name: 'Legendary', rate: 0.01,   mult: 1.75, color: '#db8432',   extraSlot: true },
  omega:     { name: 'Omega',     rate: 0.001,  mult: 2.2,  color: '#440b11',   extraSlot: true },
};

// Weapons: physical hits hull hard and bounces off shields; energy strips shields but barely scratches hull.
DATA.damageTypes = {
  physical: { name: 'Physical', icon: '▲', shield: 0.8, hull: 1, color: '#d09050' },
  energy: { name: 'Energy', icon: '◆', shield: 1, hull: 0.8, color: '#60b0e0' },
  // v0.102: special weapons do no damage of their own; each has an effect (DATA.weaponModels[].effect, Battle.special)
  special: { name: 'Special', icon: '✦', shield: 0, hull: 0, color: '#c070e0' },
};
// dmg multiplies the size's base weapon damage; cd = turns to recharge after firing; acc = hit chance before evasion.
// Weapon models. from = the lowest rarity that can roll it (v0.82.1): a ship, forged weapon or wreck of a lower rarity
// never gets it. Within what a rarity allows, weight sets how common a model is.
DATA.weaponModels = {

  autocannon: { name: 'Autocannon',        kind: 'physical', dmg: 1.0, cd: 0, acc: 95,   weight: 4,   from: 'normal' },
  massdriver: { name: 'Heavy Autocannon',  kind: 'physical', dmg: 1.6, cd: 1, acc: 85,   weight: 3,   from: 'normal' },
  railgun:    { name: 'Torpedo',           kind: 'physical', dmg: 2.4, cd: 2, acc: 80,   weight: 2,   from: 'strong' },
  torpedo:    { name: 'Missle Rack',       kind: 'physical', dmg: 3.4, cd: 3, acc: 70,   weight: 1,   from: 'epic' },
  mac:        { name: 'MAC Battery',       kind: 'physical', dmg: 5.0, cd: 8, acc: 95,   weight: 0.5, from: 'legendary' },

  pulse:      { name: 'Pulse Laser',       kind: 'energy',   dmg: 1.0, cd: 0, acc: 100,  weight: 4,   from: 'normal' },
  ion:        { name: 'Heavy Pulse Laser', kind: 'energy',   dmg: 1.6, cd: 1, acc: 90,   weight: 3,   from: 'normal' },
  plasma:     { name: 'Plasma Cannon',     kind: 'energy',   dmg: 2.4, cd: 2, acc: 80,   weight: 2,   from: 'strong' },
  particle:   { name: 'Phase Gun',         kind: 'energy',   dmg: 3.4, cd: 3, acc: 75,   weight: 1,   from: 'epic' },
  glass:      { name: 'Glassing Lance',    kind: 'energy',   dmg: 5.0, cd: 8, acc: 95,   weight: 0.5, from: 'legendary' },

  // Special weapons (v0.102): no damage; an effect instead (Battle.special). They never miss (v0.105). uses = shots per battle (none: unlimited,
  // with cd as usual). value = what one counts for in fleet power, × the size's base weapon damage (Ships.power).
  // A ship carries at most one, never in its first slot (Ships.make).
  overdrive: { name: 'Slipspace Overdrive', kind: 'special', effect: 'overdrive', dmg: 0, cd: 0, acc: 100, uses: 1, weight: 0.12, from: 'epic', value: 2,
    desc: 'Overloads the slipspace generator: this ship and the ship it targets are both destroyed. Never misses.' },
  emp:       { name: 'EMP Shock',           kind: 'special', effect: 'emp',       dmg: 0, cd: 0, acc: 100, uses: 1, weight: 0.3,  from: 'strong', value: 1.5,
    desc: 'Every ship in the battle, on both sides, loses all its shields. Never misses.' },
  virus:     { name: 'Virus SLCM',          kind: 'special', effect: 'virus',     dmg: 0, cd: 2, acc: 100, weight: 0.35, from: 'strong', value: 1.5,
    desc: 'A guided cyber missile: it seeks the most dangerous enemy not yet hacked (any lane), which is Hacked: it skips its next 2 turns and takes +25 % damage meanwhile. Never misses.' },
  interceptor: { name: 'Interceptor Missile', kind: 'special', effect: 'interceptor', dmg: 0, cd: 2, acc: 100, weight: 0.3, from: 'strong', value: 1.5,
    desc: 'Covers one of your ships (you pick it): the next hit on it is shot down and does no damage. Never misses.' },

  // monster and structure weapons
  claws: { name: 'Rending Claws', kind: 'physical', dmg: 1.3, cd: 0, acc: 90, weight: 0 },
  spit: { name: 'Acid Spit', kind: 'energy', dmg: 1.8, cd: 1, acc: 85, weight: 0 },
  battery: { name: 'Bastion Battery', kind: 'physical', dmg: 1.4, cd: 0, acc: 90, weight: 0 },
  lance: { name: 'Orbital Lance', kind: 'energy', dmg: 1.4, cd: 0, acc: 95, weight: 0 },
};

// Exploring and settling cost a flat fee instead of a ship. Both take one Cycle per hyperlane hop to arrive.
DATA.survey = { name: 'Survey probe', cost: { metal: 20, electronics: 5 }, desc: 'Charts an uncharted system next to known space.' };
// A colony expedition's fee depends on the target (v0.82.2): base cost (a Barren world) × hab[the planet's habitability].
DATA.colonize = { name: 'Colony expedition', cost: { metal: 60, electronics: 25, chemicals: 15 }, hab: { 5: 0.8, 4: 0.9, 3: 1, 2: 1.25, 1: 1.5 }, desc: 'Founds a colony on a planet you choose in a charted, unclaimed, unguarded system.' };
DATA.forge = { cost: { rare: 25, electronics: 15 }, desc: 'Forge a random weapon of the chosen size. Its rarity is rolled like a ship\'s.' };
// Raids on the Covenant (js/ai.js). No raids until the player has founded graceColonies colonies besides the
// capital; after that each living empire rolls chance × its aggression every Cycle, at most one raid underway
// per empire, and waits cooldown Cycles after launching one.
DATA.raids = { graceColonies: 3, chance: 0.025, cooldown: 12, strength: 0.9 };

// Raid strength follows the player (AI.updateThreat). The threat level tracks the power of your 5 strongest ships
// (the best fleet you could field): it catches up when you grow (rise per Cycle, as a share of the gap) and eases
// back slowly when you lose ships (fall). On top of that it creeps up a little every Cycle once raids are possible,
// so a player who stops growing faces only slowly stronger raids. Each raid is built to threat × the difficulty's
// raids.strength (±spread), never below floor.
// Omega hulls in raids (v0.111): never fitted to a raid's power, only rolled: a raid brings one Omega ship with a
// chance of perCycle for every Cycle past `from`, up to `max` (Cycle 160: 1 %, from Cycle 210: 1.5 %). Escorts (the
// smaller ships of a raid of three or more) are at most escortMax.
DATA.raidOmega = { from: 60, perCycle: 0.0001, max: 0.015, escortMax: 'epic' };
DATA.raidScale = { rise: 0.15, fall: 0.02, creep: 0.002, floor: 55, spread: 0.15, starterGrace: 25, mixed: 0.96, largeFrom: 400 }; // largeFrom (v0.104): a raid of at least this power always brings a Large ship // starterGrace: Cycles the starting fleet is left out of your strength

// Difficulty, chosen when a new game starts (G.difficulty; old saves count as 'learning'). It can't be changed later.
//   costMult   every resource price (buildings, settling, probes, hulls, forge) is multiplied by this; refunds
//              (demolish, scrap) scale with it, since they return part of what was paid
//   exempt     prices the multiplier leaves alone (colony expeditions: expanding early has to stay possible)
//   raids      replaces DATA.raids. graceColonies: no raids until that many colonies besides the capital;
//              fromCycle: no raids before that Cycle; strength: raid power as a share of the threat level (DATA.raidScale)
//   ai         income: multiplies the xeno empires' ore income; bias: added to their ship rolls (better rarities);
//              startOre: their ore at the start
//   achievements  later achievements can only be unlocked on difficulties that allow them
//   locked     shown but can't be picked yet
DATA.difficulty = {
  commander: {
    name: 'Commander', tag: 'The way the game is meant to be played',
    desc: 'They will find you, strive to survive! Make sure you keep your economy and fleet growing to win the war.',
    points: ['Achievements enabled', 'No grace period', 'Challenging raids', 'Ships are destroyed forever', 'Standard prices',],
    costMult: 1.25, exempt: ['colonize'], raids: { graceColonies: 0, fromCycle: 25, chance: 0.06, cooldown: 8, strength: 1.10 }, ai: { income: 1.4, bias: 1, startOre: 100 }, achievements: true
  },
  // Adaptive (v0.80): grace like Learning, then raids, the xenos' growth and maintenance move from Learning toward
  // Commander as your empire grows (State.adaptLevel: founded colonies / adapt.colonies). Prices stay standard.
  adaptive: {
    name: 'Adaptive', tag: 'Grows with you',
    desc: 'Starts gently and hardens toward Commander as your empire grows. Don\'t relax too much, you will regret it.',
    points: ['Achievements disabled', 'Grace period before raids', 'Raids harden as you grow', 'Ships are destroyed forever', 'Standard prices', ],
    costMult: 1, raids: DATA.raids, ai: { income: 1, bias: 0, startOre: 40 }, achievements: false, adapt: { colonies: 15 }
  },
  learning: {
    name: 'Learning', tag: 'A relaxed start',
    desc: 'Learn the game. The xenos leave you alone until you have founded {grace} colonies besides your capital, and raids stay rare.',
    points: ['Achievements disabled', 'Grace period before raids', 'Rare, small raids', 'Destroyed Strong+ ships can be revived', 'Cheaper prices', ],
    costMult: 1, raids: DATA.raids, ai: { income: 1, bias: 0, startOre: 40 }, achievements: false, graveyard: true
  },
};
// Pity (v0.87). Rarity: every Normal ship from the shipyard in a row adds perNormal to the bias toward better
// rarities (Ships.rollRarity; +0.25 = Strong-or-better odds ×1.25), and after `hard` Normals in a row the next hull
// is at least Strong; any better ship resets the streak. Relief: the first time every ship you have is destroyed,
// a relief fleet of `relief` hulls arrives (once per game), `reliefStrong` of them Strong.
DATA.pity = { perNormal: 0.25, hard: 10, relief: ['S', 'S', 'M', 'M', 'L'], reliefStrong: 1 };
// Graveyard (Learning only, v0.86): destroyed ships of minRarity or rarer can be revived for what they first cost.
// The newest `max` are kept.
DATA.graveyard = { minRarity: 'strong', max: 20 };
// Crypto Shards for a won battle (v0.80): base + perKill for every enemy ship destroyed (a Finance District mines 0.05 per Cycle).
DATA.battleShards = { base: 0.02, perKill: 0.01 };
DATA.battleSalvage = 0.5; // a win salvages this share of the hull cost (DATA.sizes, at this game's prices) of every enemy ship destroyed
// v0.109: how long the battle pauses after an action (ms) before the next computer-controlled ship (an enemy, or
// yours on Auto) acts, so you can follow every shot and move. Firing ships lunge and show their weapon; ships that
// change lanes slide into place.
DATA.battlePace = { fire: 1700, special: 2300, swap: 2000, restore: 1400, officer: 1600, hold: 1000 };
DATA.battleStartMs = 2000;                 // a battle waits this long before the first ship acts (the warning and music go first)
DATA.battleFxMs = 2000;                    // how long MISS / RESTORED float over a card
// Battle effects (v0.102): buffs and debuffs on a ship (Battle.addEffect). An effect lasts a number of the ship's own
// turns, until the end of the round, or the whole battle (v0.104). Each shows as a banner on the card. Optional
// modifiers: skip (the ship loses its turns while it lasts), dmgOut / dmgIn (× damage it deals / takes), hit (× its hit
// chance), evade / speed (added to its evasion, 0–75, and speed), block (the next hit does no damage; then it is used up). Officer abilities with a lasting effect use them too.
DATA.battleEffects = {
  hacked:  { name: 'Hacked',      icon: '☣', kind: 'debuff', skip: true, dmgIn: 1.25, desc: 'A virus has its systems: it skips its turns and takes +25 % damage while hacked.' },
  blinded: { name: 'Blinded',     icon: '☁', kind: 'debuff', hit: 0.5,               desc: 'Smoke and Mirrors: its shots hit half as often.' },
  strike:  { name: 'Coordinated', icon: '⚔', kind: 'buff',   dmgOut: 1.4,            desc: 'Coordinated Strike: +40 % damage.' },
  braced:  { name: 'Braced',      icon: '⛨', kind: 'buff',   dmgIn: 0.5,             desc: 'Brace for Impact: takes half damage.' },
  marked:  { name: 'Marked',      icon: '◎', kind: 'debuff', dmgIn: 1.35,            desc: 'Mark the Prey: takes +35 % damage.' },
  evasive: { name: 'Evasive',     icon: '↯', kind: 'buff',   evade: 12,              desc: 'Evasive Pattern: +12 evasion.' },
  fervor:  { name: 'Fervor',      icon: '✝', kind: 'buff',   dmgOut: 1.15,           desc: 'Sermon of Fire: +15 % damage, and no fatigue from maintenance.' },
  intercept: { name: 'Intercept', icon: '⛊', kind: 'buff', block: 1,          desc: 'Interceptor Missile: the next hit on this ship is shot down and does no damage.' },
  snared:  { name: 'Snared',      icon: '⌖', kind: 'debuff', evade: -100, speed: -3, desc: 'Gravity Snare: no evasion, −3 speed.' },
};
DATA.restore = { shield: 0.25, hull: 0.1, cd: 3 }; // battle action Restore: part of max shields / hull regained; then cd of the ship's own turns before it can Restore again (v0.80.1)
// Hangar: ships in no fleet wait at an Orbital Shipyard. Each shipyard holds `base` ships at level 1, plus
// `perLevel` for every level above 1; all shipyards add up.
DATA.hangar = { base: 10, perLevel: 2 };
// Fleet space (v0.98): a fleet (and each side in battle) has `fleetSlots` of space; a ship takes its size's `slots`
// (DATA.sizes: Small 1, Medium 2, Large 3 since v0.100), and holds at most `fleetMax` ships: so five Medium, three Large
// and a Small, seven Small, or a mix such as two Large and four Small.
DATA.fleetSlots = 10;
// accuracy (v0.99): hit chance multiplier for a size's guns (Small ×1.2: nimble ships fire from close in, which also
// softens their across-lane penalty, ×0.6 instead of ×0.5).
DATA.fleetMax = 7;           // most ships in one fleet (and lanes per side in battle; v0.100, was 10)
// In maintenance (v0.74, per ship since v0.75.1): after a battle, each surviving ship is in maintenance for base + 1 Cycle per `per` of its own hull lost
// in that battle, up to max, adjusted by difficulty but never outside base..max (v0.74.3: 4–7, was 1–4). It can still fight, but fatigued: damage × dmg,
// shields start at × shields.
DATA.maintenance = { base: 4, per: 0.25, max: 7, dmg: 0.75, shields: 0.5, diff: { learning: -1, commander: 1 } };
DATA.repairPerCycle = 0.2;   // fraction of max hull repaired per Cycle for fleets at home
// System projects (v0.62): megastructures built for a whole star system, not on a planet. Each system you hold has
// DATA.systemSlots project slots; a project is built once per system and stays dormant while xenos hold it.
//   cost      paid once (× difficulty price), cycles: construction time (draws DATA.construction.cap meanwhile)
//   power     Power capacity it provides, × the star's starlight (DATA.starClasses solar)
DATA.systemSlots = 1;
DATA.systemProjects = {
  dyson: {
    name: 'Dyson Sphere', cycles: 12, power: 80,
    cost: { metal: 2500, rare: 600, electronics: 900, chemicals: 400, crypto: 2 },
    desc: 'A shell of collectors around the star, drinking its light. Enormous Power for the whole empire, scaled by the star\'s starlight; a dim remnant gives little, a blue giant or the hypergiant a flood.'
  },
};
// Officers (v0.66): a card that leads a fleet. One officer per fleet (fleet.officer), owned officers in G.officers.
// In battle the officer's passives apply to the fleet's ships (not to Planetary Defenses), and its ability can be
// used once per battle on your turn, without using the ship's turn (Battle.useOfficer).
//   passives  stat: hull / shield / evade / acc / speed (all ships), dmgS / dmgM / dmgL / speedS (by size),
//             energy / physical (by weapon kind)
//   ability   key: one of Officers.types (holdline, smoke, ruin, broadside, repairs, strike, evasive, jam, mark,
//             brace, fervor, boarding, snare; see Battle.abilities)
//   face      the portrait, drawn by js/faces.js from parts and colours (try them in tools/faces/index.html)
DATA.officerPresets = {
  kroll: {
    name: 'Vashti Kroll', rank: 'Admiral', title: 'The Iron Matron',
    flavor: 'Forty years at the helm and not one ship surrendered. She does not raise her voice; she does not need to.',
    passives: [{ stat: 'hull', value: 0.1, text: '+10 % hull for every ship' }, { stat: 'dmgL', value: 0.12, text: '+12 % damage for Large ships' }],
    ability: { key: 'holdline', name: 'Hold the Line', text: 'Every ship of yours regains 30 % of its max shields.' },
    face: {
      head: 'oval', eyes: 'normal', brows: 'stern', nose: 'straight', mouth: 'grim', hair: 'bun', beard: 'none', headgear: 'none', outfit: 'admiral', marks: ['scar', 'wrinkles', 'earring'], bg: 'banner',
      colors: { skin: '#d0a080', hair: '#b8b0a4', iris: '#6a9ac8', cloth: '#2e3c4e', cloth2: '#c8c0b0', trim: '#d0a040', bg: '#5a1a1c', glow: '#f0d070' }
    },
  },
  sable: {
    name: 'Oren Sable', rank: 'Commander', title: 'Ghost of Tharsis',
    flavor: 'Officially he died at Tharsis. Unofficially, nobody who saw him there lived to file the report.',
    passives: [{ stat: 'evade', value: 6, text: '+6 evasion for every ship' }, { stat: 'speedS', value: 2, text: '+2 speed for Small ships' }],
    ability: { key: 'smoke', name: 'Smoke and Mirrors', text: 'Until the end of the round, enemy shots have half their hit chance.' },
    face: {
      head: 'long', eyes: 'normal', brows: 'flat', nose: 'hooked', mouth: 'smirk', hair: 'crop', beard: 'stubble', headgear: 'hood', outfit: 'coat', marks: ['visor'], bg: 'stars',
      colors: { skin: '#b08870', hair: '#2a2420', iris: '#50e0f0', cloth: '#26262e', cloth2: '#6a6a74', trim: '#8a8a94', metal: '#3a3a44', bg: '#0c1018', glow: '#50e0f0' }
    },
  },
  iszra: {
    name: 'Iszra', rank: 'Fleet Augur', title: 'The Blind Seer',
    flavor: 'She gave her eyes to the warp-choirs and got something better back. She sees where the shot will be, not where the ship is.',
    passives: [{ stat: 'acc', value: 0.05, text: '+5 % hit chance' }, { stat: 'energy', value: 0.12, text: '+12 % damage with energy weapons' }],
    ability: { key: 'ruin', name: 'Prophecy of Ruin', text: 'The ship your active ship targets loses all its shields.' },
    face: {
      head: 'gaunt', eyes: 'closed', brows: 'none', nose: 'straight', mouth: 'neutral', hair: 'bald', beard: 'none', headgear: 'circlet', outfit: 'robe', marks: ['bandage', 'thirdeye', 'tattoo'], bg: 'halo',
      colors: { skin: '#c09478', iris: '#f0a0ff', cloth: '#4a2458', cloth2: '#d8d0b8', trim: '#d0a040', bg: '#24122c', glow: '#e890ff' }
    },
  },
};
// The officers of the current game: rolled per game (js/officers.js → G.officerDefs); saves from before v0.73 and
// tools without a game (the Face Workshop) use the three hand-made presets above.
Object.defineProperty(DATA, 'officers', { get: () => (typeof G !== 'undefined' && G && G.officerDefs) || DATA.officerPresets });

// Fixed deposits (v0.65): a planet with p.deposit = key gets +bonus to that resource's rating. Every new game puts one
// Rare deposit on a Scorched Rock in a system next to home (Galaxy.placeStarts), so Electronics never starve for lack
// of Rare Minerals. Its crust is stable enough (habitability 3) for Core Drills on the surface.
DATA.deposits = { rare: { name: 'Rare deposit', bonus: 2 } };
DATA.construction = { cycles: 3, cap: { power: 3, infra: 3 } }; // every build or upgrade: Cycles to finish, capacity drawn meanwhile
// Godot port only (the browser game ignores it): Cycles advance on their own, each made of `subCycles` sub-cycles of
// `subSeconds` real seconds; the game can be paused. Construction finishes on the sub-cycle it began, whole Cycles
// later; production, missions, research and the xenos still move once per full Cycle.
DATA.clock = { subCycles: 4, subSeconds: 4 };
DATA.demolishRefund = 0.25;  // part of everything invested in a building (all levels) returned when it is demolished
// Blueprints (v0.112, Ships.bp): a ship of yours that is destroyed or scrapped leaves a blueprint of its rarity with
// ownChance; every enemy ship destroyed in a battle (not monsters, not Planetary Defenses) with enemyChance, paid out
// when the battle ends. `build` blueprints of a rarity build a ship of exactly that rarity in the Shipyard (paying
// the hull's cost too while payHull is on). Blueprints trade up at value[to] / value[from] (5 Normal = 1 Strong,
// 50 Normal = 1 Epic, 100 = 1 Legendary, 1000 = 1 Omega; 10 Legendary = 1 Omega, 10 Strong = 1 Epic, ...).
DATA.blueprints = { ownChance: 0.75, enemyChance: 0.10, build: 2, payHull: true, value: { normal: 1, strong: 5, epic: 50, legendary: 100, omega: 1000 } };
DATA.scrapRefund = 0.3;      // part of the build cost returned when a ship is scrapped

// Ship colours. Ship sprites are grey templates (js/shipsprites.js) painted with these on the fly.
// Each entry is one base colour per material; the shades are derived from it (js/sprites.js). An entry can also be
// a full list of shades, dark to light (hull 7, metal 6, accent 5, glass 6, glow 2, halo 2, void 1, outline 1).
//   hull: main plating · metal: guns, engines, keel · accent: trim and stripes · glass: canopies and windows
//   glow: engine exhausts · halo: the glow around them
DATA.shipPalettes = {
  player: { hull: '#d2c6aa', metal: '#5e5850', accent: '#c0592e', glass: '#5aa0b0', glow: '#ffb050', halo: '#ff7a30' },
  chorus: { hull: '#a8b89c', metal: '#3e4a36', accent: '#6ca832', glass: '#c0a830', glow: '#a0ff60', halo: '#90e050' },
  remnant: { hull: '#a0a0a4', metal: '#3a3a42', accent: '#d05030', glass: '#d03020', glow: '#ff6030', halo: '#ff5020' },
  monster: { hull: '#b84850', metal: '#b4a688', accent: '#7a4070', glass: '#f0e040', glow: '#f0e040', halo: '#d0c030' },
  pirate: { hull: '#5a5048', metal: '#2e2a28', accent: '#b03a30', glass: '#d0b040', glow: '#ff8040', halo: '#e04020' },
};

// Grim names for new ships.
DATA.shipNames = ['Penitent', 'Ashborn', 'Last Rite', 'Mercy\'s End', 'Grave Hymn', 'Hollow Vow', 'Cinder Saint', 'Bitter Psalm', 'Iron Requiem', 'Pale Lantern',
  'Ossuary', 'Widowmaker', 'Remembrance', 'Silent Choir', 'Black Candle', 'Martyr', 'Dirge', 'Shroudwalker', 'Vigil', 'Absolution', 'Emberfall', 'Thornvow',
  'Lament', 'Sorrowblade', 'Grim Tithe', 'Final Oath', 'Cold Sermon', 'Kneeler', 'Starveling', 'Heretic\'s Debt', 'Reliquary', 'Gravewake', 'Nightwarden', 'Salt and Ash',
  'Fish', 'Sierra', 'Voidwalker'
];

// Research, paid in Research points. repeat:true techs can be researched forever with growing cost (incremental layer).
// Research (v0.61): small bonuses, each researchable up to max times (10). Level n costs cost × growth^(n−1).
// mods are added once per level (see State.mods): +0.05 metal = +5 % Metals per level.
//   group  where it is listed: 'economy' or 'military'
//   max    levels (default DATA.techMax; Infinity = researched forever, each level costing more); req = { tech: level } needed first
DATA.techMax = 10;
// The Economy AI's Compute draw once researched: base + 1 per `perColonies` colonies (planets) you hold.
DATA.econAI = { base: 5, perColonies: 3 };
// The Combat AI's Compute draw once researched: per fleet with ships (v0.95).
DATA.combatAI = { perFleet: 2 };
// Fleets you can command: one per Orbital Shipyard (at least one) (v0.95).
DATA.fleetsPerYard = 1;
DATA.techs = {
  // an unlock (v0.94): one level; Auto building needs it, and while it runs it draws Compute (DATA.econAI)
  combatai:    { group: 'systems',  name: 'Combat AI',                  cost: 60, growth: 1,    max: 1, mods: {},                   desc: 'Unlocks Auto and Resolve instantly in battle. Runs on 2 Compute for every fleet' },
  econai:      { group: 'systems',  name: 'Economy AI',                 cost: 60, growth: 1,    max: 1, mods: {},                   desc: 'Unlocks Auto building. Runs on 5 Compute, +1 for every 3 colonies you hold' },
  scanning:    { group: 'economy',  name: 'Advanced Mineral Scanning',  cost: 20, growth: 1.35, mods: { metal: 0.05       }, desc: '+5 % Metals' },
  lattice:     { group: 'economy',  name: 'Deep Lattice Drilling',      cost: 30, growth: 1.35, mods: { rare: 0.05        }, desc: '+5 % Rare Minerals' },
  biovats:     { group: 'economy',  name: 'Bio-Vat Cultures',           cost: 20, growth: 1.35, mods: { organics: 0.05    }, desc: '+5 % Organics' },
  microfab:    { group: 'economy',  name: 'Microfabrication',           cost: 30, growth: 1.35, mods: { electronics: 0.05 }, desc: '+5 % Electronics' },
  catalysis:   { group: 'economy',  name: 'Reagent Catalysis',          cost: 30, growth: 1.35, mods: { chemicals: 0.05   }, desc: '+5 % Chemicals' },
  reactor:     { group: 'economy',  name: 'Reactor Litanies',           cost: 35, growth: 1.35, mods: { power: 0.04       }, desc: '+4 % Power' },
  rationing:   { group: 'economy',  name: 'Ration Protocols',           cost: 35, growth: 1.35, mods: { infra: 0.04       }, desc: '+4 % Infrastructure' },
  coldlogic:   { group: 'economy',  name: 'Cold Logic Engines',         cost: 35, growth: 1.35, mods: { compute: 0.04     }, desc: '+4 % Compute' },
  ossuary:     { group: 'economy',  name: 'Ossuary Indexing',           cost: 25, growth: 1.35, mods: { research: 0.05    }, desc: '+5 % Research' },
  austerity:   { group: 'economy',  name: 'Austerity Rites',            cost: 40, growth: 1.35, mods: { upkeep: -0.03     }, desc: '−3 % ship upkeep' },
  plasmaweave: { group: 'military', name: 'Plasma Weave',               cost: 40, growth: 1.35, mods: { atk: 0.03         }, desc: '+3 % weapon damage' },
  bonehulls:   { group: 'military', name: 'Bone-grown Hulls',           cost: 40, growth: 1.35, mods: { hp: 0.03          }, desc: '+3 % ship shields and hull' },
  augurs:      { group: 'military', name: 'Targeting Augurs',           cost: 45, growth: 1.35, mods: { acc: 0.02         }, desc: '+2 % hit chance' },
  martyr:      { group: 'military', name: 'Martyr Walls',               cost: 35, growth: 1.35, mods: { bastion: 0.06     }, desc: '+6 % Planetary Defenses strength' },
  reliquary:   { group: 'military', name: 'Field Reliquaries',          cost: 30, growth: 1.35, mods: { repair: 0.1       }, desc: '+10 % repair speed at home' },
  // late game (v0.103): no level cap (max: Infinity); needs other research first (req: { tech: level })
  advfab:      { group: 'military', name: 'Advanced Ship Fabrication',  cost: 100, growth: 1.15, max: Infinity, req: { plasmaweave: 3, bonehulls: 3 }, mods: { rarity: 0.05 }, desc: '+5 % more Strong or better hulls' },
};


// Factions. 'player' is you; chorus and remnant are AI empires. 'pirate' are the neutral bands guarding systems
// (v0.77, replacing the Lurkers; 'monster' is kept only so very old data still reads).
DATA.factions = {
  player:   { name: 'The Last Covenant', color: '#d8c8a0', short: 'You'     },
  chorus:   { name: 'The Chorus',        color: '#7fbf3f', short: 'Chorus', desc: 'A hive that sings across the void. It wants you to join the song.' },
  remnant:  { name: 'Iron Remnant',      color: '#d06030', short: 'Remnant', desc: 'Ancient war-machines still following orders from a dead empire.' },
  pirate:   { name: 'Pirates',           color: '#c04848', short: 'Pirates', desc: 'Deserters, corsairs and scavengers. The farther from home, the better armed.' },
  monster:  { name: 'Lurkers',           color: '#8a2a3a', short: 'Lurkers' },
};

// Exploration events. effect(G, ctx) mutates the game and returns a log line.
DATA.events = {
  derelict: {
    title: 'Derelict Hulk',
    text: 'A dead warship drifts here. Its crew are fused into the walls, and some of them are still breathing.',
    choices: [
      {
        label: 'Strip it for salvage', effect: (G, c) => {
          G.res.metal += 50;
          if (Math.random() < 0.3) { G.res.metal -= 20; return 'Salvage recovered (+30 Metals net). Something followed the salvage crew back; the cargo bay had to be vented.'; }
          return 'Salvage recovered (+50 Metals). The breathing stopped when the reactor was cut.';
        }
      },
      { label: 'Leave it to the dark', effect: () => 'You leave the hulk behind. The breathing is in the comm logs now.' },
    ],
  },
  signal: {
    title: 'A Voice in the Static',
    text: 'On every channel, a voice repeats the names of your crew, including some who have not been born yet.',
    choices: [
      {
        label: 'Listen', effect: (G) => {
          if (Math.random() < 0.35) { G.res.research = Math.max(0, G.res.research - 30); return 'You listen. Three archivists clawed out their eyes. −30 Research.'; }
          G.res.research += 25;
          return 'You listen (+25 Research). It knows you now.';
        }
      },
      { label: 'Burn the receiver', effect: () => 'The receiver is burned. The voice keeps speaking on a frequency you no longer have.' },
    ],
  },
  ruins: {
    title: 'Ruins Older Than Stars',
    text: 'Cyclopean structures cover the planet. The geometry hurts to look at.',
    choices: [
      { label: 'Excavate', effect: (G) => { G.res.research += 30; G.res.rare += 20; return 'Excavation complete (+30 Research, +20 Rare Minerals). The dig team will not say what they saw.'; } },
      { label: 'Seal it away', effect: () => 'The ruins are sealed under ferrocrete. Sometimes the seal is warm.' },
    ],
  },
  survivors: {
    title: 'Survivors',
    text: 'A crippled transport carries the last survivors of a fallen colony. They beg for rescue.',
    choices: [
      { label: 'Take them in', effect: (G) => { G.res.organics = Math.max(0, G.res.organics - 25); G.res.research += 15; return 'The survivors are taken aboard (−25 Organics to feed them). Their archives come with them (+15 Research). Their prayers seem to reach something.'; } },
      { label: 'Strip their vessel', effect: (G) => { G.res.metal += 50; G.res.chemicals += 15; return 'Their vessel is stripped (+50 Metals, +15 Chemicals). The transport goes dark. Nobody speaks of it.'; } },
    ],
  },
  cache: {
    title: 'Hidden Cache',
    text: 'A sealed vault, marked with the sigil of an empire that no longer exists.',
    choices: [
      { label: 'Crack it open', effect: (G) => { G.res.rare += 25; G.res.electronics += 20; return 'The vault is cracked open (+25 Rare Minerals, +20 Electronics).'; } },
    ],
  },
};

DATA.names = {
  pre: ['Mor', 'Thal', 'Vex', 'Ossu', 'Kar', 'Nihl', 'Gol', 'Sep', 'Ul', 'Drath', 'Ash', 'Cren', 'Hesk', 'Iro', 'Lith', 'Myr', 'Pyr', 'Skel', 'Tor', 'Varn', 'Zeth', 'Grav', 'Bel', 'Quor'],
  mid: ['', '', 'a', 'o', 'u', 'e', 'i'],
  post: ['mund', 'gora', 'thas', 'rax', 'cyr', 'veil', 'nox', 'grim', 'dun', 'sorrow', 'kesh', 'mor', 'ath', 'ius', 'ul'],
  suffix: ['', '', '', ' Prime', ' IV', ' VII', ' Secundus', "'s Grave", ' Reach', ' Hollow'],
};

// Building costs rise with level, to reward expanding wide (more colonies) over building tall:
// up to softCap each level costs perLevel more of the base price; past it, each level multiplies by expBase.
//   level:  1     2      3     4      5     6     7      8
//   cost:   1×    1.15×  1.3×  1.45×  1.6×  3.2×  6.4×   12.8×   (× the colony's habitability multiplier)
DATA.levelCost = { perLevel: 0.15, softCap: 5, expBase: 2 };

// The galaxy has no edge: it is generated in square chunks as it is explored (js/galaxy.js).
DATA.galaxy = {
  chunk: 160,              // chunk size in world units (1 unit = 1 map pixel at zoom 1)
  perChunk: [4, 6],        // systems per chunk
  minDist: 44,             // minimum distance between systems
  extraLane: 95,           // extra hyperlanes only between systems closer than this
  growRadius: 1,           // chunks generated around every charted system (1 = the 3x3 around it)
  alienDistance: [520, 680], // how far out the two alien empires lie from home
  lairFrom: 0.3,           // pirate dens start at this danger (distance from home / alienDistance[0])
  lairChance: 0.22, lairMax: 0.4,
  // Godot port only (the browser game ignores these): new galaxies are a disc this many units thick on either side of
  // the plane, so systems also lie above and below each other. Distances, lanes and danger are then measured in 3D,
  // and two lanes may not pass closer than laneClearance to each other. Saves from before (no galaxy.depth) stay flat.
  depth: 140,
  extraLane3d: 130,       // extraLane in a 3D galaxy (neighbours are farther apart in space)
  laneClearance: 14,
};

DATA.config = {
  historyMax: 400,        // Cycles kept for the Statistics screen
  statsMax: 5,            // metrics drawn at once on the Statistics screen
  saveKey: 'voyager_save',
};

// ---------- Tutorial ----------
// Shown once, on the first game in a browser (Settings → Replay tutorial shows it again).
// screen: the screen to open; target: CSS selector of what to outline (all: true outlines every match);
// prepare: a named setup step in js/tutorial.js. {survey} and {colonize} become the live costs.
DATA.tutorial = [
  {
    screen: 'map', title: 'Wake up, Commander',
    text: 'The Ark has crossed the dark and found a new galaxy. The frozen faithful sleep in its holds, and all you hold is a single star system.<br><br>Out there are two xeno empires: <b style="color:#7fbf3f">The Chorus</b> and the <b style="color:#d06030">Iron Remnant</b>. Take every world they hold to win. Lose all of yours and the Covenant ends.<br><br>This short tour shows you around; the game waits until it is over. You can skip it at any time, and then choose your difficulty and make your commander.'
  },
  {
    target: '#top-res', title: 'Resources',
    text: 'Your stores, with the change per Cycle next to them. <b>Metals</b>, <b>Rare Minerals</b> and <b>Organics</b> are gathered; <b>Electronics</b> and <b>Chemicals</b> are refined from them. <b>Research</b> unlocks technology. <b>Crypto Shards</b> ♃, mined in tiny amounts by Finance Districts, are an interstellar currency for trade.<br><br>On the right are your capacities, shown as used / available: <b>Power</b>, <b>Infrastructure</b> and <b>Compute</b>. Every building uses some. If you use more than you have, all production is rationed.<br><br>Point at any of them (or tap it) for details: what it is, and which colonies and buildings produce and use it.'
  },
  {
    target: '#btn-end', title: 'Cycles',
    text: 'Time moves in Cycles. <b>End Cycle</b> (or Space / Enter) advances one: colonies produce, missions travel, research progresses and the xenos make their moves.<br><br>Nothing happens until you end the Cycle, so take your time. (It unlocks when this tour is over.)',
    // Godot port (the browser game ignores this): Cycles run on their own
    godot: 'Time moves in Cycles, and in this version they run on their own: a Cycle is {subs} sub-cycles of {secs} seconds, the little bars beside the Cycle number. Finished sub-cycles stay lit, the running one blinks. Each full Cycle colonies produce, missions travel, research progresses and the xenos make their moves; construction finishes on the sub-cycle it began, whole Cycles later.<br><br>The game starts <b>paused</b>: <b>▶ Play</b> (or Space) lets time run, <b>Pause</b> stops it, and it pauses by itself when you leave the window. <b>End Cycle</b> (or Enter) ends the Cycle at once. Time also stands still during this tour, while a dialog is open and during a battle.'
  },
  {
    screen: 'map', target: '#mapcanvas', title: 'The Star Map',
    text: 'Your home system has bright brackets around it. Drag to look around; scroll or pinch to zoom. The buttons on the right zoom, jump home (⌂) and centre on the selected system; the minimap in the corner shows all you have charted.<br><br>A <b>?</b> is a system no one has charted. The galaxy has no edge: it grows as you explore.',
    // Godot port, 3D galaxy (the browser game ignores this)
    text3d: 'Your home system has bright rings around it. The galaxy is a thick disc: stars lie above and below each other (switch on <b>Height lines</b>, top right, to see how far). Drag to move, right-drag (or Shift+drag) to turn the view, scroll or pinch to zoom. Every star is a light of its own colour; big stars pulse slowly, small ones twinkle. The specks around a charted star are its planets.<br><br>A <b>?</b> is a system no one has charted. The galaxy has no edge: it grows as you explore.'
  },
  {
    screen: 'map', prepare: 'uncharted', target: '.mapscreen .side', title: 'Explore and expand',
    text: 'Click a system to select it. This panel shows what you can do there; double-click a charted system (or use <b>Open solar system</b>) to see its star and planets on the <b>Solar System</b> screen.<br><br>A <b>survey probe</b> ({survey}) charts an unknown system next to known space. A <b>colony expedition</b> ({colonize} for a Barren world; less for kinder worlds, more for harsher ones) founds a colony on a planet you choose in a charted, unclaimed system: pick it in the panel\'s planet list (<b>Send colonists</b>). Systems with coloured flags next to them are guarded: send a fleet to clear them first.<br><br>One system next to home holds a <b>Rare deposit</b>: a Scorched Rock rich in Rare Minerals, which Electronics are made from. It makes a good early colony.'
  },
  {
    screen: 'colonies', target: '#main .csys', title: 'Colonies',
    text: 'Every colony in every system you hold. Click a colony to open its buildings: the Buildings screen then shows just that colony, layer by layer, with ◂ Previous / Next ▸ to step through your colonies. Unsettled planets in your own systems can be settled right here, with no travel needed.<br><br>Each planet has a <b>surface</b> and an <b>orbit</b> layer, each with its own building slots. The more habitable a planet, the cheaper it is to build there.<br><br>Each system also has a <b>System project</b> slot for a megastructure built around its star, such as the <b>Dyson Sphere</b>: hugely expensive, but it powers your whole empire.'
  },
  {
    screen: 'buildings', target: '#main .brow', title: 'Buildings',
    text: 'Every building type in one list, with everything <b>in construction</b> at the top. <b>Auto</b> builds where it gives the most for the price, once you have researched the <b>Economy AI</b> (it then runs on Compute); click a row to choose the colony yourself.<br><br>Each level costs more, and from level 6 the price doubles every level. Every build or upgrade takes <b>{build} Cycles</b>, and the construction site draws 3 Power and 3 Infrastructure until it is done. The red <b>✕</b> demolishes a building and gives back a quarter of what it cost.'
  },
  {
    screen: 'research', target: '#main .panel', title: 'Research',
    text: 'Research Labs produce Research. Spend it here on small, lasting advantages: richer yields, cheaper upkeep, stronger ships and defenses. Every project can be researched up to <b>{techmax}</b> times (a few one-time unlocks once, and the late-game <b>Advanced Ship Fabrication</b>, for better ship rarities, forever); each level adds its bonus again and costs more. Pick one and it advances every Cycle, level after level.<br><br>Two projects are one-time unlocks: the <b>Economy AI</b> lets you build with <b>Auto</b> (it runs on 5 Compute, +1 for every 3 colonies), and the <b>Combat AI</b> lets battles play on <b>Auto</b> or resolve instantly (2 Compute per fleet).'
  },
  {
    screen: 'fleets', target: '#main .buildtile, #main .panel', title: 'Hangar: the Shipyard',
    text: 'You need an <b>Orbital Shipyard</b> in orbit around one of your planets. Then choose a hull: <b>Small</b>, <b>Medium</b> or <b>Large</b>, all available from the start. The exact type, stats and weapons are rolled, from Normal up to a one-in-a-thousand <b>Omega</b>, and every new ship is unveiled on screen as it leaves the slipway. Bad luck doesn\'t last: every Normal hull in a row raises the odds of a better one, and after nine the next is at least Strong. And if you ever lose every ship, a Relief Fleet comes once.<br><br>Small beats Large, Large beats Medium, and Medium beats Small.'
  },
  {
    screen: 'fleets', target: '#main .fleetrow, #main .panel', title: 'Hangar: fleets',
    text: 'A fleet has <b>10 slots</b> of space and at most <b>7 ships</b>: a Small ship takes 1 slot, a Medium 2, a Large 3, so a fleet is five Medium, three Large and a Small, seven Small, or a mix. You can have <b>one fleet per Orbital Shipyard</b>; and every ship costs upkeep each Cycle (Metals and a quarter as much Chemicals), the more the rarer and better-rolled it is; drag a ship onto a fleet slot to set its lane, or into the hangar. The hangar holds the ships in no fleet: {hangar} per Orbital Shipyard, +2 per shipyard level, and you can sort it. <b>Auto scrap</b> breaks up the ships you don\'t want, by rarity, hull and roll quality (and spare weapons too); scrapping destroys a ship\'s weapons, so swap out any you want to keep first. Ships you scrap or lose often leave a <b>blueprint</b> of their rarity (enemy wrecks sometimes too): two of them build a ship of exactly that rarity, and blueprints trade up (5 Normal = 1 Strong, and so on). From the Star Map you send a fleet to clear a guarded system or to strike a xeno world. Keep a fleet at home: when <b style="color:#ff5a4a">! RAID</b> appears on the map, something is coming for one of your colonies.<br><br>Each fleet can be led by an <b>officer</b> (the ＋ Officer slot after the fleet\'s ships). Officers give the fleet\'s ships passive bonuses in battle and have one ★ ability, set by their type (Gunnery Master, Spymaster, War Chaplain and ten more).'
  },
  {
    screen: 'stats', target: '#main .panel', title: 'Statistics',
    text: 'Every Cycle you end is recorded here. <b>Per Cycle</b> shows what each resource gains or loses after upkeep; <b>Stockpile</b> shows what you hold. Pick up to five metrics to compare, resources or empire numbers such as fleet power against raid strength, or start from a <b>Compare</b> preset. <b>Each own</b> scale lets lines of very different size share the chart.<br><br>A line that keeps falling is a shortage in the making: find the building or fleet that drains it before the stores run dry.'
  },
  {
    screen: 'overview', demo: 'raid', pos: 'left', target: '#main .panel.threats', title: 'Raids',
    text: 'Sooner or later the xenos come for your worlds. {raids}<br><br>A raid is spotted a few Cycles before it arrives: it shows here with its size and arrival time, and as <b style="color:#ff5a4a">! RAID</b> on the Star Map. Raids hit your <b>outlying colonies</b> first; the capital only when nothing else is in reach.<br><br>This raid is staged for practice. Let\'s play it out.'
  },
  {
    screen: 'battle', demo: 'setup', pos: 'side', target: '#main .panel', title: 'A raid arrives',
    text: 'Choose who meets the raid: a fleet at home, or none. <b>Bastions</b> (hull and a physical battery) and <b>Defense Platforms</b> (shields and an energy lance) add a <b>Planetary Defenses</b> card that fights alongside; the Star Map shows their levels under a system\'s name (⛨ ▲ Bastions ◆ Platforms).<br><br>Lose, and the whole system falls with every colony in it. Keep a fleet at home once raids begin.<br><br><b>Next</b> sends in your strongest fleet.'
  },
  {
    screen: 'battle', demo: 'fight', pos: 'side', target: '#board .bside', all: true, title: 'The battlefield',
    text: 'One lane per ship (five to seven a side), the xenos on top. Each ship fires at the ship <b>opposite</b> it; if that lane is empty it aims at the nearest one, at ×{offlane} hit chance (Small ships fire from close in: ×1.2 hit chance on every shot, so flanking costs them less).<br><br>Ships act <b>fastest first</b> (turn order at the bottom). The bar on top compares both fleets\' power. Wrecks stay where they fell.'
  },
  {
    screen: 'battle', demo: 'fight', pos: 'side', target: '#board .scard.target, #board .scard.acting', all: true, title: 'Damage',
    text: 'Damage hits <b>shields</b> first, then <b>hull</b>. <b>Physical</b> weapons tear hull but bounce off shields; <b>energy</b> weapons strip shields. Rare ✦ <b>special</b> weapons do no damage but have an effect: the Slipspace Overdrive destroys its ship and its target (its button is red), the EMP Shock knocks out every shield in the battle, the Virus SLCM <b>hacks</b> its target, which skips 2 turns (shown as a banner on the card), and the Interceptor Missile covers one of your ships you pick against its next hit. Special weapons never miss.<br><br>Sizes beat each other: <b>Small beats Large, Large beats Medium, Medium beats Small</b>. The tag on the target arrow shows the bonus (×{adv}) or penalty (×{disadv}).'
  },
  {
    screen: 'battle', demo: 'fight', pos: 'side', target: '#board .bcontrols', title: 'Your turn',
    text: 'On your ship\'s turn, pick one:<br>• <b>Fire</b> a weapon. Each button shows the damage and hit chance; small, fast ships can make you <b>MISS</b>.<br>• <b>Restore</b>: hold position and regain {restore}; that ship then needs 3 turns before it can Restore again.<br>• <b>Move</b>: drag the ship to another lane, or use ◀ ▶ on its card. Ships in between slide over.<br><br>Try it: this practice fight doesn\'t count.<br><br>Your fleet\'s <b>officer</b> sits next to its name below the ships: the <b>★ ability</b> can be used once per battle, on your turn, and doesn\'t use the ship\'s turn.'
  },
  {
    screen: 'battle', demo: 'fight', pos: 'side', target: '#board .bhead2 .btnrow', title: 'Auto, and after the fight',
    text: '<b>Auto</b> fights for you, <b>Resolve instantly</b> skips to the end (both once you have researched the <b>Combat AI</b>, which then runs on 2 Compute per fleet; here, in practice, they are free), <b>Retreat</b> pulls out (in a defense, that loses the system). <b>End Cycle</b> is locked while a fight is on.<br><br>Afterwards, damage stays: fleets at home repair {repair} % of their hull per Cycle, and destroyed ships are gone for good (on Learning, Strong or rarer ones wait in the <b>Graveyard</b> in the Hangar, to be revived for what they first cost). After every fight each surviving ship is <b>in maintenance</b> for 4 to 7 Cycles, the longer the more hull it lost: it can still fight, but <b>fatigued</b> (less damage, half shields), so keep spare ships and a second fleet ready. A victory salvages half the hull cost of every enemy ship destroyed, a few Crypto Shards and sometimes weapons for the armory; a battle report sums it up.<br><br><b>⚖ Rules of engagement</b>, under the battle log, sums all of this up with diagrams.',
    godot: '<b>Auto</b> fights for you, <b>Resolve instantly</b> skips to the end (both once you have researched the <b>Combat AI</b>, which then runs on 2 Compute per fleet; here, in practice, they are free), <b>Retreat</b> pulls out (in a defense, that loses the system). Time stands still while a fight is on.<br><br>Afterwards, damage stays: fleets at home repair {repair} % of their hull per Cycle, and destroyed ships are gone for good (on Learning, Strong or rarer ones wait in the <b>Graveyard</b> in the Hangar, to be revived for what they first cost). After every fight each surviving ship is <b>in maintenance</b> for 4 to 7 Cycles, the longer the more hull it lost: it can still fight, but <b>fatigued</b> (less damage, half shields), so keep spare ships and a second fleet ready. A victory salvages half the hull cost of every enemy ship destroyed, a few Crypto Shards and sometimes weapons for the armory; a battle report sums it up.<br><br><b>⚖ Rules of engagement</b>, under the battle log, sums all of this up with diagrams.'
  },
  {
    target: '.nav-btn[data-a="settings"]', nav: true, title: 'The void is listening',
    text: 'That is all you need to begin. Survey the systems around you, found a second colony and build up your empire. Everything that happens is written in the <b>Chronicle</b>, in the menu.<br><br>You can replay this tour in <b>Settings</b>. Next, choose your difficulty, then give your commander a name and a face; your portrait stands on the <b>Overview</b>. Good luck, Commander.'
  },
];


// Statistics screen: empire metrics recorded next to the resources (Economy.record → snap.emp), and quick comparisons.
DATA.statsEmpire = {
  fleet: { name: 'Fleet power', icon: '⚔', color: '#e06a5a', desc: 'Battle power of the strongest fleet your ships could form (10 slots, 7 ships)' },
  threat: { name: 'Raid strength', icon: '☠', color: '#b07ae0', desc: 'The strength raids are built to' },
  colonies: { name: 'Colonies', icon: '⌂', color: '#7aa6e0', desc: 'Planets you hold' },
  upkeep: { name: 'Fleet upkeep', icon: '⚙', color: '#c8a070', desc: 'Metals per Cycle spent on upkeep' },
};
DATA.statsPresets = [
  ['Gathered', ['metal', 'rare', 'organics']],
  ['Refined', ['electronics', 'chemicals']],
  ['Fleet vs raids', ['fleet', 'threat']],
  ['Metals vs upkeep', ['metal', 'upkeep']],
  ['Growth', ['colonies', 'research', 'metal']],
];

// Trading posts (v0.76, js/trade.js): charting a new system may reveal one on a planet. Each offers 1–3 services
// (its kind's speciality always). Ships and officers cost Crypto Shards; the exchange always takes a cut.
DATA.trade = {
  chance: 0.18,     // per newly charted system (not the home system, not one held by the xenos)
  restock: 12,      // Cycles between new stock (ships, rates, the officer for hire)
  kinds: {
    blackmarket: { name: 'Black Market', special: 'ships', shipBias: 3, priceMult: 1.15, loss: [0.25, 0.45], desc: 'No questions asked. Better hulls, worse rates.' },
    exchange: { name: 'Exchange Hub', special: 'exchange', shipBias: 1, priceMult: 1, loss: [0.10, 0.25], desc: 'A guild hub with the fairest rates in the Shroud.' },
    station: { name: 'Independent Station', special: 'officers', shipBias: 1, priceMult: 0.9, loss: [0.20, 0.40], desc: 'Free spacers, deserters and veterans looking for a berth.' },
    armsdealer: { name: 'Arms Dealer', special: 'weapons', shipBias: 2, weaponBias: 15, priceMult: 1.1, loss: [0.20, 0.40], desc: 'Guns pulled from wrecks and Covenant depots. Rare ordnance, rarer specials.' },
  },
  servicesPerPost: 2, // v0.108: every post offers its speciality and one other service
  services: {
    ships: { name: 'Ships', icon: '⚒', desc: 'Hulls for Crypto Shards' },
    exchange: { name: 'Material exchange', icon: '⇄', desc: 'Swap materials, always at a loss' },
    officers: { name: 'Officers', icon: '★', desc: 'Officers for hire, for Crypto Shards' },
    weapons: { name: 'Weapons', icon: '⚙', desc: 'Rare and special weapons for the armory, for Crypto Shards' },
  },
  names: ['Rustgate', 'The Hollow Coin', 'Saint Ferro\'s Rest', 'Lanternfall', 'Grieving Wheel', 'Ninefold', 'The Gilded Maw', 'Ashmarket', 'Low Choir',
    'Tallow Dock', 'Vesper Ring', 'The Drowned Ledger', 'Brass Reliquary', 'Cinderhold', 'Mercy\'s Toll', 'The Pale Bazaar', 'Salt Anchor', 'Kettle Station',
    'Last Lantern', 'Ironbough', 'The Weeping Scale', 'Gallows Quay', 'Copperhook', 'Sable Exchange', 'Widow\'s Purse', 'Oubliette Nine', 'Thorn Market', 'Grey Tithe'],
  // Ships are offered as contracts, e.g. "Epic medium hull, 1 in stock": the ship is built (random type of that
  // size, rolled stats) when you buy it. Prices in Crypto Shards (a Finance District mines 0.05 per Cycle).
  shipOffers: [2, 3],          // contracts per post
  shipStock: [1, 3],           // ships per contract (fewer for better rarities, see stockMult)
  shipPrice: { normal: 0.2, strong: 0.5, epic: 1.2, legendary: 3, omega: 8 }, // × size below, ±10 %
  sizePrice: { S: 1, M: 1.5, L: 2.2 },
  officerPrice: [0.8, 2],
  // Weapons (v0.108): single rolled weapons, one of each, delivered to the armory. Never Normal: rarity rolled with
  // weaponBias (the post kind's, else this) and at least Strong; specialChance of them are special weapons (✦).
  weaponOffers: [3, 4], weaponBias: 8, specialChance: 0.4,
  weaponPrice: { strong: 0.3, epic: 0.7, legendary: 1.6, omega: 4 }, // × size below, × special, ±10 %
  weaponSizePrice: { S: 0.8, M: 1, L: 1.3 }, specialPrice: 1.5,
  legendChance: 0.25, legendPrice: 3, // a post that recruits offers one of the ten legends (Officers.legends) this often, for this many shards (× the post's prices); restored in v0.104 (lost in v0.89.1)
  // the exchange: every gathered material for every other gathered one, every crafted for every other crafted,
  // and every material for Crypto Shards; always at a loss
  gathered: ['metal', 'rare', 'organics'],
  crafted: ['electronics', 'chemicals'],
  value: { metal: 1, organics: 1, rare: 2, chemicals: 2, electronics: 2.5 }, // what one unit is worth, for the rates
  shardValue: 400,  // value units per Crypto Shard (fair: 400 Metals = 1 shard)
  lot: 50,          // units given per trade
  exchangeStock: 5, // trades per offer until the next stock (v0.79.2)
};

// Pirates (v0.77): regular ships guarding dens. Strength grows with the distance from your home system (danger d):
// more ships, bigger hulls and better rarities the farther out.
DATA.pirates = {
  count: [2, 3], perDanger: 1.5,   // ships: 2–3, plus this × d (max a full fleet)
  medium: 0.6, large: 1.25,        // from this danger on, medium / large hulls join
  rarity: 0.9,                     // rarity bias × d
  names: [['Pirate Raiders', 0], ['Corsair Band', 0.7], ['Reaver Fleet', 1.2], ['Pirate Warlord', 1.7]], // [name, from danger]
  ships: ['Red Jack', 'Rust Widow', 'Gallows Bell', 'Knife Saint', 'Cutpurse', 'Black Tithe', 'Bonegrin', 'Salt Rat', 'Scuttler', 'Mutineer', 'Grim Fortune',
    'Cold Hook', 'Lucky Wretch', 'Debt Collector', 'Scrap Prince', 'Howling Ann', 'Blind Wager', 'Marrow Thief', 'Smiling Dog', 'Last Laugh'],
};
