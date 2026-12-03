# Voyager — an officer's name, title, passives and ability (and, in the Hangar, their fleet).
extends VBoxContainer

func show_officer(o: Dictionary, flavor: bool = false, fleet_text: String = "") -> void:
	%Name.text = "%s %s" % [o.rank, o.name]
	%Title.text = "“%s” · %s" % [o.title, o.get("type", "")]
	Kit.clear(%Passives)
	for p in o.passives: %Passives.add_child(Kit.lbl("• " + p.text, Kit.C_GOOD))
	%Ability.visible = o.get("ability") != null
	if o.get("ability"): %Ability.text = "★ %s: %s" % [o.ability.name, o.ability.text]
	%Flavor.visible = flavor and o.get("flavor", "") != ""
	%Flavor.text = o.get("flavor", "")
	%Fleet.visible = fleet_text != ""
	%Fleet.text = fleet_text
