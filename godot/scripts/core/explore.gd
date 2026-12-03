# Voyager — exploration and fog of war (js/explore.js).
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

# A system is "seen" when it neighbours something you explored.
func is_seen(id: int) -> bool:
	var s: Dictionary = G.systems[id]
	if s.explored: return true
	for n in s.lanes:
		if G.systems[n].explored: return true
	return false

func reveal(id: int) -> void:
	var s: Dictionary = G.systems[id]
	if not s.explored:
		s.explored = true
		if s.id != G.homeId: G.stats.explored += 1
		Galaxy.grow()
		Trade.maybe_spawn(s)

# A survey probe (or a fleet, f) reaches the system.
func arrive(f, sys_id: int) -> void:
	var s: Dictionary = G.systems[sys_id]
	if s.explored: return
	reveal(s.id)
	var g = Missions.guard(s)
	var names := ", ".join(s.planets.map(func(p): return Planets.label(p)))
	var h := ""
	if g: h = " Hostile contacts: %s, %d ship%s." % [g.name, g.ships.size(), "s" if g.ships.size() > 1 else ""]
	Log.add("%s charts %s, %s: %d planets (%s).%s" % [f.name if f else "A survey probe", s.name, D.starClasses[s.star].name, s.planets.size(), names, h])
	if s.owner and s.owner != "player": Log.add("%s belongs to %s. %s" % [s.name, D.factions[s.owner].name, D.factions[s.owner].get("desc", "")], "bad")
