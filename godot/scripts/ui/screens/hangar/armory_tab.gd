# Voyager — the Armory tab: weapons not fitted to a ship.
extends VBoxContainer

const ROW := preload("res://scenes/components/weapon_row.tscn")

func refresh() -> void:
	var list: Array = State.G.armory.duplicate()
	%Empty.visible = list.is_empty()
	list.sort_custom(func(a, b): return a.size < b.size if a.size != b.size else Ships.weapon_value(a) > Ships.weapon_value(b))
	Kit.clear(%List)
	for w in list:
		var r := ROW.instantiate()
		%List.add_child(r)
		r.show_weapon(w)
