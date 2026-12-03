# Voyager — missions (js/missions.js). Fleets have no position on the map: they are sent on missions that take Cycles.
# fleet.mission = { kind: 'attack', target: sysId, phase: 'out' | 'battle' | 'back', eta, total }
# G.surveys = [{ target, eta, total }] · G.expeditions = [{ target, planet, eta, total, paid }] · G.threats = raids on their way
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func known(id: int) -> bool: return G.systems[id].explored or Explore.is_seen(id)

# Hyperlane hops from the nearest Covenant system to the target, through known space. -1 = unreachable.
func distance(target_id: int) -> int:
	var best := 1 << 30
	for s in Colonies.player_systems():
		if s.id == target_id: return 1
		var p = U.path(s.id, target_id, func(id): return known(id))
		if p != null: best = mini(best, p.size())
	return -1 if best == 1 << 30 else maxi(1, best)

func targeted(sys_id: int, kind: String) -> bool:
	if kind == "explore": return G.surveys.any(func(m): return m.target == sys_id)
	if kind == "colonize": return G.expeditions.any(func(m): return m.target == sys_id)
	return G.fleets.any(func(f): return f.get("mission") and f.mission.target == sys_id and f.mission.kind == kind and f.mission.phase != "back")

# Hostile ships in a system: a pirate den or an alien garrison.
func guard(s: Dictionary):
	var g = s.get("guard")
	return g if g and g.ships.size() else null
func hostile(s: Dictionary) -> bool: return guard(s) != null or (s.owner != null and s.owner != "player")

func blocker(fleet_id: int, kind: String, sys_id: int) -> String:
	var f = Ships.fleet(fleet_id)
	var s: Dictionary = G.systems[sys_id]
	if not f or not f.ships.size(): return "No ships"
	if f.get("mission"): return "Busy"
	if distance(sys_id) < 0: return "No known route"
	if kind == "attack":
		if not s.explored: return "Uncharted"
		if not hostile(s): return "Nothing to fight"
	return ""

func launch(fleet_id: int, kind: String, sys_id: int) -> bool:
	if blocker(fleet_id, kind, sys_id) != "": return false
	var f = Ships.fleet(fleet_id)
	var eta := distance(sys_id)
	f.mission = {"kind": kind, "target": sys_id, "phase": "out", "eta": eta, "total": eta}
	Log.add("%s sets out to attack %s (%d Cycle%s)." % [f.name, G.systems[sys_id].name, eta, "s" if eta > 1 else ""])
	return true

func recall(fleet_id: int) -> bool:
	var f = Ships.fleet(fleet_id)
	if not f or not f.get("mission") or f.mission.phase != "out": return false
	var back: int = maxi(1, f.mission.total - f.mission.eta)
	f.mission = {"kind": f.mission.kind, "target": f.mission.target, "phase": "back", "eta": back, "total": back}
	Log.add("%s is recalled." % f.name)
	return true

# ---------- survey probes ----------
func survey_blocker(sys_id: int) -> String:
	var s: Dictionary = G.systems[sys_id]
	if s.explored: return "Already charted"
	if not Explore.is_seen(s.id): return "Out of sight"
	if targeted(sys_id, "explore"): return "A probe is on its way"
	if distance(sys_id) < 0: return "No known route"
	if not Colonies.can_afford(State.cost(D.survey.cost)): return "Not enough resources"
	return ""
func survey(sys_id: int) -> bool:
	if survey_blocker(sys_id) != "": return false
	Colonies.pay(State.cost(D.survey.cost))
	var eta := distance(sys_id)
	G.surveys.append({"target": sys_id, "eta": eta, "total": eta})
	Log.add("A survey probe is launched toward %s (%d Cycle%s)." % [G.systems[sys_id].name, eta, "s" if eta > 1 else ""])
	return true

# ---------- colony expeditions ----------
func colonize_blocker(sys_id: int, p_idx: int) -> String:
	var s: Dictionary = G.systems[sys_id]
	if not s.explored: return "Uncharted"
	if p_idx >= s.planets.size(): return "No such planet"
	var p: Dictionary = s.planets[p_idx]
	if p.colony: return "Already settled"
	if not (p.slots.surface + p.slots.orbit): return "Nothing can be built there"
	if s.owner: return "Already yours" if s.owner == "player" else "Claimed by " + D.factions[s.owner].name
	if guard(s): return "Guarded: clear it first"
	if targeted(sys_id, "colonize"): return "Colonists are on their way"
	if distance(sys_id) < 0: return "No known route"
	if not Colonies.can_afford(colonize_cost(p, sys_id)): return "Not enough resources"
	return ""
func colonize_cost(p: Dictionary, sys_id) -> Dictionary:
	var base := State.cost(D.colonize.cost, "colonize")
	var m := Colonies.colony_mult(p, sys_id)
	var out := {}
	for k in base: out[k] = ceil(base[k] * m)
	return out
func colonize(sys_id: int, p_idx: int) -> bool:
	if colonize_blocker(sys_id, p_idx) != "": return false
	var s: Dictionary = G.systems[sys_id]
	var cost := colonize_cost(s.planets[p_idx], sys_id)
	Colonies.pay(cost)
	var eta := distance(sys_id)
	G.expeditions.append({"target": sys_id, "planet": p_idx, "eta": eta, "total": eta, "paid": cost})
	Log.add("A colony expedition departs for %s (%d Cycle%s)." % [Colonies.planet_name(s, s.planets[p_idx]), eta, "s" if eta > 1 else ""])
	return true

# ---------- each Cycle ----------
func tick() -> void:
	for f in G.fleets:
		var m = f.get("mission")
		if not m or m.phase == "battle": continue
		m.eta -= 1
		if m.eta > 0: continue
		if m.phase == "back":
			f.mission = null
			Log.add("%s is home." % f.name)
			continue
		arrive(f)
	for m in G.surveys.duplicate():
		m.eta -= 1
		if m.eta > 0: continue
		G.surveys.erase(m)
		Explore.arrive(null, m.target)
	Galaxy.grow()
	for m in G.expeditions.duplicate():
		m.eta -= 1
		if m.eta > 0: continue
		G.expeditions.erase(m)
		var s: Dictionary = G.systems[m.target]
		if s.owner or guard(s):
			var c: Dictionary = m.get("paid", {})
			for k in c: G.res[k] += floor(c[k] / 2.0)
			Log.add("The colonists find %s taken or guarded and turn back. Half of the supplies are recovered." % s.name, "bad")
			continue
		var want = s.planets[m.planet] if m.planet < s.planets.size() else null
		var p: int = m.planet if want and not want.colony else Galaxy.best_planet(s)
		Colonies.found(s.id, p, "player")
		Explore.reveal(s.id)
		Log.add("A colony is founded on %s. The colonists bury their dead first, then start building." % Colonies.planet_name(s, s.planets[p]), "good")
		Audio.voice("colony")
	for t in G.threats.duplicate():
		t.eta -= 1
		if t.eta > 0: continue
		G.threats.erase(t)
		var s: Dictionary = G.systems[t.target]
		if s.owner != "player": continue
		Battle.queue({"kind": "defend", "sys": s.id, "threat": t})

func arrive(f: Dictionary) -> void:
	var m: Dictionary = f.mission
	var s: Dictionary = G.systems[m.target]
	if m.kind == "attack":
		if not hostile(s):
			Log.add("%s finds %s empty and turns home." % [f.name, s.name])
			send_home(f.id)
			return
		m.phase = "battle"
		Battle.queue({"kind": "attack", "sys": s.id, "fleetId": f.id})

# After an attack battle, the survivors head home.
func send_home(fleet_id: int) -> void:
	var f = Ships.fleet(fleet_id)
	if not f or not f.get("mission"): return
	var d := distance(f.mission.target)
	if d < 1: d = 1
	f.mission = {"kind": f.mission.kind, "target": f.mission.target, "phase": "back", "eta": d, "total": d}

func label(m: Dictionary) -> String:
	var s: Dictionary = G.systems[m.target]
	if m.phase == "back": return "returning from %s · %d Cycle%s" % [s.name, m.eta, "s" if m.eta > 1 else ""]
	if m.phase == "battle": return "in battle at " + s.name
	return "attacking %s · arrives in %d" % [s.name, m.eta]
