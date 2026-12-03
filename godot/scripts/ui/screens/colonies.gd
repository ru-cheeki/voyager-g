# Voyager — the Colonies screen: the system selected on the star map up close. Its solar system map takes the place of
# the galaxy on the left; this panel lists its planets: your colonies with their buildings and construction per layer
# and their yields, and the free worlds with settling or a colony expedition. A row of buttons jumps to each system
# you hold.
extends ScrollContainer

const PLANET := preload("res://scenes/components/planet_card.tscn")
var D: Dictionary:
	get: return DB.D

func refresh() -> void:
	var G: Dictionary = State.G
	var s: Dictionary = G.systems[UI.system_id()]
	var known: bool = s.explored
	%Star.visible = known
	if known: %Star.texture = Art.star(s.star, s.name)
	%Name.text = s.name if known else "Uncharted system"
	%Info.visible = known
	if known:
		var st: Dictionary = D.starClasses[s.star]
		var owner := "[color=%s]%s[/color]" % [D.factions[s.owner].color, D.factions[s.owner].name] if s.owner else "[color=#8a7f6a]Unclaimed[/color]"
		%Info.text = "[color=%s]%s[/color] · starlight ×%s Power · %s" % [st.color, st.name, U.fmt1(st.solar), owner]
	_holdings(s)
	%Uncharted.visible = not known
	%Projects.visible = false
	%PlanetsBox.visible = known
	if not known: return
	_projects(s)
	%PlanetsHead.text = "Planets · %d of %d settled" % [s.planets.filter(func(p): return p.get("colony")).size(), s.planets.size()]
	Kit.clear(%Planets)
	var picked: int = UI.sel.get("planet", -1)
	for p in s.planets:
		var c := PLANET.instantiate()
		%Planets.add_child(c)
		c.show_planet(s, p, p.idx == picked)
		if p.idx == picked: ensure_control_visible.call_deferred(c)

func _ready() -> void:
	%ToMap.pressed.connect(func(): UI.go("map"))

# Your systems (the capital first) with their colonies, to jump between them.
func _holdings(cur: Dictionary) -> void:
	var G: Dictionary = State.G
	var systems := Colonies.player_systems()
	systems.sort_custom(func(a, b): return a.id == G.homeId and b.id != G.homeId)
	var n := 0
	Kit.clear(%Holdings)
	for s in systems:
		var c: int = s.planets.filter(func(p): return p.get("colony")).size()
		n += c
		var b := Kit.btn("%s  ⌂%d/%d" % [s.name, c, s.planets.size()], func(): UI.go("colonies", s.id))
		b.theme_type_variation = "ActiveButton" if s.id == cur.id else ""
		%Holdings.add_child(b)
	%Summary.text = "Your %s in %s:" % [Txt.plural(n, "colony", "colonies"), Txt.plural(systems.size(), "system")] if systems.size() else "The Covenant has no worlds left."

func _projects(s: Dictionary) -> void:
	Kit.clear(%ProjectLines)
	if s.owner != "player": return
	for k in D.systemProjects:
		var pj: Dictionary = D.systemProjects[k]
		if s.get("projects", {}).get(k): %ProjectLines.add_child(Kit.lbl("✺ %s: online, +%s Power" % [pj.name, U.fmt1(Colonies.project_power(s, k))], Kit.C_WARN))
		for c in s.get("projectBuild", []):
			if c.key == k: %ProjectLines.add_child(Kit.lbl("✺ %s under construction · %s left" % [pj.name, Txt.plural(c.eta, "Cycle")], Kit.C_DIM))
	if %ProjectLines.get_child_count() == 0:
		%ProjectLines.add_child(Kit.lbl("None yet. Megastructures for the whole system are built on the Buildings screen.", Kit.C_DIM))
	%Projects.visible = true
