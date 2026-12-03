# Voyager — the work area: the map on the left, always visible, and the open screen in a panel beside it.
# The map is the galaxy (click a system: the Star Map screen shows it), except on the Colonies screen, where the
# solar system map of the selected system takes its place (click a planet to pick it). Opening a system from anywhere
# else selects it on the galaxy map and centres the view on it. Each screen has its own panel width (the divider can be
# dragged wider). The Overview and Statistics screens take the whole width (FULL): the map is hidden there.
extends HSplitContainer

const FULL := ["overview", "stats"]

const WIDTH := {"overview": 620, "map": 440, "colonies": 560, "buildings": 640, "research": 640, "fleets": 720, "battle": 780,
	"trade": 620, "stats": 640, "achievements": 600, "log": 520, "settings": 480}

var _centered := -1

func _ready() -> void:
	%Map.picked.connect(func(id):
		_centered = id  # the player clicked it: it is already in view
		UI.go("map", id))
	%SysMap.picked.connect(UI.select_planet)
	%BackToMap.pressed.connect(func(): UI.go("map"))
	UI.screen_changed.connect(_on_screen)
	UI.redraw.connect(_sync)
	_on_screen(UI.screen)

func _on_screen(name: String) -> void:
	var full := name in FULL
	$MapArea.visible = not full
	%ScreenHost.size_flags_horizontal = SIZE_EXPAND_FILL if full else SIZE_FILL
	%ScreenHost.custom_minimum_size.x = 0 if full else WIDTH.get(name, 560)
	split_offset = 0
	var close := name == "colonies"
	%Map.visible = not close
	%SysMap.visible = close
	%SysBar.visible = close

func _sync() -> void:
	if State.G.is_empty(): return
	var id := UI.system_id()
	%Map.selected = id
	if _centered != id:
		_centered = id
		%Map.center_on(id)
	if %SysMap.visible:
		var s: Dictionary = State.G.systems[id]
		%SysTitle.text = ("◎ " + s.name) if s.explored else "? Uncharted system"
		%SysMap.show_system(id, UI.sel.get("planet", -1))
