# Voyager — the work area: the star map, always visible, beside the open screen. Clicking a system on the map opens
# the Systems screen for it; opening a system from anywhere else selects it on the map and centres the view on it.
# Each screen has its own panel width (the divider can be dragged wider).
extends HSplitContainer

const WIDTH := {"overview": 620, "system": 500, "buildings": 640, "research": 640, "fleets": 720, "battle": 780,
	"trade": 620, "stats": 640, "achievements": 600, "log": 520, "settings": 480}

var _centered := -1

func _ready() -> void:
	%Map.picked.connect(func(id):
		_centered = id  # the player clicked it: it is already in view
		UI.go("system", id))
	UI.screen_changed.connect(_on_screen)
	UI.redraw.connect(_sync)
	_on_screen(UI.screen)

func _on_screen(name: String) -> void:
	%ScreenHost.custom_minimum_size.x = WIDTH.get(name, 560)
	split_offset = 0

func _sync() -> void:
	var G: Dictionary = State.G
	if G.is_empty(): return
	var id: int = UI.sel.get("system", G.homeId)
	if id < 0 or id >= G.systems.size(): id = G.homeId
	%Map.selected = id
	if _centered != id:
		_centered = id
		%Map.center_on(id)
