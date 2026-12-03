# Voyager — capacities and per-Cycle production (js/economy.js: Economy).
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

const GATHERED := ["metal", "rare", "organics"]
const PRODUCED := ["metal", "rare", "organics", "electronics", "chemicals", "research", "crypto"]

# Rating 0–3 of a planet for a gathered resource (dwarfs get +1 Rare Minerals; deposits add their bonus).
func rating(p: Dictionary, res: String) -> float:
	var r: float = Planets.cls(p).yields.get(res, 0.0)
	var dep: float = D.deposits[res].bonus if p.get("deposit") == res else 0.0
	return r + dep + (D.planetSizes[p.size].get("rareBonus", 0.0) if res == "rare" else 0.0)

# What a planet provides and uses: { power: { give, use }, ... }
func planet_caps(p: Dictionary) -> Dictionary:
	var m := State.mods()
	var t := Planets.mult(p)
	var solar: float = D.starClasses[p.get("star", "G")].solar
	var out := {}
	for k in D.capacities: out[k] = {"give": float(D.capacities[k].base), "use": 0.0, "building": 0.0}
	out.power.give *= solar
	for layer in Colonies.LAYERS:
		for key in p.colony[layer]:
			var lv: int = p.colony[layer][key]
			var d = D.buildings.get(key)
			if not d or not lv: continue
			for k in d.get("cap", {}):
				var v: float = d.cap[k]
				if v < 0: out[k].give += -v * lv * (solar if d.get("solar") else 1.0)
				else: out[k].use += v * lv
	for k in out: out[k].give *= t.get(k, 1.0) * m.get(k, 1.0)
	for c in p.colony.get("build", []):
		for k in D.construction.cap:
			out[k].use += D.construction.cap[k]
			out[k].building += D.construction.cap[k]
	return out

# Empire-wide capacities. eff = rationing factor when any capacity is over its cap.
func caps() -> Dictionary:
	var out := {}
	for k in D.capacities: out[k] = {"cap": 0.0, "used": 0.0, "buildings": 0.0, "ships": 0.0, "ai": 0.0, "free": 0.0}
	for sp in Colonies.player_planets():
		var c := planet_caps(sp.p)
		for k in c:
			out[k].cap += c[k].give
			out[k].buildings += c[k].use
	for s in Colonies.player_systems():
		for key in s.get("projects", {}):
			if s.projects[key]: out.power.cap += Colonies.project_power(s, key)
		for c in s.get("projectBuild", []):
			for k in D.construction.cap: out[k].buildings += D.construction.cap[k]
	out.compute.ai = Research.econ_ai_compute() + Research.combat_ai_compute()
	var eff := 1.0
	for k in D.capacities:
		out[k].used = out[k].buildings + out[k].ships + out[k].ai
		out[k].free = out[k].cap - out[k].used
		if out[k].used > out[k].cap: eff = min(eff, out[k].cap / out[k].used if out[k].used > 0 else 1.0)
	out.eff = max(D.minEfficiency, eff)
	return out

# Who makes and who uses a resource ('res:metal') or a capacity ('cap:power'), per Cycle, for the hover cards.
func breakdown(key: String) -> Dictionary:
	var kk := key.split(":")
	var kind := kk[0]
	var k := kk[1]
	var plus := []
	var minus := []
	if kind == "res":
		var eff: float = caps().eff
		for sp in Colonies.player_planets():
			var y := planet_yield(sp.p, eff)
			var name := Colonies.planet_name(sp.s, sp.p)
			if y.get(k, 0.0) > 0.004: plus.append([name, y[k]])
			if y.inputs.get(k, 0.0) > 0.004: minus.append([name + " · refining", y.inputs[k]])
		var up := Ships.upkeep()
		if k == "metal" and up: minus.append(["Fleet upkeep", up])
		if k == "chemicals" and up: minus.append(["Fleet upkeep", up * D.upkeep.chemShare])
		if k == "research" and G.researching and D.techs.has(G.researching):
			var left: float = Research.cost(G.researching) - G.researchProgress
			minus.append(["Project: " + D.techs[G.researching].name, min(left, net().research + G.res.research)])
	elif kind == "cap":
		var by_type := {}
		for sp in Colonies.player_planets():
			plus.append([Colonies.planet_name(sp.s, sp.p), planet_caps(sp.p)[k].give])
			for layer in Colonies.LAYERS:
				for b in sp.p.colony[layer]:
					var lv: int = sp.p.colony[layer][b]
					var v: float = D.buildings[b].get("cap", {}).get(k, 0.0)
					if v > 0 and lv: by_type[D.buildings[b].name] = by_type.get(D.buildings[b].name, 0.0) + v * lv
			for c in sp.p.colony.get("build", []):
				if D.construction.cap.has(k): by_type["Construction sites"] = by_type.get("Construction sites", 0.0) + D.construction.cap[k]
		for s in Colonies.player_systems():
			for pk in s.get("projects", {}):
				if s.projects[pk] and k == "power": plus.append(["%s · %s" % [D.systemProjects[pk].name, s.name], Colonies.project_power(s, pk)])
			for c in s.get("projectBuild", []):
				if D.construction.cap.has(k): by_type["Construction sites"] = by_type.get("Construction sites", 0.0) + D.construction.cap[k]
		for n in by_type: minus.append([n, by_type[n]])
		if k == "compute" and Research.econ_ai(): minus.append(["Economy AI", Research.econ_ai_compute()])
		if k == "compute" and Research.combat_ai(): minus.append(["Combat AI", Research.combat_ai_compute()])
	var srt := func(a: Array) -> Array:
		var f := a.filter(func(x): return x[1] > 0.004)
		f.sort_custom(func(x, y): return x[1] > y[1])
		return f
	return {"plus": srt.call(plus), "minus": srt.call(minus)}

func cap_shortfall(need: Dictionary = {}):
	var c := caps()
	for k in need:
		if need[k] > 0 and c[k].free < need[k] - 1e-9: return k
	return null

# Output of one planet per Cycle. eff = rationing factor. Refinery inputs are reported in `inputs`.
func planet_yield(p: Dictionary, eff: float = 1.0) -> Dictionary:
	var m := State.mods()
	var st: Dictionary = D.starClasses[p.get("star", "G")]
	var size: float = D.planetSizes[p.size].yield
	var k: float = m.all * eff
	var out := {"metal": 0.0, "rare": 0.0, "organics": 0.0, "electronics": 0.0, "chemicals": 0.0, "research": 0.0, "crypto": 0.0, "inputs": {"metal": 0.0, "rare": 0.0, "organics": 0.0}}
	for res in GATHERED:
		var lv := 0
		for key in D.buildings:
			var d: Dictionary = D.buildings[key]
			if d.get("gathers") == res or d.get("also") == res: lv += Colonies.level(p, key)
		var g2: Dictionary = D.gather[res]
		out[res] = rating(p, res) * size * (g2.base + g2.perLevel * lv) * m.get(res, 1.0) * st.get("mult", {}).get(res, 1.0) * k
	for key in D.buildings:
		var d: Dictionary = D.buildings[key]
		var lv := Colonies.level(p, key)
		if not d.has("refines") or not lv: continue
		out[d.refines.out] += d.refines.amount * lv * m.get(d.refines.out, 1.0) * k
		for r in d.refines["in"]: out.inputs[r] += d.refines["in"][r] * lv * eff
	out.research = (Colonies.level(p, "lab") * 2 + (1 if p.colony.get("capital") else 0)) * m.research * k
	for key in D.buildings:
		var d: Dictionary = D.buildings[key]
		if d.has("crypto"): out.crypto += d.crypto * Colonies.level(p, key) * k
	return out

func income() -> Dictionary:
	var c := caps()
	var out := {"metal": 0.0, "rare": 0.0, "organics": 0.0, "electronics": 0.0, "chemicals": 0.0, "research": 0.0, "crypto": 0.0, "inputs": {"metal": 0.0, "rare": 0.0, "organics": 0.0}, "caps": c}
	for sp in Colonies.player_planets():
		var y := planet_yield(sp.p, c.eff)
		for k in PRODUCED: out[k] += y[k]
		for k in y.inputs: out.inputs[k] += y.inputs[k]
	return out

# Net change per Cycle as shown in the UI (assumes refineries get their inputs).
func net() -> Dictionary:
	var i := income()
	var up := Ships.upkeep()
	return {"metal": i.metal - i.inputs.metal - up, "rare": i.rare - i.inputs.rare, "organics": i.organics - i.inputs.organics,
		"electronics": i.electronics, "chemicals": i.chemicals - up * D.upkeep.chemShare, "research": i.research, "crypto": i.crypto, "caps": i.caps, "upkeep": up}

# One Statistics snapshot per Cycle: the net change per Cycle and the stockpiles at the end of it.
func record() -> void:
	var n := net()
	var snap := {"c": G.cycle, "net": {}, "res": {}}
	for k in D.resources:
		snap.net[k] = round(n.get(k, 0.0) * 100.0) / 100.0
		snap.res[k] = round(G.res.get(k, 0.0) * 100.0) / 100.0
	var top := Ships.best_fleet(Ships.all())
	snap.emp = {"fleet": round(Ships.group_power(top)), "threat": null if G.get("threatLevel") == null else round(G.threatLevel), "colonies": Colonies.player_planets().size(), "upkeep": round(Ships.upkeep() * 10.0) / 10.0}
	G.history.append(snap)
	if G.history.size() > D.config.historyMax: G.history = G.history.slice(G.history.size() - int(D.config.historyMax))

func tick() -> void:
	Colonies.tick_build()
	var inc := income()
	for k in ["metal", "rare", "organics", "research", "crypto"]: G.res[k] += inc[k]
	# Refineries and chemical plants run as far as the stockpile allows.
	var need: Dictionary = inc.inputs
	var ratio := 1.0
	for k in need:
		if need[k] > 0: ratio = min(ratio, G.res[k] / need[k])
	if inc.electronics + inc.chemicals > 0:
		G.res.electronics += inc.electronics * ratio
		G.res.chemicals += inc.chemicals * ratio
		for k in need: G.res[k] -= need[k] * ratio
		if ratio < 1 and G.cycle % 5 == 0: Log.add("Refineries stall: not enough Metals, Organics or Rare Minerals to feed them.", "bad")
	var c: Dictionary = inc.caps
	if c.eff < 1 and G.cycle % 3 == 0:
		var over := []
		for k in D.capacities:
			if c[k].used > c[k].cap: over.append("%s %d/%d" % [D.capacities[k].name, round(c[k].used), round(c[k].cap)])
		Log.add("Rationing! Over capacity: %s. Production is down to %d%%." % [", ".join(over), round(c.eff * 100)], "bad")
	# Ship upkeep: Metals, plus DATA.upkeep.chemShare as much Chemicals.
	var up := Ships.upkeep()
	if up > 0:
		var short: bool = G.res.metal < up or G.res.chemicals < up * D.upkeep.chemShare
		G.res.metal = max(0.0, G.res.metal - up)
		G.res.chemicals = max(0.0, G.res.chemicals - up * D.upkeep.chemShare)
		if short and G.cycle % 5 == 0: Log.add("The fleet's upkeep cannot be fully paid. Crews go hungry; nothing gets repaired.", "bad")
		G.unpaid = short
	else:
		G.unpaid = false
