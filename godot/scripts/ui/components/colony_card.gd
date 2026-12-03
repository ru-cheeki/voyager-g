# Voyager — a colony on the Colonies screen: its buildings per layer, construction, and yields.
extends PanelContainer

func show_colony(s: Dictionary, p: Dictionary, eff: float) -> void:
	var D: Dictionary = DB.D
	%Sprite.texture = Art.planet(p, s.name + str(p.idx))
	%Sprite.custom_minimum_size = %Sprite.texture.get_size() * 1.5
	%Name.text = Colonies.planet_name(s, p) + (" ★" if p.colony.get("capital") else "")
	%Kind.text = Txt.planet(p)
	for layer in Colonies.LAYERS:
		if not Colonies.slots(p, layer): continue
		var parts := []
		for k in p.colony[layer]:
			if p.colony[layer][k]: parts.append("%s %d" % [D.buildings[k].name, p.colony[layer][k]])
		for c in p.colony.get("build", []):
			if c.layer == layer: parts.append("[color=#e0b050]⚒ %s (%d)[/color]" % [D.buildings[c.key].name, c.eta])
		%Layers.add_child(Kit.rich("[color=#8a7f6a]%s %d/%d:[/color] %s" % [D.layers[layer], Colonies.slots_used(p, layer), Colonies.slots(p, layer), ", ".join(parts) if parts.size() else "—"]))
	%Yields.text = Txt.yields(Economy.planet_yield(p, eff))
	%Build.pressed.connect(func():
		UI.sel.colony = Colonies.ref(s, p)
		UI.go("buildings"))
	%System.text = s.name
	%System.pressed.connect(func(): UI.go("map", s.id))
