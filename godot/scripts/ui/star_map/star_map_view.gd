# Voyager — the galaxy view of the Star Map (scenes/star_map/star_map_view.tscn): hyperlanes and the systems you know,
# drawn in a pannable, zoomable view. Drag to pan, wheel (or pinch) to zoom, click a system to select it.
extends Control

signal picked(id: int)

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

var cam := Vector2.ZERO        # galaxy point at the centre of the view
var zoom := 1.0
var selected := -1
var _drag := false
var _moved := 0.0
var _font: Font
var _t := 0.0

func _ready() -> void:
	_font = get_theme_default_font()

func _process(delta: float) -> void:
	if not is_visible_in_tree() or G.is_empty(): return
	_t += delta
	queue_redraw()

func center_on(id: int) -> void:
	if id >= 0 and id < G.systems.size(): cam = Vector2(G.systems[id].x, G.systems[id].y)

func to_screen(p: Vector2) -> Vector2: return (p - cam) * zoom + size / 2
func to_world(p: Vector2) -> Vector2: return (p - size / 2) / zoom + cam

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				_drag = true
				_moved = 0.0
			else:
				_drag = false
				if _moved < 6: _click(e.position)
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var before := to_world(e.position)
			zoom = clamp(zoom * (1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.15), 0.3, 4.0)
			cam += before - to_world(e.position)
		accept_event()
	elif e is InputEventMouseMotion and _drag:
		cam -= e.relative / zoom
		_moved += e.relative.length()
		accept_event()
	elif e is InputEventMagnifyGesture:
		zoom = clamp(zoom * e.factor, 0.3, 4.0)
	elif e is InputEventPanGesture:
		cam += e.delta * 8 / zoom

func _click(pos: Vector2) -> void:
	var best := -1
	var bd := 18.0
	for s in G.systems:
		if not Missions.known(s.id): continue
		var d := to_screen(Vector2(s.x, s.y)).distance_to(pos)
		if d < bd:
			bd = d
			best = s.id
	if best >= 0:
		selected = best
		picked.emit(best)

func _owner_col(o) -> Color:
	if o == null: return Color("#8a7f6a")
	return Color(D.factions[o].color) if D.factions.has(o) else Color("#c05050")

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#07060a"))
	# a faint background starfield, fixed to the galaxy so it moves with the view
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 260:
		var p := Vector2(rng.randf_range(-1500, 1500), rng.randf_range(-1500, 1500))
		var sp := (p - cam) * zoom * 0.3 + size / 2
		if Rect2(Vector2.ZERO, size).has_point(sp): draw_rect(Rect2(sp, Vector2.ONE), Color(1, 1, 1, 0.12 + rng.randf() * 0.2))
	# hyperlanes
	for s in G.systems:
		if not Missions.known(s.id): continue
		for n in s.lanes:
			if n < s.id and Missions.known(n): continue
			if not Missions.known(n) and not s.explored: continue
			var o: Dictionary = G.systems[n]
			var col := Color("#3a3226") if s.explored and o.explored else Color("#241e18")
			draw_line(to_screen(Vector2(s.x, s.y)), to_screen(Vector2(o.x, o.y)), col, 1.0 if zoom < 1.5 else 2.0)
	# routes of fleets, probes and colony ships
	var routes := []
	for f in G.fleets:
		if f.get("mission"): routes.append([f.mission.target, Color("#e0b050"), "➤"])
	for x in G.surveys: routes.append([x.target, Color("#6ab0d0"), "◌"])
	for x in G.expeditions: routes.append([x.target, Color("#8fc070"), "⌂"])
	var home: Dictionary = G.systems[G.homeId]
	for r in routes:
		var path = U.path(G.homeId, r[0])
		if path == null: continue
		var prev := Vector2(home.x, home.y)
		for id in path:
			var nx := Vector2(G.systems[id].x, G.systems[id].y)
			draw_dashed_line(to_screen(prev), to_screen(nx), r[1], 1.5, 5)
			prev = nx
	for t in G.threats:
		var ts: Dictionary = G.systems[t.target]
		var p := to_screen(Vector2(ts.x, ts.y))
		var pulse := 0.5 + 0.5 * sin(_t * 4)
		draw_arc(p, 16 + pulse * 4, 0, TAU, 24, Color(0.9, 0.3, 0.3, 0.5 + pulse * 0.5), 2)
	# systems
	var fs := 16
	for s in G.systems:
		if not Missions.known(s.id): continue
		var p := to_screen(Vector2(s.x, s.y))
		if p.x < -60 or p.y < -60 or p.x > size.x + 60 or p.y > size.y + 60: continue
		if s.explored:
			var st: Dictionary = D.starClasses[s.star]
			var r: float = clamp(float(st.get("size", 2)) * 1.6 + 2, 3, 9) * clamp(zoom, 0.7, 1.6)
			draw_circle(p, r + 3, Color(Color(st.color), 0.18))
			draw_circle(p, r, Color(st.color))
			if s.owner:
				draw_arc(p, r + 5, 0, TAU, 24, _owner_col(s.owner), 2)
			if s.get("guard"):
				draw_string(_font, p + Vector2(r + 4, -r), "☠" if s.guard.owner == "pirate" else "⚠", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#e06a5a"))
			if Trade.at(s.id): draw_string(_font, p + Vector2(-r - 14, -r), "⚖", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#e0b050"))
			if zoom > 0.6:
				var col: Color = _owner_col(s.owner) if s.owner else Color("#b0a488")
				draw_string(_font, p + Vector2(-40, r + 16), s.name, HORIZONTAL_ALIGNMENT_CENTER, 80, fs, col)
		else:
			draw_circle(p, 5, Color("#2a241c"))
			draw_string(_font, p + Vector2(-5, 5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#8a7f6a"))
		if s.id == selected:
			var a := _t * 1.5
			for k in 4:
				var ang := a + k * PI / 2
				draw_arc(p, 14, ang, ang + 0.9, 6, Color("#ffe0a0"), 2)
	draw_string(_font, Vector2(8, size.y - 8), "drag to pan · wheel to zoom · click a system", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#5a5040"))
