# Headless smoke test: plays a new game for N Cycles, resolving every battle instantly. Run:
#   godot --headless --path godot res://tests/sim.tscn -- 150
extends Node

func _ready() -> void:
	var n := 150
	var args := OS.get_cmdline_user_args()
	if args.size(): n = int(args[0])
	State.slot = "test"
	State.new_game()
	var G: Dictionary = State.G
	State.set_difficulty("commander")
	print("systems ", G.systems.size(), " ships ", G.ships.size(), " home ", G.homeId)
	for i in n:
		# a crude player: survey, colonize, build, research, defend
		for s in G.systems:
			if not s.explored and Missions.survey_blocker(s.id) == "": Missions.survey(s.id)
			if s.explored and not s.owner:
				for p in s.planets:
					if Missions.colonize_blocker(s.id, p.idx) == "": Missions.colonize(s.id, p.idx)
		for k in ["mine", "harvester", "drill", "fusion", "dome", "refinery", "lab", "chemplant", "shipyard", "bastion"]:
			var b = Colonies.best(k)
			if b and b.why == "": Colonies.build(b.ref, b.layer, k)
		if G.res.metal > 400: Ships.build(["S", "M", "L"][randi() % 3])
		for s in G.systems:
			if s.explored and s.get("guard") and s.guard.owner == "pirate":
				for f in Ships.idle_fleets():
					if Missions.blocker(f.id, "attack", s.id) == "" and Ships.group_power(Ships.fleet_ships(f)) > Ships.group_power(s.guard.ships) * 1.3:
						Missions.launch(f.id, "attack", s.id)
						break
		var guard := 0
		while G.get("battle") and guard < 20:
			guard += 1
			if G.battle.phase == "setup":
				var fl := Ships.idle_fleets()
				Battle.defend_with(fl[0].id if fl.size() else null)
			if G.battle and G.battle.phase == "fight": Battle.resolve()
			if G.battle and G.battle.phase == "over": Battle.close()
		Game.end_cycle()
		if G.over: break
	var net := Economy.net()
	print("cycle %d over=%s colonies=%d ships=%d explored=%d won=%d lost=%d threat=%.0f metal=%.0f net=%.1f techs=%s" % [G.cycle, G.over, Colonies.player_planets().size(), G.ships.size(), G.stats.explored, G.stats.battlesWon, G.stats.battlesLost, G.get("threatLevel", 0), G.res.metal, net.metal, G.techs])
	State.save()
	print("save ok: ", State.load_game())
	get_tree().quit()
