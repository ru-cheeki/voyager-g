# Voyager — the Scrap tab: the scrap filter (G.scrapFilter), Auto, and scrapping every matching ship.
extends VBoxContainer

const SHIP_ROW := preload("res://scenes/components/ship_row.tscn")
var rarities: Array = []
var _filling := false

func _ready() -> void:
	%Desc.text = "Break up ships you don't need for %d %% of their hull price (weapons are lost with them). Scrapping can recover blueprints." % int(DB.D.scrapRefund * 100)
	rarities = DB.D.shipRarities.keys().filter(func(r): return r != "omega")
	for r in rarities: %Rarity.add_item(DB.D.shipRarities[r].name)
	%Rarity.item_selected.connect(func(i): _change("rarity", rarities[i]))
	for z in ["S", "M", "L"]:
		get_node("%Size" + z).toggled.connect(func(on):
			var sizes: Array = Ships.scrap_filter().sizes
			if on and not sizes.has(z): sizes.append(z)
			elif not on: sizes.erase(z)
			_change("", null))
	%Fleets.toggled.connect(func(on): _change("fleets", on))
	%Auto.toggled.connect(func(on): _change("auto", on))
	%QualitySpin.value_changed.connect(func(x): _change("quality", int(x)))
	%ScrapAll.pressed.connect(func():
		var list := Ships.scrap_list()
		UI.confirm("Break up %d ships for parts?" % list.size(), func():
			Ships.scrap_many(list.map(func(s): return s.id))
			Game.changed.emit()))

func _change(key: String, v) -> void:
	if _filling: return
	if key != "": Ships.scrap_filter()[key] = v
	UI.refresh()

func refresh() -> void:
	var f := Ships.scrap_filter()
	_filling = true
	%Rarity.selected = max(0, rarities.find(f.rarity))
	for z in ["S", "M", "L"]: get_node("%Size" + z).button_pressed = f.sizes.has(z)
	%Fleets.button_pressed = f.fleets
	%Auto.button_pressed = f.auto
	%QualitySpin.value = f.quality
	_filling = false
	var list := Ships.scrap_list()
	%Summary.text = "%s match · refund %s" % [Txt.plural(list.size(), "ship"), U.cost_text(Ships.scrap_refund(list))]
	%ScrapAll.text = "Scrap %d" % list.size()
	Kit.set_why(%ScrapAll, "" if list.size() else "Nothing matches")
	Kit.clear(%List)
	for sh in list:
		var r := SHIP_ROW.instantiate()
		%List.add_child(r)
		r.show_ship(sh, Ships.fleet_of(sh.id), -1)
