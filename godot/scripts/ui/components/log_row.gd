# Voyager — one Chronicle entry: the Cycle and the text, coloured by kind.
extends HBoxContainer

const COLS := {"bad": Color("#e06a5a"), "good": Color("#8fc070"), "story": Color("#b0a0d8")}

func show_entry(e: Dictionary) -> void:
	%Cycle.text = "C%d" % e.c
	%Text.text = e.t
	%Text.add_theme_color_override("font_color", COLS.get(e.cls, Kit.C_TEXT))
