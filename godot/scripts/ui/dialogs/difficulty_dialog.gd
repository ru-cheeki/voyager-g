# Voyager — choose the difficulty at the start of a game (DATA.difficulty).
class_name DifficultyDialog
extends VBoxContainer

const SCENE := "res://scenes/dialogs/difficulty.tscn"
const CARD := preload("res://scenes/dialogs/difficulty_card.tscn")

static func open() -> void:
	UI.modal("Choose your difficulty", load(SCENE).instantiate(), [], false)

func _ready() -> void:
	for id in DB.D.difficulty:
		var c := CARD.instantiate()
		%Cards.add_child(c)
		c.show_difficulty(id, DB.D.difficulty[id])
		c.chosen.connect(_choose)

func _choose(id: String) -> void:
	if not Game.start_with(id): return
	UI.close_modal()
	if State.G.commander == null: CommanderDialog.open(true)
