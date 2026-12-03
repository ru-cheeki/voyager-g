# Voyager — the Battle screen: choosing defenders, the board of lanes, your ship's actions, the log and the report.
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G
var ui
var target := -1     # the enemy unit you aim at (index into b.units)

func _process(_d: float) -> void:
	# keep the floating combat labels and the pacing visible while the computer acts
	var b = G.get("battle") if G.size() else null
	if b and ui and ui.screen == "battle" and b.phase == "fight" and not Battle.waiting():
		_t += _d
		if _t > 0.5:
			_t = 0.0
			ui.refresh()
var _t := 0.0

func enemy_owner(b: Dictionary) -> String:
	if b.kind == "defend": return b.threat.get("owner", "pirate")
	var s: Dictionary = G.systems[b.sys]
	var g = Missions.guard(s)
	if g: return g.owner
	return s.owner if s.owner else "pirate"

func build(into: Control) -> void:
	var v := Kit.vbox(8)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	into.add_child(v)
	var b = G.get("battle")
	if not b:
		v.add_child(Kit.title("No battle"))
		v.add_child(Kit.lbl("Attack a guarded or enemy system from the Star Map. Raids on your systems come here too.", Kit.C_DIM))
		for rep in G.reports.slice(0, 10):
			v.add_child(Kit.lbl("C%d · %s vs %s — %s" % [rep.c, rep.sys, rep.enemy, rep.outcome], Kit.C_GOOD if rep.won else Kit.C_BAD))
		return
	var s: Dictionary = G.systems[b.sys]
	if b.phase == "setup":
		setup(v, b, s)
		return
	var head := Kit.hbox(12)
	head.add_child(Kit.title("Battle at " + s.name))
	head.add_child(Kit.lbl("Round %d" % (b.round + 1 if b.round == 0 else b.round), Kit.C_DIM))
	head.add_child(Kit.spacer())
	head.add_child(Kit.lbl("Your power %d · theirs %d" % [Battle.side_power("player"), Battle.side_power("enemy")], Kit.C_DIM))
	if G.battleQueue.size(): head.add_child(Kit.lbl("+%d more battle%s waiting" % [G.battleQueue.size(), "s" if G.battleQueue.size() > 1 else ""], Kit.C_WARN))
	v.add_child(head)
	var board := Kit.vbox(6)
	board.add_child(row(b, "enemy"))
	board.add_child(Kit.sep())
	board.add_child(row(b, "player"))
	v.add_child(board)
	v.add_child(controls(b))
	var lg := Kit.vbox(1)
	for e in b.log.slice(max(0, b.log.size() - 10)):
		var c: Color = Kit.C_GOOD if e.s == "player" else (Kit.C_BAD if e.s == "enemy" else Kit.C_TEXT)
		lg.add_child(Kit.wrap(e.t, c))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(lg)
	v.add_child(Kit.card(sc))
	sc.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.ready.connect(func(): sc.scroll_vertical = 100000)

func setup(v: VBoxContainer, b: Dictionary, s: Dictionary) -> void:
	v.add_child(Kit.title("⚠ %s reaches %s" % [b.threat.name, s.name]))
	v.add_child(Kit.lbl("%d enemy ships · power %d" % [b.threat.ships.size(), int(Ships.group_power(b.threat.ships))], Kit.C_BAD))
	var f := Kit.flow(4)
	var own := enemy_owner(b)
	for sh in b.threat.ships:
		var t := Kit.tex(Art.ship(sh.type, own, sh.get("variant", 0)), 1)
		t.flip_v = true
		t.tooltip_text = "%s %s · shield %d hull %d" % [D.shipRarities[sh.rarity].name, D.shipTypes[sh.type].name, sh.shield, sh.hull]
		f.add_child(t)
	v.add_child(f)
	var def = Ships.defense_stats(s)
	if def: v.add_child(Kit.lbl("⛨ Planetary defenses join the fight: shield %d · hull %d" % [def.shield, def.hull], Color("#7aa6e0")))
	v.add_child(Kit.sub("Choose a fleet to defend"))
	var fl := Ships.by_readiness(Ships.idle_fleets())
	for x in fl:
		var h := Kit.hbox()
		var ships := Ships.fleet_ships(x)
		h.add_child(Kit.lbl("%s · %d ships · power %d%s" % [x.name, ships.size(), int(Ships.group_power(ships)), (" · %d in maintenance" % Ships.maint_count(x)) if Ships.maint_count(x) else ""]))
		h.add_child(Kit.spacer())
		h.add_child(Kit.btn("Defend", func():
			Battle.defend_with(x.id)
			Game.changed.emit()))
		v.add_child(Kit.card(h, Kit.C_PANEL2))
	if fl.is_empty(): v.add_child(Kit.lbl("No fleet is at home.", Kit.C_DIM))
	v.add_child(Kit.btn("Defenses only" if def else "Don't defend", func():
		Battle.defend_with(null)
		Game.changed.emit()))

func row(b: Dictionary, side: String) -> HBoxContainer:
	var h := Kit.hbox(6)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var units := []
	for i in b.units.size():
		if b.units[i].side == side: units.append(i)
	units.sort_custom(func(a, c): return (b.units[a].lane if b.units[a].lane != null else 99) < (b.units[c].lane if b.units[c].lane != null else 99))
	var cur = Battle.current()
	if side == "enemy" and (target < 0 or target >= b.units.size() or b.units[target].dead or b.units[target].side != "enemy"):
		var t = Battle.target_for(cur) if cur and cur.side == "player" else null
		target = b.units.find(t) if t else -1
	for i in units: h.add_child(card(b, i, is_same(cur, b.units[i])))
	return h

func card(b: Dictionary, i: int, acting: bool) -> PanelContainer:
	var u: Dictionary = b.units[i]
	var v := Kit.vbox(2)
	v.custom_minimum_size.x = 132
	var top := Kit.hbox(2)
	top.add_child(Kit.lbl("L%d" % (u.lane + 1) if u.lane != null else "", Kit.C_DIM, 16))
	top.add_child(Kit.spacer())
	top.add_child(Kit.lbl(u.size, Kit.C_DIM, 16))
	v.add_child(top)
	var tex: Texture2D = null
	if not Battle.is_def(u): tex = Art.ship(u.type, "player" if u.side == "player" else enemy_owner(b), u.get("variant", 0))
	if tex:
		var t := Kit.tex(tex, 1)
		t.flip_v = u.side == "enemy"
		t.custom_minimum_size = Vector2(64, 64)
		if u.dead: t.modulate = Color(0.3, 0.3, 0.3, 0.6)
		v.add_child(t)
	else:
		v.add_child(Kit.lbl("⛨", Color("#7aa6e0"), 48))
	var nm := Kit.lbl(u.name, Color(D.shipRarities.get(u.rarity, {"color": "#d8c8a0"}).color), 16)
	nm.clip_text = true
	nm.custom_minimum_size.x = 124
	v.add_child(nm)
	if u.dead:
		v.add_child(Kit.lbl("DESTROYED", Kit.C_BAD))
	else:
		v.add_child(Kit.bar(u.shield, u.shieldMax, Color("#6ab0d0"), 124, 6))
		v.add_child(Kit.bar(u.hull, u.hullMax, Color("#c05040"), 124, 6))
		v.add_child(Kit.lbl("⛉%d ✚%d" % [int(u.shield), int(u.hull)], Kit.C_DIM, 16))
		var eff := []
		for e in u.effects:
			if Battle.live(e) and D.battleEffects.has(e.key): eff.append(D.battleEffects[e.key].icon)
		if eff.size(): v.add_child(Kit.lbl(" ".join(eff), Kit.C_WARN, 16))
	# floating combat text
	var now := Time.get_ticks_msec()
	for f in b.fx:
		if f.unit == i and now - f.t < D.battleFxMs:
			var txt := ""
			match f.kind:
				"miss": txt = "MISS"
				"hit": txt = ("−%d" % f.hu) if f.get("hu", 0) > 0 else ("⛉−%d" % int(f.get("sh", 0)))
				"restore": txt = "RESTORED"
				_: txt = f.get("label", f.kind.to_upper())
			v.add_child(Kit.lbl(txt, Kit.C_BAD if f.kind == "hit" else Kit.C_WARN, 18))
	var edge := Kit.C_EDGE
	if acting: edge = Kit.C_WARN
	elif i == target and u.side == "enemy": edge = Kit.C_BAD
	var c := Kit.card(v, Color("#1c1610") if acting else Kit.C_PANEL, edge)
	if u.side == "enemy" and not u.dead:
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		c.tooltip_text = "Click to target"
		c.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				target = i
				ui.refresh())
	return c

func controls(b: Dictionary) -> Control:
	var v := Kit.vbox(4)
	if b.phase == "over":
		var res: String = b.result
		var msg: String = {"win": "Victory!", "lose": "Defeat.", "retreat": "You withdrew."}.get(res, res)
		v.add_child(Kit.lbl(msg, Kit.C_GOOD if res == "win" else Kit.C_BAD, 30))
		if b.get("maint"): v.add_child(Kit.wrap(b.maint, Kit.C_DIM))
		v.add_child(Kit.btn("Continue" + (" to the next battle" if G.battleQueue.size() else ""), func():
			Battle.close()
			State.save()
			Game.changed.emit()
			if not G.get("battle"): ui.go("overview")))
		return Kit.card(v)
	var u = Battle.current()
	var row := Kit.flow(6)
	if Battle.waiting():
		v.add_child(Kit.lbl("Your move: %s" % u.name, Kit.C_WARN, 22))
		var t = b.units[target] if target >= 0 and target < b.units.size() else Battle.target_for(u)
		for wi in u.weapons.size():
			var w: Dictionary = u.weapons[wi]
			var why := ""
			if not Battle.ready(w):
				why = ("Reloading: %d" % w.cdLeft) if w.cdLeft > 0 else "No uses left"
			var label: String = w.name
			if t and w.kind != "special":
				var pv := Battle.preview(u, w, t)
				label += "  %d%% · ⛉%d ✚%d" % [int(Battle.hit_chance(w, t, u) * 100), int(pv.shield), int(pv.hull)]
			elif w.kind == "special": label += "  ✦"
			var ti: int = b.units.find(t) if t else -1
			row.add_child(Kit.btn("⚔ " + label, func():
				if Battle.act(wi, ti): Game.changed.emit(), why, D.weaponModels.get(w.model, {}).get("desc", "")))
		row.add_child(Kit.btn("✚ Restore", func(): if Battle.restore_turn(): Game.changed.emit(), "" if Battle.can_restore(u) else "Not ready", "Regain %d %% shields and %d %% hull instead of firing" % [int(D.restore.shield * 100), int(D.restore.hull * 100)]))
		row.add_child(Kit.btn("◀ Lane", func(): if Battle.swap_turn(u.lane - 1): Game.changed.emit(), "" if Battle.can_swap_to(u, u.lane - 1) else "Can't move"))
		row.add_child(Kit.btn("Lane ▶", func(): if Battle.swap_turn(u.lane + 1): Game.changed.emit(), "" if Battle.can_swap_to(u, u.lane + 1) else "Can't move"))
		var o = Battle.officer_def()
		if o: row.add_child(Kit.btn("★ " + o.ability.name, func(): if Battle.use_officer(): Game.changed.emit(), "" if Battle.can_use_officer() else "Used", o.ability.text))
	else:
		v.add_child(Kit.lbl(("%s acts…" % u.name) if u else "…", Kit.C_DIM, 22))
	var ai_why := "" if Research.can_auto_battle() else "Research Combat AI"
	if b.auto:
		row.add_child(Kit.btn("Manual", func():
			b.auto = false
			ui.refresh()))
	else:
		row.add_child(Kit.btn("Auto", func():
			b.auto = true
			ui.refresh(), ai_why, "Your ships fight on their own"))
	row.add_child(Kit.btn("Resolve", func():
		Battle.resolve()
		Game.changed.emit(), ai_why, "Fight the battle out instantly"))
	row.add_child(Kit.btn("Retreat", func(): ui.confirm("Break off and run? Ships that can't get away are lost.", func():
		Battle.retreat()
		Game.changed.emit())))
	v.add_child(row)
	return Kit.card(v)

func report(r: Dictionary) -> void:
	if G.reports.is_empty(): return
	var rep: Dictionary = G.reports[0]   # the summary (with the outcome text); r is the battle's own report
	var v := Kit.vbox(6)
	v.add_child(Kit.lbl("%s vs %s" % [rep.sys, rep.enemy], Kit.C_WARN, 24))
	v.add_child(Kit.lbl(rep.outcome, Kit.C_GOOD if rep.won else Kit.C_BAD))
	if rep.theirLost.size(): v.add_child(Kit.wrap("Destroyed: " + ", ".join(rep.theirLost), Kit.C_GOOD))
	if rep.myLost.size(): v.add_child(Kit.wrap("Lost: " + ", ".join(rep.myLost), Kit.C_BAD))
	var gains := []
	for k in rep.get("gains", {}):
		if rep.gains[k] > 0: gains.append("%s%s" % [D.resources[k].icon, U.amount(k, rep.gains[k])])
	if gains.size(): v.add_child(Kit.lbl("Salvage: " + " ".join(gains), Kit.C_GOOD))
	if rep.get("blueprints", {}).size(): v.add_child(Kit.lbl("Blueprints: " + Ships.bp_text(rep.blueprints), Color("#b07ae0")))
	if r.get("maint", []).size(): v.add_child(Kit.wrap("In maintenance (Cycles): " + ", ".join(r.maint), Kit.C_DIM))
	if r.get("relief"): v.add_child(Kit.wrap("Relief fleet arrives: " + ", ".join(r.relief), Kit.C_GOOD))
	ui.modal("Battle report", v, [["OK", func(): pass]])
