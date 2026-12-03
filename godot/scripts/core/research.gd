# Voyager — research. Research points pile up and flow into the current project each Cycle (js/research.js).
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func level(id: String) -> int: return int(G.techs.get(id, 0))
func max_level(id: String) -> float: return float(D.techs[id].get("max", D.techMax))
func maxed(id: String) -> bool: return level(id) >= max_level(id)
# Cost of the next level: cost × growth^(level).
func cost(id: String) -> float:
	var t: Dictionary = D.techs[id]
	return ceil(t.cost * pow(t.growth, level(id)))
func endless(id: String) -> bool: return max_level(id) > DB.INF_LEVELS
# What still has to be researched first, as text, or "".
func locked(id: String) -> String:
	var req: Dictionary = D.techs[id].get("req", {})
	var miss := []
	for k in req:
		if level(k) < req[k]: miss.append("%s %d" % [D.techs[k].name, req[k]])
	return ("Requires " + " and ".join(miss)) if miss.size() else ""
func available(id: String) -> bool: return not maxed(id) and locked(id) == ""
func rarity_bias() -> float: return State.mods().get("rarity", 0.0)
func econ_ai() -> bool: return level("econai") > 0
func combat_ai() -> bool: return level("combatai") > 0
func combat_ai_compute() -> float:
	if not combat_ai(): return 0.0
	return D.combatAI.perFleet * G.fleets.filter(func(f): return f.ships.size() > 0).size()
func can_auto_battle() -> bool: return combat_ai() or State.sandboxed
func econ_ai_compute() -> float:
	if not econ_ai(): return 0.0
	return D.econAI.base + floor(Colonies.player_planets().size() / float(D.econAI.perColonies))

func select(id: String) -> void:
	if not available(id): return
	if G.researching != id:
		G.researching = id
		G.researchProgress = 0.0

# Moves stockpiled research into the project. Returns names of completed techs.
func tick() -> Array:
	var done := []
	var guard := 0
	while G.researching and G.res.research > 0 and guard < 50:
		guard += 1
		var id: String = G.researching
		var need: float = cost(id) - G.researchProgress
		var put: float = min(need, G.res.research)
		G.researchProgress += put
		G.res.research -= put
		if G.researchProgress >= cost(id) - 1e-9:
			G.techs[id] = level(id) + 1
			G.researchProgress = 0.0
			var t: Dictionary = D.techs[id]
			done.append(t.name)
			Log.add("Research complete: %s %d%s. %s (now %s)." % [t.name, G.techs[id], "" if endless(id) else "/%d" % int(max_level(id)), t.desc, total(id)], "good")
			if maxed(id): G.researching = next_suggestion()
	if done.size(): Audio.voice("research")
	return done

# The bonus all levels of a tech give together, as text ("+15 % Metals").
func total(id: String, lvl: int = -1) -> String:
	if lvl < 0: lvl = level(id)
	var t: Dictionary = D.techs[id]
	var mods: Dictionary = t.get("mods", {})
	if mods.is_empty(): return t.desc
	var v: float = mods.values()[0]
	var p := int(round(abs(v) * lvl * 100))
	var re := RegEx.create_from_string("\\d+ %")
	var s: String = re.sub(t.desc, "%d %%" % p)
	if s.begins_with("+") or s.begins_with("−"): s = ("−" if v < 0 else "+") + s.substr(1)
	return s.trim_suffix(" from the same inputs")

func next_suggestion():
	var ids: Array = D.techs.keys().filter(func(id): return available(id))
	ids.sort_custom(func(a, b): return cost(a) < cost(b))
	return ids[0] if ids.size() else null
