# Voyager — the Systems screen: the system selected on the star map (its planets and colonies, with their buildings,
# construction and yields) and quick links to every system you hold.
extends ScrollContainer

func refresh() -> void:
	var G: Dictionary = State.G
	var id: int = UI.sel.get("system", G.homeId)
	if id < 0 or id >= G.systems.size(): id = G.homeId
	Kit.clear(%Holdings)
	for s in Colonies.player_systems():
		var n := 0
		for p in s.planets: if p.get("colony"): n += 1
		var b := Kit.btn("%s  ⌂%d" % [s.name, n], func(): UI.go("system", s.id))
		b.theme_type_variation = "ActiveButton" if s.id == id else ""
		%Holdings.add_child(b)
	%Panel.show_system(G.systems[id])
