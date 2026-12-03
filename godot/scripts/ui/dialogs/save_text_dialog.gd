# Voyager — export a save as text (copied to the clipboard), or paste one in to import it.
class_name SaveTextDialog
extends TextEdit

const SCENE := "res://scenes/dialogs/save_text.tscn"

static func export_save() -> void:
	var d: SaveTextDialog = load(SCENE).instantiate()
	d.text = State.export_save()
	d.editable = false
	DisplayServer.clipboard_set(d.text)
	UI.modal("Export save", d, [["Close", func(): pass]])
	UI.toast("Copied to the clipboard.", Kit.C_GOOD)

static func import_save() -> void:
	var d: SaveTextDialog = load(SCENE).instantiate()
	d.placeholder_text = "Paste an exported save here"
	UI.modal("Import save", d, [["Import", func():
		if State.import_save(d.text):
			State.save()
			Game.over_shown = State.G.get("over") != null
			Game.changed.emit()
			UI.toast("Save imported.", Kit.C_GOOD)
		else:
			UI.toast("That isn't a save of this version.", Kit.C_BAD)
			return true], ["Cancel", func(): pass]])
