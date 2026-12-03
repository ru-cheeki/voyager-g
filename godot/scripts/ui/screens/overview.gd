# Voyager — the Overview: your commander, the empire at a glance, research, threats, missions, reports and news.
extends ScrollContainer

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func _ready() -> void:
	%OpenResearch.pressed.connect(UI.go.bind("research"))

func refresh() -> void:
	var cmd = G.commander
	%Portrait.visible = cmd != null
	%Commander.visible = cmd != null
	%Fallback.visible = cmd == null
	if cmd:
		%Portrait.texture = Art.portrait(cmd.face)
		%CmdName.text = cmd.name
		%CmdInfo.text = "%s · Cycle %d" % [State.diff().name, G.cycle]
	# empire
	Kit.clear(%EmpireLines)
	var top := Ships.best_fleet(Ships.all())
	for t in ["⌂ %s in %s" % [Txt.plural(Colonies.player_planets().size(), "colony", "colonies"), Txt.plural(Colonies.player_systems().size(), "system")],
			"✦ %d systems charted" % G.stats.explored,
			"➤ %s · %s · best fleet power %d" % [Txt.plural(G.ships.size(), "ship"), Txt.plural(Ships.fleet_count(), "fleet"), int(Ships.group_power(top))],
			"⚔ %d battles won · %d lost" % [G.stats.battlesWon, G.stats.battlesLost]]:
		%EmpireLines.add_child(Kit.lbl(t))
	if G.get("threatLevel") != null: %EmpireLines.add_child(Kit.lbl("☠ Raids are built to strength %d" % int(G.threatLevel), Color("#b07ae0")))
	for id in G.ai:
		var held: int = G.systems.filter(func(s): return s.owner == id).size()
		%EmpireLines.add_child(Kit.rich("[color=%s]%s[/color]: %s" % [D.factions[id].color, D.factions[id].name, Txt.plural(held, "system") if G.ai[id].alive else "destroyed"]))
	# research
	var r: String = G.researching if G.researching else ""
	var on: bool = r != "" and D.techs.has(r)
	for n in [%ResName, %ResBar, %ResNums]: n.visible = on
	%ResNone.visible = not on
	if on:
		%ResName.text = "%s (level %d)" % [D.techs[r].name, Research.level(r) + 1]
		%ResBar.max_value = Research.cost(r)
		%ResBar.value = G.researchProgress
		%ResNums.text = "%s / %s ⚗" % [U.fmt(G.researchProgress), U.fmt(Research.cost(r))]
	# threats
	Kit.clear(%ThreatLines)
	if G.threats.is_empty(): %ThreatLines.add_child(Kit.lbl("No raids detected.", Kit.C_DIM))
	for th in G.threats:
		%ThreatLines.add_child(Kit.lbl("☠ %s (%s) → %s in %s" % [th.name, Txt.plural(th.ships.size(), "ship"), G.systems[th.target].name, Txt.plural(th.eta, "Cycle")], Kit.C_BAD))
	var rule := AI.raid_rule()
	%RaidRule.visible = rule != ""
	%RaidRule.text = rule
	Kit.clear(%MissionLines)
	Txt.mission_rows(%MissionLines)
	# reports and news
	%Reports.visible = G.reports.size() > 0
	Kit.clear(%ReportLines)
	for rep in G.reports.slice(0, 5):
		%ReportLines.add_child(Kit.lbl("C%d · %s vs %s — %s (lost %d, destroyed %d)" % [rep.c, rep.sys, rep.enemy, rep.outcome, rep.myLost.size(), rep.theirLost.size()], Kit.C_GOOD if rep.won else Kit.C_BAD))
	Kit.clear(%LogLines)
	Txt.log_rows(%LogLines, 12)
