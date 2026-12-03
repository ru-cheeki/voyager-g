# Voyager — the UI's shared state (autoload "UI"): which screen is open, what is selected, and the entry points every
# scene uses to change screen, redraw, open dialogs and show toasts. The scenes register themselves here.
extends Node

signal redraw                          # the game changed: visible screens and bars update themselves
signal screen_changed(name: String)

const CFG := "user://settings.cfg"
var screen := "overview"
var sel := {}                          # per-screen selection: map system, colony, hangar tab, chart preset …
var cfg := ConfigFile.new()
var dialogs: Node                      # shell/dialog_layer.gd
var toasts: Node                       # shell/toasts.gd
var tutorial: Node                     # shell/tutorial_panel.gd
var flow: Node                         # game_flow.gd
var _dirty := false

func _ready() -> void:
	cfg.load(CFG)
	Audio.enabled = cfg.get_value("audio", "sfx", true)
	Audio.volume = cfg.get_value("audio", "volume", 0.6)
	Game.changed.connect(refresh)
	Battle.started.connect(func(): go("battle"))

func go(name: String, arg = null) -> void:
	if arg != null: sel[name] = arg
	screen = name
	Game.battle_screen_open = name == "battle"
	screen_changed.emit(name)
	refresh()

# Redraw once at the end of this frame, however often it is asked for.
func refresh() -> void:
	if _dirty: return
	_dirty = true
	_emit_redraw.call_deferred()

func _emit_redraw() -> void:
	_dirty = false
	if not State.G.is_empty(): redraw.emit()

func save_cfg() -> void: cfg.save(CFG)

# Dialogs and the tutorial pause the game (End Cycle, the battle ticker).
func update_lock() -> void:
	Game.locked = (dialogs != null and dialogs.visible) or (tutorial != null and tutorial.visible)

func modal(title: String, content: Control, buttons: Array = [], closable: bool = true) -> void: dialogs.open(title, content, buttons, closable)
func close_modal() -> void: if dialogs: dialogs.close()
func confirm(text: String, cb: Callable, ok: String = "Yes") -> void: MessageDialog.ask(text, cb, ok)
func toast(text: String, col: Color = Kit.C_TEXT) -> void: if toasts: toasts.show_toast(text, col)
func blocked() -> bool: return (dialogs != null and dialogs.visible) or (tutorial != null and tutorial.visible)
