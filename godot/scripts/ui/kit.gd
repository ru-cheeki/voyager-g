# Voyager — small helpers for the rows that screens fill in at runtime (labels, buttons, rich text). The fixed parts
# of the UI are scenes (scenes/), and their look is the theme (theme/voyager.tres).
class_name Kit
extends RefCounted

const C_TEXT := Color("#d8c8a0")
const C_DIM := Color("#8a7f6a")
const C_GOOD := Color("#8fc070")
const C_BAD := Color("#e06a5a")
const C_WARN := Color("#e0b050")
const C_ACCENT := Color("#c0592e")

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

# Disable a button with a reason (shown as its tooltip), or enable it with an optional tooltip.
static func set_why(b: BaseButton, why: String, tip: String = "") -> void:
	b.disabled = why != ""
	b.tooltip_text = why if why != "" else tip

# Replace whatever a persistent button did when pressed.
static func reconnect(b: BaseButton, cb: Callable) -> void:
	for c in b.pressed.get_connections(): b.pressed.disconnect(c.callable)
	b.pressed.connect(cb)

static func hbox(sep: int = 6) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

# A panel in one of the theme's card styles (theme/voyager.tres: Card2, ActiveCard, DangerCard …).
static func card(child: Control = null, variation: StringName = &"") -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = variation
	if child: p.add_child(child)
	return p

# A section heading (the theme's HeadLabel).
static func sub(text: String) -> Label:
	var l := lbl(text)
	l.theme_type_variation = &"HeadLabel"
	return l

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
