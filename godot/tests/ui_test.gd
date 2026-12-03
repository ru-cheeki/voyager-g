# UI smoke test: opens the game window, plays a crude game and builds every screen, tab and dialog on the way.
#   godot --headless --path godot res://tests/ui_test.tscn -- 40
extends Node

func _ready() -> void:
	var n := 40
	var args := OS.get_cmdline_user_args()
	if args.size(): n = int(args[0])
	State.slot = "test"
	var ui = load("res://scenes/main.tscn").instantiate()
	ui.cfg.set_value("tutorial", "done", true)
	add_child(ui)
	await get_tree().process_frame
	ui.close_modal()
	Game.new_game()
	State.set_difficulty("commander")
	State.G.commander = {"name": "Test", "face": Officers.face()}
	for k in ui.D.tutorial.size(): ui.tutorial(k)
	ui._end_tutorial()
	ui.close_modal()
	var G: Dictionary = State.G
	for i in n:
		for s in G.systems:
			if not s.explored and Missions.survey_blocker(s.id) == "": Missions.survey(s.id)
			if s.explored and not s.owner:
				for p in s.planets:
					if Missions.colonize_blocker(s.id, p.idx) == "": Missions.colonize(s.id, p.idx)
		for k in ["mine", "harvester", "drill", "fusion", "dome", "refinery", "lab", "chemplant", "shipyard", "bastion"]:
			var b = Colonies.best(k)
			if b and b.why == "": Colonies.build(b.ref, b.layer, k)
		if G.res.metal > 300:
			var sh = Ships.build(["S", "M", "L"][randi() % 3])
			if sh and i % 7 == 0: ui.screens.hangar.splash(sh)
		for s in G.systems:
			if s.explored and s.get("guard") and s.guard.owner == "pirate":
				for f in Ships.idle_fleets():
					if Missions.blocker(f.id, "attack", s.id) == "": Missions.launch(f.id, "attack", s.id)
		for scr in ["overview", "map", "colonies", "buildings", "research", "fleets", "battle", "trade", "stats", "achievements", "log", "settings"]:
			ui.go(scr)
			await get_tree().process_frame
		for t in ["yard", "fleets", "armory", "officers", "scrap", "grave"]:
			ui.sel.hangarTab = t
			ui.go("fleets")
			await get_tree().process_frame
		for s in G.systems.slice(0, 12):
			ui.sel.map = s.id
			ui.go("map")
			await get_tree().process_frame
		if Colonies.player_planets().size():
			var sp = Colonies.player_planets()[0]
			ui.sel.colony = Colonies.ref(sp.s, sp.p)
			ui.go("buildings")
			await get_tree().process_frame
			ui.sel.colony = ""
			ui.screens.placements_modal("mine")
			ui.close_modal()
		if G.ships.size():
			ui.screens.hangar.details(G.ships.keys()[0])
			await get_tree().process_frame
			ui.close_modal()
		var guard := 0
		while G.get("battle") and guard < 30:
			guard += 1
			ui.go("battle")
			await get_tree().process_frame
			if G.battle.phase == "setup":
				var fl := Ships.idle_fleets()
				Battle.defend_with(fl[0].id if fl.size() else null)
			elif G.battle.phase == "fight":
				if Battle.waiting():
					Battle.act(0)
				else:
					Battle.step()
				if guard > 10: Battle.resolve()
			elif G.battle.phase == "over":
				Battle.close()
			Game.changed.emit()
		ui.close_modal()
		Game.end_cycle()
		ui.close_modal()
		if G.over: break
	print("UI test done: cycle %d, %d ships, %d colonies, over=%s" % [G.cycle, G.ships.size(), Colonies.player_planets().size(), G.over])
	get_tree().quit()
