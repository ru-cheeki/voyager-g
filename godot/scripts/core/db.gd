# Voyager — game content, loaded from data/data.json (exported from js/data.js by tools/godot/export_data.js).
# Numbers come in as floats; keys that are numbers in JS (habitability levels) are strings here.
extends Node

const INF_LEVELS := 1e17   # js Infinity is exported as 1e18: anything above this counts as endless

var D: Dictionary = {}
var VERSION: Dictionary = {}

func _init() -> void:
	var f := FileAccess.open("res://data/data.json", FileAccess.READ)
	var j: Dictionary = JSON.parse_string(f.get_as_text())
	D = j.data
	VERSION = j.version
	_load_ship_variants()

# How many designs each ship type has (assets/ships/<type>_<n>.png).
var ship_variants: Dictionary = {}
func _load_ship_variants() -> void:
	for t in D.shipTypes:
		var n := 1
		while ResourceLoader.exists("res://assets/ships/%s_%d.png" % [t, n + 1]):
			n += 1
		ship_variants[t] = n

func res_icon(k: String) -> String:
	return D.resources[k].icon if D.resources.has(k) else (D.capacities[k].icon if D.capacities.has(k) else "")
