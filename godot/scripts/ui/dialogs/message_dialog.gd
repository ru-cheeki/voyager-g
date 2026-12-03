# Voyager — a plain message, and the "Are you sure?" question.
class_name MessageDialog
extends Label

const SCENE := "res://scenes/dialogs/message.tscn"

static func make(text: String) -> Label:
	var d: Label = load(SCENE).instantiate()
	d.text = text
	return d

static func ask(text: String, cb: Callable, ok: String = "Yes") -> void:
	UI.modal("Are you sure?", make(text), [[ok, cb], ["Cancel", func(): pass]])
