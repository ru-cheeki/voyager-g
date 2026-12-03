# Voyager — achievements (js/achievements.js). Earned only on Commander and never in tester mode. Unlocks are kept
# across games (user://achievements.cfg); each pays a small Crypto Shard reward into the game where it was earned.
extends Node

signal unlocked(id: String)

var G: Dictionary:
	get: return State.G
const FILE := "user://achievements.save"

func _techs(g: Dictionary) -> int:
	var t := 0
	for v in g.get("techs", {}).values(): t += int(v)
	return t

# id: [name, icon, text, reward (Crypto Shards), test(G) → true when earned, progress(G) → [have, need] or null]
var list := {
	"foothold": ["First Foothold", "⌂", "Found a colony besides your capital.", 0.25, func(_g): return AI.founded_colonies() >= 1, null],
	"spread": ["Spreading Rot", "⌂", "Hold 10 colonies.", 0.5, func(_g): return Colonies.player_planets().size() >= 10, func(_g): return [Colonies.player_planets().size(), 10]],
	"dominion": ["Dominion", "⌂", "Hold 25 colonies.", 1, func(_g): return Colonies.player_planets().size() >= 25, func(_g): return [Colonies.player_planets().size(), 25]],
	"ashempire": ["Empire of Ash", "♛", "Hold 50 colonies.", 2, func(_g): return Colonies.player_planets().size() >= 50, func(_g): return [Colonies.player_planets().size(), 50]],
	"chart10": ["Cartographer", "✦", "Chart 10 systems.", 0.25, func(g): return g.stats.explored >= 10, func(g): return [g.stats.explored, 10]],
	"chart50": ["Into the Dark", "✦", "Chart 50 systems.", 1, func(g): return g.stats.explored >= 50, func(g): return [g.stats.explored, 50]],
	"edge": ["Edge of the Shroud", "✧", "Chart a system one and a half times as far out as the alien empires.", 1, func(g): return g.systems.any(func(s): return s.explored and Galaxy.danger(s.x, s.y) >= 1.5), null],
	"blooded": ["Blooded", "⚔", "Win a battle.", 0.25, func(g): return g.stats.battlesWon >= 1, null],
	"veteran": ["Veteran Fleet", "⚔", "Win 25 battles.", 1, func(g): return g.stats.battlesWon >= 25, func(g): return [g.stats.battlesWon, 25]],
	"raidbreak": ["Raid Breaker", "⛨", "Repel 10 raids.", 1, func(g): return g.stats.get("raidsRepelled", 0) >= 10, func(g): return [g.stats.get("raidsRepelled", 0), 10]],
	"pirates": ["Den Cleaner", "☠", "Destroy a pirate band.", 0.25, func(g): return g.stats.get("piratesBeaten", 0) >= 1, null],
	"warlord": ["Warlord's End", "☠", "Destroy a Pirate Warlord's fleet.", 1.5, func(g): return g.stats.get("warlordsBeaten", 0) >= 1, null],
	"chorus": ["Silence the Choir", "♪", "Take a system from the Chorus.", 1, func(g): return g.stats.get("captured", {}).get("chorus", 0) >= 1, null],
	"remnant": ["Rust to Rust", "⚙", "Take a system from the Iron Remnant.", 1, func(g): return g.stats.get("captured", {}).get("remnant", 0) >= 1, null],
	"flawless": ["Not One Lost", "✠", "Beat five enemy ships in one battle without losing a ship.", 1, func(g): return g.stats.get("flawless", 0) >= 1, null],
	"epic": ["Epic Hull", "◆", "Build or buy an Epic ship.", 0.25, func(_g): return Ships.all().any(func(s): return not s.get("starter") and s.rarity in ["epic", "legendary", "omega"]), null],
	"legend": ["Legend of the Void", "◆", "Own a Legendary ship.", 1, func(_g): return Ships.all().any(func(s): return not s.get("starter") and s.rarity in ["legendary", "omega"]), null],
	"omega": ["Omega", "Ω", "Own an Omega ship.", 3, func(_g): return Ships.all().any(func(s): return not s.get("starter") and s.rarity == "omega"), null],
	"armada": ["Armada", "➤", "Own 20 ships.", 1, func(_g): return Ships.all().size() >= 20, func(_g): return [Ships.all().size(), 20]],
	"industry": ["Industrialist", "⬡", "Make 100 Metals per Cycle after upkeep.", 0.5, func(_g): return Economy.net().metal >= 100, func(_g): return [floori(Economy.net().metal), 100]],
	"hoard": ["Hoarder", "⬡", "Hold 10,000 Metals.", 0.5, func(g): return g.res.metal >= 10000, func(g): return [floori(g.res.metal), 10000]],
	"baron": ["Shard Baron", "♃", "Hold 10 Crypto Shards.", 0, func(g): return g.res.crypto >= 10, func(g): return [floori(g.res.crypto), 10]],
	"dyson": ["Cage the Sun", "☀", "Complete a Dyson Sphere.", 2, func(g): return g.systems.any(func(s): return s.get("projects", {}).get("dyson")), null],
	"archivist": ["Archivist", "☍", "Research 20 levels in the Archives.", 1, func(g): return _techs(g) >= 20, func(g): return [_techs(g), 20]],
	"deal": ["First Deal", "⚖", "Trade at a trading post.", 0.25, func(g): return g.stats.get("deals", 0) >= 1, null],
	"contract": ["Black Marketeer", "⚖", "Buy a ship contract.", 0.25, func(g): return g.stats.get("shipsBought", 0) >= 1, null],
	"gunrunner": ["Gunrunner", "⚙", "Buy a weapon at a trading post.", 0.25, func(g): return g.stats.get("weaponsBought", 0) >= 1, null],
	"hired": ["Hired Gun", "★", "Hire an officer.", 0.25, func(g): return g.stats.get("officersHired", 0) >= 1, null],
	"endure": ["Endure", "☩", "Reach Cycle 100.", 0.5, func(g): return g.cycle >= 100, func(g): return [g.cycle, 100]],
	"longwatch": ["The Long Watch", "☩", "Reach Cycle 300.", 2, func(g): return g.cycle >= 300, func(g): return [g.cycle, 300]],
}

var pending: Array = []

func load_unlocks() -> Dictionary:
	if not FileAccess.file_exists(FILE): return {}
	var v = str_to_var(FileAccess.open(FILE, FileAccess.READ).get_as_text())
	return v if v is Dictionary else {}
func store(u: Dictionary) -> void:
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(var_to_str(u))
func has(id: String) -> bool: return load_unlocks().has(id)
func active() -> bool: return State.slot != "tester" and State.achievements_allowed() and not G.get("over")

func check() -> Array:
	if G.is_empty() or not active() or State.sandboxed: return []
	var u := load_unlocks()
	var got := []
	for id in list:
		if u.has(id): continue
		var a: Array = list[id]
		if not a[4].call(G): continue
		u[id] = {"cycle": G.cycle, "date": Time.get_date_string_from_system()}
		got.append(id)
		if a[3]: G.res.crypto = round((G.res.crypto + a[3]) * 100) / 100.0
		Log.add("✠ Achievement: %s. %s%s" % [a[0], a[2], (" +%s Crypto Shards." % str(a[3])) if a[3] else ""], "good")
	if got.size():
		store(u)
		pending.append_array(got)
		Audio.sfx("rare")
		for id in got: unlocked.emit(id)
	return got
