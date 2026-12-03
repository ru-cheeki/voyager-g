# Voyager — a new ship rolls off the line.
class_name NewShipDialog
extends HBoxContainer

const SCENE := "res://scenes/dialogs/new_ship.tscn"
var ship: Dictionary

static func open(sh: Dictionary) -> void:
	var d: NewShipDialog = load(SCENE).instantiate()
	d.ship = sh
	UI.modal("%s %s" % [DB.D.shipRarities[sh.rarity].name, DB.D.shipTypes[sh.type].name], d, [["Details", func(): ShipDialog.open(sh.id)], ["Close", func(): pass]])

func _ready() -> void:
	%Sprite.texture = Art.ship(ship.type, "player", ship.get("variant", 0))
	ShipStats.fill(%Stats, ship)
