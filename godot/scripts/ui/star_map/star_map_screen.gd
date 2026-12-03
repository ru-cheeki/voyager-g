# Voyager — the Star Map screen: the galaxy view and the panel of the selected system.
extends HBoxContainer

var _centered := -1

func _ready() -> void:
	%View.picked.connect(func(id): UI.go("map", id))

func refresh() -> void:
	var G: Dictionary = State.G
	var id: int = UI.sel.get("map", G.homeId)
	if id < 0 or id >= G.systems.size(): id = G.homeId
	%View.selected = id
	if _centered != id:
		_centered = id
		%View.center_on(id)
	%Panel.show_system(G.systems[id])
