# Voyager — a fleet: name, slots and power, its mission, its officer, and its ships in lane order.
extends PanelContainer

const SHIP_ROW := preload("res://scenes/components/ship_row.tscn")

func show_fleet(f: Dictionary) -> void:
	var D: Dictionary = DB.D
	var busy: bool = f.get("mission") != null
	theme_type_variation = &"ActiveCard" if busy else &""
	%NameEdit.text = f.name
	%NameEdit.text_submitted.connect(func(t):
		Ships.rename(f.id, t)
		Game.changed.emit())
	%NameEdit.focus_exited.connect(func(): if %NameEdit.text != f.name: Ships.rename(f.id, %NameEdit.text))
	var ships := Ships.fleet_ships(f)
	%Info.text = "%s · %d / %d slots · power %d" % [Txt.plural(ships.size(), "ship"), Ships.slots_used(f.ships), int(D.fleetSlots), int(Ships.group_power(ships))]
	%Mission.visible = busy
	%Recall.visible = busy and f.mission.phase == "out"
	%Disband.visible = not busy
	if busy: %Mission.text = Missions.label(f.mission)
	%Recall.pressed.connect(func(): if Missions.recall(f.id): Game.changed.emit())
	Kit.set_why(%Disband, "" if Ships.hangar_free() >= f.ships.size() else "Hangar too full")
	%Disband.pressed.connect(func():
		f.keep = false
		for id in f.ships.duplicate(): Ships.assign(id, null)
		Ships.cleanup()
		Game.changed.emit())
	# officer
	var o = State.officers_def().get(f.officer) if f.get("officer") else null
	%Portrait.visible = o != null
	%Relieve.visible = o != null
	%Assign.visible = false
	if o:
		%Portrait.texture = Art.portrait(o.face)
		%OfficerName.text = "%s %s commands" % [o.rank, o.name]
		%OfficerName.add_theme_color_override("font_color", Kit.C_WARN)
		Kit.set_why(%Relieve, "Busy" if busy else "")
		%Relieve.pressed.connect(func(): if Ships.unassign_officer(f.id): Game.changed.emit())
	else:
		%OfficerName.text = "No officer"
		%OfficerName.add_theme_color_override("font_color", Kit.C_DIM)
		var free := Ships.officers().filter(func(k): return Ships.officer_fleet(k) == null)
		if free.size() and not busy:
			%Assign.visible = true
			%Assign.clear()
			%Assign.add_item("Assign officer…")
			for k in free: %Assign.add_item(State.officers_def()[k].name)
			%Assign.item_selected.connect(func(i): if i > 0 and Ships.assign_officer(free[i - 1], f.id): Game.changed.emit())
	%Empty.visible = ships.is_empty()
	for i in ships.size():
		var r := SHIP_ROW.instantiate()
		%Ships.add_child(r)
		r.show_ship(ships[i], f, i)
