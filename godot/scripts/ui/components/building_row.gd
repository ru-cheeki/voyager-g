# Voyager — a building in one colony layer: its level and price, Build / Upgrade and Demolish.
extends HBoxContainer

func show_row(r: String, s: Dictionary, p: Dictionary, layer: String, k: String) -> void:
	var d: Dictionary = DB.D.buildings[k]
	var lv: int = p.colony[layer].get(k, 0)
	%Icon.texture = Art.building(k)
	%Name.text = "%s%s" % [d.name, (" · level %d" % lv) if lv else ""]
	%Name.add_theme_color_override("font_color", Kit.C_TEXT if lv else Kit.C_DIM)
	%Cost.text = U.cost_text(Colonies.build_cost(p, layer, k))
	%Build.text = "Upgrade" if lv else "Build"
	Kit.set_why(%Build, Colonies.blocker(p, layer, k))
	%Build.pressed.connect(func(): if Colonies.build(r, layer, k): Game.changed.emit())
	%Demolish.visible = lv > 0
	%Demolish.pressed.connect(func():
		var refund := Colonies.demolish_refund(p, layer, k)
		UI.confirm("Demolish one level of %s on %s? You get back %s." % [d.name, Colonies.planet_name(s, p), U.cost_plain(refund)], func():
			Colonies.demolish(r, layer, k)
			Game.changed.emit()))
