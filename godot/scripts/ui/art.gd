# Voyager — pixel art (js/sprites.js): procedural planets and stars, ship sprites recoloured from grey templates
# (assets/ships, made by tools/shipart/render.py), building icons, and simple officer portraits.
# Everything returns an ImageTexture, cached.
extends Node

var D: Dictionary:
	get: return DB.D

var cache := {}
const BAYER := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]

func _tex(img: Image) -> ImageTexture: return ImageTexture.create_from_image(img)
func _rng(key: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash(key)
	return r
func _grid_noise(rnd: RandomNumberGenerator, g: int) -> Array:
	var grid := []
	for i in g * g: grid.append(rnd.randf())
	return grid
func _noise(grid: Array, g: int, size: float, x: float, y: float) -> float:
	var gx := (x / size) * (g - 1)
	var gy := (y / size) * (g - 1)
	var x0 := floori(gx)
	var y0 := floori(gy)
	var fx := gx - x0
	var fy := gy - y0
	var v := func(i: int, j: int) -> float: return grid[mini(g - 1, j) * g + mini(g - 1, i)]
	return (v.call(x0, y0) * (1 - fx) + v.call(x0 + 1, y0) * fx) * (1 - fy) + (v.call(x0, y0 + 1) * (1 - fx) + v.call(x0 + 1, y0 + 1) * fx) * fy

# A planet: dithered sphere in its class palette (bands for gas giants).
func planet(p: Dictionary, seed_key: String, px: int = 0) -> ImageTexture:
	var size: int = px if px else int(D.planetSizes[p.size].sprite)
	var key := "p:%s:%d:%s" % [Planets.class_key(p), size, seed_key]
	if cache.has(key): return cache[key]
	var pal: Array = Planets.cls(p).palette.map(func(h): return Color(h))
	var rnd := _rng(key)
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var r := size / 2.0 - 1
	var grid := _grid_noise(rnd, 6)
	var banded: bool = p.comp == "gas"
	for y in size:
		for x in size:
			var dx := (x + 0.5 - size / 2.0) / r
			var dy := (y + 0.5 - size / 2.0) / r
			var d2 := dx * dx + dy * dy
			if d2 > 1: continue
			var z := sqrt(1 - d2)
			var light := -dx * 0.55 - dy * 0.45 + z * 0.7
			var n: float = (sin(dy * 9 + _noise(grid, 6, size, x, y) * 3) * 0.5 + 0.5) if banded else _noise(grid, 6, size, x, y)
			var v: float = light * 0.75 + n * 0.45 - 0.1 + (BAYER[y % 4][x % 4] / 16.0 - 0.5) * 0.25
			var idx := clampi(floori(v * 4), 0, 3)
			if d2 > 0.86: idx = maxi(0, idx - 1)
			img.set_pixel(x, y, pal[idx])
	cache[key] = _tex(img)
	return cache[key]

func _mix(a: Color, b: Color, t: float) -> Color: return a.lerp(b, t)

# A star portrait, 32×32: a glowing disc by class; white dwarf, pulsar and black hole drawn specially.
func star(cls: String, seed_key: String) -> ImageTexture:
	var key := "st:%s:%s" % [cls, seed_key]
	if cache.has(key): return cache[key]
	var st: Dictionary = D.starClasses[cls]
	var col := Color(st.color)
	var S := 32
	var c := S / 2.0
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	var rnd := _rng(key)
	var px := func(x: int, y: int, cc: Color, alpha: float = 1.0) -> void:
		if x < 0 or y < 0 or x >= S or y >= S: return
		var base := img.get_pixel(x, y)
		img.set_pixel(x, y, base.blend(Color(cc, alpha)))
	var dith := func(x: int, y: int) -> float: return BAYER[posmod(y, 4)][posmod(x, 4)] / 16.0
	var glow := func(r0: float, r1: float, cc: Color, strength: float) -> void:
		for y in S:
			for x in S:
				var d := Vector2(x + 0.5 - c, y + 0.5 - c).length()
				if d <= r0 or d > r1: continue
				var k := 1 - (d - r0) / (r1 - r0)
				if dith.call(x, y) < k * strength: px.call(x, y, cc, 0.35 + 0.5 * k)
	var kind: String = st.get("kind", "")
	if kind == "blackhole":
		var hot := Color("#fff0c0")
		var cool := Color("#a03818")
		var disc := func(front: bool) -> void:
			for y in range(-14, 15):
				for x in range(-15, 16):
					var d := Vector2(x, y / 0.32).length()
					if d < 6 or d > 15 or (y > 0) != front: continue
					var t := (d - 6) / 9.0
					if dith.call(x + 64, y + 64) > 1.15 - t: continue
					px.call(int(c) + x, int(c) + y, hot if t < 0.25 else (col if t < 0.6 else cool))
		disc.call(false)
		for y in range(-7, 8):
			for x in range(-7, 8):
				var d := Vector2(x, y).length()
				if d <= 5: px.call(int(c) + x, int(c) + y, Color.BLACK)
				elif d <= 6.2: px.call(int(c) + x, int(c) + y, hot)
		disc.call(true)
	elif kind == "pulsar":
		var ang := -0.8 + rnd.randf() * 0.3
		for dir in [1, -1]:
			for r in range(2, 22):
				var spread := r * 0.18
				var w := -spread
				while w <= spread:
					var x := int(round(c + dir * (cos(ang) * r - sin(ang) * w)))
					var y := int(round(c + dir * (sin(ang) * r + cos(ang) * w)))
					var fade: float = 1 - r / 22.0 - abs(w) / (spread + 1) * 0.5
					if dith.call(x, y) < fade: px.call(x, y, col, 0.6)
					w += 0.7
		glow.call(1.5, 6, col, 0.9)
		for o in [[0, 0], [-1, 0], [1, 0], [0, -1], [0, 1]]:
			px.call(int(c) - 1 + o[0], int(c) - 1 + o[1], col if (o[0] or o[1]) else Color.WHITE)
	else:
		var R: float = {"O": 13, "B": 12, "A": 11, "F": 10, "G": 10, "K": 9, "M": 7, "H": 15.5, "D": 3}.get(cls, 9)
		var shades := [_mix(col, Color.BLACK, 0.5), _mix(col, Color.BLACK, 0.22), col, _mix(col, Color.WHITE, 0.45)]
		glow.call(R, min(15.5, R + (6 if cls == "D" else 4)), col, 1.0 if cls == "D" else 0.8)
		var grid := _grid_noise(rnd, 7)
		for y in S:
			for x in S:
				var d := Vector2(x + 0.5 - c, y + 0.5 - c).length()
				if d > R: continue
				var limb := sqrt(max(0.0, 1 - (d / R) * (d / R)))
				var v: float = limb * 0.75 + _noise(grid, 7, S, x, y) * (0.1 if cls == "D" else 0.45) - 0.05 + (dith.call(x, y) - 0.5) * 0.25
				if cls == "D": v += 0.35
				img.set_pixel(x, y, shades[clampi(floori(v * 4), 0, 3)])
	cache[key] = _tex(img)
	return cache[key]

# ---------- ship sprites: grey templates recoloured with a faction palette ----------
const RAMPS := {"hull": 7, "metal": 6, "accent": 5, "glass": 6, "glow": 2, "void": 1, "halo": 2, "outline": 1}
const GREYS := {4: ["void", 0], 8: ["outline", 0], 14: ["glass", 0], 17: ["metal", 0], 25: ["hull", 0], 30: ["glass", 1], 31: ["accent", 0], 35: ["metal", 1], 50: ["glass", 2], 52: ["hull", 1], 55: ["metal", 2], 56: ["accent", 1], 78: ["glass", 3], 81: ["metal", 3], 82: ["hull", 2], 84: ["accent", 2], 89: ["halo", 1], 114: ["metal", 4], 115: ["accent", 3], 117: ["hull", 3], 141: ["glass", 4], 146: ["metal", 5], 151: ["accent", 4], 154: ["halo", 0], 157: ["hull", 4], 189: ["glow", 0], 199: ["hull", 5], 208: ["glass", 5], 220: ["glow", 1], 226: ["hull", 6]}
const KEY_POINT := {"hull": 5, "metal": 3, "accent": 3, "glass": 4, "glow": 0, "halo": 0, "void": 0, "outline": 0}
const SHIP_DEFAULTS := {"void": "#050404", "outline": "#0a0807"}

func _ramp(mat: String, base: Color, n: int) -> Array:
	var k: int = mini(n - 1, KEY_POINT.get(mat, 0))
	var out := []
	for i in n:
		var t := 0.0
		var to := base
		if mat == "halo":
			t = i * 0.45
			to = Color8(40, 8, 4)
		elif i < k:
			t = float(k - i) / k * 0.88
			to = Color.BLACK
		elif i > k:
			t = float(i - k) / max(1, n - 1 - k) * 0.45
			to = Color.WHITE
		out.append(base.lerp(to, t))
	return out

func ship_palette_key(type: String, owner: String) -> String:
	if D.shipTypes.has(type) and D.shipTypes[type].get("monster"): return "monster"
	return owner if D.shipPalettes.has(owner) else "player"

func ship_tpl_name(type: String, variant: int = 0) -> String:
	var n := "%s_%d" % [type, variant + 1] if variant > 0 else type
	return n if ResourceLoader.exists("res://assets/ships/%s.png" % n) else type

# The sprite of a ship type (and design variant) for an owner (faction).
func ship(type: String, owner: String = "player", variant: int = 0) -> Texture2D:
	var name := ship_tpl_name(type, variant)
	var pal_key := ship_palette_key(type, owner)
	var key := name + "|" + pal_key
	if cache.has(key): return cache[key]
	var path := "res://assets/ships/%s.png" % name
	if not ResourceLoader.exists(path): return null
	var src: Image = load(path).get_image()
	src.convert(Image.FORMAT_RGBA8)
	var pal: Dictionary = D.shipPalettes[pal_key]
	var ramps := {}
	for mat in RAMPS: ramps[mat] = _ramp(mat, Color(pal.get(mat, SHIP_DEFAULTS.get(mat, "#808080"))), RAMPS[mat])
	var img := Image.create(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8)
	for y in src.get_height():
		for x in src.get_width():
			var c := src.get_pixel(x, y)
			if c.a8 == 0: continue
			var m = GREYS.get(c.r8)
			var out: Color = ramps[m[0]][m[1]] if m else c
			out.a = c.a
			img.set_pixel(x, y, out)
	cache[key] = _tex(img)
	return cache[key]

func set_player_color(mat: String, hex: String) -> void:
	D.shipPalettes.player[mat] = hex
	for k in cache.keys():
		if k.ends_with("|player"): cache.erase(k)

# ---------- 12×12 building icons ----------
const BUILDING_PAL := {"k": "#14100c", "=": "#9a8c78", "#": "#4e443a", "o": "#e07030", "y": "#f0d060", "w": "#f4ecd8", "b": "#4f8fb8", "g": "#6f9a3c", "p": "#9a6cc8", "r": "#b03030"}
const BUILDING_ART := {
	"mine": [".....kk.....", "....k==k....", "....k==k....", "...k====k...", "...k#==#k...", "..k##==##k..", "..k#.==.#k..", ".k#..==..#k.", ".k#..oo..#k.", "kkkkkookkkkk", "#=#=#oo=#=#=", "############"],
	"drill": ["...kkkkkk...", "...k====k...", "...k====k...", "....k==k....", "....k==k....", ".....kk.....", ".....==.....", ".kk..==..kk.", "kpk..==..kpk", "kppk.oo.kppk", "kpppkookpppk", "############"],
	"harvester": ["....kkkk....", "..kkbbbbkk..", ".kb..gg..bk.", ".kb.g..g.bk.", "kb...gg...bk", "kb.gggggg.bk", "kb..g.g.g.bk", "kbgggggggbbk", "kkkkkkkkkkkk", "k=#=#=#=#=#k", "k##########k", "............"],
	"collector": [".k........k.", ".k=kkkkkk=k.", "..k======k..", "...k#==#k...", "....k##k....", ".....==.....", ".....==.....", "....g==g....", ".....gg.....", "bbbbbbbbbbbb", "gbbbbggbbbbg", "bbggbbbbggbb"],
	"miningfleet": ["............", ".kk.....kk..", "k=ok...k=ok.", ".kk.....kk..", "....kk......", "...k=ok.....", "....kk......", ".....k......", "....kpk..kk.", "...kpppk.kpk", "..kpppppkppk", ".kkkkkkkkkkk"],
	"refinery": [".kk.........", ".k=k........", ".k=k....kk..", ".k=k...k=k..", "kk=kkkkk==k.", "k=====k===k.", "k=y=y=k=y=k.", "k=====k===k.", "k#y#y#k#y#k.", "k#########k.", "kkkkkkkkkkk.", "............"],
	"chemplant": ["...kkk......", "..k===k.kkk.", "..k=g=k.k=k.", "..kgggk.k=k.", "..kgggk.k=k.", "..kgggk.kgk.", "..k===k.kgk.", "..kk=kkkkkk.", "...k=====k..", "...k#####k..", ".kkkkkkkkkk.", "............"],
	"fusion": ["....kkkk....", "..kk====kk..", ".k==yyyy==k.", ".k=yywwyy=k.", "k=yywwwwyy=k", "k=yywwwwyy=k", ".k=yywwyy=k.", ".k==yyyy==k.", "..kk====kk..", "...k#kk#k...", "..kk#kk#kk..", ".kkkkkkkkkk."],
	"solar": ["............", "kkkkk..kkkkk", "kbwbk..kbwbk", "kbbbkkkkbbbk", "kbbbk==kbbbk", "kbbbkkkkbbbk", "kbbbk..kbbbk", "kkkkk..kkkkk", ".....kk.....", "....kook....", ".....kk.....", "............"],
	"dome": ["............", "....kkkk....", "..kkbwbbkk..", ".kbwbbbbbbk.", ".kbbbbbbbbk.", "kbbbyb#ybbbk", "kbby##y#ybbk", "kkkkkkkkkkkk", "k=#=#=#=#=#k", "kkkkkkkkkkkk", "............", "............"],
	"ring": ["...kkkkkk...", "..k=y==y=k..", ".k=kkkkkk=k.", "k=k......k=k", "ky=..kk..=yk", "k=..k==k..=k", "k=..k==k..=k", "ky=..kk..=yk", "k=k......k=k", ".k=kkkkkk=k.", "..k=y==y=k..", "...kkkkkk..."],
	"cogitator": ["kkkkkkkkkkkk", "k==========k", "k=g=b======k", "kkkkkkkkkkkk", "k==========k", "k=b=g=g====k", "kkkkkkkkkkkk", "k==========k", "k=g=b======k", "kkkkkkkkkkkk", ".k#......#k.", "............"],
	"lab": ["....kkkk....", ".....kk.....", ".....k=k....", ".....k=k....", "....k==pk...", "...kpppppk..", "..kpppwpppk.", "..kppppwppk.", ".kpppppppppk", ".kpppppppppk", "..kkkkkkkkk.", "............"],
	"shipyard": ["k..........k", "k=kkkkkkkk=k", "k=........=k", "k=..kkk...=k", "k=.k=o=kk.=k", "k=k=====wk=k", "k=.k===kk.=k", "k=..kkk...=k", "k=........=k", "k=kkkkkkkk=k", "k..........k", "............"],
	"finance": [".yyy....kk..", "yywyy..k==k.", ".yyy...k=yk.", "..kk...k==k.", ".k==k..k=yk.", ".k=yk.kk==k.", ".k==kk=k=yk.", ".k=yk=yk==k.", ".k==k==k=yk.", "kk=yk=yk==kk", "############", "............"],
	"bastion": [".k.k.k.k.k..", ".kkkkkkkkk..", ".k=======k..", ".k=kk=kk=k..", ".k=======k..", ".k==rrr==k..", ".k=r###r=k..", ".k=r###r=k..", "kk=======kk.", "k#########k.", "kkkkkkkkkkk.", "............"],
	"dyson": ["...k=#=#k...", "..#k.kk.k#..", ".=.kyyyyk.=.", "k.kyywwyyk.k", "=kyywwwwyyk=", "#kywwwwwwyk#", "#kywwwwwwyk#", "=kyywwwwyyk=", "k.kyywwyyk.k", ".=.kyyyyk.=.", "..#k.kk.k#..", "...k=#=#k..."],
	"platform": ["............", "........kk..", ".......kwk..", "......k=k...", "...kkk=k....", "..k===kk....", ".k=rr===k...", ".k=rr====kkk", "..k========k", "...kkkkkkkk.", "....k....k..", "............"],
}
func building(key: String) -> ImageTexture:
	var k := "b:" + key
	if cache.has(k): return cache[k]
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	var art: Array = BUILDING_ART.get(key, [])
	for y in art.size():
		for x in art[y].length():
			var ch: String = art[y][x]
			if ch != ".": img.set_pixel(x, y, Color(BUILDING_PAL.get(ch, "#ff00ff")))
	cache[k] = _tex(img)
	return cache[k]

# ---------- portraits ----------
# A simplified pixel portrait from a face spec (js/faces.js draws far more detail; this keeps the same spec format).
func portrait(face: Dictionary, seed_key: String = "") -> ImageTexture:
	var key := "f:" + str(face.hash()) + seed_key
	if cache.has(key): return cache[key]
	var W := 40
	var H := 36
	var c: Dictionary = face.get("colors", {})
	var col := func(k: String, dflt: String) -> Color: return Color(c.get(k, dflt))
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	var bg: Color = col.call("bg", "#101018")
	img.fill(bg)
	var bgk: String = face.get("bg", "plain")
	for y in H:
		for x in W:
			var v := 0.0
			match bgk:
				"stars": v = 0.6 if (hash(Vector2i(x, y)) % 37) == 0 else 0.0
				"banner": v = 0.15 if x > 6 and x < 34 else 0.0
				"halo": v = 0.25 if abs(Vector2(x - 20, y - 14).length() - 13) < 1.2 else 0.0
				"grid": v = 0.12 if x % 6 == 0 or y % 6 == 0 else 0.0
				"stripes": v = 0.12 if (x + y) % 8 < 2 else 0.0
				"rays": v = 0.1 if int(atan2(y - 14, x - 20) * 4) % 2 == 0 else 0.0
			if v > 0: img.set_pixel(x, y, bg.lerp(col.call("glow", "#f0d070"), v))
	var ell := func(cx: float, cy: float, rx: float, ry: float, cc: Color, shade: bool) -> void:
		for y in H:
			for x in W:
				var nx := (x + 0.5 - cx) / rx
				var ny := (y + 0.5 - cy) / ry
				if nx * nx + ny * ny > 1: continue
				var l := 1.0
				if shade: l = 0.75 + 0.35 * (-nx * 0.5 - ny * 0.4) + (BAYER[y % 4][x % 4] / 16.0 - 0.5) * 0.12
				img.set_pixel(x, y, cc.darkened(clamp(1 - l, 0, 0.6)) if l < 1 else cc.lightened(clamp(l - 1, 0, 0.3)))
	# outfit: shoulders
	var cloth: Color = col.call("cloth", "#2e3c4e")
	ell.call(20, 40, 18, 10, cloth, true)
	var trim: Color = col.call("trim", "#d0a040")
	for x in range(8, 33):
		if x % 3 == 0: img.set_pixel(x, 31, trim)
	# neck and head
	var skin: Color = col.call("skin", "#d0a080")
	ell.call(20, 28, 4, 4, skin.darkened(0.2), false)
	var hw: float = {"wide": 9.5, "heavy": 10.0, "slim": 7.0, "gaunt": 7.2, "long": 7.5, "round": 9.0, "square": 9.0}.get(face.get("head", "oval"), 8.2)
	var hh: float = {"long": 11.5, "gaunt": 11.0, "round": 9.5, "wide": 9.5}.get(face.get("head", "oval"), 10.5)
	ell.call(20, 17, hw, hh, skin, true)
	# hair
	var hair: Color = col.call("hair", "#3a2a20")
	var hk: String = face.get("hair", "short")
	if hk != "bald":
		ell.call(20, 10 if hk in ["afro", "curly"] else 11, hw + (3 if hk == "afro" else 0.6), 6 if hk in ["afro", "curly", "spiky"] else 4.5, hair, true)
		if hk in ["long", "braids", "dreads", "wavy", "ponytail"]:
			for y in range(14, 30):
				for x in [int(20 - hw - 1), int(20 - hw), int(20 + hw - 1), int(20 + hw)]: img.set_pixel(x, y, hair.darkened(0.15))
	# headgear
	var gear: String = face.get("headgear", "none")
	var metal: Color = col.call("metal", "#3a3a44")
	if gear in ["helmet", "hood", "cap", "beret", "tricorn", "widebrim", "bandana"]:
		var gc: Color = cloth if gear in ["hood", "beret", "bandana"] else metal
		ell.call(20, 9, hw + 1.5, 5, gc, true)
	elif gear in ["circlet", "crown"]:
		for x in range(int(20 - hw), int(20 + hw)): img.set_pixel(x, 9, trim)
	# eyes
	var iris: Color = col.call("iris", "#6a9ac8")
	var ek: String = face.get("eyes", "normal")
	for ex in [16, 24]:
		if ek == "closed" or ek == "sleepy":
			img.set_pixel(ex - 1, 17, skin.darkened(0.45))
			img.set_pixel(ex, 17, skin.darkened(0.45))
		else:
			img.set_pixel(ex - 1, 17, Color("#f0ece0"))
			img.set_pixel(ex, 17, iris if ek != "glowing" else col.call("glow", "#f0d070"))
			if ek == "wide": img.set_pixel(ex, 16, Color("#f0ece0"))
	# brows
	if face.get("brows", "flat") != "none":
		for ex in [16, 24]:
			img.set_pixel(ex - 1, 15, hair.darkened(0.3))
			img.set_pixel(ex, 15, hair.darkened(0.3))
	# nose and mouth
	img.set_pixel(20, 20, skin.darkened(0.3))
	var mk: String = face.get("mouth", "neutral")
	for x in range(18, 23):
		var y := 23
		if mk in ["smile", "grin", "smirk"] and (x == 18 or x == 22): y = 22
		if mk in ["frown", "grim", "snarl"] and (x == 18 or x == 22): y = 24
		img.set_pixel(x, y, skin.darkened(0.5))
	# beard
	var bk: String = face.get("beard", "none")
	if bk in ["full", "long", "braided", "mutton", "chinstrap"]:
		ell.call(20, 24, hw - 1, 4.5, hair, true)
		for x in range(18, 23): img.set_pixel(x, 23, skin.darkened(0.5))
	elif bk in ["moustache", "handlebar"]:
		for x in range(17, 24): img.set_pixel(x, 22, hair)
	elif bk in ["stubble", "goatee", "soulpatch"]:
		for x in range(18, 23): img.set_pixel(x, 25, hair.darkened(0.1))
	# marks
	for m in face.get("marks", []):
		match m:
			"scar":
				for i in 5: img.set_pixel(23 + i / 2, 14 + i, Color("#a05050"))
			"eyepatch":
				for x in range(22, 26): img.set_pixel(x, 17, Color("#141414"))
			"monocle": img.set_pixel(25, 16, trim)
			"visor":
				for x in range(int(20 - hw + 1), int(20 + hw)): img.set_pixel(x, 17, col.call("glow", "#50e0f0"))
			"thirdeye": img.set_pixel(20, 13, col.call("glow", "#e890ff"))
			"earring": img.set_pixel(int(20 + hw), 21, trim)
	var big := img.duplicate()
	big.resize(W * 2, H * 2, Image.INTERPOLATE_NEAREST)
	cache[key] = _tex(big)
	return cache[key]
