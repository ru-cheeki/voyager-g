# Voyager — the game window: top bar (stores, capacities, End Cycle), navigation, the screens, dialogs, the tutorial.
# Every screen is rebuilt from G when the game changes (Game.changed), like js/ui.js re-renders its HTML.
extends Control

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

const NAV := [["overview", "Overview", "☰"], ["map", "Star Map", "✦"], ["colonies", "Colonies", "⌂"], ["buildings", "Buildings", "⚒"],
	["research", "Research", "⚗"], ["fleets", "Hangar", "➤"], ["battle", "Battle", "⚔"], ["trade", "Trade", "⚖"],
	["stats", "Statistics", "▤"], ["achievements", "Achievements", "★"], ["log", "Chronicle", "✎"], ["settings", "Settings", "⚙"]]

var screen := "overview"
var sel := {}                 # UI state per screen: selected system, colony, ship, chart preset …
var top: HBoxContainer
var nav: VBoxContainer
var body: PanelContainer
var scroll: ScrollContainer
var page: VBoxContainer
var full: Control             # screens that fill the area (star map, battle) instead of scrolling
var overlay: Control
var modal_box: PanelContainer
var toasts: VBoxContainer
var tut_panel: PanelContainer
var tut_step := -1
var _dirty := false
var _scroll_keep := {}
var screens: Node
var cfg := ConfigFile.new()
const CFG := "user://settings.cfg"

func _ready() -> void:
	cfg.load(CFG)
	Audio.enabled = cfg.get_value("audio", "sfx", true)
	Audio.volume = cfg.get_value("audio", "volume", 0.6)
	theme = _make_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	screens = preload("res://scripts/ui/screens.gd").new()
	screens.ui = self
	add_child(screens)
	_build_shell()
	Game.changed.connect(refresh)
	Game.game_over.connect(_on_game_over)
	Battle.started.connect(func(): go("battle"))
	Battle.report.connect(_on_report)
	Log.added.connect(_on_log)
	Achievements.unlocked.connect(func(id): toast("★ Achievement: " + Achievements.list[id][0], Kit.C_WARN))
	Game.boot()
	refresh()
	_start_flow()

func _make_theme() -> Theme:
	var t := Theme.new()
	var main_font: FontFile = load("res://assets/fonts/VT323-Regular.ttf")
	var sym: FontFile = load("res://assets/fonts/UnifontSymbols.otf")
	main_font.fallbacks = [sym]
	for f in [main_font, sym]:
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
	t.default_font = main_font
	t.default_font_size = 20
	t.set_color("font_color", "Label", Kit.C_TEXT)
	t.set_color("default_color", "RichTextLabel", Kit.C_TEXT)
	t.set_font("bold_font", "RichTextLabel", main_font)
	t.set_font("italics_font", "RichTextLabel", main_font)
	t.set_font("normal_font", "RichTextLabel", main_font)
	t.set_font_size("normal_font_size", "RichTextLabel", 20)
	t.set_font_size("bold_font_size", "RichTextLabel", 20)
	t.set_font_size("italics_font_size", "RichTextLabel", 20)
	var bn := Kit.box(Color("#2a2119"), Color("#6a5236"), 4)
	bn.content_margin_left = 8
	bn.content_margin_right = 8
	var bh := bn.duplicate()
	bh.bg_color = Color("#3a2c1e")
	bh.border_color = Kit.C_ACCENT
	var bp := bn.duplicate()
	bp.bg_color = Color("#4a3420")
	var bd := bn.duplicate()
	bd.bg_color = Color("#16120e")
	bd.border_color = Color("#2e261c")
	t.set_stylebox("normal", "Button", bn)
	t.set_stylebox("hover", "Button", bh)
	t.set_stylebox("pressed", "Button", bp)
	t.set_stylebox("disabled", "Button", bd)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Kit.C_TEXT)
	t.set_color("font_hover_color", "Button", Color("#ffe0a0"))
	t.set_color("font_disabled_color", "Button", Color("#5a5040"))
	t.set_stylebox("panel", "PanelContainer", Kit.box(Kit.C_PANEL, Kit.C_EDGE, 8))
	t.set_stylebox("panel", "TooltipPanel", Kit.box(Color("#0e0b08"), Kit.C_ACCENT, 6))
	t.set_color("font_color", "TooltipLabel", Kit.C_TEXT)
	t.set_stylebox("normal", "LineEdit", Kit.box(Color("#0e0b08"), Kit.C_EDGE, 4))
	t.set_stylebox("normal", "TextEdit", Kit.box(Color("#0e0b08"), Kit.C_EDGE, 4))
	t.set_stylebox("normal", "OptionButton", bn)
	t.set_stylebox("hover", "OptionButton", bh)
	t.set_stylebox("pressed", "OptionButton", bp)
	return t

func _build_shell() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0b0907")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := Kit.vbox(0)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var topc := PanelContainer.new()
	topc.add_theme_stylebox_override("panel", Kit.box(Color("#120e0a"), Kit.C_EDGE, 4))
	top = Kit.hbox(10)
	topc.add_child(top)
	root.add_child(topc)
	var mid := Kit.hbox(0)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(mid)
	var navc := PanelContainer.new()
	navc.add_theme_stylebox_override("panel", Kit.box(Color("#120e0a"), Kit.C_EDGE, 4))
	nav = Kit.vbox(3)
	navc.add_child(nav)
	mid.add_child(navc)
	body = PanelContainer.new()
	body.add_theme_stylebox_override("panel", Kit.box(Color("#0b0907"), Color("#0b0907"), 10, 0))
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(body)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	page = Kit.vbox(8)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	full = Control.new()
	full.visible = false
	body.add_child(full)
	var ver := Kit.lbl("v" + DB.VERSION.number, Kit.C_DIM, 16)
	ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.position = Vector2(-70, -22)
	ver.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ver)
	ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
	toasts = Kit.vbox(4)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toasts)
	toasts.anchor_left = 1.0
	toasts.anchor_right = 1.0
	toasts.offset_left = -420
	toasts.offset_right = -12
	toasts.offset_top = 52
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	modal_box = PanelContainer.new()
	modal_box.add_theme_stylebox_override("panel", Kit.box(Color("#17120d"), Kit.C_ACCENT, 14, 2))
	center.add_child(modal_box)
	tut_panel = PanelContainer.new()
	tut_panel.add_theme_stylebox_override("panel", Kit.box(Color("#17120d"), Kit.C_WARN, 12, 2))
	tut_panel.visible = false
	add_child(tut_panel)

# ---------- screens ----------
func go(name: String, arg = null) -> void:
	if screen != name: _scroll_keep[screen] = scroll.scroll_vertical
	screen = name
	if arg != null: sel[name] = arg
	_rebuild()

func refresh() -> void:
	if _dirty: return
	_dirty = true
	_rebuild.call_deferred()

func _rebuild() -> void:
	_dirty = false
	if G.is_empty(): return
	Game.battle_screen_open = screen == "battle"
	_build_top()
	_build_nav()
	var keep: int = scroll.scroll_vertical if not _scroll_keep.has(screen) else _scroll_keep[screen]
	_scroll_keep.erase(screen)
	Kit.clear(page)
	Kit.clear(full)
	var fills := screen in ["map", "battle"]
	scroll.visible = not fills
	full.visible = fills
	screens.build(screen, full if fills else page)
	if not fills:
		await get_tree().process_frame
		scroll.scroll_vertical = keep

func _build_top() -> void:
	Kit.clear(top)
	var net := Economy.net()
	for k in D.resources:
		var r: Dictionary = D.resources[k]
		var h := Kit.hbox(3)
		h.mouse_filter = Control.MOUSE_FILTER_STOP
		h.add_child(Kit.lbl(r.icon, Color(r.color), 22))
		h.add_child(Kit.lbl(U.amount(k, G.res.get(k, 0.0)), Kit.C_TEXT, 22))
		var n: float = net.get(k, 0.0)
		if abs(n) > 0.004: h.add_child(Kit.lbl(("+" if n > 0 else "") + U.rate(k, n), Kit.C_GOOD if n > 0 else Kit.C_BAD, 16))
		h.tooltip_text = _breakdown_tip("res:" + k, "%s — %s" % [r.name, r.desc])
		top.add_child(h)
	top.add_child(Kit.spacer())
	var caps := Economy.caps()
	for k in D.capacities:
		var c: Dictionary = D.capacities[k]
		var h := Kit.hbox(3)
		h.mouse_filter = Control.MOUSE_FILTER_STOP
		var over: bool = caps[k].used > caps[k].cap + 0.001
		h.add_child(Kit.lbl(c.icon, Color(c.color), 22))
		h.add_child(Kit.lbl("%s/%s" % [U.fmt1(caps[k].used), U.fmt1(caps[k].cap)], Kit.C_BAD if over else Kit.C_TEXT, 20))
		h.tooltip_text = _breakdown_tip("cap:" + k, "%s — %s" % [c.name, c.desc])
		top.add_child(h)
	if caps.eff < 0.999:
		var r := Kit.lbl("Rationed %s" % U.pct(caps.eff), Kit.C_BAD, 20)
		r.tooltip_text = "You use more capacity than you have: all production runs at this rate."
		r.mouse_filter = Control.MOUSE_FILTER_STOP
		top.add_child(r)
	top.add_child(Kit.lbl("Cycle %d" % G.cycle, Kit.C_WARN, 22))
	var why := ""
	if G.get("over"): why = "The game is over"
	elif G.get("battle"): why = "Finish the battle first"
	elif G.difficulty == null: why = "Choose a difficulty first"
	var b := Kit.btn("End Cycle ▶", _end_cycle, why, "Space / Enter")
	b.add_theme_font_size_override("font_size", 22)
	top.add_child(b)

func _breakdown_tip(key: String, head: String) -> String:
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

func _build_nav() -> void:
	Kit.clear(nav)
	nav.custom_minimum_size.x = 150
	for n in NAV:
		var label: String = "%s  %s" % [n[2], n[1]]
		if n[0] == "battle" and G.get("battle"): label += " !"
		if n[0] == "trade" and G.trade.is_empty(): continue
		var b := Kit.btn(label, go.bind(n[0]))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if n[0] == screen:
			b.add_theme_stylebox_override("normal", Kit.box(Color("#3a2c1e"), Kit.C_ACCENT, 4))
		if n[0] == "battle" and G.get("battle"): b.add_theme_color_override("font_color", Kit.C_BAD)
		nav.add_child(b)
	if G.threats.size():
		nav.add_child(Kit.sep())
		for t in G.threats:
			var l := Kit.wrap("☠ %s → %s in %d" % [t.name, G.systems[t.target].name, t.eta], Kit.C_BAD)
			l.add_theme_font_size_override("font_size", 16)
			nav.add_child(l)

func _end_cycle() -> void:
	if overlay.visible or tut_panel.visible: return
	if Game.end_cycle(): pass
	elif G.get("battle"): go("battle")

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		var f := get_viewport().gui_get_focus_owner()
		if f is LineEdit or f is TextEdit: return
		_end_cycle()
		get_viewport().set_input_as_handled()

# ---------- dialogs ----------
# A modal dialog. buttons: [[label, Callable], …]; a Callable that returns true keeps the dialog open.
func modal(title: String, content: Control, buttons: Array = [], closable: bool = true) -> void:
	Kit.clear(modal_box)
	var v := Kit.vbox(10)
	v.custom_minimum_size = Vector2(560, 0)
	var h := Kit.hbox()
	h.add_child(Kit.title(title))
	h.add_child(Kit.spacer())
	if closable: h.add_child(Kit.btn("✕", close_modal))
	v.add_child(h)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(0, min(560, get_viewport_rect().size.y - 200))
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(content)
	v.add_child(sc)
	if buttons.size():
		var row := Kit.hbox(8)
		row.alignment = BoxContainer.ALIGNMENT_END
		for b in buttons:
			var cb: Callable = b[1]
			row.add_child(Kit.btn(b[0], func():
				var keep = cb.call()
				if keep != true and overlay.visible and modal_box.get_child_count() and modal_box.get_child(0) == v: close_modal()
				, b[2] if b.size() > 2 else ""))
		v.add_child(row)
	modal_box.add_child(v)
	overlay.visible = true
	Game.locked = true
	# shrink the scroll area to the content when it is short
	await get_tree().process_frame
	if is_instance_valid(sc) and is_instance_valid(content):
		sc.custom_minimum_size.y = min(content.get_combined_minimum_size().y + 4, get_viewport_rect().size.y - 200)

func close_modal() -> void:
	overlay.visible = false
	Kit.clear(modal_box)
	Game.locked = tut_panel.visible
	refresh()

func confirm(text: String, cb: Callable, ok: String = "Yes") -> void:
	modal("Are you sure?", Kit.wrap(text), [[ok, cb], ["Cancel", func(): pass]])

func toast(text: String, col: Color = Kit.C_TEXT) -> void:
	var l := Kit.wrap(text, col)
	l.add_theme_font_size_override("font_size", 18)
	var p := Kit.card(l, Color(0.09, 0.07, 0.05, 0.92))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toasts.add_child(p)
	while toasts.get_child_count() > 4:
		var old := toasts.get_child(0)
		toasts.remove_child(old)
		old.queue_free()
	var tw := create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.8)
	tw.tween_callback(p.queue_free)

func _on_log(e: Dictionary) -> void:
	if e.cls in ["bad", "good"] and not Battle.quiet and not State.sandboxed:
		toast(e.t, Kit.C_BAD if e.cls == "bad" else Kit.C_GOOD)

func _on_report(rep: Dictionary) -> void:
	screens.battle_report(rep)

func _on_game_over(result: String) -> void:
	var v := Kit.vbox(8)
	var won := result == "win"
	v.add_child(Kit.wrap("The xeno empires are broken. Every world they held now answers to the Covenant." if won else "Your last world has fallen. The Covenant ends in the dark.", Kit.C_GOOD if won else Kit.C_BAD))
	v.add_child(Kit.wrap("Cycle %d · %d systems charted · %d battles won, %d lost." % [G.cycle, G.stats.explored, G.stats.battlesWon, G.stats.battlesLost]))
	modal("Victory" if won else "Defeat", v, [["New game", func(): Game.new_game(); _start_flow()], ["Look around", func(): pass]])

# ---------- start of a game: tutorial, difficulty, commander ----------
func _start_flow() -> void:
	if not cfg.get_value("tutorial", "done", false):
		tutorial(0)
		return
	if G.difficulty == null: difficulty_picker()
	elif G.commander == null: commander_editor(true)

func save_cfg() -> void: cfg.save(CFG)

func difficulty_picker() -> void:
	var v := Kit.vbox(10)
	v.add_child(Kit.wrap("How hard should the dark push back? This can't be changed later."))
	for id in D.difficulty:
		var d: Dictionary = D.difficulty[id]
		var c := Kit.vbox(4)
		var h := Kit.hbox()
		h.add_child(Kit.lbl(d.name, Kit.C_WARN, 26))
		h.add_child(Kit.lbl("· " + d.get("tag", ""), Kit.C_DIM))
		h.add_child(Kit.spacer())
		h.add_child(Kit.btn("Choose", func():
			if Game.start_with(id):
				close_modal()
				if G.commander == null: commander_editor(true)
			, "Locked" if d.get("locked", false) else ""))
		c.add_child(h)
		c.add_child(Kit.wrap(State.diff_text(id, d.get("desc", ""))))
		var pts := []
		for p in d.get("points", []): pts.append("• " + State.diff_text(id, p))
		c.add_child(Kit.wrap("\n".join(pts), Kit.C_DIM))
		v.add_child(Kit.card(c, Kit.C_PANEL2))
	modal("Choose your difficulty", v, [], false)

var _cmd_draft := {}
func commander_editor(first: bool = false) -> void:
	if _cmd_draft.is_empty():
		_cmd_draft = {"name": G.commander.name if G.commander else Ships.fresh_name().split(" ")[0], "face": G.commander.face if G.commander else Officers.face()}
		if not G.commander: _cmd_draft.name = "%s %s" % [U.pick(Officers.FIRST), U.pick(Officers.LAST)]
	var v := Kit.vbox(10)
	var h := Kit.hbox(14)
	h.add_child(Kit.tex(Art.portrait(_cmd_draft.face), 2))
	var right := Kit.vbox(8)
	right.add_child(Kit.lbl("Name", Kit.C_DIM))
	var name_edit := LineEdit.new()
	name_edit.text = _cmd_draft.name
	name_edit.max_length = 32
	name_edit.custom_minimum_size.x = 280
	name_edit.text_changed.connect(func(t): _cmd_draft.name = t)
	right.add_child(name_edit)
	right.add_child(Kit.btn("Random face", func():
		_cmd_draft.face = Officers.face()
		commander_editor(first)))
	right.add_child(Kit.btn("Random name", func():
		_cmd_draft.name = "%s %s" % [U.pick(Officers.FIRST), U.pick(Officers.LAST)]
		commander_editor(first)))
	h.add_child(right)
	v.add_child(h)
	v.add_child(Kit.wrap("Your commander leads the Covenant. You can change this later in Settings.", Kit.C_DIM))
	modal("Your commander", v, [["Done", func():
		var n: String = _cmd_draft.name.strip_edges()
		G.commander = {"name": n if n else "Commander", "face": _cmd_draft.face}
		_cmd_draft = {}
		State.save()
		refresh()]], not first)

# ---------- tutorial (DATA.tutorial) ----------
func tutorial(i: int) -> void:
	var steps: Array = D.tutorial
	if i < 0 or i >= steps.size():
		_end_tutorial()
		return
	tut_step = i
	var st: Dictionary = steps[i]
	var scr = st.get("screen")
	if scr and (scr != "battle" or G.get("battle")): go(scr)
	Kit.clear(tut_panel)
	var v := Kit.vbox(8)
	v.custom_minimum_size = Vector2(520, 0)
	var h := Kit.hbox()
	h.add_child(Kit.title(st.title, 24))
	h.add_child(Kit.spacer())
	h.add_child(Kit.lbl("%d / %d" % [i + 1, steps.size()], Kit.C_DIM))
	v.add_child(h)
	v.add_child(Kit.rich(Kit.html_to_bb(st.text), 500))
	var row := Kit.hbox(8)
	row.add_child(Kit.btn("Skip tour", _end_tutorial))
	row.add_child(Kit.spacer())
	if i > 0: row.add_child(Kit.btn("◀ Back", tutorial.bind(i - 1)))
	row.add_child(Kit.btn("Next ▶" if i < steps.size() - 1 else "Begin", tutorial.bind(i + 1)))
	v.add_child(row)
	tut_panel.add_child(v)
	tut_panel.visible = true
	Game.locked = true
	tut_panel.reset_size()
	await get_tree().process_frame
	var vs := get_viewport_rect().size
	tut_panel.position = Vector2(vs.x - tut_panel.size.x - 16, vs.y - tut_panel.size.y - 30)

func _end_tutorial() -> void:
	tut_panel.visible = false
	tut_step = -1
	Game.locked = overlay.visible
	cfg.set_value("tutorial", "done", true)
	save_cfg()
	refresh()
	if G.difficulty == null: difficulty_picker()
	elif G.commander == null: commander_editor(true)
