# Voyager — the game clock (autoload "Clock"): runs the sub-cycles in real time (DATA.clock: 4 sub-cycles of 4 s make a
# Cycle) by calling Game.sub_tick(). The game starts paused; it also pauses itself when the window loses focus or the
# browser tab is hidden. Time stands still (without counting as paused) during the tutorial, while a dialog is open,
# during a battle, before a difficulty is chosen and after the game is over.
extends Node

signal changed                  # paused or resumed

var paused := true
var t := 0.0                    # seconds into the current sub-cycle
var _tick := -1                 # the sub-cycle t belongs to: when End Cycle skips ahead, t starts over
var _js := []                   # keeps the browser callbacks alive

func seconds() -> float: return float(DB.D.clock.subSeconds)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"):  # the tab is hidden or the page loses focus
		var on_hide := JavaScriptBridge.create_callback(func(_args): if JavaScriptBridge.eval("document.hidden", true): pause())
		var on_blur := JavaScriptBridge.create_callback(func(_args): pause())
		_js = [on_hide, on_blur]
		JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", on_hide)
		JavaScriptBridge.get_interface("window").addEventListener("blur", on_blur)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]: pause()

# Why time stands still right now ("" = it runs, unless paused).
func halted() -> String:
	var G: Dictionary = State.G
	if G.is_empty(): return "No game"
	if G.get("over"): return "The game is over"
	if G.get("difficulty") == null: return "Choose a difficulty first"
	if Game.locked: return "Waiting for you"
	if G.get("battle"): return "A battle is on"
	return ""

func running() -> bool: return not paused and halted() == ""

func pause() -> void: set_paused(true)
func resume() -> void: set_paused(false)
func toggle() -> void: set_paused(not paused)

func set_paused(v: bool) -> void:
	if v == paused: return
	paused = v
	changed.emit()
	UI.refresh()

func _process(delta: float) -> void:
	if State.G.is_empty(): return
	var now := Game.tick_index()
	if now != _tick:
		_tick = now
		t = 0.0
	if not running(): return
	t += min(delta, 0.25)   # a long frame (the tab was hidden) doesn't skip sub-cycles
	if t >= seconds():
		t = 0.0
		Game.sub_tick()
		_tick = Game.tick_index()
