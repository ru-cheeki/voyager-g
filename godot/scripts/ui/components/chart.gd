# Voyager — a line chart of the history (Statistics): series = [[name, colour, values (null = no data)], …].
extends Control

var series := []
var cycles := []

func plot(c: Array, s: Array) -> void:
	cycles = c
	series = s
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0e0b08"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#4a3c2c"), false)
	if cycles.size() < 2: return
	var hi := 0.0
	var lo := 0.0
	for s in series:
		for v in s[2]:
			if v == null: continue
			hi = max(hi, v)
			lo = min(lo, v)
	if hi == lo: hi = lo + 1
	var pad := Vector2(48, 14)
	var w := size.x - pad.x - 10
	var h := size.y - pad.y * 2
	var font := get_theme_default_font()
	for i in 5:
		var y := pad.y + h * i / 4.0
		draw_line(Vector2(pad.x, y), Vector2(pad.x + w, y), Color(1, 1, 1, 0.06))
		draw_string(font, Vector2(2, y + 5), U.fmt(hi - (hi - lo) * i / 4.0), HORIZONTAL_ALIGNMENT_LEFT, 44, 14, Color("#8a7f6a"))
	if lo < 0:
		var y0 := pad.y + h * hi / (hi - lo)
		draw_line(Vector2(pad.x, y0), Vector2(pad.x + w, y0), Color(1, 1, 1, 0.2))
	for s in series:
		var pts := PackedVector2Array()
		for i in s[2].size():
			var v = s[2][i]
			if v == null: continue
			pts.append(Vector2(pad.x + w * i / float(cycles.size() - 1), pad.y + h * (hi - v) / (hi - lo)))
		if pts.size() > 1: draw_polyline(pts, s[1], 2)
	draw_string(font, Vector2(pad.x, size.y - 1), "C%d" % cycles[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8a7f6a"))
	draw_string(font, Vector2(size.x - 60, size.y - 1), "C%d" % cycles[-1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8a7f6a"))
