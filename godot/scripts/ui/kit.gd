# Voyager — small helpers that build UI nodes in code (labels, buttons, panels, rich text).
class_name Kit
extends RefCounted

const C_TEXT := Color("#d8c8a0")
const C_DIM := Color("#8a7f6a")
const C_GOOD := Color("#8fc070")
const C_BAD := Color("#e06a5a")
const C_WARN := Color("#e0b050")
const C_ACCENT := Color("#c0592e")
const C_PANEL := Color("#16120e")
const C_PANEL2 := Color("#201a14")
const C_EDGE := Color("#4a3c2c")

static func box(col: Color, edge: Color = C_EDGE, pad: int = 6, border: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = edge
	s.set_border_width_all(border)
	s.set_content_margin_all(pad)
	return s

static func lbl(text: String, col = null, size: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	if col != null: l.add_theme_color_override("font_color", col)
	if size: l.add_theme_font_size_override("font_size", size)
	return l

static func wrap(text: String, col = null) -> Label:
	var l := lbl(text, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	return l

static func rich(bb: String, min_w: int = 0) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.text = bb
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if min_w: r.custom_minimum_size.x = min_w
	return r

# A one-line rich label that sizes to its text (for costs in rows).
static func rich_line(bb: String) -> RichTextLabel:
	var r := rich(bb)
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.size_flags_horizontal = Control.SIZE_FILL
	return r

# A button. why: a blocker reason; when not empty the button is disabled and the reason is its tooltip.
static func btn(text: String, cb: Callable, why: String = "", tip: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	if why != "":
		b.disabled = true
		b.tooltip_text = why
	elif tip != "": b.tooltip_text = tip
	return b

static func hbox(sep: int = 6) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func vbox(sep: int = 4) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func flow(sep: int = 6) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", sep)
	f.add_theme_constant_override("v_separation", sep)
	return f

static func card(child: Control = null, col: Color = C_PANEL, edge: Color = C_EDGE) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(col, edge, 8))
	if child: p.add_child(child)
	return p

static func title(text: String, size: int = 28) -> Label:
	return lbl(text, C_WARN, size)

static func sub(text: String) -> Label:
	return lbl(text, C_ACCENT, 22)

static func sep() -> HSeparator: return HSeparator.new()

static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

static func tex(t: Texture2D, scale: float = 1.0) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if t: r.custom_minimum_size = t.get_size() * scale
	return r

static func bar(v: float, max_v: float, col: Color, w: int = 120, h: int = 8) -> ProgressBar:
	var p := ProgressBar.new()
	p.max_value = max(0.001, max_v)
	p.value = clamp(v, 0, max_v)
	p.show_percentage = false
	p.custom_minimum_size = Vector2(w, h)
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#0c0a08")
	bg.border_color = C_EDGE
	bg.set_border_width_all(1)
	p.add_theme_stylebox_override("fill", fill)
	p.add_theme_stylebox_override("background", bg)
	return p

static func hexc(c: String) -> Color: return Color(c)

# The tutorial and data texts are HTML: turn the tags we use into BBCode.
static func html_to_bb(s: String) -> String:
	var re := RegEx.new()
	re.compile("<b style=\"color:\\s*([#\\w]+)\">(.*?)</b>")
	s = re.sub(s, "[color=$1][b]$2[/b][/color]", true)
	re.compile("<span style=\"color:\\s*([#\\w]+)\">(.*?)</span>")
	s = re.sub(s, "[color=$1]$2[/color]", true)
	s = s.replace("<br>", "\n").replace("<br/>", "\n").replace("<b>", "[b]").replace("</b>", "[/b]").replace("<i>", "[i]").replace("</i>", "[/i]").replace("<em>", "[i]").replace("</em>", "[/i]").replace("<li>", "\n • ")
	re.compile("<[^>]+>")
	s = re.sub(s, "", true)
	return s.replace("&nbsp;", " ").replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">").replace("&times;", "×")

static func clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()
