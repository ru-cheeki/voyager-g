# Voyager — the game window (scenes/main.tscn). The scenes do the work; this only starts the game.
extends Control

func _ready() -> void:
	Game.boot()
	UI.go(UI.screen)
	$GameFlow.start()
