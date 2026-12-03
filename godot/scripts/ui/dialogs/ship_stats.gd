# Voyager — a ship's stats and weapons, as rows in a VBox (new-ship and ship-details dialogs).
class_name ShipStats
extends RefCounted

static func fill(v: Control, sh: Dictionary) -> void:
	Kit.clear(v)
	var D: Dictionary = DB.D
	v.add_child(Kit.rich("[color=%s]\"%s\"[/color] — %s %s" % [Txt.rarity_col(sh.rarity), sh.name, D.shipRarities[sh.rarity].name, D.shipTypes[sh.type].name]))
	v.add_child(Kit.lbl("Shield %d · Hull %d / %d · Speed %d · Evasion %d" % [sh.shield, int(sh.get("hullNow", sh.hull)), sh.hull, sh.speed, sh.maneuver]))
	v.add_child(Kit.lbl("Quality %d %% · Power %d · Upkeep %s⬡" % [sh.quality, Ships.power(sh), U.fmt1(sh.upkeep)], Kit.C_DIM))
	if Ships.in_maint(sh): v.add_child(Kit.lbl("⚙ In maintenance: %s" % Txt.plural(sh.maint, "Cycle"), Kit.C_WARN))
	for w in sh.weapons:
		if w: v.add_child(Kit.rich("  " + Txt.weapon(w)))
	v.add_child(Kit.wrap(D.shipTypes[sh.type].get("desc", ""), Kit.C_DIM))
