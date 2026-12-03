# Screenshots of the screens (needs a display; run under xvfb-run): godot --path godot res://tests/shots.tscn -- <out dir>
extends Node

func shot(ui, name: String, dir: String) -> void:
	for i in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])

func _ready() -> void:
	var dir: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() else "user://"
	State.slot = "test"
	UI.cfg.set_value("tutorial", "done", true)
	var ui = load("res://scenes/main.tscn").instantiate()
	add_child(ui)
	await get_tree().process_frame
	UI.close_modal()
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
	for s in G.systems:
		if s.explored and s.get("guard"):
			UI.select_system(s.id)
			break
	UI.go("map")
	await shot(ui, "overview_pre", dir)
	await shot(ui, "map", dir)
	UI.go("colonies", G.homeId)
	UI.select_planet(0)
	await shot(ui, "colonies", dir)
	for s in G.systems:
		if s.explored and s.id != G.homeId and D_kind(s) != "":
			UI.go("colonies", s.id)
			await shot(ui, "colonies_" + D_kind(s), dir)
	# a raid on the capital
	var ships := []
	for t in ["fighter", "gunboat", "carrier"]:
		if DB.D.shipTypes.has(t): ships.append(Ships.make(t, {"owner": "chorus"}))
	Battle.queue({"kind": "defend", "sys": G.homeId, "threat": {"owner": "chorus", "name": "Chorus Raid", "ships": ships}})
	UI.go("battle")
	await shot(ui, "battle_setup", dir)
	Battle.defend_with(G.fleets[0].id)
	Game.changed.emit()
	var guard := 0
	while not Battle.waiting() and G.battle.phase == "fight" and guard < 50:
		guard += 1
		Battle.step()
	Game.changed.emit()
	await shot(ui, "battle", dir)
	UI.sel.hangarTab = "yard"
	UI.go("fleets")
	await shot(ui, "yard", dir)
	UI.go("stats")
	await shot(ui, "stats", dir)
	UI.go("overview")
	await shot(ui, "overview", dir)
	var sp = Colonies.player_planets()[0]
	UI.sel.colony = Colonies.ref(sp.s, sp.p)
	UI.go("buildings")
	await shot(ui, "colony", dir)
	ShipDialog.open(G.ships.keys()[0])
	await shot(ui, "ship_dialog", dir)
	UI.close_modal()
	UI.tutorial.show_step(1)
	await shot(ui, "tutorial", dir)
	get_tree().quit()

func D_kind(s: Dictionary) -> String:
	var st: Dictionary = DB.D.starClasses[s.star]
	return st.get("kind", "") if st.get("kind") else ("giant" if st.size >= 4 else "")
