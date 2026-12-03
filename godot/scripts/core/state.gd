# Voyager — game state G, difficulty, empire modifiers, save/load (js/state.js).
# G is one Dictionary shaped like the JS game's G. Saves use var_to_str, which keeps ints, floats and keys exact.
extends Node

var D: Dictionary:
	get: return DB.D

# The save format. Bump it when the format changes: saves of another version start a new game instead of breaking.
const SAVE_VERSION := 1
var G: Dictionary = {}
var slot := "main"           # 'main' is the real game; 'tester' a generated test game kept separately
var sandboxed := false       # the tutorial's practice battle is never saved

func new_game() -> void:
	G = {
		"version": SAVE_VERSION,
		"cycle": 1,
		"sub": 0,                     # sub-cycle of the Cycle, 0 … DATA.clock.subCycles - 1
		"officerDefs": {},
		"officers": {},
		"graveyard": [],
		"pity": {"normals": 0, "reliefUsed": false},
		"difficulty": null,
		"commander": null,
		"res": {"metal": 500.0, "rare": 100.0, "organics": 150.0, "electronics": 30.0, "chemicals": 200.0, "research": 0.0, "crypto": 1.0},
		"systems": [],
		"ships": {},
		"fleets": [],
		"armory": [],
		"surveys": [],
		"expeditions": [],
		"threats": [],
		"battle": null,
		"battleQueue": [],
		"nextFleetId": 1, "nextShipId": 1, "nextWeaponId": 1, "nextThreatId": 1,
		"homeId": 0,
		"techs": {},
		"researching": "scanning",
		"researchProgress": 0.0,
		"ai": {
			"chorus": {"ore": 40.0, "homeId": null, "alive": true, "aggro": 1.0},
			"remnant": {"ore": 40.0, "homeId": null, "alive": true, "aggro": 0.8},
		},
		"log": [],
		"history": [],
		"trade": [],
		"nextTradeId": 1,
		"pendingEvents": [],
		"reports": [],
		"lastSeen": Time.get_unix_time_from_system(),
		"over": null,
		"stats": {"explored": 0, "battlesWon": 0, "battlesLost": 0, "coloniesTaken": 0},
	}
	G.officerDefs = Officers.generate(1)
	for k in G.officerDefs: G.officers[k] = true
	Galaxy.generate()
	Galaxy.place_starts()
	Log.add("The Covenant fleet arrives at the edge of the Shroud. The homeworld is ash behind it, and the void ahead is full of things that hunger.", "story")
	Log.add("Send your probes into the dark. Find worlds. Survive.", "story")
	Log.add("Open the Star Map, pick a \"?\" system and send a survey probe to chart it.", "story")

# This game's officers (rolled per game).
func officers_def() -> Dictionary:
	return G.get("officerDefs", {}) if G.size() and G.get("officerDefs") else D.officerPresets

# Difficulty of this game (DATA.difficulty).
func diff() -> Dictionary:
	var d: Dictionary = D.difficulty.get(str(G.get("difficulty")), D.difficulty.learning) if G.size() else D.difficulty.learning
	return adaptive(d) if d.has("adapt") else d

# Adaptive: 0 (like Learning) … 1 (like Commander), by colonies founded besides the capital.
func adapt_level() -> float:
	var d: Dictionary = D.difficulty.adaptive
	var n: int = AI.founded_colonies() if G.size() and G.has("systems") else 0
	return clamp(n / float(d.adapt.colonies), 0.0, 1.0)

func adaptive(d: Dictionary) -> Dictionary:
	var t := adapt_level()
	var L: Dictionary = D.difficulty.learning
	var C: Dictionary = D.difficulty.commander
	var mix := func(a: float, b: float) -> float: return a + (b - a) * t
	var out := d.duplicate(true)
	out.level = t
	out.raids = {"graceColonies": L.raids.graceColonies, "chance": mix.call(L.raids.chance, C.raids.chance), "cooldown": round(mix.call(L.raids.cooldown, C.raids.cooldown)), "strength": mix.call(L.raids.strength, C.raids.strength)}
	out.ai = {"income": mix.call(L.ai.income, C.ai.income), "bias": mix.call(L.ai.bias, C.ai.bias), "startOre": d.ai.startOre}
	return out

# A price after the difficulty's cost multiplier (rounded up). what: a price the difficulty may exempt ('colonize').
func cost(c: Dictionary, what: String = "") -> Dictionary:
	var d := diff()
	var m: float = 1.0 if what != "" and d.get("exempt", []).has(what) else float(d.costMult)
	var out := {}
	for k in c: out[k] = c[k] if m == 1.0 else ceil(c[k] * m)
	return out

func achievements_allowed() -> bool: return bool(diff().get("achievements", false))

func set_difficulty(id: String) -> bool:
	var d = D.difficulty.get(id)
	if d == null or d.get("locked", false): return false
	G.difficulty = id
	for k in G.ai: G.ai[k].ore = float(d.ai.startOre)
	Log.add("Difficulty: %s.%s" % [d.name, " The xenos already know where you are." if id == "commander" else ""], "bad" if id == "commander" else "story")
	return true

func diff_text(id: String, s: String) -> String:
	var d: Dictionary = D.difficulty[id]
	return s.replace("{grace}", str(int(d.raids.graceColonies))).replace("{from}", str(int(d.raids.get("fromCycle", 1)))).replace("{mult}", str(d.costMult))

# Sum of every bonus source (research).
func mods() -> Dictionary:
	var m := {"metal": 1.0, "rare": 1.0, "organics": 1.0, "electronics": 1.0, "chemicals": 1.0, "research": 1.0, "power": 1.0, "infra": 1.0, "compute": 1.0, "atk": 1.0, "hp": 1.0, "bastion": 1.0, "all": 1.0, "aiAggro": 0.0, "upkeep": 1.0, "repair": 1.0, "acc": 1.0}
	for id in G.techs:
		var lvl: int = G.techs[id]
		if lvl > 0 and D.techs.has(id):
			var tm: Dictionary = D.techs[id].mods
			for k in tm: m[k] = m.get(k, 0.0) + tm[k] * lvl
	return m

# ---------- save / load ----------
func path() -> String: return "user://%s%s.save" % [D.config.saveKey, "_tester" if slot == "tester" else ""]

func save() -> void:
	if G.is_empty() or sandboxed: return
	G.lastSeen = Time.get_unix_time_from_system()
	var f := FileAccess.open(path(), FileAccess.WRITE)
	if f: f.store_string(var_to_str(G))

func load_game() -> bool:
	if not FileAccess.file_exists(path()): return false
	var f := FileAccess.open(path(), FileAccess.READ)
	if not f: return false
	var data = str_to_var(f.get_as_text())
	if not (data is Dictionary) or data.get("version") != SAVE_VERSION: return false
	# technologies that no longer exist are dropped; levels are capped
	for id in data.techs.keys():
		if not D.techs.has(id): data.techs.erase(id)
		else: data.techs[id] = mini(int(Research.max_level(id)), int(data.techs[id]))
	if data.researching and not D.techs.has(data.researching):
		data.researching = "scanning"
		data.researchProgress = 0.0
	G = data
	migrate()
	return true

# Fields added after a save was made get their defaults.
func migrate() -> void:
	if not G.has("sub"): G.sub = 0  # sub-cycles (0.119)
	Colonies.migrate_due()
	Trade.migrate()

func wipe() -> void:
	if FileAccess.file_exists(path()): DirAccess.remove_absolute(path())

func export_save() -> String: return Marshalls.utf8_to_base64(var_to_str(G))
func import_save(s: String) -> bool:
	var data = str_to_var(Marshalls.base64_to_utf8(s.strip_edges()))
	if not (data is Dictionary) or data.get("version") != SAVE_VERSION: return false
	G = data
	migrate()
	return true
