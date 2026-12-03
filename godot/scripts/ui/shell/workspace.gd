# Voyager — the work area: the map on the left, always visible, and the open screen in a panel beside it.
# The map is the galaxy (3D for galaxies made in 3D, the flat 2D map for older saves) (click a system: the Star Map screen shows it), except on the Colonies screen, where the
# solar system map of the selected system takes its place (click a planet to pick it). Opening a system from anywhere
# else selects it on the galaxy map and centres the view on it. Each screen has its own panel width (the divider can be
# dragged wider). The Overview and Statistics screens take the whole width (FULL): the map is hidden there.
extends HSplitContainer

const FULL := ["overview", "stats"]

const WIDTH := {"overview": 620, "map": 440, "colonies": 560, "buildings": 640, "research": 640, "fleets": 720, "battle": 780,
	"trade": 620, "stats": 640, "achievements": 600, "log": 520, "settings": 480}

var _centered := -1

var _galaxy_key := ""

func _ready() -> void:
	for m in [%Map, %Map3D]:
		m.picked.connect(func(id):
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
	_show_galaxy(not close)
	%SysMap.visible = close
	%SysBar.visible = close

# The galaxy map that fits this game: 3D, or 2D for a flat galaxy from an older save.
func galaxy() -> Control: return %Map3D if Galaxy.is_3d() else %Map

func _show_galaxy(on: bool) -> void:
	var deep: bool = not State.G.is_empty() and Galaxy.is_3d()
	%Map.visible = on and not deep
	%Map3D.visible = on and deep

func _sync() -> void:
	if State.G.is_empty(): return
	var id := UI.system_id()
	var key := "%s:%s" % [State.G.systems[State.G.homeId].name, Galaxy.is_3d()]
	if key != _galaxy_key:  # a new or loaded game: show its kind of map, centred again
		_galaxy_key = key
		_centered = -1
		_show_galaxy(UI.screen != "colonies")
	var map := galaxy()
	map.selected = id
	if _centered != id:
		_centered = id
		map.center_on(id)
	if %SysMap.visible:
		var s: Dictionary = State.G.systems[id]
		%SysTitle.text = ("◎ " + s.name) if s.explored else "? Uncharted system"
		%SysMap.show_system(id, UI.sel.get("planet", -1))
