# Voyager — a weapon in the armory, with Scrap.
extends PanelContainer

func show_weapon(w: Dictionary) -> void:
	%Text.text = Txt.weapon(w)
	%Text.tooltip_text = Txt.weapon_tip(w)
	%Scrap.tooltip_text = "Scrap for %s" % U.cost_plain(Ships.weapon_scrap_refund([w]))
	%Scrap.pressed.connect(func():
		Ships.scrap_weapons([w.id])
		Game.changed.emit())
