# Voyager — a ship's details: stats, where it is, its weapon slots (fit from the armory, unfit), and scrapping it.
class_name ShipDialog
extends VBoxContainer

const SCENE := "res://scenes/dialogs/ship_details.tscn"
var ship_id: String

static func open(id: String) -> void:
	var sh = Ships.get_ship(id)
	if not sh:
		UI.close_modal()
		return
	var d: ShipDialog = load(SCENE).instantiate()
	d.ship_id = id
	var f = Ships.fleet_of(id)
	var busy: bool = f != null and f.get("mission") != null
	UI.modal("Ship", d, [["Scrap (+%s)" % U.cost_plain(Ships.scrap_refund([sh])), func():
		UI.confirm("Break up \"%s\" for parts? Its weapons are lost with it." % sh.name, func():
			Ships.scrap(id)
			Game.changed.emit())
		return true, "Away on a mission" if busy else ""], ["Close", func(): pass]])

func _ready() -> void:
	var sh: Dictionary = Ships.get_ship(ship_id)
	var f = Ships.fleet_of(ship_id)
	var busy: bool = f != null and f.get("mission") != null
	%Sprite.texture = Art.ship(sh.type, "player", sh.get("variant", 0))
	ShipStats.fill(%Stats, sh)
	%Where.text = ("In " + f.name) if f else "In the hangar"
	for slot in Ships.slot_count(sh):
		var w = sh.weapons[slot] if slot < sh.weapons.size() else null
		var row := Kit.hbox()
		row.add_child(Kit.lbl("Slot %d" % (slot + 1), Kit.C_DIM))
		if w:
			var t := Kit.rich(Txt.weapon(w))
			t.tooltip_text = Txt.weapon_tip(w)
			row.add_child(t)
			row.add_child(Kit.btn("Unfit", func():
				Ships.unfit(ship_id, slot)
				_changed(), "Away on a mission" if busy else ""))
		else:
			row.add_child(Kit.lbl("empty", Kit.C_BAD))
			row.add_child(Kit.spacer())
		var fitting: Array = State.G.armory.filter(func(x): return x.size == sh.size and Ships.fit_blocker(sh, slot, x) == "")
		if fitting.size() and not busy:
			fitting.sort_custom(func(a, b): return Ships.weapon_value(a) > Ships.weapon_value(b))
			var ob := OptionButton.new()
			ob.add_item("Fit from armory…")
			for x in fitting: ob.add_item("%s %s%s" % [DB.D.shipRarities[x.rarity].name, x.name, (" %d dmg" % x.dmg) if x.kind != "special" else " ✦"])
			ob.item_selected.connect(func(i): if i > 0 and Ships.fit(ship_id, slot, fitting[i - 1].id): _changed())
			row.add_child(ob)
		%Slots.add_child(row)

func _changed() -> void:
	Game.changed.emit()
	open(ship_id)
