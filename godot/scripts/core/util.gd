# Voyager — small helpers shared by every system (js/util.js).
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func rand(a: float, b: float) -> float: return a + randf() * (b - a)
func rand_int(a: int, b: int) -> int: return randi_range(a, b)
func pick(arr: Array):
	return arr[randi() % arr.size()] if arr.size() else null

# A normally distributed random number (Box–Muller), clamped to ±3 standard deviations.
func gauss(mean: float = 0.0, sd: float = 1.0) -> float:
	var u := 0.0
	var v := 0.0
	while u == 0.0: u = randf()
	while v == 0.0: v = randf()
	var z: float = clamp(sqrt(-2.0 * log(u)) * cos(TAU * v), -3.0, 3.0)
	return mean + z * sd

func shuffle(arr: Array) -> Array:
	arr.shuffle()
	return arr

func fmt(n: float) -> String:
	n = floor(n)
	if abs(n) >= 1e6: return "%.2fM" % (n / 1e6)
	if abs(n) >= 1e4: return "%.1fk" % (n / 1e3)
	return str(int(n))

func fmt1(n: float) -> String:
	var r: float = round(n * 10.0) / 10.0
	return str(int(r)) if r == floor(r) else "%.1f" % r

# A resource amount: whole numbers, or with DATA.resources[k].decimals (Crypto Shards: 0.05).
func amount(k: String, n: float) -> String:
	var d: int = int(D.resources.get(k, {}).get("decimals", 0))
	if d == 0: return fmt(n)
	if abs(n) >= 1000: return fmt(n)
	var p := pow(10.0, d)
	return ("%." + str(d) + "f") % (floor(n * p + 1e-6) / p)

func rate(k: String, n: float) -> String:
	var d: int = int(D.resources.get(k, {}).get("decimals", 0))
	if d == 0: return fmt1(n)
	var p := pow(10.0, d)
	return ("%." + str(d) + "f") % (round(n * p) / p)

# "⬡30 ◇10" — a price as BBCode with resource colours.
func cost_text(cost: Dictionary) -> String:
	var parts := []
	for k in cost:
		if cost[k] > 0:
			parts.append("[color=%s]%s%s[/color]" % [D.resources[k].color, D.resources[k].icon, amount(k, cost[k])])
	return " ".join(parts)

# Same, plain text.
func cost_plain(cost: Dictionary) -> String:
	var parts := []
	for k in cost:
		if cost[k] > 0: parts.append("%s%s" % [D.resources[k].icon, amount(k, cost[k])])
	return " ".join(parts)

func pct(v: float) -> String: return "%d %%" % int(round(v * 100))

# Breadth-first path over hyperlanes. allow(sysId) can restrict traversal. Returns [next, ..., dest] or null.
func path(from: int, to: int, allow = null):
	if from == to: return []
	var prev := {from: -1}
	var q := [from]
	while q.size():
		var cur: int = q.pop_front()
		for n in G.systems[cur].lanes:
			n = int(n)
			if prev.has(n): continue
			if allow != null and n != to and not allow.call(n): continue
			prev[n] = cur
			if n == to:
				var out := []
				var p := to
				while p != from:
					out.push_front(p)
					p = prev[p]
				return out
			q.append(n)
	return null

# Hop distances from one system to all others: {sysId: hops}.
func distances(from: int) -> Dictionary:
	var d := {from: 0}
	var q := [from]
	while q.size():
		var cur: int = q.pop_front()
		for n in G.systems[cur].lanes:
			n = int(n)
			if not d.has(n):
				d[n] = d[cur] + 1
				q.append(n)
	return d

func deep_copy(v): return v.duplicate(true) if (v is Dictionary or v is Array) else v

func sum(arr: Array) -> float:
	var t := 0.0
	for x in arr: t += x
	return t

func roman(i: int) -> String:
	var R := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
	return R[i] if i < R.size() else str(i + 1)

func capitalize(s: String) -> String: return s.substr(0, 1).to_upper() + s.substr(1)
