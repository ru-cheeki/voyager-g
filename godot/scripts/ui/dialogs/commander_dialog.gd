# Voyager — your commander: a name and a portrait (G.commander = { name, face }).
class_name CommanderDialog
extends VBoxContainer

const SCENE := "res://scenes/dialogs/commander.tscn"
var draft := {}

static func open(first: bool = false) -> void:
	var d: CommanderDialog = load(SCENE).instantiate()
	var c = State.G.commander
	d.draft = {"name": c.name, "face": c.face} if c else {"name": random_name(), "face": Officers.face()}
	UI.modal("Your commander", d, [["Done", d.done]], not first)

static func random_name() -> String: return "%s %s" % [U.pick(Officers.FIRST), U.pick(Officers.LAST)]

func _ready() -> void:
	%NameEdit.text = draft.name
	%NameEdit.text_changed.connect(func(t): draft.name = t)
	%RandomFace.pressed.connect(func():
		draft.face = Officers.face()
		_show())
	%RandomName.pressed.connect(func():
		draft.name = random_name()
		%NameEdit.text = draft.name)
	_show()

func _show() -> void: %Portrait.texture = Art.portrait(draft.face)

func done() -> void:
	var n: String = draft.name.strip_edges()
	State.G.commander = {"name": n if n else "Commander", "face": draft.face}
	State.save()
	UI.refresh()
