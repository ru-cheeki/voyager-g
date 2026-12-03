# Voyager — text the screens share: resource amounts, yields, planet lines, weapons, mission and log rows (BBCode).
class_name Txt
extends RefCounted

static func D() -> Dictionary: return DB.D

static func res(k: String, v: float) -> String:
	var r: Dictionary = DB.D.resources[k]
	return "[color=%s]%s%s[/color]" % [r.color, r.icon, U.amount(k, v)]

static func yields(y: Dictionary) -> String:
	var parts := []
	for k in DB.D.resources:
		if y.get(k, 0.0) > 0.004: parts.append("[color=%s]%s+%s[/color]" % [DB.D.resources[k].color, DB.D.resources[k].icon, U.rate(k, y[k])])
	for k in y.get("inputs", {}):
		if y.inputs[k] > 0.004: parts.append("[color=%s]%s−%s[/color]" % [DB.D.resources[k].color, DB.D.resources[k].icon, U.fmt1(y.inputs[k])])
	return " ".join(parts) if parts.size() else "[color=#8a7f6a]nothing yet[/color]"

static func planet(p: Dictionary) -> String:
	var hab: Dictionary = DB.D.habitability[str(int(p.hab))]
	return "%s · %s · [color=%s]%s[/color]" % [Planets.label(p), DB.D.planetSizes[p.size].name, hab.color, hab.name]

static func rarity_col(r: String) -> String: return DB.D.shipRarities[r].color

static func weapon(w: Dictionary) -> String:
	var m: Dictionary = DB.D.weaponModels.get(w.model, {})
	var dt: Dictionary = DB.D.damageTypes.get(w.kind, {})
	var s := "[color=%s]%s[/color] [color=#8a7f6a]%s[/color] " % [rarity_col(w.rarity), w.name, w.size]
	if w.kind == "special": s += "[color=#e0b050]✦ special[/color]"
	else: s += "[color=%s]%s %d dmg[/color] · %d%% acc" % [dt.get("color", "#d8c8a0"), dt.get("icon", ""), int(w.dmg), int(w.acc)]
	if int(w.get("cd", 0)) > 0: s += " · cd %d" % int(w.cd)
	if m.get("uses") != null: s += " · %d use%s" % [int(m.uses), "s" if int(m.uses) != 1 else ""]
	return s

static func weapon_tip(w: Dictionary) -> String: return DB.D.weaponModels.get(w.model, {}).get("desc", "")

static func ship_title(sh: Dictionary) -> String:
	return "[color=%s]%s[/color] [color=#8a7f6a]%s %s · %s[/color]" % [rarity_col(sh.rarity), sh.name, DB.D.shipRarities[sh.rarity].name, DB.D.shipTypes[sh.type].name, sh.size]

static func ship_tip(sh: Dictionary) -> String:
	return "%s · %s %s\nshield %d · hull %d · speed %d · evasion %d" % [sh.name, DB.D.shipRarities[sh.rarity].name, DB.D.shipTypes[sh.type].name, sh.shield, sh.hull, sh.speed, sh.maneuver]

static func plural(n: int, one: String, many: String = "") -> String:
	return "%d %s" % [n, one if n == 1 else (many if many else one + "s")]

# Rows for fleets on missions, survey probes and colony expeditions.
static func mission_rows(into: Control) -> void:
	var G: Dictionary = State.G
	var any := false
	for f in G.fleets:
		if f.get("mission"):
			into.add_child(Kit.lbl("➤ %s — %s" % [f.name, Missions.label(f.mission)]))
			any = true
	for x in G.surveys:
		into.add_child(Kit.lbl("◌ Survey probe → %s · %s" % [G.systems[x.target].name, plural(x.eta, "Cycle")], Color("#6ab0d0")))
		any = true
	for x in G.expeditions:
		var s: Dictionary = G.systems[x.target]
		into.add_child(Kit.lbl("⌂ Colony expedition → %s · %s" % [Colonies.planet_name(s, s.planets[x.planet]), plural(x.eta, "Cycle")], Kit.C_GOOD))
		any = true
	if not any: into.add_child(Kit.lbl("Nothing under way.", Kit.C_DIM))

const LOG_ROW := "res://scenes/components/log_row.tscn"
static func log_rows(into: Control, n: int) -> void:
	var scene: PackedScene = load(LOG_ROW)
	for e in State.G.log.slice(0, n):
		var r := scene.instantiate()
		into.add_child(r)
		r.show_entry(e)

static func clear(n: Node) -> void: Kit.clear(n)

# When a construction site finishes: "Cycle 6 · 2" (Cycle and sub-cycle).
static func ready_at(c: Dictionary) -> String:
	var at := Colonies.ready_at(c)
	return "Cycle %d · %d" % [at[0], at[1]]
