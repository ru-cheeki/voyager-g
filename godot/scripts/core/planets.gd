# Voyager — planet classification: composition × size × temperature → class, habitability, slots, bonuses (js/planets.js).
extends Node

var D: Dictionary:
	get: return DB.D

func class_key(p: Dictionary) -> String: return p.comp + "_" + p.temp
func cls(p: Dictionary) -> Dictionary: return D.planetClasses[class_key(p)]

# e.g. "Large Ocean World", "Hot Gas Giant" (giants don't repeat their size)
func label(p: Dictionary) -> String:
	var s: String = ("" if p.size == "giant" else D.planetSizes[p.size].name + " ") + cls(p).name
	if p.get("deposit"): s += " · " + D.deposits[p.deposit].name
	return s

func factors(p: Dictionary) -> String:
	return "%s · %s · %s" % [D.compositions[p.comp].name, D.planetSizes[p.size].name, D.temperatures[p.temp].name]

# Capacity and resource bonuses from composition, temperature and the star, combined.
func mult(p: Dictionary) -> Dictionary:
	var out := {}
	var st: Dictionary = D.starClasses[p.get("star", "G")]
	for src in [D.compositions[p.comp].mult, D.temperatures[p.temp].mult, st.get("mult", {})]:
		for k in src:
			out[k] = round(out.get(k, 1.0) * src[k] * 100.0) / 100.0
	for k in out.keys():
		if out[k] == 1.0: out.erase(k)
	return out

func slots(size: String, hab: int) -> Dictionary:
	var base: Dictionary = D.planetSizes[size].slots
	return {"surface": 0 if hab <= 1 else int(base.surface), "orbit": int(base.orbit)}

# Build a planet from its three factors. hab can be forced (e.g. the capital); -1 = roll it.
func make(idx: int, comp: String, size: String, temp: String, hab: int = -1, star: String = "G") -> Dictionary:
	var c: Dictionary = D.planetClasses[comp + "_" + temp]
	if hab < 0:
		hab = clampi(randi_range(int(c.hab[0]), int(c.hab[1])) + int(D.planetSizes[size].get("habMod", 0)) + int(D.starClasses[star].habMod), 1, 5)
	return {"idx": idx, "comp": comp, "size": size, "temp": temp, "hab": hab, "star": star, "colony": null, "slots": slots(size, hab)}

# Weighted pick from {key: weight}.
func weighted(table: Dictionary) -> String:
	var total := 0.0
	for k in table: total += table[k]
	var r := randf() * total
	for k in table:
		r -= table[k]
		if r <= 0: return k
	return table.keys()[0]

func random(idx: int, star: String = "G") -> Dictionary:
	var bias: Dictionary = D.starClasses[star].temps
	var table := {}
	for k in D.planetClasses:
		table[k] = D.planetClasses[k].weight * bias.get(k.split("_")[1], 1.0)
	var ct := weighted(table).split("_")
	var size: String = U.pick(D.compositions[ct[0]].sizes)
	return make(idx, ct[0], size, ct[1], -1, star)
