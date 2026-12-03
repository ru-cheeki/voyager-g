# Voyager — the solar system map (scenes/star_map/system_map_view.tscn), a port of js/sysmap.js: one star with its
# planets on their orbits. Sizes are to scale (real radius ratios between planets and stars), distances are compressed,
# and the stars are so much bigger than planets that only the edge of the star fits on the left.
# The star, the orbits and the background are pixel art in a small image (W × H "map pixels"), drawn K times larger;
# planets, labels and markers are drawn on top in the same pixel grid. Click a planet to pick it.
extends Control

signal picked(idx: int)

const EARTH_PX := 3        # map pixels per Earth radius
const MIN_PLANET_PX := 4   # smallest planet radius drawn (the only part not to scale)
const LIMB_X := 26         # where the star's edge sits on the centre line
const BAYER := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

var sys_id := -1
var selected := -1       # the picked planet's idx
var K := 2               # screen pixels per map pixel
var W := 200
var H := 250
var _bg: ImageTexture
var _bg_key := ""
var _font: Font

func _ready() -> void:
	_font = get_theme_default_font()
	tooltip_text = "planet"  # the real text comes from _get_tooltip
	resized.connect(queue_redraw)

func show_system(id: int, planet: int) -> void:
	sys_id = id
	selected = planet
	queue_redraw()

func _sys() -> Dictionary: return G.systems[sys_id] if sys_id >= 0 and sys_id < G.get("systems", []).size() else {}

# ---- layout (map pixels) ----
func _fit() -> void:
	K = clampi(mini(roundi(size.x / 240.0), floori(size.y / 160.0)), 1, 4)
	W = maxi(160, floori(size.x / K))
	H = maxi(120, floori(size.y / K))

func _cy() -> int: return H / 2

# Planet radius in Earth radii, fixed per planet (seeded) within its size class.
func radius_earth(s: Dictionary, p: Dictionary) -> float:
	var r: Array = D.planetSizes[p.size].radius
	var lo: float = r[0]
	var hi: float = r[1]
	if p.size == "giant":  # hot Jupiters are puffed up
		lo = 9.0 if p.temp == "hot" else 3.9
		hi = 14.0 if p.temp == "hot" else 11.0
	var rnd := RandomNumberGenerator.new()
	rnd.seed = hash("r%d-%d" % [s.id, p.idx])
	return lo + (hi - lo) * rnd.randf()

func star_radius_px(s: Dictionary) -> float: return D.starClasses[s.star].radius * D.solarRadiusInEarths * EARTH_PX

func star_center_x(s: Dictionary) -> float:
	var k = D.starClasses[s.star].get("kind")
	return 30.0 if k == "pulsar" else 40.0 if k == "blackhole" else LIMB_X - star_radius_px(s)

# Planets left to right with equal gaps between their edges: [{x, y, r}] in map pixels.
func layout(s: Dictionary) -> Array:
	var radii := []
	for p in s.planets: radii.append(maxi(MIN_PLANET_PX, roundi(radius_earth(s, p) * EARTH_PX)))
	var st: Dictionary = D.starClasses[s.star]
	var kind = st.get("kind")
	var start: float = 84.0 if kind == "blackhole" else 52.0 if kind else LIMB_X + (52.0 if st.size >= 4 else 22.0)
	var end := W - 14.0
	var used := 0.0
	for r in radii: used += r * 2
	var gap: float = max(6.0, (end - start - used) / max(1, radii.size()))
	var x := start + gap / 2
	var out := []
	for i in radii.size():
		var r: int = radii[i]
		x += r
		out.append({"x": roundi(x), "y": _cy() + roundi(sin(s.id * 3 + i * 2.1) * 18), "r": r})
		x += r + gap
	return out

# ---- the pixel-art background: starfield, orbits and the star ----
func _noise(x: float, y: float, cell: float, seed: int) -> float:
	var h := func(i: int, j: int) -> float:
		var n: int = (i * 374761393 + j * 668265263 + seed * 982451653) & 0xFFFFFFFF
		n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
		return float(n ^ (n >> 16)) / 4294967296.0
	var gx := x / cell
	var gy := y / cell
	var x0 := floori(gx)
	var y0 := floori(gy)
	var fx := gx - x0
	var fy := gy - y0
	var sx := fx * fx * (3 - 2 * fx)
	var sy := fy * fy * (3 - 2 * fy)
	return (h.call(x0, y0) * (1 - sx) + h.call(x0 + 1, y0) * sx) * (1 - sy) + (h.call(x0, y0 + 1) * (1 - sx) + h.call(x0 + 1, y0 + 1) * sx) * sy

func _dither(x: int, y: int) -> float: return BAYER[y % 4][x % 4] / 16.0

func _put(img: Image, x: int, y: int, c: Color, a: float = 1.0) -> void:
	if x < 0 or y < 0 or x >= W or y >= H: return
	if a >= 1.0: img.set_pixel(x, y, c)
	else: img.set_pixel(x, y, img.get_pixel(x, y).lerp(c, a))

func _background(s: Dictionary, lay: Array) -> ImageTexture:
	var key := "%d:%d:%d:%d" % [s.id, W, H, G.cycle]
	if key == _bg_key and _bg: return _bg
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color("#07060a"))
	var rnd := RandomNumberGenerator.new()
	rnd.seed = hash("bg%d" % s.id)
	for i in W * H / 180:
		_put(img, rnd.randi() % W, rnd.randi() % H, Color(1, 1, 1), 0.1 + rnd.randf() * 0.3)
	for pos in lay: _orbit(img, s, pos)
	var st: Dictionary = D.starClasses[s.star]
	match st.get("kind"):
		"pulsar": _pulsar(img, s, st)
		"blackhole": _black_hole(img, st)
		_: _star(img, s, st)
	_bg = ImageTexture.create_from_image(img)
	_bg_key = key
	return _bg

# Orbits are circles around the star's centre (nearly straight lines around giant stars).
func _orbit(img: Image, s: Dictionary, pos: Dictionary) -> void:
	var cx := star_center_x(s)
	var r := Vector2(pos.x - cx, pos.y - _cy()).length()
	for y in range(0, H, 3):
		var dy := y - _cy()
		if abs(dy) > r: continue
		var x := roundi(cx + sqrt(r * r - dy * dy))
		if abs(y - pos.y) > pos.r + 3: _put(img, x, y, Color("#4a4038"))

func _star(img: Image, s: Dictionary, st: Dictionary) -> void:
	var R := star_radius_px(s)
	var cx := LIMB_X - R
	var hyper: bool = st.size >= 4
	var corona := 46 if hyper else 14
	var col := Color(st.color)
	var shades := [col.lerp(Color.BLACK, 0.45), col.lerp(Color.BLACK, 0.2), col, col.lerp(Color.WHITE, 0.35)]
	for y in H:
		for x in mini(W, LIMB_X + corona + 1):
			var d := Vector2(x - cx, y - _cy()).length()
			var dither := _dither(x, y)
			if d <= R:
				# convection cells and starspots, darker towards the limb
				var n := _noise(x, y, 9 if hyper else 5, s.id) * 0.7 + _noise(x, y, 23 if hyper else 11, s.id + 7) * 0.3
				var limb: float = min(1.0, (R - d) / 10.0)
				var v := n * 0.75 + limb * 0.45 - 0.2 + (dither - 0.5) * 0.25
				_put(img, x, y, shades[clampi(floori(v * 4), 0, 3)])
			elif d - R < corona:
				# corona; a hypergiant also throws off streamers of its own atmosphere
				var k := (d - R) / corona
				if hyper: k -= (_noise(0, y, 14, s.id + 3) - 0.5) * 0.9 * (1 - k)
				if dither > k: _put(img, x, y, col if k < 0.3 else shades[1], (0.45 * (1 - k) + 0.1) if hyper else 0.3)

# Pulsar: a pinpoint with two sweeping beams. The beam angle turns each Cycle.
func _pulsar(img: Image, s: Dictionary, st: Dictionary) -> void:
	var cx := 30
	var cy := _cy()
	var col := Color(st.color)
	var ang := fmod(G.cycle * 0.9 + s.id, PI)
	for dir in [1, -1]:
		for r in range(3, 240):
			var spread := r * 0.12
			var w := -spread
			while w <= spread:
				var x := roundi(cx + dir * (cos(ang) * r - sin(ang) * w))
				var y := roundi(cy + dir * (sin(ang) * r + cos(ang) * w))
				var fade: float = 1 - r / 240.0 - absf(w) / (spread + 1) * 0.6
				if x >= 0 and y >= 0 and x < W and y < H and _dither(x, y) < fade * 0.5: _put(img, x, y, col, 0.35)
				w += 1
	for p in [[cx - 2, cy], [cx - 1, cy], [cx + 1, cy], [cx + 2, cy], [cx, cy - 2], [cx, cy + 2]]: _put(img, p[0], p[1], col)
	for dx in range(-1, 2):
		for dy in range(-1, 2): _put(img, cx + dx, cy + dy, col)
	_put(img, cx, cy, Color.WHITE)

# Black hole: a black disc, a bright photon ring and a tilted accretion disc of burning gas.
func _black_hole(img: Image, st: Dictionary) -> void:
	var cx := 40
	var cy := _cy()
	var hole := 7
	var disc := 34
	var hot := Color("#fff0c0")
	var warm := Color(st.color)
	var cool := Color("#a03818")
	var ring := func(front: bool) -> void:
		for y in range(-disc, disc + 1):
			for x in range(-disc, disc + 1):
				var d := Vector2(x, y / 0.28).length()  # flattened disc
				if d < hole + 2 or d > disc or (y > 0) != front: continue
				var t := (d - hole) / (disc - hole)
				if _dither(cx + x + 64, cy + y + 64) > 1.1 - t: continue
				_put(img, cx + x, cy + y, hot if t < 0.25 else warm if t < 0.6 else cool)
	ring.call(false)  # far side of the disc, behind the hole
	for y in range(-hole - 2, hole + 3):
		for x in range(-hole - 2, hole + 3):
			var d := Vector2(x, y).length()
			if d <= hole: _put(img, cx + x, cy + y, Color.BLACK)
			elif d <= hole + 1.5: _put(img, cx + x, cy + y, hot)
	ring.call(true)  # near side, in front

# ---- drawing ----
func _origin() -> Vector2: return ((size - Vector2(W, H) * K) / 2).floor()
func _sp(x: float, y: float) -> Vector2: return _origin() + Vector2(x, y) * K

func _brackets(pos: Dictionary, half: float, col: Color) -> void:
	var L := 3
	for sg in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var c := Vector2(pos.x + sg.x * half, pos.y + sg.y * half)
		draw_rect(Rect2(_sp(min(c.x, c.x - sg.x * L), c.y), Vector2(L, 1) * K), col)
		draw_rect(Rect2(_sp(c.x, min(c.y, c.y - sg.y * L)), Vector2(1, L) * K), col)

func _text(x: float, y: float, t: String, col: Color, fs: int = 16, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var p := _sp(x, y)
	if align == HORIZONTAL_ALIGNMENT_CENTER: draw_string(_font, p - Vector2(100, 0), t, align, 200, fs, col)
	else: draw_string(_font, p, t, align, -1, fs, col)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#07060a"))
	var s := _sys()
	if s.is_empty(): return
	_fit()
	if not s.explored:
		draw_string(_font, Vector2(0, size.y / 2), "? Uncharted. Send a survey probe to see its star and planets.", HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color("#8a7f6a"))
		return
	var lay := layout(s)
	draw_texture_rect(_background(s, lay), Rect2(_origin(), Vector2(W, H) * K), false)
	var owner_col: Color = Color(D.factions[s.owner].color) if s.owner else Color("#a89a80")
	var post = Trade.at(s.id)
	for i in s.planets.size():
		var p: Dictionary = s.planets[i]
		var pos: Dictionary = lay[i]
		var tex := Art.planet(p, "%d-%d" % [s.id, p.idx], pos.r * 2 + 2)
		var tsz := tex.get_size() * K
		draw_texture_rect(tex, Rect2(_sp(pos.x, pos.y) - tsz / 2, tsz), false)
		var half: float = pos.r + 4
		var colony = p.get("colony")
		if colony and s.owner:
			_brackets(pos, half, owner_col)
			# a little station above planets with orbital buildings
			var orbital := false
			for k in colony.orbit: if colony.orbit[k] > 0: orbital = true
			if orbital:
				draw_rect(Rect2(_sp(pos.x - 4, pos.y - half - 5), Vector2(9, 1) * K), owner_col)
				draw_rect(Rect2(_sp(pos.x - 1, pos.y - half - 7), Vector2(3, 3) * K), owner_col)
		if p.idx == selected: _brackets(pos, half + 3, Color("#f0e8d0"))
		if post and post.planet == p.idx:  # the trading post's planet
			_text(pos.x + half + 9, pos.y - half - 1, "⚖", Color("#f0c860") if Trade.is_open(post) else Color("#706050"), 20)
		var fy: float = pos.y + half + 4
		_text(pos.x, fy + 14.0 / K, U.roman(p.idx), owner_col if colony and s.owner else Color("#a89a80"))
		var hab: Dictionary = D.habitability[str(int(p.hab))]
		var n := int(p.hab)  # habitability pips, one per point
		for k in n: draw_rect(Rect2(_sp(pos.x - n * 1.5 + k * 3, fy + 22.0 / K), Vector2(2, 2) * K), Color(hab.color))
	var kind = D.starClasses[s.star].get("kind")
	var note := "BLACK HOLE AND DISC ENLARGED · DISTANCES NOT TO SCALE" if kind == "blackhole" else "PULSAR ENLARGED · DISTANCES NOT TO SCALE" if kind == "pulsar" else "SIZES TO SCALE · DISTANCES NOT"
	draw_string(_font, Vector2(8, size.y - 26), note, HORIZONTAL_ALIGNMENT_LEFT, size.x - 16, 16, Color("#5a5040"))
	draw_string(_font, Vector2(8, size.y - 8), "Hot worlds orbit close, frozen ones far out. Click a planet.", HORIZONTAL_ALIGNMENT_LEFT, size.x - 16, 16, Color("#5a5040"))
	# a guard (monster lair or alien garrison) waits at the jump point
	var g = Missions.guard(s)
	if g:
		var jx := W - 22.0
		var jy := 18.0
		var gc := Color(D.factions[g.owner].color)
		_text(jx, jy - 4, "JUMP", Color("#5a5040"), 14)
		for i in g.ships.size():
			var f := _sp(jx - 8 + (i % 3) * 6, jy + floori(i / 3.0) * 5)
			draw_rect(Rect2(f, Vector2(4, 1) * K), gc)
			draw_rect(Rect2(f + Vector2(0, 1) * K, Vector2(2, 1) * K), gc)
			draw_rect(Rect2(f + Vector2(0, 2) * K, Vector2(1, 1) * K), gc)
		_text(jx, jy + 16 + 14.0 / K, "%d HOSTILE" % g.ships.size(), gc, 14)

# ---- input ----
func _hit(at: Vector2) -> int:
	var s := _sys()
	if s.is_empty() or not s.explored: return -1
	var m := (at - _origin()) / K
	var lay := layout(s)
	var best := -1
	var bd := INF
	for i in s.planets.size():
		var d := Vector2(lay[i].x, lay[i].y).distance_to(m)
		if d < lay[i].r + 10 and d < bd:
			bd = d
			best = s.planets[i].idx
	return best

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var idx := _hit(e.position)
		if idx >= 0: picked.emit(idx)
		accept_event()
	elif e is InputEventMouseMotion:
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if _hit(e.position) >= 0 else CURSOR_ARROW

func _get_tooltip(at: Vector2) -> String:
	var idx := _hit(at)
	if idx < 0: return ""
	var s := _sys()
	for p in s.planets:
		if p.idx == idx: return "%s\n%s" % [Colonies.planet_name(s, p), Planets.label(p)]
	return ""
