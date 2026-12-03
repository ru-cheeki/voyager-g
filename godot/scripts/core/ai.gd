# Voyager — alien AI empires (js/ai.js). They grow, spread, garrison their worlds with ship cards and send raids.
# Garrisons live on the system (s.guard); raids travel as threats (Missions) and are fought as battles.
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

const IDS := ["chorus", "remnant"]
const WEAPONS := {"chorus": "energy", "remnant": "physical"}
const SHIP_COST := {"S": 14, "M": 30, "L": 65}

func bias() -> float: return min(5.0, G.cycle / 35.0) + State.diff().ai.bias
func pick_size() -> String:
	var c: int = G.cycle
	var r := randf()
	if c > 60 and r < 0.3: return "L"
	if c > 30 and r < 0.65: return "M"
	return "S"
func _types(size: String) -> Array: return Ships.types_of(size).filter(func(k): return k != "scout")
func make_ship(id: String, size: String = "") -> Dictionary:
	if size == "": size = pick_size()
	var type: String = U.pick(_types(size))
	return Ships.make(type, {"owner": id, "kindBias": WEAPONS[id], "bias": bias(), "name": "%s %s" % [D.factions[id].short, D.shipTypes[type].name]})
func team(id: String, n: int) -> Array:
	var out := []
	for i in n: out.append(make_ship(id))
	return out
func set_guard(s: Dictionary, id: String, n: int) -> void:
	s.guard = {"owner": id, "name": D.factions[id].short + " Garrison", "ships": team(id, n)}

func founded_colonies() -> int: return Colonies.player_planets().filter(func(sp): return not sp.p.colony.get("capital")).size()
func raids() -> Dictionary: return State.diff().raids
func raid_rule() -> String:
	if G.get("difficulty") == null and State.slot == "main":
		var L: Dictionary = D.difficulty.learning.raids
		var C: Dictionary = D.difficulty.commander.raids
		return "On [b]Learning[/b] the xenos ignore you until you have founded [b]%d[/b] colonies besides your capital; on [b]Commander[/b] raids can come from Cycle [b]%d[/b]. You choose the difficulty when this tour ends." % [L.graceColonies, C.fromCycle]
	var R := raids()
	if R.get("graceColonies", 0): return "The xenos ignore you at first. Raids only begin once you have founded [b]%d[/b] colonies besides your capital." % R.graceColonies
	return "On [b]%s[/b] there is no grace period: the xenos know where you are, and raids can come from Cycle [b]%d[/b]." % [State.diff().name, R.get("fromCycle", 1)]
func raids_open() -> bool:
	if G.get("raidsOpen"): return true
	var R := raids()
	if founded_colonies() < R.get("graceColonies", 0) or G.cycle < R.get("fromCycle", 0): return false
	G.raidsOpen = true
	Log.add("⚠ The Covenant has grown loud enough to be heard. The xenos have noticed you: from now on, expect raids on your colonies.", "bad")
	Audio.voice("signatures")
	return true

func tick() -> void:
	var aggro: float = State.mods().aiAggro
	update_threat()
	for id in IDS:
		var ai: Dictionary = G.ai[id]
		if not ai.alive: continue
		var owned: Array = G.systems.filter(func(s): return s.owner == id)
		ai.ore += owned.size() * (3 + G.cycle * 0.06) * State.diff().ai.income
		for s in owned:
			if s.get("guard"):
				for sh in s.guard.ships: sh.hullNow = mini(sh.hull, sh.hullNow + ceili(sh.hull * 0.1))
		# Expand to neighbouring empty, unguarded systems.
		if ai.ore >= 55 and randf() < 0.2:
			var targets := {}
			for s in owned:
				for n in s.lanes:
					var t: Dictionary = G.systems[n]
					if not t.owner and not Missions.guard(t): targets[n] = true
			if targets.size():
				var t: Dictionary = G.systems[U.pick(targets.keys())]
				ai.ore -= 55
				Colonies.found(t.id, Galaxy.best_planet(t), id, {"bastion": 1} if randf() < 0.5 else {})
				set_guard(t, id, 1)
				if Explore.is_seen(t.id): Log.add("%s spreads to %s." % [D.factions[id].name, t.name], "bad")
		# Reinforce garrisons: the home system up to a full fleet, other worlds up to two or three.
		var order: Array = owned.duplicate()
		order.sort_custom(func(a, b): return int(a.id == ai.homeId) > int(b.id == ai.homeId))
		for s in order:
			if not s.get("guard"): s.guard = {"owner": id, "name": D.factions[id].short + " Garrison", "ships": []}
			var want: int = int(D.fleetSlots) if s.id == ai.homeId else (3 if G.cycle > 40 else 2) * 2
			while Ships.slots_used(s.guard.ships) < want and s.guard.ships.size() < D.fleetMax:
				var size := pick_size()
				var room: int = want - Ships.slots_used(s.guard.ships)
				if Ships.slots_of(size) > room: size = "M" if Ships.slots_of("M") <= room and randf() < 0.5 else "S"
				if ai.ore < SHIP_COST[size]: break
				ai.ore -= SHIP_COST[size]
				s.guard.ships.append(make_ship(id, size))
		# A full home garrison gets refitted: the weakest ship is replaced.
		var home: Dictionary = G.systems[ai.homeId]
		if home.owner == id and home.get("guard") and home.guard.ships.size() and Ships.slots_used(home.guard.ships) >= D.fleetSlots - 1 and ai.ore > 90 and randf() < 0.2:
			var weakest: Dictionary = home.guard.ships[0]
			for sh in home.guard.ships:
				if Ships.power(sh) < Ships.power(weakest): weakest = sh
			var room: int = int(D.fleetSlots) - Ships.slots_used(home.guard.ships) + Ships.slots_of(weakest)
			var size := pick_size()
			if Ships.slots_of(size) > room: size = "M" if Ships.slots_of("M") <= room else "S"
			ai.ore -= SHIP_COST[size]
			home.guard.ships[home.guard.ships.find(weakest)] = make_ship(id, size)
		# Raids on the Covenant (after the grace period).
		var R := raids()
		if raids_open() and not G.threats.any(func(t): return t.owner == id) and G.cycle - ai.get("lastRaid", -999) >= R.cooldown and randf() < R.chance * (ai.aggro + aggro):
			var ships := compose_raid(id, raid_power())
			var cost: float = round(Ships.group_power(ships) / 5.0)
			var target = pick_target(id)
			if target and ai.ore >= cost:
				ai.ore -= cost
				ai.lastRaid = G.cycle
				var eta: int = maxi(2, target.d)
				G.threats.append({"id": "t%d" % G.nextThreatId, "owner": id, "name": D.factions[id].short + " Raid", "target": target.s.id, "eta": eta, "total": eta, "ships": ships})
				G.nextThreatId += 1
				Log.add("⚠ Long-range augurs detect a %s raid of %d ships moving toward %s. Arrival in %d Cycles." % [D.factions[id].short, ships.size(), target.s.name, eta], "bad")
				Audio.voice("raid")

# ---- raid strength follows the player (DATA.raidScale) ----
func player_strength() -> float:
	var early: bool = G.cycle <= D.raidScale.starterGrace
	return Ships.group_power(Ships.best_fleet(Ships.all().filter(func(s): return not (early and s.get("starter")))))
func update_threat() -> void:
	var S: Dictionary = D.raidScale
	var P := player_strength()
	if G.get("threatLevel") == null: G.threatLevel = max(S.floor, P)
	var L: float = G.threatLevel
	G.threatLevel = L + (P - L) * S.rise if P > L else L - (L - P) * S.fall
	if G.get("raidsOpen"): G.threatLevel *= 1 + S.creep
	G.threatLevel = max(S.floor, G.threatLevel)
func raid_power() -> float:
	var S: Dictionary = D.raidScale
	var tl = G.get("threatLevel")
	return max(S.floor, (tl if tl else S.floor) * raids().get("strength", 1.0) * (1 + (randf() * 2 - 1) * S.spread))

# Ships for a raid of about this power (at least 2, at most a full fleet), each given a rarity to fit its share.
func compose_raid(id: String, power: float) -> Array:
	power *= D.raidScale.get("mixed", 1.0)
	var base := {"S": 32.0, "M": 70.0, "L": 170.0}
	var rar: Array = D.shipRarities.keys().filter(func(k): return k != "omega")
	rar.sort_custom(func(a, b): return D.shipRarities[a].mult < D.shipRarities[b].mult)
	var max_mult: float = D.shipRarities[rar[-1]].mult
	var escort_mult: float = D.shipRarities[D.raidOmega.escortMax].mult
	var n := 2
	while n < D.fleetSlots / 2 and power / n > base.M * 1.5: n += 1
	var ships := []
	var st := {"left": power, "used": 0}
	var make := func(size: String, share: float) -> void:
		var want: float = share / base[size]
		var rarity: String = rar[-1]
		for k in rar:
			if D.shipRarities[k].mult >= want * 0.95:
				rarity = k
				break
		var type: String = U.pick(_types(size))
		var s := Ships.make(type, {"owner": id, "kindBias": WEAPONS[id], "rarity": rarity, "name": "%s %s" % [D.factions[id].short, D.shipTypes[type].name]})
		ships.append(s)
		st.used += Ships.slots_of(size)
		st.left -= Ships.power(s)
	var escorts: Array = ["M", "S"] if n >= 5 else ([U.pick(["S", "M"])] if n >= 3 else [])
	for z in escorts: make.call(z, min(power / n, base[z] * escort_mult))
	for i in range(escorts.size(), n):
		var rest := n - i - 1
		var room: int = int(D.fleetSlots) - st.used - rest
		var crew: int = int(D.fleetMax) - ships.size() - rest
		if room < 1 or crew < 1: break
		var per: float = st.left / (n - i)
		if power >= D.raidScale.get("largeFrom", 1e18) and not ships.any(func(s): return s.size == "L") and Ships.slots_of("L") <= room:
			make.call("L", max(per, base.L * 0.8))
			continue
		var fits: Array = ["S", "M", "L"].filter(func(z): return Ships.slots_of(z) <= room and per / base[z] >= 0.6 and per / base[z] / (2.0 if z == "S" else 1.0) <= max_mult * 1.1)
		var fresh: Array = fits.filter(func(z): return not ships.any(func(s): return s.size == z))
		var z: String
		if fits.size(): z = U.pick(fresh if fresh.size() else fits)
		else:
			z = "S"
			for x in ["L", "M", "S"]:
				if Ships.slots_of(x) <= room and (x != "L" or per > base.L):
					z = x
					break
		if z == "S" and per / 2.0 / base.S >= 0.6 and room >= 2 * Ships.slots_of("S") and crew >= 2:
			var was: float = st.left
			make.call("S", per / 2.0)
			make.call("S", per - (was - st.left))
		else:
			make.call(z, per)
	# top-up: power still missing goes into upgrades, commonest ship first, one rarity at a time
	for guard in 20:
		if st.left <= 0: break
		var pick := -1
		for k in ships.size():
			var ri: int = rar.find(ships[k].rarity)
			if ri >= 0 and ri < rar.size() - 1 and (pick < 0 or ri < rar.find(ships[pick].rarity)): pick = k
		if pick < 0: break
		var o: Dictionary = ships[pick]
		var up := Ships.make(o.type, {"owner": id, "kindBias": WEAPONS[id], "rarity": rar[rar.find(o.rarity) + 1], "name": o.name})
		var gain: float = Ships.power(up) - Ships.power(o)
		if gain <= 0 or gain - st.left > gain / 2.0: break
		ships[pick] = up
		st.left -= gain
	# the rare Omega: now and then one ship of the raid is an Omega hull
	if ships.size() and randf() < omega_chance():
		var k := randi() % ships.size()
		var o: Dictionary = ships[k]
		ships[k] = Ships.make(o.type, {"owner": id, "kindBias": WEAPONS[id], "rarity": "omega", "name": o.name})
	ships.shuffle()
	return ships
func omega_chance() -> float:
	var O: Dictionary = D.raidOmega
	return min(O.max, max(0.0, G.cycle - O.from) * O.perCycle)

# The Covenant system nearest to this faction's worlds; the capital only when nothing else is in reach.
func pick_target(id: String):
	var best = null
	var capital = null
	for s in G.systems.filter(func(x): return x.owner == id):
		var d := U.distances(s.id)
		for t in Colonies.player_systems():
			if not d.has(t.id): continue
			if t.id == G.homeId:
				if not capital or d[t.id] < capital.d: capital = {"s": t, "d": d[t.id]}
				continue
			if not best or d[t.id] < best.d: best = {"s": t, "d": d[t.id]}
	return best if best else capital
