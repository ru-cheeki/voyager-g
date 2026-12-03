# Voyager — an officer in the Hangar: portrait, details, and the fleet they command.
extends PanelContainer

func show_officer(key: String) -> void:
	var o: Dictionary = State.officers_def()[key]
	%Portrait.texture = Art.portrait(o.face)
	var fl = Ships.officer_fleet(key)
	%Info.show_officer(o, true, ("Commands " + fl.name) if fl else "Unassigned")
