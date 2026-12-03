# Voyager — the top bar: stores with their change per Cycle, capacities, rationing, the Cycle and End Cycle (Space / Enter).
extends PanelContainer

const CHIP := preload("res://scenes/shell/stat_chip.tscn")
var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G
var chips := {}

func _ready() -> void:
	for k in D.resources: chips["res:" + k] = _chip(%Resources)
	for k in D.capacities: chips["cap:" + k] = _chip(%Capacities)
	%EndCycle.pressed.connect(end_cycle)
	UI.redraw.connect(refresh)

func _chip(into: Control) -> Control:
	var c := CHIP.instantiate()
	into.add_child(c)
	return c

func refresh() -> void:
	var net := Economy.net()
	for k in D.resources:
		var r: Dictionary = D.resources[k]
		var n: float = net.get(k, 0.0)
		var d := ("+" if n > 0 else "") + U.rate(k, n) if abs(n) > 0.004 else ""
		chips["res:" + k].show_stat(r.icon, Color(r.color), U.amount(k, G.res.get(k, 0.0)), Kit.C_TEXT, d, Kit.C_GOOD if n > 0 else Kit.C_BAD,
			_tip("res:" + k, "%s — %s" % [r.name, r.desc]))
	var caps := Economy.caps()
	for k in D.capacities:
		var c: Dictionary = D.capacities[k]
		var over: bool = caps[k].used > caps[k].cap + 0.001
		chips["cap:" + k].show_stat(c.icon, Color(c.color), "%s/%s" % [U.fmt1(caps[k].used), U.fmt1(caps[k].cap)], Kit.C_BAD if over else Kit.C_TEXT, "", Kit.C_TEXT,
			_tip("cap:" + k, "%s — %s" % [c.name, c.desc]))
	%Rationed.visible = caps.eff < 0.999
	%Rationed.text = "Rationed %s" % U.pct(caps.eff)
	%Cycle.text = "Cycle %d" % G.cycle
	var why := ""
	if G.get("over"): why = "The game is over"
	elif G.get("battle"): why = "Finish the battle first"
	elif G.difficulty == null: why = "Choose a difficulty first"
	%EndCycle.disabled = why != ""
	%EndCycle.tooltip_text = why if why else "Space / Enter"

func _tip(key: String, head: String) -> String:
	var bd := Economy.breakdown(key)
	var lines := [head, ""]
	if bd.plus.size():
		lines.append("Made:")
		for x in bd.plus.slice(0, 12): lines.append("  +%s  %s" % [U.fmt1(x[1]), x[0]])
	if bd.minus.size():
		lines.append("Used:")
		for x in bd.minus.slice(0, 12): lines.append("  −%s  %s" % [U.fmt1(x[1]), x[0]])
	if not bd.plus.size() and not bd.minus.size(): lines.append("Nothing makes or uses it yet.")
	return "\n".join(lines)

func end_cycle() -> void:
	if UI.blocked(): return
	if not Game.end_cycle() and G.get("battle"): UI.go("battle")

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		var f := get_viewport().gui_get_focus_owner()
		if f is LineEdit or f is TextEdit: return
		end_cycle()
		get_viewport().set_input_as_handled()
