# UI smoke test: loads every scene, then opens the game window, plays a crude game and shows every screen, tab and
# dialog on the way.   godot --headless --path godot res://tests/ui_test.tscn -- 40
extends Node

func _scenes(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn"): out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir): _scenes(dir + "/" + d, out)

func _ready() -> void:
	var n := 40
	var args := OS.get_cmdline_user_args()
	if args.size(): n = int(args[0])
	State.slot = "test"
	UI.cfg.set_value("tutorial", "done", true)
	var ui = load("res://scenes/main.tscn").instantiate()
	add_child(ui)
	await get_tree().process_frame
	UI.close_modal()
	Game.new_game()
	State.set_difficulty("commander")
	State.G.commander = {"name": "Test", "face": Officers.face()}
	# every scene loads and instantiates
	var all := []
	_scenes("res://scenes", all)
	for p in all:
		var s = load(p)
		if not s: push_error("can't load " + p)
		else: s.instantiate().free()
	print("scenes ok: ", all.size())
	for k in DB.D.tutorial.size(): UI.tutorial.show_step(k)
	UI.tutorial.finish()
	UI.close_modal()
	DifficultyDialog.open()
	UI.close_modal()
	CommanderDialog.open()
	UI.close_modal()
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
			if sh and i % 7 == 0: NewShipDialog.open(sh)
		for s in G.systems:
			if s.explored and s.get("guard") and s.guard.owner == "pirate":
				for f in Ships.idle_fleets():
					if Missions.blocker(f.id, "attack", s.id) == "": Missions.launch(f.id, "attack", s.id)
		for scr in ["overview", "map", "colonies", "buildings", "research", "fleets", "battle", "trade", "stats", "achievements", "log", "settings"]:
			UI.go(scr)
			await get_tree().process_frame
		for t in ["yard", "fleets", "armory", "officers", "scrap", "grave"]:
			UI.sel.hangarTab = t
			UI.go("fleets")
			await get_tree().process_frame
		for s in G.systems.slice(0, 12):
			UI.go("map", s.id)
			await get_tree().process_frame
			UI.go("colonies", s.id)
			if s.planets.size(): UI.select_planet(s.planets[-1].idx)
			await get_tree().process_frame
		var map: Control = ui.find_child("Workspace", true, false).galaxy()
		var pick: int = G.systems[i % G.systems.size()].id
		map.picked.emit(pick)  # a click on the always-visible star map opens that system
		await get_tree().process_frame
		assert(UI.screen == "map" and UI.system_id() == pick and map.selected == pick)
		if Colonies.player_planets().size():
			var sp = Colonies.player_planets()[0]
			UI.sel.colony = Colonies.ref(sp.s, sp.p)
			UI.go("buildings")
			await get_tree().process_frame
			UI.sel.colony = ""
			PlacementsDialog.open("mine")
			UI.close_modal()
		if G.ships.size():
			ShipDialog.open(G.ships.keys()[0])
			await get_tree().process_frame
			UI.close_modal()
		var guard := 0
		while G.get("battle") and guard < 30:
			guard += 1
			UI.go("battle")
			await get_tree().process_frame
			if G.battle.phase == "setup":
				var fl := Ships.idle_fleets()
				Battle.defend_with(fl[0].id if fl.size() else null)
			elif G.battle.phase == "fight":
				if Battle.waiting(): Battle.act(0)
				else: Battle.step()
				if guard > 10: Battle.resolve()
			elif G.battle.phase == "over":
				Battle.close()
			Game.changed.emit()
		UI.close_modal()
		Game.end_cycle()
		await get_tree().process_frame
		UI.close_modal()
		if G.over: break
	print("UI test done: cycle %d, %d ships, %d colonies, over=%s" % [G.cycle, G.ships.size(), Colonies.player_planets().size(), G.over])
	# the clock: sub-cycles, timed construction, pausing
	UI.close_modal()
	Game.new_game()
	State.set_difficulty("commander")
	G = State.G
	assert(Clock.paused)
	for k in G.res: G.res[k] = 1e6
	var b = null
	for k in ["fusion", "mine", "harvester", "lab", "dome"]:
		b = Colonies.best(k)
		if b and b.why == "":
			b.key = k
			break
	assert(b and b.why == "")
	Game.sub_tick()  # now on sub-cycle 2 (index 1)
	var c0: int = G.cycle
	assert(Game.sub() == 1)
	Colonies.build(b.ref, b.layer, b.key)
	var site: Dictionary = Colonies.get_ref(b.ref).p.colony.build[-1]
	assert(Colonies.ready_at(site) == [c0 + 3, 2])
	var metal: float = G.res.metal
	Game.sub_tick()
	assert(G.res.metal == metal and G.cycle == c0)  # resources move only when a Cycle ends
	while Game.tick_index() < site.due - 1: assert(Game.sub_tick())
	assert(Colonies.get_ref(b.ref).p.colony.build.has(site))
	Game.sub_tick()
	assert(G.cycle == c0 + 3 and Game.sub() == 1 and not Colonies.get_ref(b.ref).p.colony.build.has(site))
	# real time: 4 s per sub-cycle while running; focus loss pauses
	Clock.resume()
	var before := Game.tick_index()
	for i in 17: Clock._process(0.25)
	assert(Game.tick_index() == before + 1)
	Clock._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(Clock.paused)
	for i in 40: Clock._process(0.25)
	assert(Game.tick_index() == before + 1)
	print("clock ok")
	# a flat galaxy from an older save (no galaxy.depth, no z) loads, shows the 2D map and keeps growing flat
	UI.close_modal()
	Game.new_game()
	assert(Galaxy.is_3d() and State.G.systems.all(func(s): return s.has("z")))
	UI.go("map")
	await get_tree().process_frame
	await get_tree().process_frame
	assert(ui.find_child("Map3D", true, false).visible and not ui.find_child("Map", true, false).visible)
	var hl: Button = ui.find_child("Map3D", true, false).get_node("%HeightLines")
	for on in [true, false]:
		hl.button_pressed = on
		await get_tree().process_frame
		assert(UI.cfg.get_value("map", "height_lines") == on)
	State.G.galaxy.erase("depth")
	for s in State.G.systems: s.erase("z")
	State.save()
	assert(State.load_game())
	UI.close_modal()
	Game.changed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	assert(not Galaxy.is_3d() and ui.find_child("Map", true, false).visible and not ui.find_child("Map3D", true, false).visible)
	G = State.G
	for i in 8:
		for s in G.systems:
			if not s.explored and Missions.survey_blocker(s.id) == "": Missions.survey(s.id)
		Game.end_cycle()
		UI.close_modal()
		if G.get("battle"): Battle.resolve()
		await get_tree().process_frame
	assert(not G.systems.any(func(s): return s.has("z")))
	print("flat galaxy ok: %d systems, %d charted" % [G.systems.size(), G.systems.filter(func(s): return s.explored).size()])
	get_tree().quit()
