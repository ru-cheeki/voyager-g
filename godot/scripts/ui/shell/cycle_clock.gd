# Voyager — the Cycle in the top bar: its number, one little bar per sub-cycle, Play/Pause (Space) and End Cycle
# (Enter). Finished sub-cycles stay lit; the running one blinks once a second; the rest are dark. While paused (or
# while time stands still) the running bar glows dimly without blinking.
extends HBoxContainer

const LIT := Color("#e0b050")
const DIM := Color("#6a5430")
const DARK := Color("#2a241c")
var _bars := []

func _ready() -> void:
	for i in int(DB.D.clock.subCycles):
		var b := ColorRect.new()
		b.custom_minimum_size = Vector2(9, 20)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		%Bars.add_child(b)
		_bars.append(b)
	%Pause.pressed.connect(func(): if not UI.blocked(): Clock.toggle())
	%EndCycle.pressed.connect(end_cycle)
	UI.redraw.connect(refresh)
	Clock.changed.connect(refresh)

func refresh() -> void:
	var G: Dictionary = State.G
	if G.is_empty(): return
	var n: int = _bars.size()
	%Cycle.text = "Cycle %d" % G.cycle
	var halt := Clock.halted()
	var sec := int(Clock.seconds())
	var tip := "Cycle %d, sub-cycle %d of %d. A Cycle is %d sub-cycles of %d seconds; production, missions, research and the xenos move once per Cycle, construction finishes on the sub-cycle it began." % [G.cycle, Game.sub() + 1, n, n, sec]
	if halt: tip += "\nTime stands still: " + halt.to_lower() + "."
	elif Clock.paused: tip += "\nPaused."
	%Cycle.tooltip_text = tip
	%Bars.tooltip_text = tip
	%Pause.text = "Pause" if not Clock.paused else "▶ Play"
	%Pause.theme_type_variation = "ActiveButton" if Clock.paused and halt == "" else ""
	%Pause.tooltip_text = ("Pause (Space)" if not Clock.paused else "Let time run (Space)") + ("\n" + halt if halt else "")
	var why := halt if halt != "Waiting for you" else ""
	if G.get("battle"): why = "Finish the battle first"
	%EndCycle.disabled = why != ""
	%EndCycle.tooltip_text = why if why else "End this Cycle now: its remaining sub-cycles pass at once (Enter)"

func _process(_delta: float) -> void:
	if State.G.is_empty(): return
	var cur := Game.sub()
	var blink_on := fmod(Clock.t, 1.0) < 0.5
	for i in _bars.size():
		var c := DARK
		if i < cur: c = LIT
		elif i == cur: c = (LIT if blink_on else DARK) if Clock.running() else DIM
		_bars[i].color = c

func end_cycle() -> void:
	if UI.blocked(): return
	if not Game.end_cycle() and State.G.get("battle"): UI.go("battle")

func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	if not e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]: return
	var f := get_viewport().gui_get_focus_owner()
	if f is LineEdit or f is TextEdit: return
	if e.keycode == KEY_SPACE:
		if not UI.blocked(): Clock.toggle()
	else:
		end_cycle()
	get_viewport().set_input_as_handled()
