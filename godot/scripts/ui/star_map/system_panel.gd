# Voyager — the selected system: star, owner, route, raids, survey, guards and defenses, attacking, trade, projects, planets.
extends VBoxContainer

const PLANET := preload("res://scenes/components/planet_card.tscn")
var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G
var sys_id := -1

func _ready() -> void:
	%SurveyButton.pressed.connect(func(): if Missions.survey(sys_id): Game.changed.emit())
	%TradePost.pressed.connect(UI.go.bind("trade"))

func show_system(s: Dictionary) -> void:
	sys_id = s.id
	var known: bool = s.explored
	%Star.visible = known
	if known: %Star.texture = Art.star(s.star, s.name)
	%Name.text = s.name if known else "Uncharted system"
	%StarClass.visible = known
	%Owner.visible = known
	if known:
		%StarClass.text = D.starClasses[s.star].name
		%StarClass.add_theme_color_override("font_color", Color(D.starClasses[s.star].color))
		%Owner.text = "[color=%s]%s[/color]" % [D.factions[s.owner].color, D.factions[s.owner].name] if s.owner else "[color=#8a7f6a]Unclaimed[/color]"
	var dist := Missions.distance(s.id)
	%Distance.text = ("%s from your space" % Txt.plural(dist, "jump")) if dist >= 0 else "No known route"
	%Capital.visible = s.id == G.homeId
	Kit.clear(%Threats)
	for th in G.threats:
		if th.target == s.id: %Threats.add_child(Kit.lbl("☠ %s arrives in %s!" % [th.name, Txt.plural(th.eta, "Cycle")], Kit.C_BAD))
	%Survey.visible = not known
	for n in [%Guard, %Defenses, %Attack, %TradePost, %Projects, %PlanetsBox]: n.visible = false
	if not known:
		%SurveyCost.text = "Survey probe: " + U.cost_text(State.cost(D.survey.cost))
		Kit.set_why(%SurveyButton, Missions.survey_blocker(s.id))
		%SurveyDesc.text = D.survey.desc
		return
	_guard(s)
	_attack(s)
	var post = Trade.at(s.id)
	%TradePost.visible = post != null
	if post: %TradePost.text = "⚖ " + Trade.title(post)
	_projects(s)
	%PlanetsBox.visible = true
	%NoPlanets.visible = s.planets.is_empty()
	Kit.clear(%Planets)
	for p in s.planets:
		var c := PLANET.instantiate()
		%Planets.add_child(c)
		c.show_planet(s, p)

func _guard(s: Dictionary) -> void:
	var g = Missions.guard(s)
	%Guard.visible = g != null
	if g:
		%GuardName.text = "☠ " + g.name
		%GuardInfo.text = "%s · power %d" % [Txt.plural(g.ships.size(), "ship"), int(Ships.group_power(g.ships))]
		Kit.clear(%GuardShips)
		for sh in g.ships:
			var t := Kit.tex(Art.ship(sh.type, sh.get("owner", "pirate"), sh.get("variant", 0)), 1)
			t.tooltip_text = Txt.ship_tip(sh)
			%GuardShips.add_child(t)
	var def = Ships.defense_stats(s)
	%Defenses.visible = s.owner != null and def != null
	if %Defenses.visible:
		%Defenses.text = "⛨ Planetary defenses: shield %d · hull %d" % [int(def.shield), int(def.hull)]
		%Defenses.add_theme_color_override("font_color", Color("#7aa6e0"))

func _attack(s: Dictionary) -> void:
	%Attack.visible = Missions.hostile(s)
	if not %Attack.visible: return
	Kit.clear(%AttackFleets)
	var any := false
	for f in G.fleets:
		if not f.ships.size(): continue
		any = true
		var row := Kit.hbox()
		row.add_child(Kit.lbl("%s · power %d" % [f.name, int(Ships.group_power(Ships.fleet_ships(f)))]))
		row.add_child(Kit.spacer())
		row.add_child(Kit.btn("⚔ Attack", func(): if Missions.launch(f.id, "attack", s.id): Game.changed.emit(), Missions.blocker(f.id, "attack", s.id)))
		%AttackFleets.add_child(row)
	%NoFleets.visible = not any

func _projects(s: Dictionary) -> void:
	Kit.clear(%Projects)
	if s.owner != "player": return
	for k in D.systemProjects:
		var pj: Dictionary = D.systemProjects[k]
		if s.get("projects", {}).get(k): %Projects.add_child(Kit.lbl("✺ %s: +%s Power" % [pj.name, U.fmt1(Colonies.project_power(s, k))], Kit.C_WARN))
		for c in s.get("projectBuild", []):
			if c.key == k: %Projects.add_child(Kit.lbl("✺ %s under construction · %s" % [pj.name, Txt.plural(c.eta, "Cycle")], Kit.C_DIM))
	%Projects.visible = %Projects.get_child_count() > 0
