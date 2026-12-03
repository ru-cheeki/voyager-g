# Voyager — short notices in the top-right corner that fade away (at most four at a time).
extends VBoxContainer

func _ready() -> void: UI.toasts = self

func show_toast(text: String, col: Color) -> void:
	var l := Kit.wrap(text, col)
	l.add_theme_font_size_override("font_size", 18)
	var p := PanelContainer.new()
	p.theme_type_variation = &"ToastPanel"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	add_child(p)
	while get_child_count() > 4:
		var old := get_child(0)
		remove_child(old)
		old.queue_free()
	var tw := p.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.8)
	tw.tween_callback(p.queue_free)
