# Voyager — a building type on the Buildings screen: holdings, the best spot to build it, Build / Auto / Where.
extends PanelContainer

func show_building(k: String) -> void:
	var D: Dictionary = DB.D
	var d: Dictionary = D.buildings[k]
	%Icon.texture = Art.building(k)
	var hold := Colonies.holdings(k)
	%Name.text = "%s  ·  %s on %s" % [d.name, Txt.plural(hold.levels, "level"), Txt.plural(hold.list.size(), "colony", "colonies")]
	%Desc.text = d.desc
	var capt := []
	for c in d.get("cap", {}):
		var cv: float = d.cap[c]
		capt.append("[color=%s]%s%s%s[/color]" % [D.capacities[c].color, D.capacities[c].icon, "+" if cv < 0 else "−", U.fmt1(abs(cv))])
	var b = Colonies.best(k)
	%Best.visible = b != null
	%Nowhere.visible = b == null
	%Warning.visible = false
	%Build.visible = b != null
	%Auto.visible = b != null
	%Where.visible = Colonies.placements(k).size() > 1
	%Where.pressed.connect(func(): PlacementsDialog.open(k))
	if not b: return
	var where := "%s (%s)%s" % [Colonies.planet_name(b.s, b.p), D.layers[b.layer], (" → level %d" % (b.lvl + 1)) if b.lvl else ""]
	%Best.text = "Best spot: %s · %s  %s" % [where, U.cost_text(b.cost), " ".join(capt)]
	var eff = Colonies.build_effect(b.p, b.layer, k)
	if eff:
		%Warning.visible = true
		%Warning.text = "⚠ Rations production: %s now → %s" % [U.pct(eff.now), U.pct(min(eff.during, eff.after))]
	Kit.set_why(%Build, b.why)
	%Build.pressed.connect(func(): if Colonies.build(b.ref, b.layer, k): Game.changed.emit())
	Kit.set_why(%Auto, "Research Economy AI" if not Research.econ_ai() else b.why, "Build at the best spot")
	%Auto.pressed.connect(func(): if Colonies.build_auto(k): Game.changed.emit())
