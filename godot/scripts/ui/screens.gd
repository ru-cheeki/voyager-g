# Voyager — the screens: each builds its content from G into a container (js/ui.js and friends).
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

var ui    # the main window (scripts/ui/main.gd)
var hangar: Node
var battle: Node

func _ready() -> void:
	hangar = preload("res://scripts/ui/hangar.gd").new()
	hangar.ui = ui
	add_child(hangar)
	battle = preload("res://scripts/ui/battle_view.gd").new()
	battle.ui = ui
	add_child(battle)

func build(name: String, into: Control) -> void:
	match name:
		"overview": overview(into)
		"map": star_map(into)
		"colonies": colonies(into)
		"buildings": buildings(into)
		"research": research(into)
		"fleets": hangar.build(into)
		"battle": battle.build(into)
		"trade": trade(into)
		"stats": stats(into)
		"achievements": achievements(into)
		"log": chronicle(into)
		"settings": settings(into)

func battle_report(rep: Dictionary) -> void: battle.report(rep)

# ---------- shared bits ----------
func res_line(k: String, v: float) -> String:
	return "[color=%s]%s%s[/color]" % [D.resources[k].color, D.resources[k].icon, U.amount(k, v)]

func yields_text(y: Dictionary) -> String:
	var parts := []
	for k in D.resources:
		if y.get(k, 0.0) > 0.004: parts.append("[color=%s]%s+%s[/color]" % [D.resources[k].color, D.resources[k].icon, U.rate(k, y[k])])
	for k in y.get("inputs", {}):
		if y.inputs[k] > 0.004: parts.append("[color=%s]%s−%s[/color]" % [D.resources[k].color, D.resources[k].icon, U.fmt1(y.inputs[k])])
	return " ".join(parts) if parts.size() else "[color=#8a7f6a]nothing yet[/color]"

func planet_line(s: Dictionary, p: Dictionary) -> String:
	var hab: Dictionary = D.habitability[str(int(p.hab))]
	return "%s · %s · [color=%s]%s[/color]" % [Planets.label(p), D.planetSizes[p.size].name, hab.color, hab.name]

func sys_link(s: Dictionary) -> Button:
	return Kit.btn(s.name, func():
		ui.sel.map = s.id
		ui.go("map"))

func mission_rows(into: Control) -> void:
	var any := false
	for f in G.fleets:
		if f.get("mission"):
			into.add_child(Kit.lbl("➤ %s — %s" % [f.name, Missions.label(f.mission)]))
			any = true
	for x in G.surveys:
		into.add_child(Kit.lbl("◌ Survey probe → %s · %d Cycle%s" % [G.systems[x.target].name, x.eta, "s" if x.eta > 1 else ""], Color("#6ab0d0")))
		any = true
	for x in G.expeditions:
		var s: Dictionary = G.systems[x.target]
		into.add_child(Kit.lbl("⌂ Colony expedition → %s · %d Cycle%s" % [Colonies.planet_name(s, s.planets[x.planet]), x.eta, "s" if x.eta > 1 else ""], Kit.C_GOOD))
		any = true
	if not any: into.add_child(Kit.lbl("Nothing under way.", Kit.C_DIM))

func log_rows(into: Control, n: int) -> void:
	var cols := {"bad": Kit.C_BAD, "good": Kit.C_GOOD, "story": Color("#b0a0d8")}
	for e in G.log.slice(0, n):
		var h := Kit.hbox(8)
		var c := Kit.lbl("C%d" % e.c, Kit.C_DIM)
		c.custom_minimum_size.x = 48
		h.add_child(c)
		var t := Kit.wrap(e.t, cols.get(e.cls, Kit.C_TEXT))
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(t)
		into.add_child(h)

# ---------- Overview ----------
func overview(into: Control) -> void:
	var head := Kit.hbox(16)
	if G.commander:
		head.add_child(Kit.tex(Art.portrait(G.commander.face), 1.5))
		var cv := Kit.vbox(2)
		cv.add_child(Kit.lbl("Commander", Kit.C_DIM))
		cv.add_child(Kit.lbl(G.commander.name, Kit.C_WARN, 30))
		var d := State.diff()
		cv.add_child(Kit.lbl("%s · Cycle %d" % [d.name, G.cycle], Kit.C_DIM))
		head.add_child(cv)
	else:
		head.add_child(Kit.title("The Last Covenant"))
	into.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	into.add_child(grid)
	# empire
	var e := Kit.vbox(4)
	e.add_child(Kit.sub("Empire"))
	var top := Ships.best_fleet(Ships.all())
	e.add_child(Kit.lbl("⌂ %d colonies in %d systems" % [Colonies.player_planets().size(), Colonies.player_systems().size()]))
	e.add_child(Kit.lbl("✦ %d systems charted" % G.stats.explored))
	e.add_child(Kit.lbl("➤ %d ships · %d fleets · best fleet power %d" % [G.ships.size(), Ships.fleet_count(), int(Ships.group_power(top))]))
	e.add_child(Kit.lbl("⚔ %d battles won · %d lost" % [G.stats.battlesWon, G.stats.battlesLost]))
	if G.get("threatLevel") != null: e.add_child(Kit.lbl("☠ Raids are built to strength %d" % int(G.threatLevel), Color("#b07ae0")))
	for id in G.ai:
		var a: Dictionary = G.ai[id]
		var held: int = G.systems.filter(func(s): return s.owner == id).size()
		e.add_child(Kit.rich("[color=%s]%s[/color]: %s" % [D.factions[id].color, D.factions[id].name, ("%d systems" % held) if a.alive else "destroyed"]))
	grid.add_child(_panel(e))
	# research
	var r := Kit.vbox(4)
	r.add_child(Kit.sub("Research"))
	if G.researching and D.techs.has(G.researching):
		var t: Dictionary = D.techs[G.researching]
		r.add_child(Kit.lbl("%s (level %d)" % [t.name, Research.level(G.researching) + 1]))
		r.add_child(Kit.bar(G.researchProgress, Research.cost(G.researching), Color("#6ab0d0"), 260, 10))
		r.add_child(Kit.lbl("%s / %s ⚗" % [U.fmt(G.researchProgress), U.fmt(Research.cost(G.researching))], Kit.C_DIM))
	else:
		r.add_child(Kit.lbl("No project. Pick one in Research.", Kit.C_WARN))
	r.add_child(Kit.btn("Open Research", ui.go.bind("research")))
	grid.add_child(_panel(r))
	# threats
	var t2 := Kit.vbox(4)
	t2.add_child(Kit.sub("Threats"))
	if G.threats.is_empty(): t2.add_child(Kit.lbl("No raids detected.", Kit.C_DIM))
	for th in G.threats:
		t2.add_child(Kit.lbl("☠ %s (%d ships) → %s in %d Cycle%s" % [th.name, th.ships.size(), G.systems[th.target].name, th.eta, "s" if th.eta > 1 else ""], Kit.C_BAD))
	var rr := AI.raid_rule()
	if rr: t2.add_child(Kit.rich(rr))
	grid.add_child(_panel(t2))
	# missions
	var m := Kit.vbox(4)
	m.add_child(Kit.sub("Under way"))
	mission_rows(m)
	grid.add_child(_panel(m))
	for c in grid.get_children(): c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# reports
	if G.reports.size():
		var rp := Kit.vbox(4)
		rp.add_child(Kit.sub("Battle reports"))
		for rep in G.reports.slice(0, 5):
			rp.add_child(Kit.lbl("C%d · %s vs %s — %s (lost %d, destroyed %d)" % [rep.c, rep.sys, rep.enemy, rep.outcome, rep.myLost.size(), rep.theirLost.size()], Kit.C_GOOD if rep.won else Kit.C_BAD))
		into.add_child(_panel(rp))
	var lg := Kit.vbox(4)
	lg.add_child(Kit.sub("Latest"))
	log_rows(lg, 12)
	into.add_child(_panel(lg))

func _panel(c: Control) -> PanelContainer:
	var p := Kit.card(c)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return p

# ---------- Star Map ----------
var map_view: Control
func star_map(into: Control) -> void:
	var h := Kit.hbox(8)
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	into.add_child(h)
	if not map_view or not is_instance_valid(map_view):
		map_view = preload("res://scripts/ui/starmap.gd").new()
		map_view.picked.connect(func(id):
			ui.sel.map = id
			ui.refresh())
		map_view.center_on(G.homeId)
	if map_view.get_parent(): map_view.get_parent().remove_child(map_view)
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_child(map_view)
	var id: int = ui.sel.get("map", G.homeId)
	if id >= G.systems.size(): id = G.homeId
	if map_view.selected != id:
		map_view.selected = id
		map_view.center_on(id)
	var side := ScrollContainer.new()
	side.custom_minimum_size.x = 400
	side.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := Kit.vbox(6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_child(v)
	h.add_child(side)
	system_panel(v, G.systems[id])

func _exit_tree() -> void:
	if map_view and is_instance_valid(map_view) and not map_view.get_parent(): map_view.free()

func system_panel(v: VBoxContainer, s: Dictionary) -> void:
	var head := Kit.hbox(10)
	if s.explored: head.add_child(Kit.tex(Art.star(s.star, s.name), 2))
	var hv := Kit.vbox(2)
	hv.add_child(Kit.title(s.name if s.explored else "Uncharted system"))
	if s.explored:
		hv.add_child(Kit.lbl(D.starClasses[s.star].name, Color(D.starClasses[s.star].color)))
		hv.add_child(Kit.rich("[color=%s]%s[/color]" % [D.factions[s.owner].color, D.factions[s.owner].name] if s.owner else "[color=#8a7f6a]Unclaimed[/color]"))
	head.add_child(hv)
	v.add_child(head)
	var dist := Missions.distance(s.id)
	v.add_child(Kit.lbl(("%d jump%s from your space" % [dist, "s" if dist != 1 else ""]) if dist >= 0 else "No known route", Kit.C_DIM))
	if s.id == G.homeId: v.add_child(Kit.lbl("★ Capital", Kit.C_WARN))
	for th in G.threats:
		if th.target == s.id: v.add_child(Kit.lbl("☠ %s arrives in %d Cycle%s!" % [th.name, th.eta, "s" if th.eta > 1 else ""], Kit.C_BAD))
	if not s.explored:
		var why := Missions.survey_blocker(s.id)
		v.add_child(Kit.rich("Survey probe: " + U.cost_text(State.cost(D.survey.cost))))
		v.add_child(Kit.btn("◌ Send survey probe", func(): if Missions.survey(s.id): Game.changed.emit(), why))
		v.add_child(Kit.wrap(D.survey.desc, Kit.C_DIM))
		return
	# guard
	var g = Missions.guard(s)
	if g:
		var gv := Kit.vbox(3)
		gv.add_child(Kit.lbl("☠ " + g.name, Kit.C_BAD, 22))
		gv.add_child(Kit.lbl("%d ships · power %d" % [g.ships.size(), int(Ships.group_power(g.ships))]))
		var f := Kit.flow(2)
		for sh in g.ships: f.add_child(_ship_icon(sh, 1))
		gv.add_child(f)
		v.add_child(Kit.card(gv, Color("#1e1010"), Color("#6a2c2c")))
	var def = Ships.defense_stats(s)
	if s.owner and def:
		v.add_child(Kit.lbl("⛨ Planetary defenses: shield %d · hull %d" % [int(def.get("shield", 0)), int(def.get("hull", 0))], Color("#7aa6e0")))
	# attack
	if Missions.hostile(s):
		v.add_child(Kit.sub("Attack"))
		var any := false
		for f in G.fleets:
			if not f.ships.size(): continue
			any = true
			var row := Kit.hbox()
			row.add_child(Kit.lbl("%s · power %d" % [f.name, int(Ships.group_power(Ships.fleet_ships(f)))]))
			row.add_child(Kit.spacer())
			row.add_child(Kit.btn("⚔ Attack", func(): if Missions.launch(f.id, "attack", s.id): Game.changed.emit(), Missions.blocker(f.id, "attack", s.id)))
			v.add_child(row)
		if not any: v.add_child(Kit.lbl("You have no fleets. Build ships in the Hangar.", Kit.C_DIM))
	# trade post
	var post = Trade.at(s.id)
	if post:
		v.add_child(Kit.btn("⚖ " + Trade.title(post), ui.go.bind("trade")))
	# projects
	if s.owner == "player":
		for k in D.systemProjects:
			var pj: Dictionary = D.systemProjects[k]
			var built: bool = true if s.get("projects", {}).get(k) else false
			var bld = null
			for c in s.get("projectBuild", []):
				if c.key == k: bld = c
			if built: v.add_child(Kit.lbl("✺ %s: +%s Power" % [pj.name, U.fmt1(Colonies.project_power(s, k))], Kit.C_WARN))
			elif bld: v.add_child(Kit.lbl("✺ %s under construction · %d Cycles" % [pj.name, bld.eta], Kit.C_DIM))
	# planets
	v.add_child(Kit.sub("Planets"))
	if s.planets.is_empty(): v.add_child(Kit.lbl("No planets.", Kit.C_DIM))
	for p in s.planets:
		v.add_child(planet_card(s, p))

func planet_card(s: Dictionary, p: Dictionary) -> PanelContainer:
	var h := Kit.hbox(8)
	h.add_child(Kit.tex(Art.planet(p, s.name + str(p.idx)), 1.5 if D.planetSizes[p.size].sprite > 20 else 2))
	var v := Kit.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nm := Colonies.planet_name(s, p)
	if p.get("colony"): nm += "  ⌂" + (" ★" if p.colony.get("capital") else "")
	v.add_child(Kit.lbl(nm, Kit.C_WARN if p.get("colony") else Kit.C_TEXT))
	v.add_child(Kit.rich(planet_line(s, p)))
	v.add_child(Kit.lbl("Slots: %d surface · %d orbit" % [int(p.slots.surface), int(p.slots.orbit)], Kit.C_DIM))
	var ry := []
	for k in ["metal", "rare", "organics"]:
		var r := Economy.rating(p, k)
		if r > 0: ry.append("[color=%s]%s%s[/color]" % [D.resources[k].color, D.resources[k].icon, U.fmt1(r)])
	if ry.size(): v.add_child(Kit.rich("Ratings: " + " ".join(ry)))
	if p.get("deposit"): v.add_child(Kit.lbl("◆ " + D.deposits[p.deposit].name, Color("#b07ae0")))
	if p.get("colony") and s.owner == "player":
		v.add_child(Kit.rich(yields_text(Economy.planet_yield(p, Economy.caps().eff))))
		v.add_child(Kit.btn("⚒ Buildings", func():
			ui.sel.colony = Colonies.ref(s, p)
			ui.go("buildings")))
	elif not p.get("colony"):
		if s.owner == "player":
			var cost := Colonies.settle_cost(p, s.id)
			var why := "" if Colonies.can_afford(cost) else "Not enough resources"
			if not (p.slots.surface + p.slots.orbit): why = "Nothing can be built there"
			v.add_child(Kit.rich("Settle: " + U.cost_text(cost)))
			v.add_child(Kit.btn("⌂ Settle", func(): if Colonies.settle(s.id, p.idx): Game.changed.emit(), why))
		elif not s.owner:
			var why := Missions.colonize_blocker(s.id, p.idx)
			v.add_child(Kit.rich("Colonize: " + U.cost_text(Missions.colonize_cost(p, s.id))))
			v.add_child(Kit.btn("⌂ Send colony expedition", func(): if Missions.colonize(s.id, p.idx): Game.changed.emit(), why))
	h.add_child(v)
	return Kit.card(h, Kit.C_PANEL2)

func _ship_icon(sh: Dictionary, scale: float = 1.0) -> TextureRect:
	var t := Kit.tex(Art.ship(sh.type, sh.get("owner", "player"), sh.get("variant", 0)), scale)
	t.tooltip_text = "%s · %s %s\nshield %d · hull %d · speed %d · evasion %d" % [sh.name, D.shipRarities[sh.rarity].name, D.shipTypes[sh.type].name, sh.shield, sh.hull, sh.speed, sh.maneuver]
	t.modulate = Color.WHITE
	return t

# ---------- Colonies ----------
func colonies(into: Control) -> void:
	into.add_child(Kit.title("Colonies"))
	var eff: float = Economy.caps().eff
	var total := {}
	for sp in Colonies.player_planets():
		var s: Dictionary = sp.s
		var p: Dictionary = sp.p
		var h := Kit.hbox(10)
		h.add_child(Kit.tex(Art.planet(p, s.name + str(p.idx)), 1.5))
		var v := Kit.vbox(2)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nh := Kit.hbox()
		nh.add_child(Kit.lbl(Colonies.planet_name(s, p) + (" ★" if p.colony.get("capital") else ""), Kit.C_WARN, 22))
		nh.add_child(Kit.rich_line(planet_line(s, p)))
		v.add_child(nh)
		for layer in Colonies.LAYERS:
			if not Colonies.slots(p, layer): continue
			var parts := []
			for k in p.colony[layer]:
				if p.colony[layer][k]: parts.append("%s %d" % [D.buildings[k].name, p.colony[layer][k]])
			for c in p.colony.get("build", []):
				if c.layer == layer: parts.append("[color=#e0b050]⚒ %s (%d)[/color]" % [D.buildings[c.key].name, c.eta])
			v.add_child(Kit.rich("[color=#8a7f6a]%s %d/%d:[/color] %s" % [D.layers[layer], Colonies.slots_used(p, layer), Colonies.slots(p, layer), ", ".join(parts) if parts.size() else "—"]))
		var y := Economy.planet_yield(p, eff)
		v.add_child(Kit.rich(yields_text(y)))
		h.add_child(v)
		var bv := Kit.vbox(4)
		bv.add_child(Kit.btn("⚒ Build", func():
			ui.sel.colony = Colonies.ref(s, p)
			ui.go("buildings")))
		bv.add_child(sys_link(s))
		h.add_child(bv)
		into.add_child(Kit.card(h))

# ---------- Buildings ----------
func buildings(into: Control) -> void:
	var head := Kit.hbox()
	head.add_child(Kit.title("Buildings"))
	head.add_child(Kit.spacer())
	var pick := OptionButton.new()
	pick.add_item("All building types")
	var refs := [""]
	for sp in Colonies.player_planets():
		pick.add_item(Colonies.planet_name(sp.s, sp.p))
		refs.append(Colonies.ref(sp.s, sp.p))
	var cur: String = ui.sel.get("colony", "")
	pick.selected = max(0, refs.find(cur))
	pick.item_selected.connect(func(i):
		ui.sel.colony = refs[i]
		ui.refresh())
	head.add_child(pick)
	into.add_child(head)
	if cur != "" and refs.has(cur):
		colony_buildings(into, cur)
		return
	ui.sel.colony = ""
	if not Research.econ_ai(): into.add_child(Kit.lbl("Research Economy AI to unlock Auto (builds at the best spot).", Kit.C_DIM))
	var groups := {}
	for k in D.buildings:
		var g := Colonies.group(k)
		if not groups.has(g): groups[g] = []
		groups[g].append(k)
	for g in groups:
		into.add_child(Kit.sub(g))
		for k in groups[g]: into.add_child(building_tile(k))

func building_tile(k: String) -> PanelContainer:
	var d: Dictionary = D.buildings[k]
	var h := Kit.hbox(10)
	h.add_child(Kit.tex(Art.building(k), 3))
	var v := Kit.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hold := Colonies.holdings(k)
	v.add_child(Kit.lbl("%s  ·  %d level%s on %d colon%s" % [d.name, hold.levels, "s" if hold.levels != 1 else "", hold.list.size(), "ies" if hold.list.size() != 1 else "y"], Kit.C_WARN))
	v.add_child(Kit.wrap(d.desc, Kit.C_DIM))
	var capt := []
	for c in d.get("cap", {}):
		var cv: float = d.cap[c]
		capt.append("[color=%s]%s%s%s[/color]" % [D.capacities[c].color, D.capacities[c].icon, "+" if cv < 0 else "−", U.fmt1(abs(cv))])
	var b = Colonies.best(k)
	if b:
		var where := "%s (%s)%s" % [Colonies.planet_name(b.s, b.p), D.layers[b.layer], (" → level %d" % (b.lvl + 1)) if b.lvl else ""]
		v.add_child(Kit.rich("Best spot: %s · %s  %s" % [where, U.cost_text(b.cost), " ".join(capt)]))
		var eff = Colonies.build_effect(b.p, b.layer, k)
		if eff: v.add_child(Kit.lbl("⚠ Rations production: %s now → %s" % [U.pct(eff.now), U.pct(min(eff.during, eff.after))], Kit.C_BAD))
	else:
		v.add_child(Kit.lbl("No colony can take it.", Kit.C_DIM))
	h.add_child(v)
	var bv := Kit.vbox(4)
	if b:
		bv.add_child(Kit.btn("Build", func(): if Colonies.build(b.ref, b.layer, k): Game.changed.emit(), b.why))
		bv.add_child(Kit.btn("Auto", func(): if Colonies.build_auto(k): Game.changed.emit(), "Research Economy AI" if not Research.econ_ai() else b.why, "Build at the best spot"))
	var places := Colonies.placements(k)
	if places.size() > 1:
		bv.add_child(Kit.btn("Where…", placements_modal.bind(k)))
	h.add_child(bv)
	return Kit.card(h)

func placements_modal(k: String) -> void:
	var v := Kit.vbox(4)
	for x in Colonies.placements(k):
		var row := Kit.hbox()
		row.add_child(Kit.lbl("%s (%s)%s" % [Colonies.planet_name(x.s, x.p), D.layers[x.layer], (" lvl %d" % x.lvl) if x.lvl else ""]))
		row.add_child(Kit.spacer())
		row.add_child(Kit.rich_line(U.cost_text(x.cost)))
		row.add_child(Kit.btn("Build", func():
			if Colonies.build(x.ref, x.layer, k):
				Game.changed.emit()
				placements_modal(k), x.why))
		v.add_child(row)
	ui.modal(D.buildings[k].name, v)

func colony_buildings(into: Control, r: String) -> void:
	var sp := Colonies.get_ref(r)
	var s: Dictionary = sp.s
	var p: Dictionary = sp.p
	var h := Kit.hbox(10)
	h.add_child(Kit.tex(Art.planet(p, s.name + str(p.idx)), 2))
	var v := Kit.vbox(2)
	v.add_child(Kit.lbl(Colonies.planet_name(s, p), Kit.C_WARN, 26))
	v.add_child(Kit.rich(planet_line(s, p)))
	v.add_child(Kit.rich(yields_text(Economy.planet_yield(p, Economy.caps().eff))))
	h.add_child(v)
	into.add_child(h)
	for layer in Colonies.LAYERS:
		if not Colonies.slots(p, layer): continue
		into.add_child(Kit.sub("%s · %d / %d slots" % [D.layers[layer], Colonies.slots_used(p, layer), Colonies.slots(p, layer)]))
		for c in p.colony.get("build", []):
			if c.layer != layer: continue
			var ch := Kit.hbox()
			ch.add_child(Kit.tex(Art.building(c.key), 2))
			ch.add_child(Kit.lbl("⚒ %s — ready in %d Cycle%s" % [D.buildings[c.key].name, c.eta, "s" if c.eta > 1 else ""], Kit.C_WARN))
			ch.add_child(Kit.bar(c.total - c.eta, c.total, Kit.C_WARN, 100))
			into.add_child(ch)
		for k in D.buildings:
			var d: Dictionary = D.buildings[k]
			if not d.layers.has(layer): continue
			var lv: int = p.colony[layer].get(k, 0)
			var why := Colonies.blocker(p, layer, k)
			if not lv and why in ["Nothing to gather here", "No free %s slots" % layer]: continue
			var row := Kit.hbox(8)
			row.add_child(Kit.tex(Art.building(k), 2))
			var nm := Kit.lbl("%s%s" % [d.name, (" · level %d" % lv) if lv else ""], Kit.C_TEXT if lv else Kit.C_DIM)
			nm.custom_minimum_size.x = 300
			row.add_child(nm)
			row.add_child(Kit.rich_line(U.cost_text(Colonies.build_cost(p, layer, k))))
			row.add_child(Kit.spacer())
			row.add_child(Kit.btn("Upgrade" if lv else "Build", func(): if Colonies.build(r, layer, k): Game.changed.emit(), why))
			if lv:
				row.add_child(Kit.btn("Demolish", func():
					var ref := Colonies.demolish_refund(p, layer, k)
					ui.confirm("Demolish one level of %s on %s? You get back %s." % [d.name, Colonies.planet_name(s, p), U.cost_plain(ref)], func():
						Colonies.demolish(r, layer, k)
						Game.changed.emit()), "Can't demolish the capital's last building" if false else ""))
			into.add_child(row)
	# system project
	if s.owner == "player":
		for k in D.systemProjects:
			var pj: Dictionary = D.systemProjects[k]
			into.add_child(Kit.sub("System project · " + s.name))
			var ph := Kit.vbox(3)
			ph.add_child(Kit.lbl(pj.name, Kit.C_WARN))
			ph.add_child(Kit.wrap(pj.desc, Kit.C_DIM))
			ph.add_child(Kit.rich("%s · %d Cycles · +%s Power" % [U.cost_text(Colonies.project_cost(k)), pj.cycles, U.fmt1(Colonies.project_power(s, k))]))
			ph.add_child(Kit.btn("Build", func(): if Colonies.build_project(s.id, k): Game.changed.emit(), Colonies.project_blocker(s, k)))
			into.add_child(Kit.card(ph))

# ---------- Research ----------
func research(into: Control) -> void:
	into.add_child(Kit.title("Research"))
	var net: float = Economy.net().research
	if G.researching and D.techs.has(G.researching):
		var t: Dictionary = D.techs[G.researching]
		var c := Research.cost(G.researching)
		var h := Kit.hbox(10)
		h.add_child(Kit.lbl("Researching: %s %s" % [t.name, U.roman(Research.level(G.researching))], Kit.C_WARN, 24))
		h.add_child(Kit.bar(G.researchProgress, c, Color("#6ab0d0"), 240, 12))
		var left: float = c - G.researchProgress
		var inc: float = Economy.income().get("research", 0.0)
		h.add_child(Kit.lbl("%s / %s%s" % [U.fmt(G.researchProgress), U.fmt(c), ("  · ~%d Cycles" % ceili(left / inc)) if inc > 0 else ""], Kit.C_DIM))
		into.add_child(Kit.card(h))
	var groups := {}
	for id in D.techs:
		var g: String = D.techs[id].get("group", "other")
		if not groups.has(g): groups[g] = []
		groups[g].append(id)
	for g in groups:
		into.add_child(Kit.sub(g.capitalize()))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		for id in groups[g]:
			var t: Dictionary = D.techs[id]
			var v := Kit.vbox(2)
			var lv := Research.level(id)
			var mx := "∞" if Research.endless(id) else str(int(Research.max_level(id)))
			var hh := Kit.hbox()
			hh.add_child(Kit.lbl(t.name, Kit.C_WARN if id == G.researching else Kit.C_TEXT, 22))
			hh.add_child(Kit.spacer())
			hh.add_child(Kit.lbl("%d / %s" % [lv, mx], Kit.C_DIM))
			v.add_child(hh)
			v.add_child(Kit.wrap(t.desc, Kit.C_DIM))
			var tot := Research.total(id)
			if lv and tot != "": v.add_child(Kit.lbl("Now: " + tot, Kit.C_GOOD))
			var lock := Research.locked(id)
			var row := Kit.hbox()
			if Research.maxed(id): row.add_child(Kit.lbl("Complete", Kit.C_GOOD))
			else:
				row.add_child(Kit.lbl("⚗ %s" % U.fmt(Research.cost(id)), Color("#6ab0d0")))
				row.add_child(Kit.spacer())
				var why := lock
				if id == G.researching: why = "Researching"
				row.add_child(Kit.btn("Research", func():
					Research.select(id)
					Game.changed.emit(), why))
			v.add_child(row)
			var card := Kit.card(v, Color("#1c1610") if id == G.researching else Kit.C_PANEL, Kit.C_ACCENT if id == G.researching else Kit.C_EDGE)
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(card)
		into.add_child(grid)
	if net < 0.01: into.add_child(Kit.lbl("You make no Research: build Research Labs.", Kit.C_BAD))

# ---------- Trade ----------
func trade(into: Control) -> void:
	into.add_child(Kit.title("Trade"))
	into.add_child(Kit.wrap("Trading posts hide in charted systems. They sell for Crypto Shards ♃ and swap materials at a loss. Stock is restocked every %d Cycles." % int(D.trade.restock), Kit.C_DIM))
	if G.trade.is_empty(): into.add_child(Kit.lbl("No trading posts found yet. Chart more systems.", Kit.C_DIM))
	for post in G.trade:
		var s: Dictionary = G.systems[post.sys]
		var v := Kit.vbox(4)
		var h := Kit.hbox()
		h.add_child(Kit.lbl("⚖ " + Trade.title(post), Kit.C_WARN, 24))
		h.add_child(Kit.spacer())
		h.add_child(sys_link(s))
		v.add_child(h)
		v.add_child(Kit.wrap(D.trade.kinds[post.kind].desc, Kit.C_DIM))
		if not Trade.is_open(post):
			v.add_child(Kit.lbl("Closed: you need a safe route there (and it must not be in enemy hands).", Kit.C_BAD))
			into.add_child(Kit.card(v))
			continue
		v.add_child(Kit.lbl("Restocks in %d Cycles" % max(0, post.next - G.cycle), Kit.C_DIM))
		if post.get("ships", []).size():
			v.add_child(Kit.sub("⚒ Ships"))
			for i in post.ships.size():
				var o: Dictionary = post.ships[i]
				var row := Kit.hbox()
				row.add_child(Kit.rich_line("[color=%s]%s[/color] %s hull · %d in stock" % [D.shipRarities[o.rarity].color, D.shipRarities[o.rarity].name, D.sizes[o.size].name, o.stock]))
				row.add_child(Kit.spacer())
				row.add_child(Kit.rich_line(res_line("crypto", o.price)))
				row.add_child(Kit.btn("Buy", func():
					var sh = Trade.buy_ship(post.id, i)
					if sh: hangar.splash(sh)
					Game.changed.emit(), Trade.buy_ship_blocker(post, i)))
				v.add_child(row)
		for list in ["rates", "sell"]:
			var offers := Trade.offer_list(post, list)
			if offers.is_empty(): continue
			v.add_child(Kit.sub("⇄ Exchange" if list == "rates" else "♃ Sell for Crypto Shards"))
			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 16)
			for i in offers.size():
				var o: Dictionary = offers[i]
				var row := Kit.hbox()
				row.add_child(Kit.rich_line("%s → %s  [color=#8a7f6a]−%d%% · %d left[/color]" % [res_line(o.from, o.give), res_line(o.to, o.get), o.loss, o.stock]))
				row.add_child(Kit.spacer())
				row.add_child(Kit.btn("×1", func(): if Trade.exchange(post.id, i, 1, list): Game.changed.emit(), Trade.exchange_blocker(post, i, 1, list)))
				row.add_child(Kit.btn("×5", func(): if Trade.exchange(post.id, i, 5, list): Game.changed.emit(), Trade.exchange_blocker(post, i, 5, list)))
				grid.add_child(row)
			v.add_child(grid)
		if post.get("weapons", []).size():
			v.add_child(Kit.sub("⚙ Weapons"))
			for i in post.weapons.size():
				var o: Dictionary = post.weapons[i]
				var w: Dictionary = o.get("w", o)
				var row := Kit.hbox()
				row.add_child(Kit.rich_line(hangar.weapon_text(w)))
				row.add_child(Kit.spacer())
				row.add_child(Kit.rich_line(res_line("crypto", o.get("price", 0.0))))
				row.add_child(Kit.btn("Buy", func(): if Trade.buy_weapon(post.id, i): Game.changed.emit(), Trade.buy_weapon_blocker(post, i)))
				v.add_child(row)
		if post.get("officer"):
			v.add_child(Kit.sub("★ Officer for hire"))
			var od: Dictionary = post.officer.def
			var row := Kit.hbox(10)
			row.add_child(Kit.tex(Art.portrait(od.face), 1))
			row.add_child(hangar.officer_text(od))
			var bv := Kit.vbox()
			bv.add_child(Kit.rich_line(res_line("crypto", post.officer.price)))
			bv.add_child(Kit.btn("Hire", func(): if Trade.hire_officer(post.id): Game.changed.emit(), Trade.officer_blocker(post)))
			row.add_child(bv)
			v.add_child(row)
		into.add_child(Kit.card(v))

# ---------- Statistics ----------
class Chart extends Control:
	var series := []    # [[name, color, [values]]]
	var cycles := []
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#0e0b08"))
		draw_rect(Rect2(Vector2.ZERO, size), Color("#4a3c2c"), false)
		if cycles.size() < 2: return
		var hi := 0.0
		var lo := 0.0
		for s in series:
			for v in s[2]:
				if v == null: continue
				hi = max(hi, v)
				lo = min(lo, v)
		if hi == lo: hi = lo + 1
		var pad := Vector2(48, 14)
		var w := size.x - pad.x - 10
		var h := size.y - pad.y * 2
		var font := get_theme_default_font()
		for i in 5:
			var y := pad.y + h * i / 4.0
			draw_line(Vector2(pad.x, y), Vector2(pad.x + w, y), Color(1, 1, 1, 0.06))
			draw_string(font, Vector2(2, y + 5), U.fmt(hi - (hi - lo) * i / 4.0), HORIZONTAL_ALIGNMENT_LEFT, 44, 14, Color("#8a7f6a"))
		if lo < 0:
			var y0 := pad.y + h * hi / (hi - lo)
			draw_line(Vector2(pad.x, y0), Vector2(pad.x + w, y0), Color(1, 1, 1, 0.2))
		for s in series:
			var pts := PackedVector2Array()
			for i in s[2].size():
				var v = s[2][i]
				if v == null: continue
				pts.append(Vector2(pad.x + w * i / float(cycles.size() - 1), pad.y + h * (hi - v) / (hi - lo)))
			if pts.size() > 1: draw_polyline(pts, s[1], 2)
		draw_string(font, Vector2(pad.x, size.y - 1), "C%d" % cycles[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8a7f6a"))
		draw_string(font, Vector2(size.x - 60, size.y - 1), "C%d" % cycles[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8a7f6a"))

func stats(into: Control) -> void:
	into.add_child(Kit.title("Statistics"))
	var mode: String = ui.sel.get("statsMode", "net")
	var preset: int = ui.sel.get("stats", 0)
	var row := Kit.flow()
	for i in D.statsPresets.size():
		var b := Kit.btn(D.statsPresets[i][0], func():
			ui.sel.stats = i
			ui.refresh())
		if i == preset: b.add_theme_stylebox_override("normal", Kit.box(Color("#3a2c1e"), Kit.C_ACCENT, 4))
		row.add_child(b)
	row.add_child(Kit.btn("Per Cycle" if mode == "net" else "Stored", func():
		ui.sel.statsMode = "res" if mode == "net" else "net"
		ui.refresh(), "", "Switch between change per Cycle and amounts stored"))
	into.add_child(row)
	var keys: Array = D.statsPresets[min(preset, D.statsPresets.size() - 1)][1]
	var ch := Chart.new()
	ch.custom_minimum_size = Vector2(600, 320)
	ch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hist: Array = G.history
	for snap in hist: ch.cycles.append(snap.c)
	var legend := Kit.flow(14)
	for k in keys:
		var name := ""
		var col := Color.WHITE
		var vals := []
		if D.resources.has(k):
			name = D.resources[k].name
			col = Color(D.resources[k].color)
			for snap in hist: vals.append(snap[mode].get(k, 0.0))
		elif D.statsEmpire.has(k):
			name = D.statsEmpire[k].name
			col = Color(D.statsEmpire[k].color)
			for snap in hist: vals.append(snap.get("emp", {}).get(k))
		ch.series.append([name, col, vals])
		legend.add_child(Kit.lbl("■ " + name, col))
	into.add_child(legend)
	into.add_child(ch)
	if hist.size() < 2: into.add_child(Kit.lbl("End a few Cycles to see the history.", Kit.C_DIM))

# ---------- Achievements ----------
func achievements(into: Control) -> void:
	into.add_child(Kit.title("Achievements"))
	if not State.achievements_allowed(): into.add_child(Kit.lbl("Achievements are only earned on Commander difficulty.", Kit.C_WARN))
	var unl := Achievements.load_unlocks()
	into.add_child(Kit.lbl("%d / %d unlocked (kept across games)" % [unl.size(), Achievements.list.size()], Kit.C_DIM))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for id in Achievements.list:
		var a: Array = Achievements.list[id]
		var got := unl.has(id)
		var h := Kit.hbox(10)
		h.add_child(Kit.lbl(a[1], Kit.C_WARN if got else Kit.C_DIM, 34))
		var v := Kit.vbox(1)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(Kit.lbl(a[0], Kit.C_WARN if got else Kit.C_TEXT, 22))
		v.add_child(Kit.wrap(a[2], Kit.C_DIM))
		if a[3] > 0: v.add_child(Kit.rich("Reward " + res_line("crypto", a[3])))
		if not got and a[5] != null and G.size():
			var pr: Array = a[5].call(G)
			v.add_child(Kit.bar(pr[0], pr[1], Kit.C_ACCENT, 200))
		h.add_child(v)
		var c := Kit.card(h, Color("#1c1610") if got else Kit.C_PANEL)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(c)
	into.add_child(grid)

# ---------- Chronicle ----------
func chronicle(into: Control) -> void:
	into.add_child(Kit.title("Chronicle"))
	log_rows(into, 200)

# ---------- Settings ----------
func settings(into: Control) -> void:
	into.add_child(Kit.title("Settings"))
	var v := Kit.vbox(8)
	var ah := Kit.hbox()
	var sfx := CheckBox.new()
	sfx.text = "Sound effects"
	sfx.button_pressed = Audio.enabled
	sfx.toggled.connect(func(on):
		Audio.enabled = on
		ui.cfg.set_value("audio", "sfx", on)
		ui.save_cfg())
	ah.add_child(sfx)
	var vol := HSlider.new()
	vol.min_value = 0
	vol.max_value = 1
	vol.step = 0.05
	vol.value = Audio.volume
	vol.custom_minimum_size.x = 200
	vol.value_changed.connect(func(x):
		Audio.volume = x
		ui.cfg.set_value("audio", "volume", x)
		ui.save_cfg())
	ah.add_child(Kit.lbl("Volume"))
	ah.add_child(vol)
	v.add_child(ah)
	v.add_child(Kit.btn("Edit commander", func(): ui.commander_editor(false)))
	v.add_child(Kit.btn("Replay tutorial", func(): ui.tutorial(0)))
	v.add_child(Kit.btn("Save now", func():
		State.save()
		ui.toast("Saved.", Kit.C_GOOD)))
	v.add_child(Kit.btn("Export save…", func():
		var te := TextEdit.new()
		te.text = State.export_save()
		te.custom_minimum_size = Vector2(520, 220)
		te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		DisplayServer.clipboard_set(te.text)
		ui.modal("Export save", te, [["Close", func(): pass]])
		ui.toast("Copied to the clipboard.", Kit.C_GOOD)))
	v.add_child(Kit.btn("Import save…", func():
		var te := TextEdit.new()
		te.placeholder_text = "Paste an exported save here"
		te.custom_minimum_size = Vector2(520, 220)
		te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		ui.modal("Import save", te, [["Import", func():
			if State.import_save(te.text):
				State.save()
				Game.over_shown = G.get("over") != null
				Game.changed.emit()
				ui.toast("Save imported.", Kit.C_GOOD)
			else:
				ui.toast("That isn't a save of this version.", Kit.C_BAD)
				return true], ["Cancel", func(): pass]])))
	v.add_child(Kit.btn("New game", func(): ui.confirm("Abandon this game and start a new one?", func():
		Game.new_game()
		ui._start_flow()), "", "Start over"))
	into.add_child(Kit.card(v))
	into.add_child(Kit.wrap("Voyager %s — a Godot port of the browser game. The game saves itself every Cycle and every few seconds." % DB.VERSION.number, Kit.C_DIM))
