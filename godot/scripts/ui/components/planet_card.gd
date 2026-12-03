# Voyager — a planet in the Star Map's system panel: what it is, its ratings, and settling or colonizing it.
extends PanelContainer

func show_planet(s: Dictionary, p: Dictionary) -> void:
	var D: Dictionary = DB.D
	%Sprite.texture = Art.planet(p, s.name + str(p.idx))
	%Sprite.custom_minimum_size = %Sprite.texture.get_size() * (1.5 if D.planetSizes[p.size].sprite > 20 else 2.0)
	var colony = p.get("colony")
	%Name.text = Colonies.planet_name(s, p) + (("  ⌂" + (" ★" if colony.get("capital") else "")) if colony else "")
	%Name.add_theme_color_override("font_color", Kit.C_WARN if colony else Kit.C_TEXT)
	%Kind.text = Txt.planet(p)
	%Slots.text = "Slots: %d surface · %d orbit" % [int(p.slots.surface), int(p.slots.orbit)]
	var ry := []
	for k in ["metal", "rare", "organics"]:
		var r := Economy.rating(p, k)
		if r > 0: ry.append("[color=%s]%s%s[/color]" % [D.resources[k].color, D.resources[k].icon, U.fmt1(r)])
	%Ratings.text = "Ratings: " + " ".join(ry)
	%Ratings.visible = ry.size() > 0
	%Deposit.visible = p.get("deposit") != null and p.get("deposit") != ""
	if %Deposit.visible:
		%Deposit.text = "◆ " + D.deposits[p.deposit].name
		%Deposit.add_theme_color_override("font_color", Color("#b07ae0"))
	var mine: bool = colony != null and s.owner == "player"
	%Yields.visible = mine
	%Buildings.visible = mine
	%Cost.visible = false
	%Action.visible = false
	if mine:
		%Yields.text = Txt.yields(Economy.planet_yield(p, Economy.caps().eff))
		%Buildings.pressed.connect(func():
			UI.sel.colony = Colonies.ref(s, p)
			UI.go("buildings"))
	elif not colony and s.owner == "player":
		var cost := Colonies.settle_cost(p, s.id)
		var why := "" if Colonies.can_afford(cost) else "Not enough resources"
		if not (p.slots.surface + p.slots.orbit): why = "Nothing can be built there"
		_action("Settle: " + U.cost_text(cost), "⌂ Settle", why, func(): return Colonies.settle(s.id, p.idx))
	elif not colony and not s.owner:
		_action("Colonize: " + U.cost_text(Missions.colonize_cost(p, s.id)), "⌂ Send colony expedition", Missions.colonize_blocker(s.id, p.idx), func(): return Missions.colonize(s.id, p.idx))

func _action(cost: String, label: String, why: String, act: Callable) -> void:
	%Cost.visible = true
	%Cost.text = cost
	%Action.visible = true
	%Action.text = label
	%Action.disabled = why != ""
	%Action.tooltip_text = why
	%Action.pressed.connect(func(): if act.call(): Game.changed.emit())
