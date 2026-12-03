# Voyager — the 3D star map (scenes/star_map/star_map_3d.tscn), used for galaxies made in 3D (Galaxy.is_3d(); older
# flat saves keep the 2D view, star_map_view.gd). The galaxy is a thick disc: each known system is a star_light scene
# (a flickering light with its markers) at its place in space, joined by hyperlanes. Height lines (a toggle in the
# corner, off by default, remembered in the settings) drop from every star to
# the galactic plane, so you can see how far above or below it lies. Same API as the 2D view: picked(id), selected,
# center_on(id).
# Drag to pan, right-drag (or Shift+drag) to turn the view, wheel or pinch to zoom, click a star to select it.
extends Control

signal picked(id: int)

const STAR := preload("res://scenes/star_map/star_light.tscn")
const SCALE := 0.05          # metres per map unit: a 160-unit chunk is 8 m
const PICK_PX := 20.0

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

var selected := -1:
	set(v):
		if v != selected: _dirty = true
		selected = v
var target := Vector3.ZERO     # the point the camera turns around
var _goal := Vector3.ZERO
var yaw := 0.5
var pitch := 0.8               # radians above the galactic plane (negative: below it)
const PITCH_MAX := 1.4835         # 85°: turn from 85° below the plane to 85° above it
var dist := 26.0
var _stars := {}               # system id → star_light node
var _dirty := true
var _t := 0.0
var _drag := 0                 # 0 none, 1 pan, 2 turn
var _moved := 0.0
var _lines_mat: StandardMaterial3D

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#07060a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#30281e")
	env.ambient_light_energy = 0.25
	# no post-process glow: in the Compatibility renderer it lifts the whole dark sky. Each star's additive halo glows instead.
	%Camera.environment = env
	%Camera.fov = 50
	%Camera.near = 0.05
	%Camera.far = 1500
	_lines_mat = StandardMaterial3D.new()
	_lines_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lines_mat.vertex_color_use_as_albedo = true
	_lines_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_backdrop()
	%HeightLines.button_pressed = UI.cfg.get_value("map", "height_lines", false)
	%HeightLines.toggled.connect(func(on):
		UI.cfg.set_value("map", "height_lines", on)
		UI.save_cfg()
		_dirty = true)
	UI.redraw.connect(func(): _dirty = true)
	visibility_changed.connect(func(): _dirty = true)
	%Hint.text = "drag to pan · right-drag or Shift+drag to turn · wheel to zoom · click a star"

# Godot is Y-up: the galactic plane (map x, y) is the XZ plane, and height above it (map z) is Y.
func world(s: Dictionary) -> Vector3: return Vector3(s.x, s.get("z", 0), s.y) * SCALE

func center_on(id: int) -> void:
	if id >= 0 and id < G.systems.size(): _goal = world(G.systems[id])

func _process(delta: float) -> void:
	if not is_visible_in_tree() or G.is_empty(): return
	_t += delta
	if _dirty: _sync()
	target = target.lerp(_goal, min(1.0, delta * 6.0))
	var off := Vector3(cos(pitch) * sin(yaw), sin(pitch), cos(pitch) * cos(yaw)) * dist
	%Camera.position = target + off
	%Camera.look_at(target, Vector3.UP)
	%Backdrop.position = %Camera.position
	for id in _stars: _stars[id].flicker(_t, id == selected)

# ---- building the scene from the game ----
func _sync() -> void:
	_dirty = false
	# a new game reuses system ids: start over when a star no longer matches its system
	for id in _stars.keys():
		if id >= G.systems.size() or G.systems[id].name != _stars[id].sys_name:
			for n in _stars.values(): n.queue_free()
			_stars.clear()
			break
	var threats := {}
	for th in G.threats: threats[th.target] = true
	for s in G.systems:
		if not Missions.known(s.id): continue
		var n = _stars.get(s.id)
		if n == null:
			n = STAR.instantiate()
			%Stars.add_child(n)
			_stars[s.id] = n
		n.position = world(s)
		n.show_system(s, _owner_col(s.owner))
		n.threatened = threats.has(s.id)
	_lines()

func _owner_col(o) -> Color:
	if o == null: return Color("#8a7f6a")
	return Kit.C_WARN if o == "player" else Color(D.factions[o].color)

func _lines() -> void:
	var m := ImmediateMesh.new()
	m.surface_begin(Mesh.PRIMITIVE_LINES, _lines_mat)
	var seg := func(a: Vector3, b: Vector3, c: Color) -> void:
		m.surface_set_color(c)
		m.surface_add_vertex(a)
		m.surface_set_color(c)
		m.surface_add_vertex(b)
	# hyperlanes, as on the 2D map
	for s in G.systems:
		if not Missions.known(s.id): continue
		for n in s.lanes:
			if n < s.id and Missions.known(n): continue
			if not Missions.known(n) and not s.explored: continue
			var o: Dictionary = G.systems[n]
			seg.call(world(s), world(o), Color(0.55, 0.46, 0.33, 0.55) if s.explored and o.explored else Color(0.35, 0.3, 0.24, 0.35))
	# height lines down to the galactic plane, with a little cross where they meet it (when switched on)
	for s in G.systems:
		if not %HeightLines.button_pressed or not Missions.known(s.id): continue
		var p := world(s)
		var b := Vector3(p.x, 0, p.z)
		var c := Color(0.45, 0.4, 0.5, 0.22)
		seg.call(p, b, c)
		seg.call(b - Vector3(0.12, 0, 0), b + Vector3(0.12, 0, 0), c)
		seg.call(b - Vector3(0, 0, 0.12), b + Vector3(0, 0, 0.12), c)
	# routes of fleets, probes and colony ships, dashed
	var routes := []
	for f in G.fleets:
		if f.get("mission"): routes.append([f.mission.target, Color("#e0b050")])
	for x in G.surveys: routes.append([x.target, Color("#6ab0d0")])
	for x in G.expeditions: routes.append([x.target, Color("#8fc070")])
	for r in routes:
		var path = U.path(G.homeId, r[0])
		if path == null: continue
		var prev := world(G.systems[G.homeId])
		for id in path:
			var nx := world(G.systems[id])
			var steps := maxi(2, int(prev.distance_to(nx) / 0.25))
			for k in range(0, steps, 2):
				seg.call(prev.lerp(nx, float(k) / steps), prev.lerp(nx, float(k + 1) / steps), r[1])
			prev = nx
	m.surface_end()
	%Lines.mesh = m

# Faint stars far away in every direction (they move with the camera, so they stay at infinity).
func _backdrop() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	var m := ArrayMesh.new()
	var pts := PackedVector3Array()
	var cols := PackedColorArray()
	for i in 1800:
		var v := Vector3(rnd.randfn(), rnd.randfn() * 0.45, rnd.randfn()).normalized() * 600.0  # denser along the disc
		pts.append(v)
		var b := rnd.randf_range(0.15, 0.5)
		cols.append(Color(b, b * 0.95, b * 0.9))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	arr[Mesh.ARRAY_COLOR] = cols
	m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arr)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.use_point_size = true
	mat.point_size = 1.5
	m.surface_set_material(0, mat)
	%Backdrop.mesh = m

# ---- input ----
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			if e.pressed:
				_drag = 2 if e.button_index == MOUSE_BUTTON_RIGHT or (e.button_index == MOUSE_BUTTON_LEFT and e.shift_pressed) else 1
				_moved = 0.0
			else:
				if e.button_index == MOUSE_BUTTON_LEFT and _moved < 6: _click(e.position)
				_drag = 0
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			dist = clamp(dist * (1 / 1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.12), 3.0, 140.0)
		accept_event()
	elif e is InputEventMouseMotion and _drag:
		_moved += e.relative.length()
		if _drag == 2:
			yaw -= e.relative.x * 0.008
			pitch = clamp(pitch + e.relative.y * 0.006, -PITCH_MAX, PITCH_MAX)
		else:
			_pan(e.relative)
		accept_event()
	elif e is InputEventMagnifyGesture:
		dist = clamp(dist / e.factor, 3.0, 140.0)
	elif e is InputEventPanGesture:
		_pan(-e.delta * 8)

func _pan(rel: Vector2) -> void:
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
	var k := dist * 0.0022
	target += (-right * rel.x + fwd * rel.y) * k
	_goal = target

func _click(pos: Vector2) -> void:
	var best := -1
	var bd := PICK_PX
	for id in _stars:
		var p: Vector3 = _stars[id].global_position
		if %Camera.is_position_behind(p): continue
		var d: float = %Camera.unproject_position(p).distance_to(pos)
		if d < bd:
			bd = d
			best = id
	if best >= 0: picked.emit(best)
