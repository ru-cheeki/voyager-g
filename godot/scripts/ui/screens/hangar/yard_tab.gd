# Voyager — the Shipyard tab: the three hull sizes (build and forge), rarity odds and pity, and blueprints.
extends VBoxContainer

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func _ready() -> void:
	%BlueprintsDesc.text = "Recovered when you scrap ships (%d %%) and from enemy wrecks (%d %%). %d blueprints of a rarity build a ship of it." % [int(D.blueprints.ownChance * 100), int(D.blueprints.enemyChance * 100), int(D.blueprints.build)]

func refresh() -> void:
	for z in ["S", "M", "L"]: $Hulls.get_node(z).show_hull(z)
	var odds := Ships.rarity_odds(Ships.build_bias())
	var parts := []
	for r in odds:
		if odds[r] > 0.0005: parts.append("[color=%s]%s %.1f%%[/color]" % [Txt.rarity_col(r), D.shipRarities[r].name, odds[r] * 100])
	%Odds.text = "Odds: " + " · ".join(parts)
	var n: int = G.pity.get("normals", 0)
	%Pity.visible = n > 0
	%Pity.text = "Pity: %s in a row — the next one is guaranteed Strong after %d." % [Txt.plural(n, "Normal hull"), int(D.pity.hard)]
	%NoYard.visible = Colonies.yards().is_empty()
	Kit.clear(%Blueprints)
	var bp := Ships.bp()
	for r in D.shipRarities:
		var row := Kit.hbox()
		var nm := Kit.lbl("%s: %d" % [D.shipRarities[r].name, bp[r]], Color(Txt.rarity_col(r)))
		nm.custom_minimum_size.x = 160
		row.add_child(nm)
		for size in ["S", "M", "L"]:
			row.add_child(Kit.btn("Build " + size, func():
				var sh = Ships.build_blueprint(r, size)
				if sh: NewShipDialog.open(sh)
				Game.changed.emit(), Ships.bp_build_blocker(r, size)))
		for to in D.shipRarities:
			var k := Ships.bp_rate(r, to)
			if k and Ships.rarity_idx(to) == Ships.rarity_idx(r) + 1:
				row.add_child(Kit.btn("%d → 1 %s" % [k, D.shipRarities[to].name], func(): if Ships.trade_blueprints(r, to): Game.changed.emit(), "" if bp[r] >= k else "Not enough blueprints"))
		%Blueprints.add_child(row)
