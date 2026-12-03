# Voyager — the dialog layer: a dimmed backdrop and one dialog at a time. Content is a scene from scenes/dialogs;
# buttons are [[label, Callable, blocker?], …], and a Callable that returns true keeps the dialog open.
extends Control

var _content: Control

func _ready() -> void:
	UI.dialogs = self
	%Close.pressed.connect(close)

func open(title: String, content: Control, buttons: Array = [], closable: bool = true) -> void:
	_clear()
	%Title.text = title
	%Close.visible = closable
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	%Content.add_child(content)
	_content = content
	for b in buttons:
		var cb: Callable = b[1]
		var why: String = b[2] if b.size() > 2 else ""
		%Buttons.add_child(Kit.btn(b[0], func():
			var mine := _content
			var keep = cb.call()
			if keep != true and visible and is_same(_content, mine): close()
			, why))
	%Buttons.visible = buttons.size() > 0
	visible = true
	UI.update_lock()
	# fit the scroll area to the content, up to the window height
	%Scroll.custom_minimum_size.y = 0
	await get_tree().process_frame
	if is_instance_valid(content):
		%Scroll.custom_minimum_size.y = min(content.get_combined_minimum_size().y + 4, get_viewport_rect().size.y - 200)

func close() -> void:
	visible = false
	_clear()
	UI.update_lock()
	UI.refresh()

func _clear() -> void:
	Kit.clear(%Content)
	Kit.clear(%Buttons)
	_content = null
