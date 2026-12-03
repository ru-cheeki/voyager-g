# Voyager — one star on the 3D star map (scenes/star_map/star_light.tscn). The star is a real light source: an
# OmniLight3D in its class colour that lights the dust drifting around it, with a glowing core and halo. It flickers
# by its size: dwarfs twinkle fast and shallow, giants breathe slowly and deeply, a hypergiant heaves; a pulsar blinks
# and a black hole only glows faintly from its disc. Also its name, owner ring, guard and trading post markers, the
# threat warning and the selection.
extends Node3D

# Flicker by star size (DATA.starClasses[].size, 1–4): [cycles per second, depth].
const FLICKER := {1: [4.5, 0.32], 2: [2.2, 0.2], 3: [0.9, 0.24], 4: [0.3, 0.38]}

var sys_id := -1
var sys_name := ""
var explored := false
var threatened := false
var _freq := 1.0
var _amp := 0.2
var _phase := 0.0
var _energy := 1.0
var _halo := 1.0
var _kind = null
var _halo_mat: StandardMaterial3D

static var _glow: ImageTexture
static var _ring: ImageTexture
static var _dust_mat: StandardMaterial3D
static var _dust_mesh: SphereMesh
static var _font: Font

static func glow_tex() -> ImageTexture:
	if _glow: return _glow
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d := Vector2(x + 0.5 - n / 2.0, y + 0.5 - n / 2.0).length() / (n / 2.0)
			var a: float = clamp(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	_glow = ImageTexture.create_from_image(img)
	return _glow

static func ring_tex() -> ImageTexture:
	if _ring: return _ring
	var n := 48
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d := Vector2(x + 0.5 - n / 2.0, y + 0.5 - n / 2.0).length()
			if d > n / 2.0 - 5 and d < n / 2.0 - 2: img.set_pixel(x, y, Color.WHITE)
	_ring = ImageTexture.create_from_image(img)
	return _ring

static func font() -> Font:
	if not _font: _font = load("res://theme/voyager.tres").default_font
	return _font

func _ready() -> void:
	for l in [%Name, %Guard, %Trade]: l.font = font()
	for sp in [%Ring, %Mark, %Threat]: sp.texture = ring_tex()
	%Core.mesh = SphereMesh.new()
	var cm := StandardMaterial3D.new()
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	%Core.material_override = cm
	%Halo.mesh = QuadMesh.new()
	_halo_mat = StandardMaterial3D.new()
	_halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_halo_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_halo_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_halo_mat.albedo_texture = glow_tex()
	_halo_mat.no_depth_test = false
	%Halo.material_override = _halo_mat

func show_system(s: Dictionary, owner_col: Color) -> void:
	sys_id = s.id
	sys_name = s.name
	explored = s.explored
	var rnd := RandomNumberGenerator.new()
	rnd.seed = hash("flicker%d" % s.id)
	_phase = rnd.randf() * TAU
	var lit: bool = explored
	%Light.visible = lit
	%Halo.visible = lit
	%Dust.visible = lit
	%Name.text = s.name if explored else "?"
	%Name.modulate = owner_col if s.owner else (Color("#b0a488") if explored else Color("#8a7f6a"))
	%Ring.visible = s.owner != null
	%Ring.modulate = owner_col
	var g = s.get("guard")
	%Guard.visible = explored and g != null
	if %Guard.visible: %Guard.text = "☠" if g.owner == "pirate" else "⚠"
	%Trade.visible = explored and Trade.at(s.id) != null
	var core := %Core.mesh as SphereMesh
	var core_mat := %Core.material_override as StandardMaterial3D
	if not lit:
		core.radius = 0.08
		core.height = 0.16
		core_mat.albedo_color = Color("#5a5040")
		return
	var st: Dictionary = DB.D.starClasses[s.star]
	var col := Color(st.color)
	var size: int = clampi(int(st.get("size", 2)), 1, 4)
	_kind = st.get("kind")
	var r := 0.1 + size * 0.06
	if _kind in ["pulsar", "blackhole"]: r = 0.08
	core.radius = r
	core.height = r * 2
	core_mat.albedo_color = Color.BLACK if _kind == "blackhole" else col.lerp(Color.WHITE, 0.45)
	_halo = r * (12.0 if _kind != "blackhole" else 7.0)
	_halo_mat.albedo_color = col
	%Light.light_color = col
	%Light.omni_range = 1.6 + size * 0.9
	_energy = (0.5 + size * 0.45) * (0.35 if _kind == "blackhole" else 1.0)
	var f: Array = FLICKER[size]
	_freq = f[0] * rnd.randf_range(0.8, 1.25)
	_amp = f[1]
	if _kind == "pulsar": _freq = 2.6
	_dust(s, rnd, %Light.omni_range)

# One grain of dust per planet, on its orbit: hot worlds close to the star, frozen ones far out, all near the star's
# own plane. A grain's size follows its planet's size class.
const GRAIN := {"dwarf": 0.7, "average": 1.0, "large": 1.25, "giant": 1.7}

func _dust(s: Dictionary, rnd: RandomNumberGenerator, reach: float) -> void:
	if not _dust_mesh:
		_dust_mesh = SphereMesh.new()
		_dust_mesh.radius = 0.022
		_dust_mesh.height = 0.044
		_dust_mesh.radial_segments = 6
		_dust_mesh.rings = 3
		_dust_mat = StandardMaterial3D.new()
		_dust_mat.albedo_color = Color("#a89880")
		_dust_mat.roughness = 1.0
		_dust_mesh.material = _dust_mat
	var n: int = s.planets.size()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _dust_mesh
	mm.instance_count = n
	for i in n:
		var p: Dictionary = s.planets[i]
		var orbit: float = 0.45 + (i + 0.5) / maxf(1.0, n) * reach * 0.55
		var ang := rnd.randf() * TAU
		var pos := Vector3(cos(ang) * orbit, rnd.randf_range(-0.06, 0.06) * orbit, sin(ang) * orbit)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * GRAIN.get(p.size, 1.0)), pos))
	%Dust.multimesh = mm

func flicker(t: float, selected: bool) -> void:
	%Mark.visible = selected
	if selected: %Mark.scale = Vector3.ONE * (1.0 + 0.12 * sin(t * 4.0))
	%Threat.visible = threatened
	if threatened: %Threat.modulate.a = 0.5 + 0.5 * sin(t * 4.0)
	if not explored: return
	var f: float
	if _kind == "pulsar":
		f = 0.35 + 1.6 * pow(max(0.0, sin(t * _freq * TAU + _phase)), 12)
	else:
		var w := t * _freq * TAU + _phase
		f = 1.0 + _amp * (sin(w) * 0.6 + sin(w * 2.73 + 1.3) * 0.3 + sin(w * 5.1 + 0.4) * 0.1)
	%Light.light_energy = _energy * f
	_halo_mat.albedo_color.a = clamp(0.8 * f, 0.0, 1.0)
	%Halo.scale = Vector3.ONE * _halo * (0.85 + 0.15 * f)
