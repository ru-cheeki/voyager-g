# Voyager — the Chronicle: every event of the game, newest first.
extends Node

signal added(entry: Dictionary)

func add(text: String, cls: String = "") -> void:
	var G: Dictionary = State.G
	var e := {"c": G.cycle, "t": text, "cls": cls}
	G.log.push_front(e)
	if G.log.size() > 200: G.log.resize(200)
	added.emit(e)
