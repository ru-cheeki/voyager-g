# Voyager — ships as cards: the build gacha, weapons, the hangar, the armory, fleets, blueprints, graveyard (js/ships.js).
# G.ships {id: ship} every ship the Covenant owns · G.fleets [{id, name, ships: [shipId], mission, officer}] · G.armory [weapon]
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func rarity_order() -> Array: return D.shipRarities.keys()
func rarity_idx(r: String) -> int: return rarity_order().find(r)

# Buildable hull types of a size.
func types_of(size: String) -> Array:
	return D.shipTypes.keys().filter(func(k): var t: Dictionary = D.shipTypes[k]; return t.size == size and not t.get("monster") and not t.get("structure"))

# ---------- rolling ----------
# The odds rollRarity gives each rarity for a bias (better rarities filled first, Omega down).
func rarity_odds(bias: float = 0.0) -> Dictionary:
	var out := {}
	var acc := 0.0
	var keys := rarity_order()
	keys.reverse()
	for k in keys:
		var nxt: float = acc + D.shipRarities[k].rate * (1.0 if k == "normal" else 1.0 + bias)
		out[k] = max(0.0, min(1.0, nxt) - min(1.0, acc))
		acc = nxt
	out.normal += max(0.0, 1.0 - min(1.0, acc))
	return out

func roll_rarity(bias: float = 0.0) -> String:
	var keys := rarity_order()
	keys.reverse()
	var r := randf()
	var acc := 0.0
	for k in keys:
		acc += D.shipRarities[k].rate * (1.0 if k == "normal" else 1.0 + bias)
		if r < acc: return k
	return "normal"

func roll(mean: float, key: String) -> float: return U.gauss(mean, mean * D.statSpread[key]) if mean > 0 else 0.0

# What a special weapon counts for in fleet power.
func weapon_value(w: Dictionary) -> float:
	var m: Dictionary = D.weaponModels.get(w.model, {})
	return m.get("value", 0.0) * D.sizes[w.size].weaponDmg * D.shipRarities.get(w.rarity, {"mult": 1.0}).mult

# A weapon for a ship of the given size. kind_bias: 'physical' | 'energy' | ''.
func make_weapon(size: String, rarity: String = "normal", kind_bias: String = "", model_key: String = "") -> Dictionary:
	if model_key == "":
		var ri := rarity_idx(rarity)
		var allowed: Array = D.weaponModels.keys().filter(func(k): var m: Dictionary = D.weaponModels[k]; return m.weight > 0 and rarity_idx(m.get("from", "normal")) <= ri)
		var pool: Array = allowed.filter(func(k): return kind_bias == "" or randf() < 0.25 or D.weaponModels[k].kind == kind_bias)
		if pool.is_empty(): pool = allowed
		var total := 0.0
		for k in pool: total += D.weaponModels[k].weight
		var r := randf() * total
		model_key = pool[-1]
		for k in pool:
			r -= D.weaponModels[k].weight
			if r <= 0:
				model_key = k
				break
	var m: Dictionary = D.weaponModels[model_key]
	var rar: Dictionary = D.shipRarities[rarity]
	G.nextWeaponId += 1
	return {"id": "w%d" % (G.nextWeaponId - 1), "model": model_key, "name": m.name, "kind": m.kind, "size": size, "rarity": rarity,
		"dmg": 0 if m.kind == "special" else maxi(1, int(round(roll(D.sizes[size].weaponDmg * m.dmg * rar.mult, "dmg")))),
		"cd": int(m.cd), "acc": float(m.acc)}

# A grim name no Covenant ship carries right now (numbered once all are taken).
func fresh_name() -> String:
	var used := {}
	for s in G.get("ships", {}).values(): used[s.name] = true
	var free: Array = D.shipNames.filter(func(n): return not used.has(n))
	if free.size(): return U.pick(free)
	var n := 2
	var base: String = U.pick(D.shipNames)
	while used.has("%s %d" % [base, n]): n += 1
	return "%s %d" % [base, n]

# A new ship card. opts: { rarity, owner, kindBias, bias, name }
func make(type: String, opts: Dictionary = {}) -> Dictionary:
	var t: Dictionary = D.shipTypes[type]
	var rarity: String = opts.get("rarity", "") if opts.get("rarity", "") else roll_rarity(opts.get("bias", 0.0))
	var rar: Dictionary = D.shipRarities[rarity]
	var mult: float = rar.mult
	var nslots: int = mini(3, int(t.slots) + (1 if rar.get("extraSlot") else 0))
	var mean := {"shield": t.shield * mult, "hull": t.hull * mult, "speed": t.speed * (1 + (mult - 1) * 0.5), "maneuver": t.maneuver * (1 + (mult - 1) * 0.5)}
	var r := {
		"shield": maxi(0, int(round(roll(mean.shield, "shield")))),
		"hull": maxi(1, int(round(roll(mean.hull, "hull")))),
		"speed": maxi(1, int(round(roll(mean.speed, "speed")))),
		"maneuver": clampi(int(round(roll(mean.maneuver, "maneuver"))), 0, 60),
	}
	var parts := []
	for k in mean:
		if mean[k] > 0: parts.append(r[k] / mean[k])
	var quality: float = U.sum(parts) / parts.size()
	G.nextShipId += 1
	var ship := {
		"id": "s%d" % (G.nextShipId - 1), "type": type, "size": t.size, "rarity": rarity, "owner": opts.get("owner", "player"),
		"name": opts.get("name", "") if opts.get("name", "") else (t.name if t.get("monster") or t.get("structure") else fresh_name()),
		"shield": r.shield, "hull": r.hull, "speed": r.speed, "maneuver": r.maneuver,
		"quality": int(round(quality * 100)), "upkeep": 0.0, "weapons": [],
		"variant": randi_range(0, DB.ship_variants.get(type, 1) - 1), "built": G.cycle,
		"upkeepRoll": clamp(U.gauss(1, D.upkeep.spread), 0.7, 1.3), "maint": 0,
	}
	ship.hullNow = ship.hull
	if t.get("monster"):
		for i in nslots: ship.weapons.append(make_weapon(t.size, rarity, "", "spit" if i % 2 else "claws"))
	else:
		for i in nslots:
			# special weapons: at most one per ship, and never in the first slot, so every ship has a gun
			var w := make_weapon(t.size, rarity, opts.get("kindBias", ""))
			var guard := 0
			while w.kind == "special" and (i == 0 or ship.weapons.any(func(x): return x and x.kind == "special")) and guard < 30:
				guard += 1
				w = make_weapon(t.size, rarity, opts.get("kindBias", ""))
			ship.weapons.append(w)
	ship.upkeep = roll_upkeep(ship)
	return ship

# A system's Planetary Defenses: Bastion and Defense Platform levels over all its colonies, and the strength multiplier.
func defense_levels(s: Dictionary) -> Dictionary:
	var bastion := 0
	var platform := 0
	for p in s.planets:
		if p.colony:
			bastion += int(p.colony.surface.get("bastion", 0))
			platform += int(p.colony.orbit.get("platform", 0))
	if s.owner == "player" and s.planets.any(func(p): return p.colony and p.colony.get("capital")):
		bastion += 1
		platform += 1
	return {"bastion": bastion, "platform": platform, "m": State.mods().bastion if s.owner == "player" else 1.0 + G.cycle / 100.0}

func defense_stats(s: Dictionary):
	var dl := defense_levels(s)
	if not dl.bastion and not dl.platform: return null
	var gun := func(key: String, lv: int) -> int: return int(round(D.sizes.M.weaponDmg * D.weaponModels[key].dmg * (0.8 + 0.25 * lv) * dl.m)) if lv else 0
	return {"bastion": dl.bastion, "platform": dl.platform, "shield": int(round((10 + 18 * dl.platform) * dl.m)), "hull": int(round((20 + 30 * dl.bastion) * dl.m)),
		"battery": gun.call("battery", dl.bastion), "lance": gun.call("lance", dl.platform)}

func defense_card(s: Dictionary):
	var dl := defense_levels(s)
	if not dl.bastion and not dl.platform: return null
	var d := make("defense", {"rarity": "normal", "owner": s.owner, "name": "Defenses of " + s.name})
	d.weapons = []
	d.shield = int(round((10 + 18 * dl.platform) * dl.m))
	d.hull = int(round((20 + 30 * dl.bastion) * dl.m))
	d.hullNow = d.hull
	if dl.bastion:
		var w := make_weapon("M", "normal", "", "battery")
		w.dmg = int(round(w.dmg * (0.8 + 0.25 * dl.bastion) * dl.m))
		d.weapons.append(w)
	if dl.platform:
		var w := make_weapon("M", "normal", "", "lance")
		w.dmg = int(round(w.dmg * (0.8 + 0.25 * dl.platform) * dl.m))
		d.weapons.append(w)
	return d

# ---------- reading ----------
func get_ship(id) : return G.ships.get(id)
func all() -> Array: return G.ships.values()
func fleet_of(id):
	for f in G.fleets:
		if f.ships.has(id): return f
	return null
func hangar() -> Array: return all().filter(func(s): return fleet_of(s.id) == null)
func hangar_cap() -> int:
	var t := 0
	for sp in Colonies.yards(): t += int(D.hangar.base + D.hangar.perLevel * (sp.p.colony.orbit.shipyard - 1))
	return t
func hangar_free() -> int: return hangar_cap() - hangar().size()
func fleet(id):
	for f in G.fleets:
		if f.id == int(id): return f
	return null
func fleet_ships(f: Dictionary) -> Array:
	var out := []
	for id in f.ships:
		if G.ships.has(id): out.append(G.ships[id])
	return out
# ---- fleet space ----
func slots_of(s) -> int:
	var z = s if s is String else (s.size if s is Dictionary else "")
	return int(D.sizes[z].slots) if D.sizes.has(z) else 2
func slots_used(list: Array) -> int:
	var t := 0
	for s in list:
		if s is Dictionary: t += slots_of(s)
		elif D.sizes.has(s): t += slots_of(s)
		elif G.ships.has(s): t += slots_of(G.ships[s])
		else: t += 2
	return t
func fits(f, ship) -> bool:
	if not f: return false
	if ship is Dictionary and f.ships.has(ship.id): return true
	return f.ships.size() < D.fleetMax and slots_used(f.ships) + slots_of(ship) <= D.fleetSlots
func fit_fleet(list: Array) -> Array:
	var out := []
	var used := 0
	for s in list:
		var k := slots_of(s)
		if out.size() < D.fleetMax and used + k <= D.fleetSlots:
			out.append(s)
			used += k
	return out
func best_fleet(list: Array) -> Array:
	var l := list.duplicate()
	l.sort_custom(func(a, b): return power(a) > power(b))
	return fit_fleet(l)
func idle_fleets() -> Array: return G.fleets.filter(func(f): return not f.get("mission") and f.ships.size())
func power(s: Dictionary) -> int:
	var dmg := 0.0
	for w in s.weapons:
		if not w: continue
		dmg += weapon_value(w) if w.kind == "special" else w.dmg / (1.0 + w.cd * 0.6)
	return int(round((s.shield + s.hull) * 0.25 + dmg * 2 + s.speed))
func group_power(list: Array) -> float:
	var t := 0.0
	for s in list: t += power(s)
	return t
# ---- officers: one per fleet, stored as fleet.officer ----
func officers() -> Array: return State.officers_def().keys().filter(func(k): return G.get("officers", {}).get(k))
func officer_fleet(key: String):
	for f in G.fleets:
		if f.get("officer") == key: return f
	return null
func assign_officer(key: String, fleet_id: int) -> bool:
	var f = fleet(fleet_id)
	var from = officer_fleet(key)
	if not f or not G.officers.get(key) or f.get("mission") or (from and from.get("mission")): return false
	if from: from.officer = null
	f.officer = key
	var o: Dictionary = State.officers_def()[key]
	Log.add("%s %s takes command of %s." % [o.rank, o.name, f.name])
	return true
func unassign_officer(fleet_id: int) -> bool:
	var f = fleet(fleet_id)
	if not f or f.get("mission") or not f.get("officer"): return false
	f.officer = null
	return true

func upkeep() -> float:
	var t := 0.0
	for s in all(): t += s.upkeep
	return t * max(0.0, State.mods().upkeep)
func roll_upkeep(ship: Dictionary) -> float:
	var t: Dictionary = D.shipTypes[ship.type]
	var u: Dictionary = D.upkeep
	var mult: float = D.shipRarities[ship.rarity].mult
	if ship.get("upkeepRoll") == null: ship.upkeepRoll = clamp(U.gauss(1, u.spread), 0.7, 1.3)
	var v: float = t.upkeep * u.scale * pow(mult, u.rarityExp) * pow(ship.get("quality", 100) / 100.0, u.qualityExp) * ship.upkeepRoll
	return round(v * 100.0) / 100.0
func unlocked(size: String) -> bool:
	var req = D.sizes[size].get("req")
	return not req or Research.level(req) > 0

# ---------- building (the gacha) ----------
func build_cost(size: String) -> Dictionary: return State.cost(D.sizes[size].cost)
func blocker(size: String) -> String:
	if not Colonies.yards().size(): return "No Orbital Shipyard"
	if not unlocked(size): return "Requires " + D.techs[D.sizes[size].req].name
	if not Colonies.can_afford(build_cost(size)): return "Not enough resources"
	if hangar_free() <= 0 and not roomy_fleet(size): return "Hangar full"
	return ""
# A fleet at home that has ships and room for one more of this size.
func roomy_fleet(size = null):
	for x in G.fleets:
		if not x.get("mission") and x.ships.size() and (size == null or fits(x, size)) and (size != null or x.ships.size() < D.fleetMax): return x
	return null
func build(size: String):
	if blocker(size) != "": return null
	Colonies.pay(build_cost(size))
	var pity: Dictionary = G.pity
	var rarity := roll_rarity(build_bias())
	var forced: bool = rarity == "normal" and pity.normals + 1 >= D.pity.hard
	if forced: rarity = "strong"
	pity.normals = pity.normals + 1 if rarity == "normal" else 0
	var ship := make(U.pick(types_of(size)), {"rarity": rarity})
	if forced: Log.add("Pity: after %d Normal hulls in a row, the yard's masters take this one personally. It comes out Strong." % (int(D.pity.hard) - 1), "good")
	ship.paid = build_cost(size)
	G.ships[ship.id] = ship
	G.stats.shipsBuilt = G.stats.get("shipsBuilt", 0) + 1
	var f = roomy_fleet(ship.size)
	if f: f.ships.append(ship.id)
	var rar: Dictionary = D.shipRarities[ship.rarity]
	Log.add("%s %s \"%s\" leaves the slipway%s." % [rar.name, D.shipTypes[ship.type].name, ship.name, (" and joins " + f.name) if f else ""], "" if ship.rarity == "normal" else ("good" if ship.rarity == "strong" else "mythic"))
	var sf := scrap_filter()
	var sf2 := sf.duplicate()
	sf2.fleets = true
	if sf.auto and scrap_matches(ship, sf2):
		scrap_many([ship.id])
		ship.scrapped = true
	return ship

func forge(size: String):
	if not unlocked(size) or not Colonies.can_afford(State.cost(D.forge.cost)): return null
	Colonies.pay(State.cost(D.forge.cost))
	var w := make_weapon(size, roll_rarity())
	Log.add("The forge spits out a %s %s (%s)." % [D.shipRarities[w.rarity].name, w.name, D.sizes[size].name], "" if w.rarity == "normal" else "good")
	armory_add(w)
	return w

# ---------- fleets ----------
func fleet_cap() -> int: return maxi(1, Colonies.yards().size() * int(D.fleetsPerYard))
func fleet_count() -> int: return G.fleets.filter(func(f): return f.ships.size() or f.get("keep")).size()
func can_new_fleet() -> bool: return fleet_count() < fleet_cap()
func new_fleet(name: String = "") -> Dictionary:
	var f := {"id": G.nextFleetId, "name": name if name else fleet_name(), "ships": [], "mission": null, "officer": null}
	G.nextFleetId += 1
	G.fleets.append(f)
	return f
func fleet_name() -> String:
	var used := {}
	for f in G.fleets: used[f.name] = true
	for n in ["Home Guard", "Ash Lance", "Pathfinder", "Grey Vigil", "Bone Choir", "Penance", "Ember Host", "Cold Hand", "Last Light", "Tithe", "Requiem"]:
		if not used.has(n): return n
	return "Battlegroup %d" % G.nextFleetId
# Move a ship into a fleet (or the hangar with fleet_id null). Fleets on a mission can't change.
func assign(ship_id: String, fleet_id) -> bool:
	var ship = G.ships.get(ship_id)
	var from = fleet_of(ship_id)
	if not ship or (from and from.get("mission")): return false
	var to = null if fleet_id == null else fleet(fleet_id)
	if to and (to.get("mission") or not fits(to, ship)): return false
	if not to and from and hangar_free() <= 0: return false
	if from: from.ships.erase(ship_id)
	if to: to.ships.append(ship_id)
	cleanup()
	return true
# Put a ship at a position in a fleet (its lane), pushing the others along. fleet_id null = the hangar.
func place(ship_id: String, fleet_id, pos: int) -> bool:
	var from = fleet_of(ship_id)
	if fleet_id == null: return assign(ship_id, null) if from else true
	var to = fleet(fleet_id)
	if not G.ships.has(ship_id) or not to or to.get("mission") or (from and from.get("mission")): return false
	if not is_same(from, to) and not fits(to, G.ships[ship_id]): return false
	if from: from.ships.erase(ship_id)
	to.ships.insert(clampi(pos, 0, to.ships.size()), ship_id)
	cleanup()
	return true
func cleanup() -> void:
	for f in G.fleets: f.ships = f.ships.filter(func(id): return G.ships.has(id))
	G.fleets = G.fleets.filter(func(f): return f.ships.size() or f.get("keep"))
func shift(ship_id: String, dir: int) -> bool:
	var f = fleet_of(ship_id)
	if not f or f.get("mission"): return false
	var i: int = f.ships.find(ship_id)
	var j := i + dir
	if j < 0 or j >= f.ships.size(): return false
	var tmp = f.ships[i]
	f.ships[i] = f.ships[j]
	f.ships[j] = tmp
	return true
func rename(fleet_id: int, name: String) -> void:
	var f = fleet(fleet_id)
	if f and name: f.name = name.substr(0, 24)

# ---------- weapons ----------
func fit(ship_id: String, slot: int, weapon_id: String) -> bool:
	var ship = G.ships.get(ship_id)
	var f = fleet_of(ship_id)
	if not ship or (f and f.get("mission")): return false
	var i := -1
	for k in G.armory.size():
		if G.armory[k].id == weapon_id: i = k
	if i < 0 or G.armory[i].size != ship.size or fit_blocker(ship, slot, G.armory[i]) != "": return false
	var w = G.armory[i]
	G.armory.remove_at(i)
	while ship.weapons.size() <= slot: ship.weapons.append(null)
	if ship.weapons[slot]: G.armory.append(ship.weapons[slot])
	ship.weapons[slot] = w
	return true
# Take a weapon off into the armory.
func unfit(ship_id: String, slot: int) -> bool:
	var ship = G.ships.get(ship_id)
	var f = fleet_of(ship_id)
	if not ship or (f and f.get("mission")) or slot >= ship.weapons.size() or not ship.weapons[slot]: return false
	G.armory.append(ship.weapons[slot])
	ship.weapons[slot] = null
	return true
func fit_blocker(ship: Dictionary, slot: int, w: Dictionary) -> String:
	if w.kind == "special":
		for k in ship.weapons.size():
			if k != slot and ship.weapons[k] and ship.weapons[k].kind == "special": return "Only one special weapon per ship"
	return ""
func slot_count(ship: Dictionary) -> int:
	return mini(3, int(D.shipTypes[ship.type].slots) + (1 if D.shipRarities[ship.rarity].get("extraSlot") else 0))

func scrap(ship_id: String) -> bool:
	var ship = G.ships.get(ship_id)
	var f = fleet_of(ship_id)
	if not ship or (f and f.get("mission")): return false
	var lost := weapon_count([ship])
	var cost := build_cost(ship.size)
	for k in cost: G.res[k] += floor(cost[k] * D.scrapRefund)
	G.ships.erase(ship_id)
	cleanup()
	var bp = blueprint_roll(ship, D.blueprints.ownChance)
	var wtxt := ""
	if lost: wtxt = ", its weapon with it" if lost == 1 else ", its %d weapons with it" % lost
	Log.add("\"%s\" is broken up for parts%s.%s" % [ship.name, wtxt, (" A %s blueprint is recovered." % D.shipRarities[bp].name) if bp else ""])
	return true

# ---------- auto scrap ----------
func scrap_filter() -> Dictionary:
	if not G.get("scrapFilter"): G.scrapFilter = {"rarity": "normal", "sizes": ["S", "M", "L"], "quality": 0, "fleets": false, "auto": false}
	return G.scrapFilter
func scrap_matches(ship: Dictionary, f = null) -> bool:
	if f == null: f = scrap_filter()
	var fl = fleet_of(ship.id)
	if ship.rarity == "omega" or rarity_idx(ship.rarity) > rarity_idx(f.rarity): return false
	if not f.sizes.has(ship.size): return false
	if f.quality and not (ship.quality < f.quality): return false
	if fl and (not f.fleets or fl.get("mission")): return false
	return true
func scrap_list() -> Array: return all().filter(func(s): return scrap_matches(s))
func weapon_count(ships: Array) -> int:
	var n := 0
	for s in ships:
		for w in s.weapons:
			if w: n += 1
	return n
func scrap_refund(ships: Array) -> Dictionary:
	var out := {}
	for s in ships:
		var c := build_cost(s.size)
		for k in c: out[k] = out.get(k, 0.0) + floor(c[k] * D.scrapRefund)
	return out
func scrap_many(ids: Array) -> int:
	var ships: Array = ids.map(func(id): return G.ships.get(id)).filter(func(s): return s != null)
	var refund := scrap_refund(ships)
	var got := {}
	var n := 0
	for s in ships:
		var f = fleet_of(s.id)
		if f and f.get("mission"): continue
		G.ships.erase(s.id)
		var bp = blueprint_roll(s, D.blueprints.ownChance)
		if bp: got[bp] = got.get(bp, 0) + 1
		n += 1
	for k in refund: G.res[k] += refund[k]
	cleanup()
	if n:
		var parts := []
		for k in refund: parts.append("%d %s" % [refund[k], D.resources[k].name])
		Log.add("%d ship%s broken up for parts, weapons and all (+%s)%s." % [n, "s are" if n > 1 else " is", ", ".join(parts), ("; blueprints recovered: " + bp_text(got)) if got.size() else ""])
	return n

# ---------- weapon auto scrap ----------
func weapon_scrap_filter() -> Dictionary:
	if not G.get("weaponScrap"): G.weaponScrap = {"rarity": "normal", "sizes": ["S", "M", "L"], "kinds": ["physical", "energy"], "auto": false}
	return G.weaponScrap
func weapon_scrap_matches(w: Dictionary, f = null) -> bool:
	if f == null: f = weapon_scrap_filter()
	if w.rarity == "omega" or rarity_idx(w.rarity) > rarity_idx(f.rarity): return false
	return f.sizes.has(w.size) and f.kinds.has(w.kind)
func weapon_scrap_list() -> Array: return G.armory.filter(func(w): return weapon_scrap_matches(w))
func weapon_scrap_refund(ws: Array) -> Dictionary:
	var out := {}
	var cost := State.cost(D.forge.cost)
	for k in cost:
		var v: float = floor(cost[k] * D.scrapRefund) * ws.size()
		if v > 0: out[k] = v
	return out
func scrap_weapons(ids: Array, quiet: bool = false) -> int:
	var ws: Array = G.armory.filter(func(w): return ids.has(w.id))
	if ws.is_empty(): return 0
	var refund := weapon_scrap_refund(ws)
	G.armory = G.armory.filter(func(w): return not ids.has(w.id))
	for k in refund: G.res[k] += refund[k]
	if not quiet: Log.add("%d weapon%s melted down (+%s)." % [ws.size(), "s are" if ws.size() > 1 else " is", U.cost_plain(refund)])
	return ws.size()
func armory_add(w: Dictionary) -> bool:
	G.armory.append(w)
	var f := weapon_scrap_filter()
	if not f.auto or not weapon_scrap_matches(w, f): return true
	var refund := weapon_scrap_refund([w])
	scrap_weapons([w.id], true)
	w.scrapped = true
	Log.add("Auto scrap: the %s %s (%s) is melted down (+%s)." % [D.shipRarities[w.rarity].name, w.name, D.sizes[w.size].name, U.cost_plain(refund)])
	return false

# ---------- blueprints ----------
func bp() -> Dictionary:
	if not G.get("blueprints"): G.blueprints = {}
	for k in D.shipRarities:
		if G.blueprints.get(k) == null: G.blueprints[k] = 0
	return G.blueprints
func bp_text(got: Dictionary) -> String:
	var parts := []
	for k in D.shipRarities:
		if got.get(k): parts.append("%d %s" % [got[k], D.shipRarities[k].name])
	return ", ".join(parts)
func blueprint_roll(ship, chance: float):
	var t = D.shipTypes.get(ship.type) if ship else null
	if not t or t.get("monster") or t.get("structure") or not D.shipRarities.has(ship.rarity) or randf() >= chance: return null
	bp()[ship.rarity] += 1
	G.stats.blueprints = G.stats.get("blueprints", 0) + 1
	return ship.rarity
func bp_build_blocker(rarity: String, size: String) -> String:
	if bp().get(rarity, 0) < D.blueprints.build: return "Needs %d blueprints" % int(D.blueprints.build)
	if not Colonies.yards().size(): return "No Orbital Shipyard"
	if not unlocked(size): return "Requires " + D.techs[D.sizes[size].req].name
	if D.blueprints.payHull and not Colonies.can_afford(build_cost(size)): return "Not enough resources"
	if hangar_free() <= 0 and not roomy_fleet(size): return "Hangar full"
	return ""
func build_blueprint(rarity: String, size: String):
	if bp_build_blocker(rarity, size) != "": return null
	if D.blueprints.payHull: Colonies.pay(build_cost(size))
	bp()[rarity] -= int(D.blueprints.build)
	var ship := make(U.pick(types_of(size)), {"rarity": rarity})
	ship.paid = build_cost(size) if D.blueprints.payHull else {}
	G.ships[ship.id] = ship
	var f = roomy_fleet(ship.size)
	if f: f.ships.append(ship.id)
	G.stats.shipsBuilt = G.stats.get("shipsBuilt", 0) + 1
	var rn: String = D.shipRarities[rarity].name
	Log.add("From %d %s blueprints: %s %s \"%s\" leaves the slipway%s." % [int(D.blueprints.build), rn, rn, D.shipTypes[ship.type].name, ship.name, (" and joins " + f.name) if f else ""], "" if rarity == "normal" else ("good" if rarity == "strong" else "mythic"))
	return ship
func bp_rate(from: String, to: String) -> int:
	var v: Dictionary = D.blueprints.value
	if rarity_idx(to) <= rarity_idx(from) or not v.get(from) or not v.get(to): return 0
	return int(round(v[to] / v[from]))
func trade_blueprints(from: String, to: String) -> bool:
	var n := bp_rate(from, to)
	var b := bp()
	if not n or b[from] < n: return false
	b[from] -= n
	b[to] += 1
	Log.add("%d %s blueprints are worked into one %s blueprint." % [n, D.shipRarities[from].name, D.shipRarities[to].name], "good")
	return true

# ---- pity ----
func pity_bias() -> float: return G.pity.get("normals", 0) * D.pity.perNormal
func build_bias() -> float: return pity_bias() + Research.rarity_bias()
func check_relief():
	var pity: Dictionary = G.pity
	if pity.reliefUsed or all().size() or G.over: return null
	pity.reliefUsed = true
	var f := new_fleet("Relief Fleet")
	var sizes: Array = D.pity.relief
	var idx := range(sizes.size())
	idx.shuffle()
	var strong := idx.slice(0, int(D.pity.reliefStrong))
	for i in sizes.size():
		var sh := make(U.pick(types_of(sizes[i])), {"rarity": "strong" if strong.has(i) else "normal"})
		G.ships[sh.id] = sh
		f.ships.append(sh.id)
	G.stats.reliefCycle = G.cycle
	Log.add("⚑ The last of your ships is gone, but the Covenant is not alone: a Relief Fleet of %d hulls drops out of the dark and takes up station at home. This happens only once." % sizes.size(), "good")
	return f

# ---- the Graveyard (Learning only) ----
func graveyard_on() -> bool: return bool(State.diff().get("graveyard", false))
func bury(ship, where: String = "") -> bool:
	if not ship or not graveyard_on(): return false
	if rarity_idx(ship.rarity) < rarity_idx(D.graveyard.minRarity): return false
	G.graveyard.push_front({"ship": ship.duplicate(true), "died": G.cycle, "where": where})
	if G.graveyard.size() > D.graveyard.max: G.graveyard.resize(int(D.graveyard.max))
	return true
func revive_cost(g: Dictionary) -> Dictionary: return g.ship.paid.duplicate() if g.ship.get("paid") else build_cost(g.ship.size)
func revive_blocker(i: int) -> String:
	if i >= G.graveyard.size(): return "Gone"
	var g: Dictionary = G.graveyard[i]
	if not graveyard_on(): return "Only on Learning"
	if not Colonies.yards().size(): return "No Orbital Shipyard"
	if not Colonies.can_afford(revive_cost(g)): return "Not enough resources"
	if hangar_free() <= 0 and not roomy_fleet(): return "Hangar full"
	return ""
func revive(i: int):
	if revive_blocker(i) != "": return null
	var g: Dictionary = G.graveyard[i]
	Colonies.pay(revive_cost(g))
	G.graveyard.remove_at(i)
	var ship: Dictionary = g.ship
	if G.ships.has(ship.id):
		ship.id = "s%d" % G.nextShipId
		G.nextShipId += 1
	ship.hullNow = ship.hull
	ship.maint = 0
	ship.erase("starter")
	ship.erase("scrapped")
	G.ships[ship.id] = ship
	var f = roomy_fleet()
	if f: f.ships.append(ship.id)
	Log.add("☩ %s %s \"%s\" is raised from the Graveyard, rebuilt around its old keel%s." % [D.shipRarities[ship.rarity].name, D.shipTypes[ship.type].name, ship.name, (", and joins " + f.name) if f else ""], "good")
	return ship
func dismiss_grave(i: int) -> void:
	if i < G.graveyard.size(): G.graveyard.remove_at(i)

func lose_random(fleet_id: int) -> bool:
	var f = fleet(fleet_id)
	if not f or not f.ships.size(): return false
	var lost: String = U.pick(f.ships)
	bury(G.ships[lost], "lost on a mission")
	G.ships.erase(lost)
	cleanup()
	check_relief()
	return true

# ---- in maintenance (DATA.maintenance): ship.maint = Cycles left ----
func in_maint(sh) -> bool: return sh != null and sh.get("maint", 0) > 0
func maint_count(f, after: int = 0) -> int:
	if not f: return 0
	return fleet_ships(f).filter(func(sh): return sh.get("maint", 0) > after).size()
func maint_cycles(lost_frac: float) -> int:
	var M: Dictionary = D.maintenance
	var n: int = int(M.base) + floori(max(0.0, lost_frac) / M.per + 1e-9)
	var adj: int
	if G.difficulty == "adaptive": adj = int(round(M.diff.learning + (M.diff.commander - M.diff.learning) * State.adapt_level()))
	else: adj = int(M.diff.get(str(G.difficulty), 0))
	return clampi(mini(int(M.max), n) + adj, int(M.base), int(M.max))
func tick_maint() -> void:
	for sh in all():
		if sh.get("maint", 0) > 0: sh.maint -= 1
func by_readiness(fleets: Array) -> Array:
	var l := fleets.duplicate()
	l.sort_custom(func(a, b):
		var ma := maint_count(a)
		var mb := maint_count(b)
		if ma != mb: return ma < mb
		return group_power(fleet_ships(a)) > group_power(fleet_ships(b)))
	return l

func repair() -> void:
	if G.get("unpaid"): return
	for s in all():
		var f = fleet_of(s.id)
		if f and f.get("mission"): continue
		s.hullNow = mini(s.hull, s.hullNow + ceili(s.hull * D.repairPerCycle * State.mods().repair))
