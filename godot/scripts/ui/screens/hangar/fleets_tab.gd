# Voyager — the Fleets tab: every fleet, a new fleet, and the ships waiting in the hangar.
extends VBoxContainer

const FLEET := preload("res://scenes/components/fleet_card.tscn")
const SHIP_ROW := preload("res://scenes/components/ship_row.tscn")
var D: Dictionary:
	get: return DB.D

func _ready() -> void:
	%NewFleet.pressed.connect(func():
		var f := Ships.new_fleet()
		f.keep = true
		Game.changed.emit())

func refresh() -> void:
	%Info.text = "Fleets %d / %d (one per Orbital Shipyard) · each holds up to %d ships in %d slots (S 1, M 2, L 3)" % [Ships.fleet_count(), Ships.fleet_cap(), int(D.fleetMax), int(D.fleetSlots)]
	Kit.set_why(%NewFleet, "" if Ships.can_new_fleet() else "Fleet limit: build more Orbital Shipyards")
	Kit.clear(%Fleets)
	for f in State.G.fleets:
		var c := FLEET.instantiate()
		%Fleets.add_child(c)
		c.show_fleet(f)
	var hs := Ships.hangar()
	hs.sort_custom(func(a, b): return Ships.power(a) > Ships.power(b))
	%HangarHead.text = "Hangar · %d / %d" % [hs.size(), Ships.hangar_cap()]
	%HangarEmpty.visible = hs.is_empty()
	Kit.clear(%HangarShips)
	for sh in hs:
		var r := SHIP_ROW.instantiate()
		%HangarShips.add_child(r)
		r.show_ship(sh, null)
