# Screenshots of the screens (needs a display; run under xvfb-run): godot --path godot res://tests/shots.tscn -- <out dir>
extends Node

func shot(ui, name: String, dir: String) -> void:
	for i in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

func _ready() -> void:
	var dir: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() else "user://"
	State.slot = "test"
	var ui = load("res://scenes/main.tscn").instantiate()
	ui.cfg.set_value("tutorial", "done", true)
	add_child(ui)
	await get_tree().process_frame
	ui.close_modal()
	Game.new_game()
	State.set_difficulty("learning")
	State.G.commander = {"name": "Test", "face": Officers.face()}
	var G: Dictionary = State.G
	G.res.metal = 5000.0
	G.res.electronics = 1000.0
	G.res.chemicals = 1000.0
	G.res.rare = 1000.0
	for i in 12:
		for s in G.systems:
			if not s.explored and Missions.survey_blocker(s.id) == "": Missions.survey(s.id)
		Game.end_cycle()
	ui.go("map")
	for s in G.systems:
		if s.explored and s.get("guard"):
			ui.sel.map = s.id
			break
	ui.go("map")
	await shot(ui, "map", dir)
	# a raid on the capital
	var ships := []
	for t in ["fighter", "gunboat", "carrier"]:
		if ui.D.shipTypes.has(t): ships.append(Ships.make(t, {"owner": "chorus"}))
	Battle.queue({"kind": "defend", "sys": G.homeId, "threat": {"owner": "chorus", "name": "Chorus Raid", "ships": ships}})
	ui.go("battle")
	await shot(ui, "battle_setup", dir)
	Battle.defend_with(G.fleets[0].id)
	Game.changed.emit()
	var guard := 0
	while not Battle.waiting() and G.battle.phase == "fight" and guard < 50:
		guard += 1
		Battle.step()
	Game.changed.emit()
	await shot(ui, "battle", dir)
	ui.sel.hangarTab = "yard"
	ui.go("fleets")
	await shot(ui, "yard", dir)
	ui.go("stats")
	await shot(ui, "stats", dir)
	get_tree().quit()
