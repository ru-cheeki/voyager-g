# Voyager — the navigation column: one button per screen (named after the screen) and the incoming raids.
extends PanelContainer

var G: Dictionary:
	get: return State.G
var buttons := {}

func _ready() -> void:
	for b in $Column.get_children():
		if b is Button:
			buttons[b.name] = b
			b.pressed.connect(UI.go.bind(String(b.name)))
	UI.redraw.connect(refresh)
	UI.screen_changed.connect(func(_n): refresh())

func refresh() -> void:
	if G.is_empty(): return
	for id in buttons:
		var b: Button = buttons[id]
		b.theme_type_variation = &"ActiveButton" if id == UI.screen else &""
	buttons.trade.visible = G.trade.size() > 0
	var fighting: bool = G.get("battle") != null
	buttons.battle.text = "⚔  Battle" + (" !" if fighting else "")
	if fighting: buttons.battle.add_theme_color_override("font_color", Kit.C_BAD)
	else: buttons.battle.remove_theme_color_override("font_color")
	Kit.clear(%Threats)
	$Column/Separator.visible = G.threats.size() > 0
	for t in G.threats:
		var l := Kit.wrap("☠ %s → %s in %d" % [t.name, G.systems[t.target].name, t.eta], Kit.C_BAD)
		l.add_theme_font_size_override("font_size", 16)
		%Threats.add_child(l)
