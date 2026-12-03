# Voyager — one store or capacity in the top bar: icon, amount, change per Cycle; the tooltip says who makes and uses it.
extends HBoxContainer

func show_stat(icon: String, col: Color, value: String, value_col: Color, delta: String, delta_col: Color, tip: String) -> void:
	%Icon.text = icon
	%Icon.add_theme_color_override("font_color", col)
	%Value.text = value
	%Value.add_theme_color_override("font_color", value_col)
	%Delta.text = delta
	%Delta.visible = delta != ""
	%Delta.add_theme_color_override("font_color", delta_col)
	tooltip_text = tip
