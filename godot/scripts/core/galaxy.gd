# Voyager — galaxy generation: an endless galaxy made in chunks as it is explored; hyperlanes; starting positions (js/galaxy.js).
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func make_name(used: Dictionary) -> String:
	var N: Dictionary = D.names
	for i in 50:
		var n: String = U.pick(N.pre) + U.pick(N.mid) + U.pick(N.post) + U.pick(N.suffix)
		if not used.has(n):
			used[n] = true
			return n
	return "System %d" % used.size()

func _orient(p: Dictionary, q: Dictionary, r: Dictionary) -> float:
	return sign((q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x))

func segments_cross(a: Dictionary, b: Dictionary, c: Dictionary, d: Dictionary) -> bool:
	if a.id == c.id or a.id == d.id or b.id == c.id or b.id == d.id: return false
	return _orient(a, b, c) != _orient(a, b, d) and _orient(c, d, a) != _orient(c, d, b)

func make_planets(star: String) -> Array:
	var r: Array = D.starClasses[star].planets
	var n := randi_range(int(r[0]), int(r[1]))
	var out := []
	for i in n: out.append(Planets.random(i, star))
	return order_planets(out)

# Hot worlds orbit closest to the star, frozen ones farthest out; numbering follows the orbits.
func order_planets(planets: Array) -> Array:
	var rank := {"hot": 0, "temperate": 1, "frozen": 2}
	planets.sort_custom(func(a, b):
		if rank[a.temp] != rank[b.temp]: return rank[a.temp] < rank[b.temp]
		return int(a.comp == "gas") < int(b.comp == "gas"))
	for i in planets.size(): planets[i].idx = i
	return planets

# Best planet in a system for a first colony: most slots, never a gas giant if avoidable.
func best_planet(s: Dictionary) -> int:
	var score := func(p): return p.slots.surface + p.slots.orbit + p.hab
	var ps: Array = s.planets.duplicate()
	ps.sort_custom(func(a, b): return score.call(a) > score.call(b))
	return ps[0].idx

func chunk_of(x: float, y: float) -> Vector2i:
	var C: float = D.galaxy.chunk
	return Vector2i(floori(x / C), floori(y / C))

func home_xy() -> Vector2:
	if G.systems.size() > int(G.homeId): return Vector2(G.systems[G.homeId].x, G.systems[G.homeId].y)
	return Vector2.ZERO

# Danger grows with distance from home (0 at home, about 1 at the alien homes).
func danger(x: float, y: float) -> float:
	return home_xy().distance_to(Vector2(x, y)) / float(D.galaxy.alienDistance[0])

func new_system(x: float, y: float) -> Dictionary:
	var weights := {}
	for k in D.starClasses: weights[k] = D.starClasses[k].weight
	var star := Planets.weighted(weights)
	var used := {}
	for n in G.galaxy.names: used[n] = true
	var s := {"id": G.systems.size(), "name": make_name(used), "x": int(round(x)), "y": int(round(y)), "star": star,
		"planets": make_planets(star), "lanes": [], "owner": null, "garrison": 0, "explored": false, "guard": null}
	G.galaxy.names.append(s.name)
	G.systems.append(s)
	return s

func link(a: Dictionary, b: Dictionary) -> void:
	if a.id != b.id and not a.lanes.has(b.id):
		a.lanes.append(b.id)
		b.lanes.append(a.id)

func crosses_any(a: Dictionary, b: Dictionary) -> bool:
	for c in G.systems:
		if Vector2(c.x - a.x, c.y - a.y).length() >= 260: continue
		for n in c.lanes:
			if n < c.id: continue
			if segments_cross(a, b, c, G.systems[n]): return true
	return false

func _dist(s: Dictionary, x: float, y: float) -> float: return Vector2(s.x - x, s.y - y).length()

# Generate one chunk: a few systems, spaced apart, each linked to the nearest older system (so the galaxy always
# stays connected) and to a neighbour or two more; pirate dens scaled by distance from home.
func ensure_chunk(cx: int, cy: int) -> Array:
	var key := "%d,%d" % [cx, cy]
	if G.galaxy.chunks.has(key): return []
	G.galaxy.chunks[key] = true
	var g: Dictionary = D.galaxy
	var C: float = g.chunk
	var made := []
	var n := randi_range(int(g.perChunk[0]), int(g.perChunk[1]))
	var tries := 0
	while made.size() < n and tries < 60:
		tries += 1
		var x := (cx + U.rand(0.08, 0.92)) * C
		var y := (cy + U.rand(0.08, 0.92)) * C
		if G.systems.any(func(s): return _dist(s, x, y) < g.minDist): continue
		var older: Array = G.systems.duplicate()
		var s := new_system(x, y)
		made.append(s)
		if older.size():
			older.sort_custom(func(a, b): return _dist(a, x, y) < _dist(b, x, y))
			link(s, older[0])
			for t in older.slice(1, 4):
				if _dist(t, x, y) < g.extraLane and randf() < 0.45 and not crosses_any(s, t): link(s, t)
		populate(s)
	return made

func populate(s: Dictionary) -> void:
	var d := danger(s.x, s.y)
	var g: Dictionary = D.galaxy
	if G.get("homeId") == null or d < g.lairFrom: return
	if randf() > min(g.lairMax, g.lairChance * (d - g.lairFrom + 0.3)): return
	s.guard = pirates(d)

# A pirate band for danger d (DATA.pirates): regular ships, scaled by the distance from home.
func pirates(d: float) -> Dictionary:
	var P: Dictionary = D.pirates
	var n: int = mini(int(D.fleetSlots / 2), randi_range(int(P.count[0]), int(P.count[1])) + floori(d * P.perDanger))
	var sizes := ["S"]
	if d >= P.medium: sizes += ["M", "M"]
	if d >= P.large: sizes.append("L")
	var ships := []
	for k in n:
		var size: String = U.pick(sizes)
		ships.append(Ships.make(U.pick(Ships.types_of(size)), {"owner": "pirate", "rarity": Ships.roll_rarity(d * P.rarity), "name": U.pick(P.ships)}))
	ships = Ships.fit_fleet(ships)
	var name := ""
	for nm in P.names:
		if d >= nm[1]: name = nm[0]
	return {"owner": "pirate", "name": name, "ships": ships}

# Make sure the space around every charted (or Covenant) system exists, so its neighbours can be found.
func grow() -> void:
	if not G.has("galaxy"): return
	var R: int = int(D.galaxy.growRadius)
	var seeds: Array = G.systems.filter(func(s): return s.explored or s.owner == "player")
	for s in seeds:
		var c := chunk_of(s.x, s.y)
		for dy in range(-R, R + 1):
			for dx in range(-R, R + 1): ensure_chunk(c.x + dx, c.y + dy)

# Chunks along a straight line, so two far-apart places are joined by generated space.
func corridor(x0: float, y0: float, x1: float, y1: float) -> void:
	var steps := ceili(Vector2(x1 - x0, y1 - y0).length() / (D.galaxy.chunk * 0.5))
	for i in steps + 1:
		var c := chunk_of(x0 + (x1 - x0) * i / steps, y0 + (y1 - y0) * i / steps)
		ensure_chunk(c.x, c.y)

func generate() -> Array:
	G.systems = []
	G.galaxy = {"chunks": {}, "names": []}
	var R: int = int(D.galaxy.growRadius)
	for dy in range(-R, R + 1):
		for dx in range(-R, R + 1): ensure_chunk(dx, dy)
	return G.systems

func _nearest(x: float, y: float, ok: Callable) -> Dictionary:
	var best = null
	for s in G.systems:
		if not ok.call(s): continue
		if best == null or _dist(s, x, y) < _dist(best, x, y): best = s
	return best

# Place the player and the AI empires as far apart as possible.
func place_starts() -> void:
	var S: Array = G.systems
	var home := _nearest(0, 0, func(_s): return true)
	# The home star is a yellow dwarf like the lost Sun, with a large Terran capital and at least three planets.
	home.star = "G"
	home.planets = make_planets("G")
	while home.planets.size() < 3: home.planets.append(Planets.random(home.planets.size(), "G"))
	var capital := Planets.make(0, "silicate", "large", "temperate", 5, "G")
	home.planets[0] = capital
	order_planets(home.planets)
	home.name = "Covenant Ark-Home"
	G.galaxy.names.append(home.name)
	G.homeId = home.id
	G.homePlanet = capital.idx
	Colonies.found(home.id, capital.idx, "player", {"mine": 2, "harvester": 1, "refinery": 1, "dome": 1, "fusion": 3}, {"shipyard": 1, "lab": 1, "cogitator": 1, "chemplant": 2})
	capital.colony.capital = true

	# One system next door always holds a rich Rare deposit: a Scorched Rock with a stable crust.
	var nxt: Array = U.shuffle(home.lanes.map(func(id): return S[id]).filter(func(s): return not s.owner))
	var dep_sys = nxt[0] if nxt.size() else _nearest(home.x, home.y, func(s): return s.id != home.id)
	if dep_sys:
		var rock := Planets.make(dep_sys.planets.size(), "silicate", "average", "hot", 3, dep_sys.star)
		rock.deposit = "rare"
		if dep_sys.planets.size() >= 5: dep_sys.planets[randi_range(0, dep_sys.planets.size() - 1)] = rock
		else: dep_sys.planets.append(rock)
		order_planets(dep_sys.planets)
		G.depositSys = dep_sys.id

	# The alien empires lie far out in two different directions, joined to home by generated space.
	var g: Dictionary = D.galaxy
	var a0 := randf() * TAU
	var homes := []
	for i in AI.IDS.size():
		var id: String = AI.IDS[i]
		var ang := a0 if i == 0 else a0 + U.rand(0.65, 1.35) * PI
		var dist := U.rand(g.alienDistance[0], g.alienDistance[1])
		var tx: float = home.x + cos(ang) * dist
		var ty: float = home.y + sin(ang) * dist
		corridor(home.x, home.y, tx, ty)
		var c := chunk_of(tx, ty)
		for dy in range(-1, 2):
			for dx in range(-1, 2): ensure_chunk(c.x + dx, c.y + dy)
		var h := _nearest(tx, ty, func(s): return s.id != home.id and not homes.has(s.id))
		h.guard = null
		for n in h.lanes: G.systems[n].guard = null
		Colonies.found(h.id, best_planet(h), id, {"bastion": 1})
		G.ai[id].homeId = h.id
		AI.set_guard(h, id, 4)
		homes.append(h.id)

	# Starting fleet: two small ships, one medium and one large, of random types; one of the four is Epic.
	var guard := Ships.new_fleet("Home Guard")
	guard.officer = State.officers_def().keys()[0]
	var small: Array = U.shuffle(Ships.types_of("S"))
	var start := [small[0], small[1], U.pick(Ships.types_of("M")), U.pick(Ships.types_of("L"))]
	var epic := randi() % start.size()
	for i in start.size():
		var sh := Ships.make(start[i], {"rarity": "epic" if i == epic else "normal"})
		sh.starter = true
		G.ships[sh.id] = sh
		guard.ships.append(sh.id)

	# Space near home is safe: no lairs next door.
	var dH := U.distances(home.id)
	for s in S:
		if dH.has(s.id) and dH[s.id] <= 1: s.guard = null
	home.explored = true

	# A red hypergiant close to home, for show: two or three jumps out, not an alien home.
	var pk: Array = U.shuffle(S.filter(func(s): return dH.get(s.id, -1) in [2, 3] and not s.owner))
	if pk.size():
		pk[0].star = "H"
		pk[0].planets = make_planets("H")
	grow()
