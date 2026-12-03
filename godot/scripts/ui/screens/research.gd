# Voyager — the Research screen: the current project and every technology by group.
extends ScrollContainer

const CARD := preload("res://scenes/components/tech_card.tscn")
var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func refresh() -> void:
	var r: String = G.researching if G.researching else ""
	%Current.visible = r != "" and D.techs.has(r)
	if %Current.visible:
		var c := Research.cost(r)
		%CurName.text = "Researching: %s %s" % [D.techs[r].name, U.roman(Research.level(r))]
		%CurBar.max_value = c
		%CurBar.value = G.researchProgress
		var inc: float = Economy.income().get("research", 0.0)
		%CurNums.text = "%s / %s%s" % [U.fmt(G.researchProgress), U.fmt(c), ("  · ~%d Cycles" % ceili((c - G.researchProgress) / inc)) if inc > 0 else ""]
	Kit.clear(%Groups)
	var groups := {}
	for id in D.techs:
		var g: String = D.techs[id].get("group", "other")
		if not groups.has(g): groups[g] = []
		groups[g].append(id)
	for g in groups:
		%Groups.add_child(Kit.sub(g.capitalize()))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		%Groups.add_child(grid)
		for id in groups[g]:
			var card := CARD.instantiate()
			grid.add_child(card)
			card.show_tech(id)
	%NoResearch.visible = Economy.net().research < 0.01
