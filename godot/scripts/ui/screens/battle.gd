# Voyager — the Battle screen: choosing defenders, the board of lanes, your ship's actions, the log.
extends VBoxContainer

const UNIT := preload("res://scenes/components/unit_card.tscn")
var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G
var target := -1     # the enemy unit you aim at (index into b.units)
var _t := 0.0

func _ready() -> void:
	%DefendNone.pressed.connect(func():
		Battle.defend_with(null)
		Game.changed.emit())
	%Continue.pressed.connect(func():
		Battle.close()
		State.save()
		Game.changed.emit()
		if not G.get("battle"): UI.go(UI.DEFAULT_SCREEN))

# While the computer acts, redraw now and then so combat text appears and fades.
func _process(delta: float) -> void:
	if not visible or G.is_empty(): return
	var b = G.get("battle")
	if b and b.phase == "fight" and not Battle.waiting():
		_t += delta
		if _t > 0.5:
			_t = 0.0
			UI.refresh()

func enemy_owner(b: Dictionary) -> String:
	if b.kind == "defend": return b.threat.get("owner", "pirate")
	var s: Dictionary = G.systems[b.sys]
	var g = Missions.guard(s)
	if g: return g.owner
	return s.owner if s.owner else "pirate"

func refresh() -> void:
	var b = G.get("battle")
	%NoBattle.visible = b == null
	%Setup.visible = b != null and b.phase == "setup"
	%Fight.visible = b != null and b.phase != "setup"
	if b == null:
		Kit.clear(%Reports)
		for rep in G.reports.slice(0, 10):
			%Reports.add_child(Kit.lbl("C%d · %s vs %s — %s" % [rep.c, rep.sys, rep.enemy, rep.outcome], Kit.C_GOOD if rep.won else Kit.C_BAD))
	elif b.phase == "setup": _setup(b)
	else: _fight(b)

func _setup(b: Dictionary) -> void:
	var s: Dictionary = G.systems[b.sys]
	%SetupTitle.text = "⚠ %s reaches %s" % [b.threat.name, s.name]
	%SetupInfo.text = "%s · power %d" % [Txt.plural(b.threat.ships.size(), "enemy ship"), int(Ships.group_power(b.threat.ships))]
	Kit.clear(%SetupShips)
	var own := enemy_owner(b)
	for sh in b.threat.ships:
		var t := Kit.tex(Art.ship(sh.type, own, sh.get("variant", 0)), 1)
		t.flip_v = true
		t.tooltip_text = Txt.ship_tip(sh)
		%SetupShips.add_child(t)
	var def = Ships.defense_stats(s)
	%SetupDefenses.visible = def != null
	if def:
		%SetupDefenses.text = "⛨ Planetary defenses join the fight: shield %d · hull %d" % [def.shield, def.hull]
		%SetupDefenses.add_theme_color_override("font_color", Color("#7aa6e0"))
	%DefendNone.text = "Defenses only" if def else "Don't defend"
	Kit.clear(%SetupFleets)
	var fl := Ships.by_readiness(Ships.idle_fleets())
	%NoFleet.visible = fl.is_empty()
	for x in fl:
		var h := Kit.hbox()
		var ships := Ships.fleet_ships(x)
		var m := Ships.maint_count(x)
		h.add_child(Kit.lbl("%s · %s · power %d%s" % [x.name, Txt.plural(ships.size(), "ship"), int(Ships.group_power(ships)), (" · %d in maintenance" % m) if m else ""]))
		h.add_child(Kit.spacer())
		h.add_child(Kit.btn("Defend", func():
			Battle.defend_with(x.id)
			Game.changed.emit()))
		%SetupFleets.add_child(Kit.card(h, &"Card2"))

func _fight(b: Dictionary) -> void:
	var s: Dictionary = G.systems[b.sys]
	%FightTitle.text = "Battle at " + s.name
	%Round.text = "Round %d" % max(1, b.round)
	%Power.text = "Your power %d · theirs %d" % [Battle.side_power("player"), Battle.side_power("enemy")]
	%Queue.visible = G.battleQueue.size() > 0
	%Queue.text = "+%s waiting" % Txt.plural(G.battleQueue.size(), "more battle")
	var cur = Battle.current()
	if target < 0 or target >= b.units.size() or b.units[target].dead or b.units[target].side != "enemy":
		var t = Battle.target_for(cur) if cur and cur.side == "player" else null
		target = b.units.find(t) if t else -1
	_row(%EnemyRow, b, "enemy", cur)
	_row(%PlayerRow, b, "player", cur)
	_controls(b, cur)
	Kit.clear(%Log)
	for e in b.log.slice(max(0, b.log.size() - 12)):
		%Log.add_child(Kit.wrap(e.t, Kit.C_GOOD if e.s == "player" else (Kit.C_BAD if e.s == "enemy" else Kit.C_TEXT)))
	await get_tree().process_frame
	%LogScroll.scroll_vertical = 100000

func _row(row: Control, b: Dictionary, side: String, cur) -> void:
	Kit.clear(row)
	var idx := []
	for i in b.units.size():
		if b.units[i].side == side: idx.append(i)
	idx.sort_custom(func(a, c): return (b.units[a].lane if b.units[a].lane != null else 99) < (b.units[c].lane if b.units[c].lane != null else 99))
	var own := enemy_owner(b)
	for i in idx:
		var card := UNIT.instantiate()
		row.add_child(card)
		card.show_unit(b, i, is_same(cur, b.units[i]), i == target, own)
		card.clicked.connect(func(k):
			target = k
			UI.refresh())

func _controls(b: Dictionary, u) -> void:
	var over: bool = b.phase == "over"
	%Over.visible = over
	%Status.visible = not over
	%Actions.visible = not over
	if over:
		var res: String = b.result
		%Result.text = {"win": "Victory!", "lose": "Defeat.", "retreat": "You withdrew."}.get(res, res)
		%Result.add_theme_color_override("font_color", Kit.C_GOOD if res == "win" else Kit.C_BAD)
		%Maint.visible = b.get("maint", "") != ""
		%Maint.text = b.get("maint", "")
		%Continue.text = "Continue" + (" to the next battle" if G.battleQueue.size() else "")
		return
	Kit.clear(%Actions)
	if Battle.waiting():
		%Status.text = "Your move: %s" % u.name
		var t = b.units[target] if target >= 0 and target < b.units.size() else Battle.target_for(u)
		var ti: int = b.units.find(t) if t else -1
		for wi in u.weapons.size():
			var w: Dictionary = u.weapons[wi]
			var why := ""
			if not Battle.ready(w): why = ("Reloading: %d" % w.cdLeft) if w.cdLeft > 0 else "No uses left"
			var label: String = w.name
			if t and w.kind != "special":
				var pv := Battle.preview(u, w, t)
				label += "  %d%% · ⛉%d ✚%d" % [int(Battle.hit_chance(w, t, u) * 100), int(pv.shield), int(pv.hull)]
			elif w.kind == "special": label += "  ✦"
			%Actions.add_child(Kit.btn("⚔ " + label, func(): if Battle.act(wi, ti): Game.changed.emit(), why, Txt.weapon_tip(w)))
		%Actions.add_child(Kit.btn("✚ Restore", func(): if Battle.restore_turn(): Game.changed.emit(), "" if Battle.can_restore(u) else "Not ready",
			"Regain %d %% shields and %d %% hull instead of firing" % [int(D.restore.shield * 100), int(D.restore.hull * 100)]))
		%Actions.add_child(Kit.btn("◀ Lane", func(): if Battle.swap_turn(u.lane - 1): Game.changed.emit(), "" if Battle.can_swap_to(u, u.lane - 1) else "Can't move"))
		%Actions.add_child(Kit.btn("Lane ▶", func(): if Battle.swap_turn(u.lane + 1): Game.changed.emit(), "" if Battle.can_swap_to(u, u.lane + 1) else "Can't move"))
		var o = Battle.officer_def()
		if o: %Actions.add_child(Kit.btn("★ " + o.ability.name, func(): if Battle.use_officer(): Game.changed.emit(), "" if Battle.can_use_officer() else "Used", o.ability.text))
	else:
		%Status.text = ("%s acts…" % u.name) if u else "…"
	var ai_why := "" if Research.can_auto_battle() else "Research Combat AI"
	if b.auto:
		%Actions.add_child(Kit.btn("Manual", func():
			b.auto = false
			UI.refresh()))
	else:
		%Actions.add_child(Kit.btn("Auto", func():
			b.auto = true
			UI.refresh(), ai_why, "Your ships fight on their own"))
	%Actions.add_child(Kit.btn("Resolve", func():
		Battle.resolve()
		Game.changed.emit(), ai_why, "Fight the battle out instantly"))
	%Actions.add_child(Kit.btn("Retreat", func(): UI.confirm("Break off and run? Ships that can't get away are lost.", func():
		Battle.retreat()
		Game.changed.emit())))
