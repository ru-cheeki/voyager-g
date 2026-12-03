# Voyager — a fallen ship in the Graveyard: Revive or Let rest.
extends PanelContainer

func show_grave(i: int, g: Dictionary) -> void:
	var sh: Dictionary = g.ship
	%Icon.texture = Art.ship(sh.type, "player", sh.get("variant", 0))
	%Text.text = "☩ [color=%s]%s[/color] %s — lost Cycle %d%s" % [Txt.rarity_col(sh.rarity), sh.name, DB.D.shipTypes[sh.type].name, g.died, (" at " + g.where) if g.get("where") else ""]
	%Cost.text = U.cost_text(Ships.revive_cost(g))
	Kit.set_why(%Revive, Ships.revive_blocker(i))
	%Revive.pressed.connect(func(): if Ships.revive(i): Game.changed.emit())
	%Dismiss.pressed.connect(func():
		Ships.dismiss_grave(i)
		Game.changed.emit())
