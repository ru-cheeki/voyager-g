# Voyager — the Star Map screen: the panel of the system selected on the galaxy map (star, owner, route, raids,
# survey, guards and defenses, attacking, trade). Its planets and colonies are on the Colonies screen.
extends ScrollContainer

func _ready() -> void:
	%OpenColonies.pressed.connect(func(): UI.go("colonies"))

func refresh() -> void:
	var s: Dictionary = State.G.systems[UI.system_id()]
	%Panel.show_system(s)
	%OpenColonies.visible = s.explored
