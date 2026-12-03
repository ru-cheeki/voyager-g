# Voyager — holds the screens (its children, named after them) and shows the open one. A screen updates itself
# (its refresh()) when it is shown and whenever the game changes while it is visible.
extends PanelContainer

func _ready() -> void:
	UI.screen_changed.connect(_show)
	UI.redraw.connect(_refresh)
	_show(UI.screen)

func _show(name: String) -> void:
	for c in get_children(): c.visible = c.name == name

func _refresh() -> void:
	var s := get_node_or_null(NodePath(UI.screen))
	if s and s.has_method("refresh"): s.refresh()
