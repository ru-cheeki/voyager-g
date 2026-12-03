# Voyager — the Graveyard tab (Learning): fallen ships that can be revived.
extends VBoxContainer

const ROW := preload("res://scenes/components/grave_row.tscn")

func refresh() -> void:
	var G: Dictionary = State.G
	%Empty.visible = G.graveyard.is_empty()
	Kit.clear(%List)
	for i in G.graveyard.size():
		var r := ROW.instantiate()
		%List.add_child(r)
		r.show_grave(i, G.graveyard[i])
