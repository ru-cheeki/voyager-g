# Voyager — the end of a game.
class_name GameOverDialog
extends VBoxContainer

const SCENE := "res://scenes/dialogs/game_over.tscn"
var result := ""

static func open(r: String) -> void:
	var d: GameOverDialog = load(SCENE).instantiate()
	d.result = r
	UI.modal("Victory" if r == "win" else "Defeat", d, [["New game", func(): UI.flow.new_game()], ["Look around", func(): pass]])

func _ready() -> void:
	var G: Dictionary = State.G
	var won := result == "win"
	%Verdict.text = "The xeno empires are broken. Every world they held now answers to the Covenant." if won else "Your last world has fallen. The Covenant ends in the dark."
	%Verdict.add_theme_color_override("font_color", Kit.C_GOOD if won else Kit.C_BAD)
	%Summary.text = "Cycle %d · %d systems charted · %d battles won, %d lost." % [G.cycle, G.stats.explored, G.stats.battlesWon, G.stats.battlesLost]
