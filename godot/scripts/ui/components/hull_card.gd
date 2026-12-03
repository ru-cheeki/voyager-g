# Voyager — a hull size in the Shipyard: the types it rolls, the price, Build, and forging a weapon of that size.
extends PanelContainer

func show_hull(size: String) -> void:
	var D: Dictionary = DB.D
	var z: Dictionary = D.sizes[size]
	%Name.text = "%s hull" % z.name
	Kit.clear(%Sprites)
	var types := []
	for t in Ships.types_of(size):
		%Sprites.add_child(Kit.tex(Art.ship(t, "player"), 1))
		types.append(D.shipTypes[t].name)
	%Types.text = "One of: " + ", ".join(types)
	%Slots.text = "%s · %d fleet slots" % [Txt.plural(int(z.slots), "weapon slot"), Ships.slots_of(size)]
	%Cost.text = U.cost_text(Ships.build_cost(size))
	Kit.set_why(%Build, Ships.blocker(size))
	Kit.reconnect(%Build, func():
		var sh = Ships.build(size)
		if sh and not sh.get("scrapped"): NewShipDialog.open(sh)
		Game.changed.emit())
	var forge := State.cost(D.forge.cost)
	%ForgeCost.text = "Forge a %s weapon: %s" % [z.name, U.cost_text(forge)]
	var why := ""
	if not Ships.unlocked(size): why = "Requires " + D.techs[z.req].name
	elif not Colonies.can_afford(forge): why = "Not enough resources"
	Kit.set_why(%Forge, why)
	Kit.reconnect(%Forge, func():
		var w = Ships.forge(size)
		if w: UI.toast("Forged: %s %s" % [D.shipRarities[w.rarity].name, w.name], Color(Txt.rarity_col(w.rarity)))
		Game.changed.emit())
