# Voyager — the Officers tab.
extends VBoxContainer

const CARD := preload("res://scenes/components/officer_card.tscn")

func refresh() -> void:
	Kit.clear(%List)
	for k in Ships.officers():
		var c := CARD.instantiate()
		%List.add_child(c)
		c.show_officer(k)
