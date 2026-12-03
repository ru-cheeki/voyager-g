# Voyager — a technology on the Research screen.
extends PanelContainer

func show_tech(id: String) -> void:
	var t: Dictionary = DB.D.techs[id]
	var lv := Research.level(id)
	var current: bool = id == State.G.researching
	theme_type_variation = &"ActiveCard" if current else &""
	%Name.text = t.name
	%Name.add_theme_color_override("font_color", Kit.C_WARN if current else Kit.C_TEXT)
	%Level.text = "%d / %s" % [lv, "∞" if Research.endless(id) else str(int(Research.max_level(id)))]
	%Desc.text = t.desc
	var tot := Research.total(id)
	%Now.visible = lv > 0 and tot != ""
	%Now.text = "Now: " + tot
	var done := Research.maxed(id)
	%Complete.visible = done
	%Cost.visible = not done
	%Research.visible = not done
	%Cost.text = "⚗ %s" % U.fmt(Research.cost(id))
	%Cost.add_theme_color_override("font_color", Color("#6ab0d0"))
	Kit.set_why(%Research, "Researching" if current else Research.locked(id))
	%Research.pressed.connect(func():
		Research.select(id)
		Game.changed.emit())
