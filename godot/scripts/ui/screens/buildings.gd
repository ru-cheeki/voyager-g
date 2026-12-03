# Voyager — the Buildings screen: every building type with its best spot (all colonies), or one colony's layers.
extends ScrollContainer

const TILE := preload("res://scenes/components/building_tile.tscn")
const ROW := preload("res://scenes/components/building_row.tscn")
const SITE := preload("res://scenes/components/construction_row.tscn")
var D: Dictionary:
	get: return DB.D
var refs := [""]

func _ready() -> void:
	%ColonyPick.item_selected.connect(func(i):
		UI.sel.colony = refs[i]
		UI.refresh())

func refresh() -> void:
	%ColonyPick.clear()
	%ColonyPick.add_item("All building types")
	refs = [""]
	for sp in Colonies.player_planets():
		%ColonyPick.add_item(Colonies.planet_name(sp.s, sp.p))
		refs.append(Colonies.ref(sp.s, sp.p))
	var cur: String = UI.sel.get("colony", "")
	if not refs.has(cur): cur = ""
	UI.sel.colony = cur
	%ColonyPick.selected = refs.find(cur)
	%Groups.visible = cur == ""
	%AutoHint.visible = cur == "" and not Research.econ_ai()
	%Colony.visible = cur != ""
	if cur == "": _all()
	else: _colony(cur)

func _all() -> void:
	Kit.clear(%Groups)
	var groups := {}
	for k in D.buildings:
		var g := Colonies.group(k)
		if not groups.has(g): groups[g] = []
		groups[g].append(k)
	for g in groups:
		%Groups.add_child(Kit.sub(g))
		for k in groups[g]:
			var t := TILE.instantiate()
			%Groups.add_child(t)
			t.show_building(k)

func _colony(r: String) -> void:
	var sp := Colonies.get_ref(r)
	var s: Dictionary = sp.s
	var p: Dictionary = sp.p
	%Sprite.texture = Art.planet(p, s.name + str(p.idx))
	%ColonyName.text = Colonies.planet_name(s, p)
	%ColonyKind.text = Txt.planet(p)
	%ColonyYields.text = Txt.yields(Economy.planet_yield(p, Economy.caps().eff))
	Kit.clear(%Layers)
	for layer in Colonies.LAYERS:
		if not Colonies.slots(p, layer): continue
		%Layers.add_child(Kit.sub("%s · %d / %d slots" % [D.layers[layer], Colonies.slots_used(p, layer), Colonies.slots(p, layer)]))
		for c in p.colony.get("build", []):
			if c.layer != layer: continue
			var site := SITE.instantiate()
			%Layers.add_child(site)
			site.show_site(c.key, c.eta, c.total, D.buildings[c.key].name)
		for k in D.buildings:
			if not D.buildings[k].layers.has(layer): continue
			var lv: int = p.colony[layer].get(k, 0)
			var why := Colonies.blocker(p, layer, k)
			if not lv and why in ["Nothing to gather here", "No free %s slots" % layer]: continue
			var row := ROW.instantiate()
			%Layers.add_child(row)
			row.show_row(r, s, p, layer, k)
	# the system project (Dyson Sphere)
	%Project.visible = s.owner == "player" and D.systemProjects.size() > 0
	for k in D.systemProjects:
		var pj: Dictionary = D.systemProjects[k]
		%ProjectHead.text = "System project · " + s.name
		%ProjectName.text = pj.name
		%ProjectDesc.text = pj.desc
		var state := ""
		if s.get("projects", {}).get(k): state = " · built"
		for c in s.get("projectBuild", []):
			if c.key == k: state = " · under construction, %s" % Txt.plural(c.eta, "Cycle")
		%ProjectInfo.text = "%s · %d Cycles · +%s Power%s" % [U.cost_text(Colonies.project_cost(k)), pj.cycles, U.fmt1(Colonies.project_power(s, k)), state]
		Kit.set_why(%ProjectBuild, Colonies.project_blocker(s, k))
		Kit.reconnect(%ProjectBuild, func(): if Colonies.build_project(s.id, k): Game.changed.emit())
