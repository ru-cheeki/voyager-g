# Voyager — turn-based card battles (js/battle.js). Two sides face each other, each a fleet of up to DATA.fleetSlots
# of space and DATA.fleetMax ships. Every round each ship acts once, fastest first. Ships stand in lanes (their
# position in the fleet); targeting is automatic: the ship opposite, else the nearest one by DATA.targetOrder.
# Shields soak damage first, then hull. Sizes beat each other: Small > Large > Medium > Small.
#
# G.battle (saved): { kind: 'attack' | 'defend', sys, fleetId, threat, phase: 'setup' | 'fight' | 'over',
#   units: [unit], order: [unit index], turn, round, log: [{t, s}], result, auto }
extends Node

signal started
signal report(rep: Dictionary)

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

const MAX_ROUNDS := 25
var quiet := false   # Resolve instantly: no shot-by-shot sounds

func now_ms() -> int: return Time.get_ticks_msec()
func B(): return G.get("battle")
func is_def(u: Dictionary) -> bool: return u.ref is String and u.ref == "defense"

func queue(setup: Dictionary) -> void:
	G.battleQueue.append(setup)
	if not G.get("battle"): next()

func next(chained: bool = false) -> void:
	if G.battleQueue.is_empty(): return
	var s: Dictionary = G.battleQueue.pop_front()
	var b := {"phase": "setup" if s.kind == "defend" else "fight", "units": [], "order": [], "turn": 0, "round": 0, "log": [], "result": null, "auto": false, "fleetId": null, "fx": [], "beat": null, "lastHit": null, "officer": null}
	b.merge(s, true)
	G.battle = b
	if b.phase == "fight": begin()
	Audio.music_battle(0.8)
	if not chained: Audio.voice("combat")
	started.emit()

# ---------- setting up ----------
func unit_from(ship: Dictionary, side: String, ref) -> Dictionary:
	var m: Dictionary = State.mods() if side == "player" else {"hp": 1.0, "atk": 1.0}
	var ws := []
	for w in ship.weapons:
		if not w: continue
		var c: Dictionary = w.duplicate(true)
		c.cdLeft = 0
		var uses = D.weaponModels.get(w.model, {}).get("uses")
		c.usesLeft = int(uses) if uses != null else null
		ws.append(c)
	var hn = ship.get("hullNow")
	return {
		"side": side, "ref": ref, "name": ship.name, "type": ship.type, "variant": ship.get("variant", 0), "size": ship.size, "rarity": ship.rarity,
		"shieldMax": round(ship.shield * m.hp), "shield": round(ship.shield * m.hp),
		"hullMax": round(ship.hull * m.hp), "hull": max(1.0, round((ship.hull if hn == null else hn) * m.hp)),
		"speed": ship.speed, "maneuver": ship.maneuver, "dmgMult": m.atk, "accMult": 1.0, "energyMult": 1.0, "physMult": 1.0,
		"weapons": ws, "effects": [], "dead": false, "lane": null, "maint": 0, "restoreCd": 0, "broadside": false, "swapped": null,
	}

# An officer's passives, applied to one of its fleet's ships at the start of a battle.
func officer_passives(u: Dictionary, key) -> Dictionary:
	if key == null: return u
	var o = State.officers_def().get(key)
	if not o: return u
	for p in o.passives:
		var v: float = p.value
		match p.stat:
			"hull":
				u.hullMax = round(u.hullMax * (1 + v))
				u.hull = round(u.hull * (1 + v))
			"evade": u.maneuver = min(75, u.maneuver + v)
			"acc": u.accMult *= 1 + v
			"dmgL": if u.size == "L": u.dmgMult *= 1 + v
			"speedS": if u.size == "S": u.speed += v
			"energy": u.energyMult *= 1 + v
			"physical": u.physMult *= 1 + v
			"shield":
				u.shieldMax = round(u.shieldMax * (1 + v))
				u.shield = round(u.shield * (1 + v))
			"dmgS": if u.size == "S": u.dmgMult *= 1 + v
			"dmgM": if u.size == "M": u.dmgMult *= 1 + v
			"speed": u.speed += v
	return u

# ---------- officer abilities: use() and wise() (when Auto uses it) ----------
func _sum(list: Array, f: String) -> float:
	var t := 0.0
	for u in list: t += u[f]
	return t
func _enemy_turns_left(b: Dictionary) -> int:
	var n := 0
	for i in b.order.slice(b.turn + 1):
		if b.units[i].side == "enemy" and not b.units[i].dead: n += 1
	return n

func ability_use(key: String, b: Dictionary) -> String:
	match key:
		"holdline":
			for u in alive("player"):
				u.shield = min(u.shieldMax, round((u.shield + u.shieldMax * 0.3) * 10) / 10.0)
				fx(b.units.find(u), "restore")
			return "every ship's shields surge back"
		"smoke":
			for u in alive("enemy"): add_effect(u, "blinded", "round", "Smoke and Mirrors")
			return "enemy gunners lose their mark until the round ends"
		"ruin":
			var t = target_for(current())
			if not t: return "there is nothing to curse"
			var was: int = int(round(t.shield))
			t.shield = 0.0
			fx(b.units.find(t), "hit", {"sh": was, "hu": 0})
			return "%s's shields collapse (−%d)" % [t.name, was]
		"broadside":
			var a = current()
			for w in a.weapons: w.cdLeft = 0
			a.broadside = true
			fx(b.units.find(a), "restore")
			return a.name + " runs out every gun"
		"repairs":
			for u in alive("player"):
				u.hull = min(u.hullMax, round((u.hull + u.hullMax * 0.2) * 10) / 10.0)
				fx(b.units.find(u), "restore")
			return "damage crews patch every hull"
		"strike":
			for u in alive("player"): add_effect(u, "strike", "round", "Coordinated Strike")
			return "every gun fires on the same count until the round ends"
		"evasive":
			for u in alive("player"): add_effect(u, "evasive", "battle", "Evasive Pattern")
			return "the fleet breaks into evasive patterns"
		"jam":
			for u in alive("enemy"):
				for w in u.weapons: w.cdLeft = max(w.cdLeft, 0) + 2
			return "enemy fire control goes dark; their next shots are lost"
		"mark":
			var t = target_for(current())
			if not t: return "there is no prey"
			add_effect(t, "marked", "battle", "Mark the Prey")
			return t.name + " is marked for the kill"
		"brace":
			for u in alive("player"): add_effect(u, "braced", "round", "Brace for Impact")
			return "all hands brace; incoming fire is halved until the round ends"
		"fervor":
			for u in alive("player"):
				add_effect(u, "fervor", "battle", "Sermon of Fire")
				if u.maint:
					u.dmgMult /= D.maintenance.dmg
					u.maint = 0
			return "the crews take up the hymn; fatigue burns away"
		"boarding":
			var t = target_for(current())
			if not t: return "there is nothing to board"
			var d: float = min(t.hull, round(t.hullMax * 0.25 * 10) / 10.0)
			t.hull = max(0.0, round((t.hull - d) * 10) / 10.0)
			fx(b.units.find(t), "hit", {"sh": 0, "hu": int(round(d))})
			if t.hull <= 0:
				t.dead = true
				if alive("enemy").is_empty():
					say("Marines take %s; it is destroyed!" % t.name, "player")
					finish("win")
					return t.name + " is taken"
				return "marines gut %s; it is destroyed" % t.name
			return "marines storm %s (−%d hull)" % [t.name, int(round(d))]
		"snare":
			var t = target_for(current())
			if not t: return "there is nothing to snare"
			add_effect(t, "snared", "battle", "Gravity Snare")
			return t.name + " is caught in a gravity snare"
	return ""

func ability_wise(key: String, b: Dictionary) -> bool:
	var ps := alive("player")
	match key:
		"holdline":
			var mx := _sum(ps, "shieldMax")
			return mx > 0 and _sum(ps, "shield") < mx * 0.5
		"smoke": return side_power("enemy") > side_power("player") * 0.6 and b.turn < b.order.size() / 2.0
		"ruin":
			var t = target_for(current())
			return t != null and t.shield >= max(12, t.shieldMax * 0.5)
		"broadside":
			var a = current()
			var t = target_for(a)
			var ready_max := 0.0
			for x in a.weapons:
				if x.cdLeft == 0: ready_max = max(ready_max, x.dmg)
			return t != null and b.round >= 2 and a.weapons.any(func(w): return w.cdLeft > 0 and w.dmg >= ready_max)
		"repairs": return _sum(ps, "hull") < _sum(ps, "hullMax") * 0.65
		"strike": return ps.size() >= 2 and b.turn <= b.order.size() / 3.0
		"evasive": return b.round == 1
		"jam": return _enemy_turns_left(b) >= 2
		"mark":
			var t = target_for(current())
			var top := 0.0
			for x in alive("enemy"): top = max(top, x.hull)
			return t != null and not has_effect(t, "marked") and t.hull >= top * 0.9
		"brace": return side_power("enemy") > side_power("player") * 0.7 and _enemy_turns_left(b) >= 2
		"fervor": return b.round == 1 or ps.any(func(u): return u.maint)
		"boarding":
			var t = target_for(current())
			return t != null and (t.hull <= t.hullMax * 0.25 + 1 or (t.size == "L" and t.hull >= t.hullMax * 0.6))
		"snare":
			var t = target_for(current())
			return t != null and not has_effect(t, "snared") and evasion(t) >= 20
	return false

func officer_def():
	var b = B()
	if not b or not b.get("officer"): return null
	return State.officers_def().get(b.officer.key)

func can_use_officer() -> bool:
	var b = B()
	return b != null and b.phase == "fight" and b.get("officer") != null and not b.officer.used and current() != null and current().side == "player"

func use_officer() -> bool:
	var b = B()
	if not can_use_officer(): return false
	var o: Dictionary = officer_def()
	b.officer.used = true
	var what := ability_use(o.ability.key, b)
	say("%s %s: %s! %s." % [o.rank, o.name, o.ability.name, U.capitalize(what)], "player")
	beat("officer")
	Audio.sfx("officer")
	return true

# The defending side chooses a fleet (or none) before a raid battle starts.
func defend_with(fleet_id) -> void:
	var b = B()
	if not b or b.phase != "setup": return
	var f = Ships.fleet(fleet_id) if fleet_id != null else null
	if f and (f.get("mission") or not f.ships.size()): return
	b.fleetId = f.id if f else null
	if f: f.mission = {"kind": "defend", "target": b.sys, "phase": "battle", "eta": 0, "total": 0}
	b.phase = "fight"
	begin()

func begin() -> void:
	var b: Dictionary = G.battle
	var s: Dictionary = G.systems[b.sys]
	var units := []
	var f = Ships.fleet(b.fleetId) if b.fleetId != null else null
	var M: Dictionary = D.maintenance
	if f:
		for ship in Ships.fleet_ships(f):
			var u := officer_passives(unit_from(ship, "player", ship.id), f.get("officer"))
			if Ships.in_maint(ship):
				u.maint = ship.maint
				u.dmgMult *= M.dmg
				u.shield = round(u.shield * M.shields * 10) / 10.0
			u.hull0 = u.hull
			units.append(u)
	b.officer = {"key": f.officer, "used": false} if f and f.get("officer") and State.officers_def().has(f.officer) else null
	if b.kind == "attack":
		var g = Missions.guard(s)
		if g:
			var fitted := Ships.fit_fleet(g.ships)
			for i in fitted.size(): units.append(unit_from(fitted[i], "enemy", g.ships.find(fitted[i])))
		var def = Ships.defense_card(s) if s.owner and s.owner != "player" else null
		if def: units.append(unit_from(def, "enemy", "defense"))
	else:
		var def = Ships.defense_card(s)
		if def: units.append(unit_from(def, "player", "defense"))
		b.threat.ships = Ships.fit_fleet(b.threat.ships)
		for i in b.threat.ships.size(): units.append(unit_from(b.threat.ships[i], "enemy", i))
	b.units = units
	lanes()
	b.round = 0
	if b.kind == "attack":
		var g = Missions.guard(s)
		say("Battle at %s: %s engages %s." % [s.name, f.name if f else "your fleet", g.name if g else D.factions[s.owner].name])
	else:
		say("%s reaches %s!" % [b.threat.name, s.name])
	if alive("player").is_empty():
		finish("lose")
		return
	if alive("enemy").is_empty():
		finish("win")
		return
	new_round()

# ---------- lanes and targets ----------
func lanes() -> void:
	for side in ["player", "enemy"]:
		var i := 0
		for u in G.battle.units:
			if u.side == side:
				if u.lane == null: u.lane = i
				i += 1
	pack()
func lane_count() -> int:
	var n := 5
	for u in G.battle.units: n = maxi(n, int(u.lane) + 1)
	return n

func target_for(u):
	if u == null: return null
	lanes()
	var foes := alive("enemy" if u.side == "player" else "player")
	for off in D.targetOrder:
		for f in foes:
			if f.lane == u.lane + int(off): return f
	return foes[0] if foes.size() else null

# ---------- weapons ready, and buffs / debuffs (DATA.battleEffects) ----------
func ready(w: Dictionary) -> bool: return w.cdLeft == 0 and (w.usesLeft == null or w.usesLeft > 0)
func add_effect(u: Dictionary, key: String, dur, from: String = "") -> void:
	var b = B()
	var e = null
	for x in u.effects:
		if x.key == key: e = x
	var fresh := {}
	if dur is int: fresh = {"turns": dur}
	elif dur == "round": fresh = {"until": b.round if b else 0}
	else: fresh = {"battle": true}
	if e == null:
		var ne := {"key": key, "from": from}
		ne.merge(fresh)
		u.effects.append(ne)
		return
	if fresh.has("battle"): e.battle = true
	if fresh.has("turns"): e.turns = maxi(e.get("turns", 0), fresh.turns)
	if fresh.has("until"): e.until = maxi(e.get("until", -1), fresh.until)
func live(e) -> bool:
	var b = B()
	return e != null and (e.get("battle", false) or e.get("turns", 0) > 0 or (e.get("until") != null and b != null and e.until >= b.round))
func has_effect(u: Dictionary, key: String) -> bool:
	for e in u.effects:
		if e.key == key and live(e): return true
	return false
func effect_mult(u: Dictionary, field: String) -> float:
	var m := 1.0
	for e in u.effects:
		if live(e): m *= D.battleEffects.get(e.key, {}).get(field, 1.0)
	return m
func effect_sum(u: Dictionary, field: String) -> float:
	var m := 0.0
	for e in u.effects:
		if live(e): m += D.battleEffects.get(e.key, {}).get(field, 0.0)
	return m
func evasion(u: Dictionary) -> float: return clamp(u.maneuver + effect_sum(u, "evade"), 0.0, 75.0)
func speed_of(u: Dictionary) -> float: return max(1.0, u.speed + effect_sum(u, "speed"))
func tick_effects(u: Dictionary):
	if u.effects.is_empty(): return null
	var skip = null
	for e in u.effects:
		if e.get("turns", 0) > 0 and D.battleEffects.get(e.key, {}).get("skip"):
			skip = e
			break
	for e in u.effects:
		if e.has("turns"): e.turns -= 1
	u.effects = u.effects.filter(func(e): return live(e))
	return skip
func end_round_effects() -> void:
	for u in G.battle.units:
		if u.effects.size(): u.effects = u.effects.filter(func(e): return live(e))

# ---------- turn flow ----------
func alive(side: String) -> Array: return G.battle.units.filter(func(u): return u.side == side and not u.dead)
func current():
	var b = B()
	if not b or b.phase != "fight" or b.turn >= b.order.size(): return null
	return b.units[b.order[b.turn]]
func waiting() -> bool:
	var u = current()
	return u != null and u.side == "player" and not G.battle.auto

func new_round() -> void:
	var b: Dictionary = G.battle
	b.round += 1
	if b.round > MAX_ROUNDS:
		finish("draw" if b.kind == "attack" else "win")
		return
	end_round_effects()
	var ord := []
	for i in b.units.size():
		if not b.units[i].dead: ord.append({"i": i, "k": speed_of(b.units[i]) + randf() * 0.5})
	ord.sort_custom(func(x, y): return x.k > y.k)
	b.order = ord.map(func(x): return x.i)
	b.turn = 0
	say("— Round %d —" % b.round)
	start_turn()

func start_turn() -> void:
	var b: Dictionary = G.battle
	while b.turn < b.order.size() and b.units[b.order[b.turn]].dead: b.turn += 1
	if b.turn >= b.order.size():
		new_round()
		return
	var u: Dictionary = b.units[b.order[b.turn]]
	for w in u.weapons: w.cdLeft = maxi(0, w.cdLeft - 1)
	if u.restoreCd > 0: u.restoreCd -= 1
	var skip = tick_effects(u)
	if skip:
		var d: Dictionary = D.battleEffects[skip.key]
		say("%s is %s and loses its turn%s." % [u.name, d.name.to_lower(), (" (%d more)" % skip.turns) if skip.turns > 0 else ""], "enemy" if u.side == "player" else "player")
		fx(b.units.find(u), "skip", {"label": "%s %s" % [d.icon, d.name.to_upper()]})
		end_turn()
		return
	if not u.weapons.any(func(w): return ready(w)):
		say(u.name + " recharges its weapons.")
		end_turn()

func end_turn() -> void:
	var b: Dictionary = G.battle
	if b.phase != "fight": return
	if alive("enemy").is_empty():
		finish("win")
		return
	if alive("player").is_empty():
		finish("lose")
		return
	b.turn += 1
	start_turn()

# Advance one step for a computer-controlled ship (enemy, or yours on Auto). Returns false if waiting for the player.
func step() -> bool:
	var b = B()
	if not b or b.phase != "fight": return false
	var u = current()
	if not u: return false
	if u.side == "player" and not b.auto: return false
	if u.side == "player" and can_use_officer() and ability_wise(officer_def().ability.key, b):
		use_officer()
		if b.phase != "fight": return true
	var sw := swap_worth(u)
	if sw >= 0:
		swap(u, sw)
		return true
	if restore_worth(u):
		restore(u)
		return true
	var pk = choose(u)
	if pk: fire(u, pk.w, pk.t)
	else:
		say(u.name + " holds.")
		beat("hold", u)
		end_turn()
	return true

# ---------- swapping formation ----------
func in_lane(side: String, lane: int):
	for x in G.battle.units:
		if x.side == side and x.lane == lane: return x
	return null
func pushed(u: Dictionary, lane: int) -> Array:
	var a: int = u.lane
	var lo := mini(a, lane)
	var hi := maxi(a, lane)
	var dir := -1 if lane > a else 1
	var out := []
	for x in G.battle.units:
		if not is_same(x, u) and x.side == u.side and x.lane >= lo and x.lane <= hi: out.append([x, x.lane + dir])
	return out
func row_size(side: String) -> int: return G.battle.units.filter(func(x): return x.side == side).size()
func can_swap_to(u: Dictionary, lane: int) -> bool: return not u.dead and lane != u.lane and lane >= 0 and lane < row_size(u.side)
func pack() -> void:
	for side in ["player", "enemy"]:
		var row: Array = G.battle.units.filter(func(u): return u.side == side)
		row.sort_custom(func(a, c): return a.lane < c.lane)
		for i in row.size(): row[i].lane = i
func shift(u: Dictionary, lane: int) -> Callable:
	var moves := pushed(u, lane)
	var old := [[u, u.lane]]
	for m in moves: old.append([m[0], m[0].lane])
	for m in moves: m[0].lane = m[1]
	u.lane = lane
	return func():
		for o in old: o[0].lane = o[1]
func swap(u: Dictionary, lane: int) -> bool:
	if not can_swap_to(u, lane): return false
	var moved := pushed(u, lane).filter(func(m): return not m[0].dead).size()
	var b: Dictionary = G.battle
	var before := []
	for x in b.units:
		if x.side == u.side: before.append([x, x.lane])
	shift(u, lane)
	var list := []
	for e in before:
		if e[0].lane != e[1]: list.append([b.units.find(e[0]), e[1] - e[0].lane])
	b.moves = {"t": now_ms(), "list": list}
	beat("swap", u)
	fx(b.units.find(u), "move", {"label": "⇄ LANE %d" % (lane + 1)})
	u.swapped = b.round
	var mv := ""
	if moved: mv = "; %s room" % ("one ship makes" if moved == 1 else "%d ships make" % moved)
	say("%s moves to lane %d%s." % [u.name, lane + 1, mv], u.side)
	end_turn()
	return true
func swap_turn(lane: int) -> bool:
	var u = current()
	if not u or u.side != "player": return false
	return swap(u, lane)
func best_shot(u: Dictionary) -> float:
	var t = target_for(u)
	if not t: return 0.0
	var best := 0.0
	for w in u.weapons:
		if ready(w): best = max(best, expected(u, w, t))
	return best
func swap_worth(u: Dictionary) -> int:
	if u.swapped != null and u.swapped >= G.battle.round - 1: return -1
	if not u.weapons.any(func(w): return ready(w)): return -1
	var now := best_shot(u)
	var best := -1
	var best_gain := 0.0
	for lane in lane_count():
		if not can_swap_to(u, lane): continue
		var mates: Array = pushed(u, lane).map(func(m): return m[0]).filter(func(x): return not x.dead)
		var before := now
		for x in mates: before += best_shot(x)
		var undo := shift(u, lane)
		var after := best_shot(u)
		for x in mates: after += best_shot(x)
		undo.call()
		var gain := after - before - now * 0.6
		if gain > best_gain and after > before * 1.4:
			best_gain = gain
			best = lane
	return best

func unit_power(u: Dictionary) -> float:
	if u.dead: return 0.0
	var dmg := 0.0
	for w in u.weapons:
		if w.kind == "special": dmg += Ships.weapon_value(w) if ready(w) or w.usesLeft == null else 0.0
		else: dmg += w.dmg * u.dmgMult / (1 + w.cd * 0.6)
	return (u.shield + u.hull) * 0.25 + dmg * 2 + u.speed
func side_power(side: String) -> int:
	var t := 0.0
	for u in G.battle.units:
		if u.side == side: t += unit_power(u)
	return int(round(t))

# The player's action: fire weapon w_idx. t_idx: a unit index, for a special weapon aimed at one of your own ships.
func act(w_idx: int, t_idx: int = -1) -> bool:
	var u = current()
	if not u or u.side != "player" or w_idx >= u.weapons.size(): return false
	var w: Dictionary = u.weapons[w_idx]
	var t = G.battle.units[t_idx] if t_idx >= 0 and t_idx < G.battle.units.size() else target_for(u)
	if not ready(w) or not t: return false
	fire(u, w, t)
	return true

# Floating labels over a card (MISS, RESTORED, damage) that stay up for a while.
func fx(unit: int, kind: String, data: Dictionary = {}) -> void:
	var b: Dictionary = G.battle
	var t := now_ms()
	b.fx = b.fx.filter(func(f): return t - f.t < D.battleFxMs and f.unit != unit)
	var e := {"unit": unit, "kind": kind, "t": t}
	e.merge(data)
	b.fx.append(e)
	if quiet: return
	var rate := 0.94 + randf() * 0.12
	if kind == "miss": Audio.sfx("miss", rate)
	elif kind == "restore": Audio.sfx("restore")
	elif kind == "hit": Audio.sfx("hull" if data.get("hu", 0) > 0 else "shield", rate)

# The pause after an action before the next computer-controlled ship acts.
func beat(kind: String, a = null, w = null) -> void:
	var b: Dictionary = G.battle
	b.beat = {"kind": kind, "t": now_ms(), "ms": D.battlePace.get(kind, 1000), "from": b.units.find(a) if a else -1, "w": w.name if w else "", "side": a.side if a else ""}

# ---------- restore ----------
func restore_gain(u: Dictionary) -> Dictionary:
	return {"shield": min(u.shieldMax - u.shield, round(u.shieldMax * D.restore.shield)), "hull": min(u.hullMax - u.hull, round(u.hullMax * D.restore.hull))}
func can_restore(u: Dictionary) -> bool:
	if u.restoreCd > 0: return false
	var g := restore_gain(u)
	return g.shield > 0 or g.hull > 0
func restore(u) -> bool:
	if not u or not can_restore(u): return false
	var g := restore_gain(u)
	u.shield += g.shield
	u.hull += g.hull
	var parts := []
	if g.shield: parts.append("%d shield" % g.shield)
	if g.hull: parts.append("%d hull" % g.hull)
	say("%s holds position and restores %s." % [u.name, " and ".join(parts)], u.side)
	u.restoreCd = int(D.restore.cd) + 1
	G.battle.lastHit = {"to": G.battle.units.find(u), "t": now_ms(), "restore": true}
	fx(G.battle.units.find(u), "restore")
	beat("restore", u)
	end_turn()
	return true
func restore_turn() -> bool:
	var u = current()
	if not u or u.side != "player": return false
	return restore(u)
func restore_worth(u: Dictionary) -> bool:
	if u.hull > u.hullMax * 0.5 or not can_restore(u): return false
	var g := restore_gain(u)
	return (g.shield * 0.6 + g.hull) * 0.6 > best_shot(u)

# Play the rest of the battle instantly (both sides on Auto).
func resolve() -> void:
	var b = B()
	if not b or b.phase != "fight": return
	b.auto = true
	var guard := 0
	quiet = true
	while is_same(G.get("battle"), b) and b.phase == "fight" and guard < 2000:
		guard += 1
		step()
	quiet = false
	if b.phase == "over" and b.result: Audio.sfx("victory" if b.result == "win" else "defeat")

func retreat() -> void:
	var b = B()
	if not b or b.phase != "fight": return
	say("Your ships break off and run.")
	finish("retreat" if b.kind == "attack" else "lose")

# ---------- damage ----------
func size_mult(a: Dictionary, t: Dictionary) -> float:
	if D.sizes[a.size].beats == t.size: return D.sizeAdvantage
	if D.sizes[t.size].beats == a.size: return D.sizeDisadvantage
	return 1.0
func hit_chance(w: Dictionary, t: Dictionary, a = null) -> float:
	var lane: float = D.offLaneHit if a and a.lane != t.lane else 1.0
	var track: float = D.largeVsSmallHit if a and a.size == "L" and t.size == "S" else 1.0
	var aug: float = State.mods().acc * a.accMult if a and a.side == "player" else 1.0
	var size: float = D.sizes[a.size].get("accuracy", 1.0) if a and D.sizes.has(a.size) else 1.0
	var fxm: float = effect_mult(a, "hit") if a else 1.0
	return clamp((w.acc / 100.0) * (1 - evasion(t) / 100.0) * lane * track * aug * size * fxm, 0.05, 1.0)

# Damage a weapon would do right now: { shield, hull } taken off the target (before randomness).
func preview(a: Dictionary, w: Dictionary, t: Dictionary, roll: float = 1.0) -> Dictionary:
	if w.kind == "special": return {"shield": 0.0, "hull": 0.0}
	var dt: Dictionary = D.damageTypes[w.kind]
	var officer := 1.5 if a.broadside else 1.0
	var kind_mult: float = a.energyMult if w.kind == "energy" else (a.physMult if w.kind == "physical" else 1.0)
	var base: float = w.dmg * a.dmgMult * kind_mult * size_mult(a, t) * roll * officer * effect_mult(a, "dmgOut") * effect_mult(t, "dmgIn")
	var to_shield := 0.0
	var to_hull := 0.0
	if t.shield > 0:
		var eff: float = base * dt.shield
		if eff <= t.shield: to_shield = eff
		else:
			to_shield = t.shield
			to_hull = base * (1 - t.shield / eff) * dt.hull
	else:
		to_hull = base * dt.hull
	return {"shield": to_shield, "hull": min(t.hull, to_hull)}

func fire(a: Dictionary, w: Dictionary, t: Dictionary) -> void:
	var b: Dictionary = G.battle
	beat("special" if w.kind == "special" else "fire", a, w)
	if w.kind == "special":
		special(a, w, t)
		return
	w.cdLeft = w.cd + 1
	var broadside: bool = a.broadside
	a.broadside = false
	var across := " (across lanes)" if a.lane != t.lane else ""
	var ai : int = b.units.find(a)
	var ti : int = b.units.find(t)
	if randf() > hit_chance(w, t, a):
		say("%s fires %s at %s%s: missed." % [a.name, w.name, t.name, across], a.side)
		b.lastHit = {"from": ai, "to": ti, "t": now_ms(), "miss": true}
		fx(ti, "miss")
		end_turn()
		return
	a.broadside = broadside
	var cover = null
	for e in t.effects:
		if D.battleEffects.get(e.key, {}).get("block") and live(e): cover = e
	if cover:
		t.effects.erase(cover)
		a.broadside = false
		say("%s fires %s at %s%s: an interceptor shoots it down." % [a.name, w.name, t.name, across], a.side)
		b.lastHit = {"from": ai, "to": ti, "t": now_ms(), "miss": true}
		fx(ti, "skip", {"label": "⛊ INTERCEPTED"})
		end_turn()
		return
	var d := preview(a, w, t, U.rand(0.9, 1.1))
	a.broadside = false
	t.shield = max(0.0, round((t.shield - d.shield) * 10) / 10.0)
	t.hull = max(0.0, round((t.hull - d.hull) * 10) / 10.0)
	var sm := size_mult(a, t)
	var parts := []
	if d.shield >= 0.5: parts.append("%d shield" % round(d.shield))
	if d.hull >= 0.5: parts.append("%d hull" % round(d.hull))
	var line := "%s hits %s%s with %s: %s%s." % [a.name, t.name, across, w.name, " + ".join(parts) if parts.size() else "no damage", " (size advantage!)" if sm > 1 else (" (size disadvantage)" if sm < 1 else "")]
	if t.hull <= 0:
		t.dead = true
		line += " %s is destroyed!" % t.name
		if not quiet: Audio.sfx("explode", 0.9 + randf() * 0.2)
	say(line, a.side)
	b.lastHit = {"from": ai, "to": ti, "t": now_ms()}
	fx(ti, "hit", {"sh": int(round(d.shield)), "hu": int(round(d.hull))})
	end_turn()

# Enemy (and Auto) choice: the target is fixed by lane; pick the weapon with the best expected damage.
func choose(u: Dictionary):
	var t = target_for(u)
	if not t: return null
	var best = null
	for w in u.weapons:
		if not ready(w): continue
		var v := expected(u, w, t) * U.rand(0.9, 1.1)
		if w.kind == "special" and v <= 0: continue
		if best == null or v > best.v: best = {"w": w, "t": t, "v": v}
	return best

# ---------- special weapons ----------
func special(a: Dictionary, w: Dictionary, t: Dictionary) -> void:
	var b: Dictionary = G.battle
	var m: Dictionary = D.weaponModels.get(w.model, {})
	var ai : int = b.units.find(a)
	w.cdLeft = w.cd + 1
	if w.usesLeft != null: w.usesLeft -= 1
	b.lastHit = {"from": ai, "to": b.units.find(t), "t": now_ms()}
	match m.get("effect", ""):
		"overdrive":
			for x in [t, a]:
				x.shield = 0.0
				x.hull = 0.0
				x.dead = true
				fx(b.units.find(x), "skip", {"label": "✦ OVERDRIVE"})
			if not quiet: Audio.sfx("explode", 0.7)
			say("%s overloads its slipspace generator: %s and %s are torn out of space!" % [a.name, a.name, t.name], a.side)
		"emp":
			for x in b.units:
				if not x.dead and x.shield > 0:
					x.shield = 0.0
					fx(b.units.find(x), "skip", {"label": "⚡ SHIELDS DOWN"})
			say("%s fires an EMP Shock: every shield in the battle collapses." % a.name, a.side)
		"virus":
			var g = guided_target(a)
			if g: t = g
			var across := " (guided)" if a.lane != t.lane else ""
			b.lastHit.to = b.units.find(t)
			add_effect(t, "hacked", 2, a.name)
			say("%s's %s hits %s%s: its systems are hacked for 2 turns (+25 %% damage taken)." % [a.name, w.name, t.name, across], a.side)
			fx(b.units.find(t), "skip", {"label": "☣ HACKED"})
		"interceptor":
			var own = t if t.side == a.side and not t.dead else protect_target(a)
			if own:
				add_effect(own, "intercept", "battle", a.name)
				b.lastHit = {"from": ai, "to": b.units.find(own), "t": now_ms()}
				say("%s launches %s: it stands guard over %s, ready to take down the next shot." % [a.name, w.name, "itself" if is_same(own, a) else own.name], a.side)
				fx(b.units.find(own), "skip", {"label": "⛊ COVERED"})
	end_turn()

func threat(x: Dictionary) -> float:
	var t = target_for(x)
	if not t: return 0.0
	var best := 0.0
	for w in x.weapons:
		if w.kind != "special": best = max(best, expected(x, w, t))
	return best
func incoming(x: Dictionary) -> float:
	var best := 0.0
	for f in alive("enemy" if x.side == "player" else "player"):
		if is_same(target_for(f), x): best = max(best, threat(f))
	return best
func protect_target(u: Dictionary):
	var best = null
	for x in alive(u.side):
		if has_effect(x, "intercept"): continue
		if best == null or incoming(x) > incoming(best): best = x
	return best
func guided_target(u: Dictionary):
	var best = null
	for x in alive("enemy" if u.side == "player" else "player"):
		if has_effect(x, "hacked"): continue
		if best == null or threat(x) > threat(best): best = x
	return best
func special_worth(u: Dictionary, w: Dictionary, t: Dictionary) -> float:
	var m: Dictionary = D.weaponModels.get(w.model, {})
	var foe := "enemy" if u.side == "player" else "player"
	match m.get("effect", ""):
		"overdrive":
			var gain := unit_power(t) - unit_power(u) * 1.3
			return (t.shield * 0.6 + t.hull + gain) * 1.5 if gain > 0 else 0.0
		"emp":
			var theirs := _sum(alive(foe), "shield")
			var ours := _sum(alive(u.side), "shield")
			return (theirs - ours) * 1.2 + 10 if theirs > ours * 1.05 and theirs > 20 else 0.0
		"virus":
			var g = guided_target(u)
			if not g: return 0.0
			return threat(g) * 1.6 + (g.shield * 0.6 + g.hull) * 0.1
		"interceptor":
			var p = protect_target(u)
			return incoming(p) * 0.9 if p else 0.0
	return 0.0

# Expected value of a shot (hull counts more, kills count most).
func expected(u: Dictionary, w: Dictionary, t: Dictionary) -> float:
	if w.kind == "special": return special_worth(u, w, t)
	var d := preview(u, w, t)
	var v: float = (d.shield * 0.6 + d.hull) * hit_chance(w, t, u)
	if d.hull >= t.hull: v *= 2.5
	return v

func say(text: String, side: String = "") -> void:
	var b: Dictionary = G.battle
	b.log.append({"t": text, "s": side})
	if b.log.size() > 80: b.log.pop_front()

# ---------- the end ----------
func finish(result: String) -> void:
	var b: Dictionary = G.battle
	var s: Dictionary = G.systems[b.sys]
	b.phase = "over"
	b.result = result
	if not quiet: Audio.sfx("victory" if result == "win" else "defeat")
	var m := State.mods()
	var my_lost := []
	var their_lost := []
	var buried := []
	var blueprints := {}
	var mine: Array = b.units.filter(func(x): return x.side == "player" and not is_def(x))
	var maint_note := []
	for u in mine:
		if u.dead: continue
		var ship = G.ships.get(u.ref)
		if not ship: continue
		var h0: float = u.get("hull0", u.hullMax)
		ship.maint = maxi(ship.get("maint", 0), Ships.maint_cycles(max(0.0, h0 - u.hull) / u.hullMax if u.hullMax else 0.0))
		maint_note.append("%s %d" % [ship.name, ship.maint])
	b.maint = ("In maintenance (Cycles): %s." % ", ".join(maint_note)) if maint_note.size() else ""
	for u in mine:
		var ship = G.ships.get(u.ref)
		if not ship: continue
		if u.dead:
			my_lost.append(ship.name)
			if Ships.bury(ship, "the battle at " + s.name): buried.append(ship.name)
			G.ships.erase(u.ref)
			var bp = Ships.blueprint_roll(ship, D.blueprints.ownChance)
			if bp: blueprints[bp] = blueprints.get(bp, 0) + 1
		else:
			ship.hullNow = maxi(1, int(round(u.hull / m.hp)))
	for u in b.units:
		if u.side == "enemy" and u.dead and not is_def(u):
			var bp = Ships.blueprint_roll(u, D.blueprints.enemyChance)
			if bp: blueprints[bp] = blueprints.get(bp, 0) + 1
	var enemy_ships: Array = (s.guard.ships if s.get("guard") else []) if b.kind == "attack" else b.threat.ships
	var dead_idx := {}
	for u in b.units:
		if u.side != "enemy" or is_def(u): continue
		if u.ref >= enemy_ships.size(): continue
		var ship: Dictionary = enemy_ships[u.ref]
		if u.dead:
			their_lost.append(ship.name)
			dead_idx[u.ref] = true
		else: ship.hullNow = maxi(1, int(round(u.hull)))
	var survivors := []
	for i in enemy_ships.size():
		if not dead_idx.has(i): survivors.append(enemy_ships[i])
	if b.kind == "attack" and s.get("guard"): s.guard.ships = survivors
	if b.kind == "defend": b.threat.ships = survivors

	var won := result == "win"
	var outcome := ""
	var gains := {"res": {}, "weapons": [], "blueprints": blueprints}
	if won:
		Audio.voice("win")
		G.stats.battlesWon += 1
		if b.kind == "defend": G.stats.raidsRepelled = G.stats.get("raidsRepelled", 0) + 1
		if b.kind == "attack" and s.get("guard") and s.guard.owner == "pirate":
			G.stats.piratesBeaten = G.stats.get("piratesBeaten", 0) + 1
			if s.guard.name == "Pirate Warlord": G.stats.warlordsBeaten = G.stats.get("warlordsBeaten", 0) + 1
		if b.kind == "attack" and s.owner and s.owner != "player":
			if not G.stats.has("captured"): G.stats.captured = {}
			G.stats.captured[s.owner] = G.stats.captured.get(s.owner, 0) + 1
		if b.units.filter(func(x): return x.side == "enemy" and not is_def(x)).size() >= 5 and not b.units.any(func(x): return x.side == "player" and not is_def(x) and x.dead):
			G.stats.flawless = G.stats.get("flawless", 0) + 1
		var drops := []
		var killed: Array = b.units.filter(func(x): return x.side == "enemy" and x.dead and not is_def(x))
		for x in killed:
			if D.shipTypes[x.type].get("monster"): continue
			if randf() < 0.3 and x.weapons.size():
				var w: Dictionary = U.pick(x.weapons).duplicate(true)
				w.erase("cdLeft")
				w.erase("usesLeft")
				w.id = "w%d" % G.nextWeaponId
				G.nextWeaponId += 1
				drops.append(w.name if Ships.armory_add(w) else w.name + " (auto-scrapped)")
		var shards: float = round((D.battleShards.base + D.battleShards.perKill * killed.size()) * 100) / 100.0
		G.res.crypto = round((G.res.crypto + shards) * 100) / 100.0
		var salvage := {}
		for x in killed:
			if not D.sizes.has(x.size): continue
			var c := Ships.build_cost(x.size)
			for k in c: salvage[k] = salvage.get(k, 0.0) + c[k] * D.battleSalvage
		for k in salvage.keys():
			salvage[k] = floor(salvage[k])
			if salvage[k] > 0: G.res[k] += salvage[k]
			else: salvage.erase(k)
		var res := salvage.duplicate()
		if shards > 0: res.crypto = shards
		gains = {"res": res, "weapons": drops, "blueprints": blueprints}
		var sv := []
		for k in salvage: sv.append("%d %s" % [salvage[k], D.resources[k].name])
		outcome = "Victory. +%s Crypto Shards%s.%s" % [str(shards), (", salvage " + ", ".join(sv)) if sv.size() else "", (" Salvaged %s." % ", ".join(drops)) if drops.size() else ""]
		if b.kind == "attack":
			if s.owner and s.owner != "player":
				var old = Colonies.capture(s.id, "player")
				s.guard = null
				G.stats.coloniesTaken += 1
				Explore.reveal(s.id)
				outcome += " %s falls to the Covenant. Survivors of %s are put to work." % [s.name, D.factions[old].name]
			else:
				s.guard = null
				outcome += " %s is clear." % s.name
		else:
			outcome += " %s holds." % s.name
	else:
		G.stats.battlesLost += 1
		if b.kind == "defend":
			var att: String = b.threat.owner
			Colonies.capture(s.id, att)
			s.guard = {"owner": att, "name": D.factions[att].short + " Garrison", "ships": Ships.fit_fleet(survivors)}
			outcome = "Defeat. ☠ %s has fallen to %s. Its people will not be seen again." % [s.name, D.factions[att].name]
		elif result == "retreat": outcome = "Your ships withdraw."
		elif result == "draw": outcome = "Neither side breaks. Your ships withdraw."
		else: outcome = "Defeat. Your ships are gone, and so are their crews."
	var enemy_name: String
	if b.kind == "attack":
		if s.get("guard"): enemy_name = s.guard.name
		elif s.owner and D.factions.has(s.owner): enemy_name = D.factions[s.owner].name
		else: enemy_name = "Pirates"
	else: enemy_name = b.threat.name
	if blueprints.size(): outcome += " Blueprints recovered: %s." % Ships.bp_text(blueprints)
	say(outcome)
	var rep := {"c": G.cycle, "sys": s.name, "enemy": enemy_name, "myLost": my_lost, "theirLost": their_lost, "outcome": outcome, "won": won, "lost": not won, "gains": gains.res, "blueprints": blueprints}
	var relief = null if Ships.all().size() else Ships.check_relief()
	b.report = {"result": result, "sys": s.name, "enemy": enemy_name, "myLost": my_lost, "theirLost": their_lost, "gains": gains, "maint": maint_note, "buried": buried,
		"relief": Ships.fleet_ships(relief).map(func(x): return "%s %s" % [D.shipRarities[x.rarity].name, D.shipTypes[x.type].name]) if relief else null}
	if buried.size(): Log.add("☩ %s %s laid in the Graveyard. On Learning, a fallen ship can be revived in the Hangar for what it first cost." % [", ".join(buried), "are" if buried.size() > 1 else "is"])
	G.reports.push_front(rep)
	if G.reports.size() > 30: G.reports.resize(30)
	if b.maint: say(b.maint)
	Log.add("⚔ Battle at %s. Lost: %s. Destroyed: %s. %s%s" % [s.name, ", ".join(my_lost) if my_lost.size() else "none", ", ".join(their_lost) if their_lost.size() else "none", outcome, (" " + b.maint) if b.maint else ""], "good" if won else "bad")
	if not State.sandboxed: report.emit(b.report)
	Achievements.check()
	Ships.cleanup()
	var f = Ships.fleet(b.fleetId) if b.fleetId != null else null
	if f:
		if b.kind == "attack": Missions.send_home(f.id)
		else: f.mission = null
	check_factions()
	Audio.music_battle(0.5 if won else 1.0)

# Leave the result screen; start the next queued battle, if any.
func close() -> void:
	if not G.get("battle") or G.battle.phase != "over": return
	G.battle = null
	next(true)

func check_factions() -> void:
	for id in AI.IDS:
		var ai: Dictionary = G.ai[id]
		if not ai.alive or G.systems.any(func(s): return s.owner == id): continue
		ai.alive = false
		G.threats = G.threats.filter(func(t): return t.owner != id)
		Log.add("%s is extinguished. Its last ships drift dark and silent." % D.factions[id].name, "good")
	if not G.systems.any(func(s): return s.owner == "player"): G.over = "lose"
	elif not G.ai.chorus.alive and not G.ai.remnant.alive: G.over = "win"
