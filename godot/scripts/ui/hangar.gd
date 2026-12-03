# Voyager — the Hangar screen: shipyard, blueprints and forge, fleets and their lanes, the hangar, ship details with
# weapon fitting, the armory, officers, auto scrap and the graveyard (js/ui.js fleets screen).
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G
var ui

const TABS := [["yard", "Shipyard"], ["fleets", "Fleets"], ["armory", "Armory"], ["officers", "Officers"], ["scrap", "Scrap"], ["grave", "Graveyard"]]

func rar_col(r: String) -> String: return D.shipRarities[r].color

func weapon_text(w: Dictionary) -> String:
	var m: Dictionary = D.weaponModels.get(w.model, {})
	var dt: Dictionary = D.damageTypes.get(w.kind, {})
	var s := "[color=%s]%s[/color] [color=#8a7f6a]%s[/color] " % [rar_col(w.rarity), w.name, w.size]
	if w.kind == "special":
		s += "[color=#e0b050]✦ special[/color]"
	else:
		s += "[color=%s]%s %d dmg[/color] · %d%% acc" % [dt.get("color", "#d8c8a0"), dt.get("icon", ""), int(w.dmg), int(w.acc)]
	if int(w.get("cd", 0)) > 0: s += " · cd %d" % int(w.cd)
	if m.get("uses") != null: s += " · %d use%s" % [int(m.uses), "s" if int(m.uses) != 1 else ""]
	return s

func weapon_tip(w: Dictionary) -> String:
	return D.weaponModels.get(w.model, {}).get("desc", "")

func officer_text(o: Dictionary) -> VBoxContainer:
	var v := Kit.vbox(1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(Kit.lbl("%s %s" % [o.rank, o.name], Kit.C_WARN, 22))
	v.add_child(Kit.lbl("“%s” · %s" % [o.title, o.get("type", "")], Kit.C_DIM))
	for p in o.passives: v.add_child(Kit.lbl("• " + p.text, Kit.C_GOOD))
	if o.get("ability"): v.add_child(Kit.wrap("★ %s: %s" % [o.ability.name, o.ability.text], Color("#e0b050")))
	return v

func build(into: Control) -> void:
	var tab: String = ui.sel.get("hangarTab", "fleets")
	var h := Kit.hbox()
	h.add_child(Kit.title("Hangar"))
	h.add_child(Kit.spacer())
	h.add_child(Kit.lbl("%d ships · hangar %d / %d · upkeep %s⬡/Cycle" % [G.ships.size(), Ships.hangar().size(), Ships.hangar_cap(), U.fmt1(Ships.upkeep())], Kit.C_DIM))
	into.add_child(h)
	var tabs := Kit.hbox(4)
	for t in TABS:
		if t[0] == "grave" and not Ships.graveyard_on(): continue
		var b := Kit.btn(t[1], func():
			ui.sel.hangarTab = t[0]
			ui.refresh())
		if t[0] == tab: b.add_theme_stylebox_override("normal", Kit.box(Color("#3a2c1e"), Kit.C_ACCENT, 4))
		tabs.add_child(b)
	into.add_child(tabs)
	match tab:
		"yard": yard(into)
		"fleets": fleets(into)
		"armory": armory(into)
		"officers": officers(into)
		"scrap": scrap(into)
		"grave": grave(into)

# ---------- shipyard ----------
func yard(into: Control) -> void:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	for size in ["S", "M", "L"]:
		var z: Dictionary = D.sizes[size]
		var v := Kit.vbox(4)
		v.add_child(Kit.lbl("%s hull" % z.name, Kit.C_WARN, 24))
		var f := Kit.flow(4)
		for t in Ships.types_of(size): f.add_child(Kit.tex(Art.ship(t, "player"), 1))
		v.add_child(f)
		var types := []
		for t in Ships.types_of(size): types.append(D.shipTypes[t].name)
		v.add_child(Kit.wrap("One of: " + ", ".join(types), Kit.C_DIM))
		v.add_child(Kit.lbl("%d weapon slot%s · %d fleet slots" % [int(z.slots), "s" if z.slots > 1 else "", Ships.slots_of(size)], Kit.C_DIM))
		v.add_child(Kit.rich(U.cost_text(Ships.build_cost(size))))
		v.add_child(Kit.btn("Build", func():
			var sh = Ships.build(size)
			if sh:
				if not sh.get("scrapped"): splash(sh)
				Game.changed.emit(), Ships.blocker(size)))
		v.add_child(Kit.sep())
		v.add_child(Kit.rich("Forge a %s weapon: %s" % [z.name, U.cost_text(State.cost(D.forge.cost))]))
		var why := ""
		if not Ships.unlocked(size): why = "Requires " + D.techs[z.req].name
		elif not Colonies.can_afford(State.cost(D.forge.cost)): why = "Not enough resources"
		v.add_child(Kit.btn("⚒ Forge", func():
			var w = Ships.forge(size)
			if w: ui.toast("Forged: %s %s" % [D.shipRarities[w.rarity].name, w.name], Color(rar_col(w.rarity)))
			Game.changed.emit(), why))
		var c := Kit.card(v)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(c)
	into.add_child(grid)
	# odds
	var odds := Ships.rarity_odds(Ships.build_bias())
	var parts := []
	for r in odds:
		if odds[r] > 0.0005: parts.append("[color=%s]%s %.1f%%[/color]" % [rar_col(r), D.shipRarities[r].name, odds[r] * 100])
	into.add_child(Kit.rich("Odds: " + " · ".join(parts)))
	if G.pity.get("normals", 0) > 0: into.add_child(Kit.lbl("Pity: %d Normal hull%s in a row — the next one is guaranteed Strong after %d." % [G.pity.normals, "s" if G.pity.normals > 1 else "", int(D.pity.hard)], Kit.C_DIM))
	if not Colonies.yards().size(): into.add_child(Kit.lbl("Build an Orbital Shipyard on a colony first.", Kit.C_BAD))
	# blueprints
	into.add_child(Kit.sub("Blueprints"))
	into.add_child(Kit.wrap("Recovered when you scrap ships (%d %%) and from enemy wrecks (%d %%). %d blueprints of a rarity build a ship of it." % [int(D.blueprints.ownChance * 100), int(D.blueprints.enemyChance * 100), int(D.blueprints.build)], Kit.C_DIM))
	var bp := Ships.bp()
	for r in D.shipRarities:
		var row := Kit.hbox()
		var nm := Kit.lbl("%s: %d" % [D.shipRarities[r].name, bp[r]], Color(rar_col(r)))
		nm.custom_minimum_size.x = 160
		row.add_child(nm)
		for size in ["S", "M", "L"]:
			row.add_child(Kit.btn("Build " + size, func():
				var sh = Ships.build_blueprint(r, size)
				if sh: splash(sh)
				Game.changed.emit(), Ships.bp_build_blocker(r, size)))
		for to in D.shipRarities:
			var n := Ships.bp_rate(r, to)
			if n and Ships.rarity_idx(to) == Ships.rarity_idx(r) + 1:
				row.add_child(Kit.btn("%d → 1 %s" % [n, D.shipRarities[to].name], func(): if Ships.trade_blueprints(r, to): Game.changed.emit(), "" if bp[r] >= n else "Not enough blueprints"))
		into.add_child(row)

# A new ship rolls off the line.
func splash(sh: Dictionary) -> void:
	var v := Kit.vbox(8)
	var h := Kit.hbox(14)
	h.add_child(Kit.tex(Art.ship(sh.type, "player", sh.get("variant", 0)), 3))
	h.add_child(ship_stats(sh))
	v.add_child(h)
	ui.modal("%s %s" % [D.shipRarities[sh.rarity].name, D.shipTypes[sh.type].name], v, [["Details", func(): details(sh.id)], ["Close", func(): pass]])

func ship_stats(sh: Dictionary) -> VBoxContainer:
	var v := Kit.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(Kit.rich("[color=%s]\"%s\"[/color] — %s %s" % [rar_col(sh.rarity), sh.name, D.shipRarities[sh.rarity].name, D.shipTypes[sh.type].name]))
	v.add_child(Kit.lbl("Shield %d · Hull %d / %d · Speed %d · Evasion %d" % [sh.shield, int(sh.get("hullNow", sh.hull)), sh.hull, sh.speed, sh.maneuver]))
	v.add_child(Kit.lbl("Quality %d %% · Power %d · Upkeep %s⬡" % [sh.quality, Ships.power(sh), U.fmt1(sh.upkeep)], Kit.C_DIM))
	if Ships.in_maint(sh): v.add_child(Kit.lbl("⚙ In maintenance: %d Cycle%s" % [sh.maint, "s" if sh.maint > 1 else ""], Kit.C_WARN))
	for w in sh.weapons:
		if w: v.add_child(Kit.rich("  " + weapon_text(w)))
	v.add_child(Kit.wrap(D.shipTypes[sh.type].get("desc", ""), Kit.C_DIM))
	return v

# ---------- fleets ----------
func fleets(into: Control) -> void:
	var top := Kit.hbox()
	top.add_child(Kit.lbl("Fleets %d / %d (one per Orbital Shipyard) · each holds up to %d ships in %d slots (S 1, M 2, L 3)" % [Ships.fleet_count(), Ships.fleet_cap(), int(D.fleetMax), int(D.fleetSlots)], Kit.C_DIM))
	top.add_child(Kit.spacer())
	top.add_child(Kit.btn("+ New fleet", func():
		var f := Ships.new_fleet()
		f.keep = true
		Game.changed.emit(), "" if Ships.can_new_fleet() else "Fleet limit: build more Orbital Shipyards"))
	into.add_child(top)
	for f in G.fleets: into.add_child(fleet_card(f))
	# the hangar
	var hs := Ships.hangar()
	into.add_child(Kit.sub("Hangar · %d / %d" % [hs.size(), Ships.hangar_cap()]))
	if hs.is_empty(): into.add_child(Kit.lbl("Empty.", Kit.C_DIM))
	hs.sort_custom(func(a, b): return Ships.power(a) > Ships.power(b))
	for sh in hs:
		var row := ship_row(sh, null)
		into.add_child(row)

func fleet_card(f: Dictionary) -> PanelContainer:
	var v := Kit.vbox(4)
	var h := Kit.hbox(8)
	var name := LineEdit.new()
	name.text = f.name
	name.custom_minimum_size.x = 220
	name.text_submitted.connect(func(t):
		Ships.rename(f.id, t)
		Game.changed.emit())
	name.focus_exited.connect(func(): if name.text != f.name: Ships.rename(f.id, name.text))
	h.add_child(name)
	var ships := Ships.fleet_ships(f)
	h.add_child(Kit.lbl("%d ships · %d / %d slots · power %d" % [ships.size(), Ships.slots_used(f.ships), int(D.fleetSlots), int(Ships.group_power(ships))], Kit.C_DIM))
	h.add_child(Kit.spacer())
	if f.get("mission"):
		h.add_child(Kit.lbl(Missions.label(f.mission), Kit.C_WARN))
		if f.mission.phase == "out": h.add_child(Kit.btn("Recall", func(): if Missions.recall(f.id): Game.changed.emit()))
	else:
		h.add_child(Kit.btn("Disband", func():
			f.keep = false
			for id in f.ships.duplicate(): Ships.assign(id, null)
			Ships.cleanup()
			Game.changed.emit(), "" if Ships.hangar_free() >= f.ships.size() else "Hangar too full"))
	v.add_child(h)
	# officer
	var oh := Kit.hbox(8)
	if f.get("officer") and State.officers_def().has(f.officer):
		var o: Dictionary = State.officers_def()[f.officer]
		oh.add_child(Kit.tex(Art.portrait(o.face), 0.5))
		oh.add_child(Kit.lbl("%s %s commands" % [o.rank, o.name], Kit.C_WARN))
		oh.add_child(Kit.btn("Relieve", func(): if Ships.unassign_officer(f.id): Game.changed.emit(), "Busy" if f.get("mission") else ""))
	else:
		oh.add_child(Kit.lbl("No officer", Kit.C_DIM))
		var free := Ships.officers().filter(func(k): return Ships.officer_fleet(k) == null)
		if free.size() and not f.get("mission"):
			var ob := OptionButton.new()
			ob.add_item("Assign officer…")
			for k in free: ob.add_item(State.officers_def()[k].name)
			ob.item_selected.connect(func(i): if i > 0 and Ships.assign_officer(free[i - 1], f.id): Game.changed.emit())
			oh.add_child(ob)
	v.add_child(oh)
	if ships.is_empty(): v.add_child(Kit.lbl("No ships. Add some from the hangar.", Kit.C_DIM))
	for i in ships.size():
		v.add_child(ship_row(ships[i], f, i))
	return Kit.card(v, Kit.C_PANEL, Kit.C_ACCENT if f.get("mission") else Kit.C_EDGE)

func ship_row(sh: Dictionary, f, lane: int = -1) -> PanelContainer:
	var h := Kit.hbox(8)
	if lane >= 0: h.add_child(Kit.lbl("L%d" % (lane + 1), Kit.C_DIM))
	var icon := Kit.tex(Art.ship(sh.type, "player", sh.get("variant", 0)), 1)
	h.add_child(icon)
	var v := Kit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(Kit.rich("[color=%s]%s[/color] [color=#8a7f6a]%s %s · %s[/color]" % [rar_col(sh.rarity), sh.name, D.shipRarities[sh.rarity].name, D.shipTypes[sh.type].name, sh.size]))
	var ws := []
	for w in sh.weapons:
		if w: ws.append("[color=%s]%s[/color]" % [rar_col(w.rarity), w.name])
	v.add_child(Kit.rich("⛉%d ✚%d/%d ➤%d ◌%d · pow %d · %s%s" % [sh.shield, int(sh.get("hullNow", sh.hull)), sh.hull, sh.speed, sh.maneuver, Ships.power(sh), ", ".join(ws) if ws.size() else "[color=#e06a5a]unarmed[/color]", (" · [color=#e0b050]⚙ maint %d[/color]" % sh.maint) if Ships.in_maint(sh) else ""]))
	h.add_child(v)
	var busy: bool = f != null and f.get("mission") != null
	if f != null and not busy:
		h.add_child(Kit.btn("▲", func(): if Ships.shift(sh.id, -1): Game.changed.emit(), "" if lane > 0 else "First lane"))
		h.add_child(Kit.btn("▼", func(): if Ships.shift(sh.id, 1): Game.changed.emit(), "" if lane < f.ships.size() - 1 else "Last lane"))
		h.add_child(Kit.btn("To hangar", func(): if Ships.assign(sh.id, null): Game.changed.emit(), "" if Ships.hangar_free() > 0 else "Hangar full"))
	elif f == null:
		var targets: Array = G.fleets.filter(func(x): return not x.get("mission") and Ships.fits(x, sh))
		if targets.size():
			var ob := OptionButton.new()
			ob.add_item("Add to fleet…")
			for x in targets: ob.add_item(x.name)
			ob.item_selected.connect(func(i): if i > 0 and Ships.assign(sh.id, targets[i - 1].id): Game.changed.emit())
			h.add_child(ob)
		elif Ships.can_new_fleet():
			h.add_child(Kit.btn("New fleet", func():
				var nf := Ships.new_fleet()
				nf.keep = true
				Ships.assign(sh.id, nf.id)
				Game.changed.emit()))
	h.add_child(Kit.btn("Details", details.bind(sh.id)))
	return Kit.card(h, Kit.C_PANEL2)

func details(ship_id: String) -> void:
	var sh = Ships.get_ship(ship_id)
	if not sh:
		ui.close_modal()
		return
	var f = Ships.fleet_of(ship_id)
	var busy: bool = f != null and f.get("mission") != null
	var v := Kit.vbox(8)
	var h := Kit.hbox(14)
	h.add_child(Kit.tex(Art.ship(sh.type, "player", sh.get("variant", 0)), 3))
	h.add_child(ship_stats(sh))
	v.add_child(h)
	v.add_child(Kit.lbl("In " + f.name if f else "In the hangar", Kit.C_DIM))
	v.add_child(Kit.sub("Weapons"))
	for slot in Ships.slot_count(sh):
		var w = sh.weapons[slot] if slot < sh.weapons.size() else null
		var row := Kit.hbox()
		row.add_child(Kit.lbl("Slot %d" % (slot + 1), Kit.C_DIM))
		if w:
			var t := Kit.rich(weapon_text(w))
			t.tooltip_text = weapon_tip(w)
			row.add_child(t)
			row.add_child(Kit.btn("Unfit", func():
				Ships.unfit(ship_id, slot)
				Game.changed.emit()
				details(ship_id), "Away on a mission" if busy else ""))
		else:
			row.add_child(Kit.lbl("empty", Kit.C_BAD))
			row.add_child(Kit.spacer())
		var fitting: Array = G.armory.filter(func(x): return x.size == sh.size and Ships.fit_blocker(sh, slot, x) == "")
		if fitting.size() and not busy:
			var ob := OptionButton.new()
			ob.add_item("Fit from armory…")
			fitting.sort_custom(func(a, b): return Ships.weapon_value(a) > Ships.weapon_value(b))
			for x in fitting: ob.add_item("%s %s%s" % [D.shipRarities[x.rarity].name, x.name, (" %d dmg" % x.dmg) if x.kind != "special" else " ✦"])
			ob.item_selected.connect(func(i):
				if i > 0 and Ships.fit(ship_id, slot, fitting[i - 1].id):
					Game.changed.emit()
					details(ship_id))
			row.add_child(ob)
		v.add_child(row)
	var refund := Ships.scrap_refund([sh])
	ui.modal("Ship", v, [["Scrap (+%s)" % U.cost_plain(refund), func():
		ui.confirm("Break up \"%s\" for parts? Its weapons are lost with it." % sh.name, func():
			Ships.scrap(ship_id)
			Game.changed.emit())
		return true, "Away on a mission" if busy else ""], ["Close", func(): pass]])

# ---------- armory ----------
func armory(into: Control) -> void:
	into.add_child(Kit.wrap("Weapons not fitted to a ship. Fit them from a ship's Details.", Kit.C_DIM))
	if G.armory.is_empty(): into.add_child(Kit.lbl("The armory is empty. Forge weapons in the Shipyard.", Kit.C_DIM))
	var list: Array = G.armory.duplicate()
	list.sort_custom(func(a, b): return a.size < b.size if a.size != b.size else Ships.weapon_value(a) > Ships.weapon_value(b))
	for w in list:
		var row := Kit.hbox()
		var t := Kit.rich(weapon_text(w))
		t.tooltip_text = weapon_tip(w)
		row.add_child(t)
		row.add_child(Kit.btn("Scrap", func():
			Ships.scrap_weapons([w.id])
			Game.changed.emit(), "", "Scrap for %s" % U.cost_plain(Ships.weapon_scrap_refund([w]))))
		into.add_child(Kit.card(row, Kit.C_PANEL2))

# ---------- officers ----------
func officers(into: Control) -> void:
	into.add_child(Kit.wrap("Officers command a fleet: their passives apply to its ships, and once per battle you can call their ability.", Kit.C_DIM))
	for k in Ships.officers():
		var o: Dictionary = State.officers_def()[k]
		var h := Kit.hbox(12)
		h.add_child(Kit.tex(Art.portrait(o.face), 1.5))
		var v := officer_text(o)
		if o.get("flavor"): v.add_child(Kit.wrap(o.flavor, Kit.C_DIM))
		var fl = Ships.officer_fleet(k)
		v.add_child(Kit.lbl(("Commands " + fl.name) if fl else "Unassigned", Kit.C_TEXT if fl else Kit.C_DIM))
		h.add_child(v)
		into.add_child(Kit.card(h))

# ---------- scrap ----------
func scrap(into: Control) -> void:
	var f := Ships.scrap_filter()
	into.add_child(Kit.wrap("Break up ships you don't need for %d %% of their hull price (weapons are lost with them). Scrapping can recover blueprints." % int(D.scrapRefund * 100), Kit.C_DIM))
	var row := Kit.hbox(10)
	row.add_child(Kit.lbl("Up to rarity"))
	var ob := OptionButton.new()
	var rs: Array = D.shipRarities.keys().filter(func(r): return r != "omega")
	for r in rs: ob.add_item(D.shipRarities[r].name)
	ob.selected = max(0, rs.find(f.rarity))
	ob.item_selected.connect(func(i):
		f.rarity = rs[i]
		ui.refresh())
	row.add_child(ob)
	for size in ["S", "M", "L"]:
		var cb := CheckBox.new()
		cb.text = size
		cb.button_pressed = f.sizes.has(size)
		cb.toggled.connect(func(on):
			if on and not f.sizes.has(size): f.sizes.append(size)
			elif not on: f.sizes.erase(size)
			ui.refresh())
		row.add_child(cb)
	var fl := CheckBox.new()
	fl.text = "Include ships in fleets"
	fl.button_pressed = f.fleets
	fl.toggled.connect(func(on):
		f.fleets = on
		ui.refresh())
	row.add_child(fl)
	var au := CheckBox.new()
	au.text = "Auto-scrap new matching ships"
	au.button_pressed = f.auto
	au.toggled.connect(func(on):
		f.auto = on
		ui.refresh())
	row.add_child(au)
	into.add_child(row)
	var q := Kit.hbox()
	q.add_child(Kit.lbl("Only below quality %"))
	var sp := SpinBox.new()
	sp.min_value = 0
	sp.max_value = 150
	sp.value = f.quality
	sp.value_changed.connect(func(x):
		f.quality = int(x)
		ui.refresh())
	q.add_child(sp)
	q.add_child(Kit.lbl("(0 = any)", Kit.C_DIM))
	into.add_child(q)
	var list := Ships.scrap_list()
	into.add_child(Kit.rich("%d ship%s match · refund %s" % [list.size(), "s" if list.size() != 1 else "", U.cost_text(Ships.scrap_refund(list))]))
	into.add_child(Kit.btn("Scrap %d" % list.size(), func(): ui.confirm("Break up %d ships for parts?" % list.size(), func():
		Ships.scrap_many(list.map(func(s): return s.id))
		Game.changed.emit()), "" if list.size() else "Nothing matches"))
	for sh in list: into.add_child(ship_row(sh, Ships.fleet_of(sh.id), -1))

# ---------- graveyard ----------
func grave(into: Control) -> void:
	into.add_child(Kit.wrap("On this difficulty, lost ships of Strong rarity or better can be rebuilt around their old keels.", Kit.C_DIM))
	if G.graveyard.is_empty(): into.add_child(Kit.lbl("No one rests here yet.", Kit.C_DIM))
	for i in G.graveyard.size():
		var g: Dictionary = G.graveyard[i]
		var sh: Dictionary = g.ship
		var h := Kit.hbox(8)
		h.add_child(Kit.tex(Art.ship(sh.type, "player", sh.get("variant", 0)), 1))
		h.add_child(Kit.rich("☩ [color=%s]%s[/color] %s — lost Cycle %d%s" % [rar_col(sh.rarity), sh.name, D.shipTypes[sh.type].name, g.died, (" at " + g.where) if g.get("where") else ""]))
		h.add_child(Kit.rich_line(U.cost_text(Ships.revive_cost(g))))
		h.add_child(Kit.btn("Revive", func(): if Ships.revive(i): Game.changed.emit(), Ships.revive_blocker(i)))
		h.add_child(Kit.btn("Let rest", func():
			Ships.dismiss_grave(i)
			Game.changed.emit()))
		into.add_child(Kit.card(h, Kit.C_PANEL2))
