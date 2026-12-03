# Voyager — every colony layer where a building type could go, best first.
class_name PlacementsDialog
extends VBoxContainer

const SCENE := "res://scenes/dialogs/placements.tscn"
var key := ""

static func open(k: String) -> void:
	var d: PlacementsDialog = load(SCENE).instantiate()
	d.key = k
	UI.modal(DB.D.buildings[k].name, d)

func _ready() -> void:
	for x in Colonies.placements(key):
		var row := Kit.hbox()
		row.add_child(Kit.lbl("%s (%s)%s" % [Colonies.planet_name(x.s, x.p), DB.D.layers[x.layer], (" lvl %d" % x.lvl) if x.lvl else ""]))
		row.add_child(Kit.spacer())
		row.add_child(Kit.rich_line(U.cost_text(x.cost)))
		row.add_child(Kit.btn("Build", func():
			if Colonies.build(x.ref, x.layer, key):
				Game.changed.emit()
				open(key), x.why))
		%Rows.add_child(row)
