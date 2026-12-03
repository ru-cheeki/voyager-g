# Voyager — the Colonies screen: every colony with its buildings, construction and yields.
extends ScrollContainer

const CARD := preload("res://scenes/components/colony_card.tscn")

func refresh() -> void:
	Kit.clear(%List)
	var eff: float = Economy.caps().eff
	for sp in Colonies.player_planets():
		var c := CARD.instantiate()
		%List.add_child(c)
		c.show_colony(sp.s, sp.p, eff)
