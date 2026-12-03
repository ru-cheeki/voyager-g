# Voyager — colonies (surface + orbit), construction, settling, system projects (js/economy.js: Colonies).
# A system is owned as a whole; every settled planet in it belongs to the system owner. A planet ref is "sysId:planetIdx".
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

const LAYERS := ["surface", "orbit"]

func ref(s: Dictionary, p: Dictionary) -> String: return "%d:%d" % [s.id, p.idx]
func get_ref(r: String) -> Dictionary:
	var parts := r.split(":")
	var s = G.systems[int(parts[0])] if int(parts[0]) < G.systems.size() else null
	return {"s": s, "p": s.planets[int(parts[1])] if s and int(parts[1]) < s.planets.size() else null}
func planet_name(s: Dictionary, p: Dictionary) -> String: return "%s %s" % [s.name, U.roman(p.idx)]

func slots(p: Dictionary, layer: String) -> int: return int(p.slots[layer])
# A slot is taken by a standing building or by one under construction.
func slots_used(p: Dictionary, layer: String) -> int:
	var keys := {}
	for k in p.colony[layer]:
		if p.colony[layer][k] > 0: keys[k] = true
	for c in p.colony.get("build", []):
		if c.layer == layer: keys[c.key] = true
	return keys.size()

func constructing(p: Dictionary, layer: String, key: String):
	if not p.get("colony"): return null
	for c in p.colony.get("build", []):
		if c.layer == layer and c.key == key: return c
	return null

# Construction is timed in sub-cycles (Game.tick_index()): a site started on sub-cycle s of Cycle c with n Cycles to go
# finishes on sub-cycle s of Cycle c + n (`due`). `eta` is kept as the whole Cycles still to go, for display and saves.
func due_in(n: int) -> int: return Game.tick_index() + n * Game.subs()
func subs_left(c: Dictionary) -> int: return int(c.get("due", Game.tick_index() + int(c.eta) * Game.subs())) - Game.tick_index()
# [Cycle, sub-cycle 1–4] on which a construction site finishes.
func ready_at(c: Dictionary) -> Array:
	var due: int = int(c.get("due", Game.tick_index() + int(c.eta) * Game.subs()))
	return [due / Game.subs(), due % Game.subs() + 1]

# Finish every construction site that is due; finished ones raise the building's level.
func finish_due(silent: bool = false) -> int:
	var done := 0
	var now := Game.tick_index()
	for sp in player_planets():
		var s: Dictionary = sp.s
		var p: Dictionary = sp.p
		if not p.colony.get("build"): continue
		for c in p.colony.build.duplicate():
			if not c.has("due"): continue  # a capacity probe (build_effect), not a real site
			c.eta = ceili(float(c.due - now) / Game.subs())
			if c.due > now: continue
			p.colony.build.erase(c)
			p.colony[c.layer][c.key] = p.colony[c.layer].get(c.key, 0) + 1
			if c.key == "bastion" or c.key == "platform": s.garrison = max_garrison(s)
			var lv: int = p.colony[c.layer][c.key]
			Log.add("%s (%s) %s on %s." % [D.buildings[c.key].name, D.layers[c.layer], ("upgraded to level %d" % lv) if lv > 1 else "completed", planet_name(s, p)], "good")
			done += 1
	for s in player_systems():
		for c in s.get("projectBuild", []).duplicate():
			if not c.has("due"): continue
			c.eta = ceili(float(c.due - now) / Game.subs())
			if c.due > now: continue
			s.projectBuild.erase(c)
			if not s.get("projects"): s.projects = {}
			s.projects[c.key] = 1
			Log.add("%s completed around %s: +%s Power for the empire." % [D.systemProjects[c.key].name, s.name, U.fmt1(project_power(s, c.key))], "good")
			done += 1
	if done and not silent: Audio.voice("construction")
	return done

# Saves from before sub-cycles: a site with `eta` Cycles to go finishes as the Cycle `eta` from now begins.
func migrate_due() -> void:
	for s in G.systems:
		for p in s.planets:
			if p.get("colony"):
				for c in p.colony.get("build", []):
					if not c.has("due") and not c.get("probe"): c.due = (int(G.cycle) + int(c.eta)) * Game.subs()
		for c in s.get("projectBuild", []):
			if not c.has("due") and c.key != "_probe": c.due = (int(G.cycle) + int(c.eta)) * Game.subs()

func level(p: Dictionary, key: String) -> int:
	if not p.get("colony"): return 0
	return int(p.colony.surface.get(key, 0)) + int(p.colony.orbit.get(key, 0))
func sys_level(s: Dictionary, key: String) -> int:
	var t := 0
	for p in s.planets: t += level(p, key)
	return t

func found(sys_id: int, p_idx: int, owner: String, surface: Dictionary = {}, orbit: Dictionary = {}) -> Dictionary:
	var s: Dictionary = G.systems[sys_id]
	var p: Dictionary = s.planets[p_idx]
	p.colony = {"founded": G.cycle, "surface": surface.duplicate(), "orbit": orbit.duplicate(), "build": []}
	if s.owner != owner:
		s.owner = owner
		s.garrison = 0
	s.garrison = max_garrison(s)
	return p

# Habitability cost multiplier for a layer of a planet.
func hab_mult(p: Dictionary, layer: String = "surface") -> float: return D.habitability[str(p.hab)][layer]

# Settling another planet in a system you hold: base × habitability factor × distance from the capital.
func settle_cost(p: Dictionary, sys_id = null) -> Dictionary:
	var m := colony_mult(p, sys_id)
	var out := {}
	for k in D.settleCost: out[k] = ceil(D.settleCost[k] * State.diff().costMult * m)
	return out

func sys_of(p: Dictionary):
	for s in G.systems:
		for q in s.planets:
			if is_same(q, p): return s
	return null

# Hyperlane hops from the capital's system; 0 for the home system.
func hops_from_capital(sys_id) -> int:
	if sys_id == null or sys_id == G.homeId: return 0
	var pth = U.path(G.homeId, sys_id, func(_n): return true)
	return pth.size() if pth != null else 0

# A colony's price factor: habitability (DATA.colonize.hab) × distance (DATA.colonyDistance).
func colony_mult(p: Dictionary, sys_id = null) -> float:
	if sys_id == null:
		var s = sys_of(p)
		sys_id = s.id if s else null
	var h: float = D.colonize.hab.get(str(p.hab), 1.0)
	var Dd: Dictionary = D.colonyDistance
	return h * min(Dd.max, 1.0 + Dd.perHop * hops_from_capital(sys_id))

func settle(sys_id: int, p_idx: int) -> bool:
	var s: Dictionary = G.systems[sys_id]
	var p: Dictionary = s.planets[p_idx]
	if s.owner != "player" or p.colony: return false
	var cost := settle_cost(p, sys_id)
	if not can_afford(cost): return false
	pay(cost)
	found(sys_id, p_idx, "player")
	Log.add("Settlers land on %s." % planet_name(s, p), "good")
	Audio.voice("colony")
	return true

func max_garrison(s: Dictionary) -> int:
	var mod: float = State.mods().bastion if s.owner == "player" else 1.0 + G.cycle / 60.0
	return int(round((20 + sys_level(s, "bastion") * 25 + sys_level(s, "platform") * 15) * mod))

func defense_atk(s: Dictionary) -> float:
	if not s.owner: return 0.0
	var mod: float = State.mods().bastion if s.owner == "player" else 1.0 + G.cycle / 80.0
	return (sys_level(s, "bastion") * 6 + sys_level(s, "platform") * 10) * mod

# Cost multiplier for building a level: +15 % of base per level up to level 5, then doubling every level.
func level_mult(lv: int) -> float:
	var c: Dictionary = D.levelCost
	if lv <= c.softCap: return 1.0 + c.perLevel * (lv - 1)
	return (1.0 + c.perLevel * (c.softCap - 1)) * pow(c.expBase, lv - c.softCap)

func build_cost(p: Dictionary, layer: String, key: String) -> Dictionary:
	var def: Dictionary = D.buildings[key]
	var nxt: int = (int(p.colony[layer].get(key, 0)) if p.get("colony") else 0) + 1
	var m: float = hab_mult(p, layer) * level_mult(nxt) * State.diff().costMult
	var out := {}
	for k in def.cost: out[k] = ceil(def.cost[k] * m)
	return out

func can_afford(cost: Dictionary) -> bool:
	for k in cost:
		if G.res.get(k, 0.0) < cost[k]: return false
	return true
func pay(cost: Dictionary) -> void:
	for k in cost: G.res[k] -= cost[k]

func gathers_here(p: Dictionary, def: Dictionary) -> bool:
	return Economy.rating(p, def.gathers) > 0 or (def.has("also") and Economy.rating(p, def.also) > 0)

# Why a building can't be built right now, or "" if it can.
func blocker(p: Dictionary, layer: String, key: String) -> String:
	var def: Dictionary = D.buildings[key]
	if not def.layers.has(layer): return "Wrong layer"
	if constructing(p, layer, key): return "Under construction"
	if not (p.colony[layer].get(key, 0) > 0) and slots_used(p, layer) >= slots(p, layer): return "No free %s slots" % layer
	if def.has("gathers") and not gathers_here(p, def): return "Nothing to gather here"
	if not can_afford(build_cost(p, layer, key)): return "Not enough resources"
	return ""

# How a build or upgrade would ration production: while the site draws and once the new level is online.
func build_effect(p: Dictionary, layer: String, key: String):
	var now: float = Economy.caps().eff
	p.colony.build.append({"layer": layer, "key": key, "eta": 1, "total": 1, "probe": true})
	var during: float = Economy.caps().eff
	p.colony.build.pop_back()
	var lv: int = p.colony[layer].get(key, 0)
	p.colony[layer][key] = lv + 1
	var after: float = Economy.caps().eff
	if lv == 0: p.colony[layer].erase(key)
	else: p.colony[layer][key] = lv
	return {"now": now, "during": during, "after": after} if during < now - 1e-9 or after < now - 1e-9 else null

func project_effect(s: Dictionary):
	var now: float = Economy.caps().eff
	if not s.get("projectBuild"): s.projectBuild = []
	s.projectBuild.append({"key": "_probe", "eta": 1, "total": 1})
	var during: float = Economy.caps().eff
	s.projectBuild.pop_back()
	return {"now": now, "during": during, "after": now} if during < now - 1e-9 else null

func build(r: String, layer: String, key: String) -> bool:
	var sp := get_ref(r)
	var s = sp.s
	var p = sp.p
	if not p or not p.colony or s.owner != "player" or blocker(p, layer, key) != "": return false
	pay(build_cost(p, layer, key))
	var n: int = D.construction.cycles
	var lv: int = p.colony[layer].get(key, 0) + 1
	p.colony.build.append({"layer": layer, "key": key, "eta": n, "total": n, "due": due_in(n)})
	Audio.sfx("construct")
	var at := ready_at(p.colony.build[-1])
	Log.add("Construction begins: %s %s(%s) on %s, ready on Cycle %d · %d." % [D.buildings[key].name, ("level %d " % lv) if lv > 1 else "", D.layers[layer], planet_name(s, p), at[0], at[1]])
	return true

# Everything paid for a building so far: the price of each level from 1 up to its current level.
func invested(p: Dictionary, layer: String, key: String) -> Dictionary:
	var def: Dictionary = D.buildings[key]
	var lv: int = p.colony[layer].get(key, 0) if p.get("colony") else 0
	var h: float = hab_mult(p, layer) * State.diff().costMult
	var out := {}
	for i in range(1, lv + 1):
		for k in def.cost: out[k] = out.get(k, 0.0) + ceil(def.cost[k] * h * level_mult(i))
	return out

func demolish_refund(p: Dictionary, layer: String, key: String) -> Dictionary:
	var out := {}
	var inv := invested(p, layer, key)
	for k in inv:
		var v: float = floor(inv[k] * D.demolishRefund)
		if v > 0: out[k] = v
	return out

# What the empire would look like without this building: capacities it would leave short, and production afterwards.
func demolish_effect(p: Dictionary, layer: String, key: String) -> Dictionary:
	var before: Dictionary = Economy.caps()
	var lv: int = p.colony[layer][key]
	p.colony[layer][key] = 0
	var after: Dictionary = Economy.caps()
	p.colony[layer][key] = lv
	var short := []
	for k in D.capacities:
		if after[k].used > after[k].cap + 1e-9 and after[k].free < before[k].free - 1e-9: short.append(k)
	return {"short": short, "eff": after.eff, "effBefore": before.eff}

func demolish(r: String, layer: String, key: String) -> bool:
	var sp := get_ref(r)
	var s = sp.s
	var p = sp.p
	if not p or not p.colony or s.owner != "player" or not (p.colony[layer].get(key, 0) > 0) or constructing(p, layer, key): return false
	var refund := demolish_refund(p, layer, key)
	var lv: int = p.colony[layer][key]
	for k in refund: G.res[k] = G.res.get(k, 0.0) + refund[k]
	p.colony[layer].erase(key)
	if key == "bastion" or key == "platform": s.garrison = mini(s.garrison, max_garrison(s))
	var parts := []
	for k in refund: parts.append("%d %s" % [refund[k], D.resources[k].name])
	Log.add("%s Lv %d (%s) demolished on %s. Salvaged %s." % [D.buildings[key].name, lv, D.layers[layer], planet_name(s, p), ", ".join(parts) if parts.size() else "nothing"])
	return true

# Group a building type for the Buildings screen.
func group(key: String) -> String:
	var d: Dictionary = D.buildings[key]
	if d.has("gathers"): return "Gathering"
	if d.has("refines"): return "Refining"
	for v in d.get("cap", {}).values():
		if v < 0: return "Power, habitation & compute"
	return "Research, finance, ships & defense"

# How much one more level would produce at this colony layer (relative; used to pick the best spot).
func placement_value(p: Dictionary, layer: String, key: String) -> float:
	var d: Dictionary = D.buildings[key]
	var m := Planets.mult(p)
	var st: Dictionary = D.starClasses[p.get("star", "G")]
	if d.has("gathers"):
		var size: float = D.planetSizes[p.size].yield
		var v := 0.0
		for res in [d.gathers, d.get("also")]:
			if res: v += Economy.rating(p, res) * size * st.get("mult", {}).get(res, 1.0)
		return v
	for k in d.get("cap", {}):
		if d.cap[k] < 0: return m.get(k, 1.0) * (st.solar if d.get("solar") else 1.0)
	return 1.0

# Every colony layer where this building could get one more level, with cost and what stops it.
func placements(key: String) -> Array:
	var def: Dictionary = D.buildings[key]
	var out := []
	for sp in player_planets():
		var s: Dictionary = sp.s
		var p: Dictionary = sp.p
		for layer in def.layers:
			if not slots(p, layer): continue
			var lv: int = p.colony[layer].get(key, 0)
			if not lv and slots_used(p, layer) >= slots(p, layer): continue
			if def.has("gathers") and not gathers_here(p, def): continue
			var cost := build_cost(p, layer, key)
			var value := placement_value(p, layer, key)
			var price: float = U.sum(cost.values())
			out.append({"s": s, "p": p, "layer": layer, "lvl": lv, "cost": cost, "value": value, "score": value / max(1.0, price), "ref": ref(s, p), "why": blocker(p, layer, key)})
	out.sort_custom(func(a, b): return a.score > b.score if a.score != b.score else a.lvl > b.lvl)
	return out

func best(key: String):
	var all := placements(key)
	for x in all:
		if x.why == "": return x
	return all[0] if all.size() else null

func build_auto(key: String) -> bool:
	if not Research.econ_ai(): return false
	var b = best(key)
	if not b or b.why != "": return false
	return build(b.ref, b.layer, key)

# Where a building type stands: total levels and the colonies it is on.
func holdings(key: String) -> Dictionary:
	var list := []
	var total := 0
	for sp in player_planets():
		for layer in LAYERS:
			var lv: int = sp.p.colony[layer].get(key, 0)
			if lv:
				list.append({"s": sp.s, "p": sp.p, "layer": layer, "lvl": lv, "ref": ref(sp.s, sp.p)})
				total += lv
	return {"levels": total, "list": list}

# Capture: every colony in the system changes hands, buildings are damaged, the garrison is reset.
func capture(sys_id: int, new_owner: String):
	var s: Dictionary = G.systems[sys_id]
	var old = s.owner
	for p in s.planets:
		if p.colony:
			for layer in LAYERS:
				for k in p.colony[layer]: p.colony[layer][k] = maxi(0, p.colony[layer][k] - 1)
			p.colony.build = []
	s.projectBuild = []
	s.owner = new_owner
	s.garrison = int(round(max_garrison(s) * 0.3))
	return old

func player_systems() -> Array: return G.systems.filter(func(s): return s.owner == "player")

# ---- system projects (DATA.systemProjects): one per system ----
func project_power(s: Dictionary, key: String) -> float:
	return D.systemProjects[key].get("power", 0.0) * D.starClasses[s.star].solar * State.mods().get("power", 1.0)
func project_cost(key: String) -> Dictionary: return State.cost(D.systemProjects[key].cost)
func project_slots_used(s: Dictionary) -> int:
	var n := 0
	for v in s.get("projects", {}).values():
		if v: n += 1
	return n + s.get("projectBuild", []).size()
func project_blocker(s: Dictionary, key: String) -> String:
	if s.owner != "player": return "Not your system"
	if s.get("projects", {}).get(key): return "Already built"
	if s.get("projectBuild", []).any(func(c): return c.key == key): return "Under construction"
	if project_slots_used(s) >= D.systemSlots: return "No free project slot"
	if not can_afford(project_cost(key)): return "Not enough resources"
	return ""
func build_project(sys_id: int, key: String) -> bool:
	var s: Dictionary = G.systems[sys_id]
	if project_blocker(s, key) != "": return false
	pay(project_cost(key))
	var n: int = D.systemProjects[key].cycles
	if not s.get("projectBuild"): s.projectBuild = []
	s.projectBuild.append({"key": key, "eta": n, "total": n, "due": due_in(n)})
	Audio.sfx("construct")
	var at := ready_at(s.projectBuild[-1])
	Log.add("Construction begins: %s around %s, ready on Cycle %d · %d." % [D.systemProjects[key].name, s.name, at[0], at[1]])
	return true

func player_planets() -> Array:
	var out := []
	for s in player_systems():
		for p in s.planets:
			if p.colony: out.append({"s": s, "p": p})
	return out
func yards() -> Array: return player_planets().filter(func(sp): return sp.p.colony.orbit.get("shipyard", 0) > 0)
