# Voyager — the turn loop and the battle ticker (js/main.js: Game).
extends Node

signal changed          # something in G changed: the UI redraws
signal game_over(result: String)

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

var over_shown := false
var locked := false     # the UI locks End Cycle (tutorial, modal dialogs)
var _hold_for = null
var _hold_until := 0
var _save_t := 0.0
var _over_ticks := 0
var battle_screen_open := false   # the battle ticker only runs while the battle is on screen

# ---- time: Cycles of DATA.clock.subCycles sub-cycles (Clock runs them in real time; End Cycle skips ahead) ----
func subs() -> int: return int(D.clock.subCycles)
func sub() -> int: return int(G.get("sub", 0))
# Sub-cycles since the start of the game: construction is timed in these.
func tick_index() -> int: return int(G.cycle) * subs() + sub()

func can_advance() -> bool:
	if G.is_empty() or G.get("over") or locked or State.sandboxed: return false
	if G.get("battle") and G.battle.phase == "over": Battle.close()
	return not G.get("battle")   # finish the battle first

# One sub-cycle passes. After the last one the Cycle ends (production, missions, research, the xenos …).
func sub_tick() -> bool:
	if not can_advance(): return false
	if sub() + 1 >= subs(): return _cycle()
	G.sub = sub() + 1
	Colonies.finish_due()
	changed.emit()
	return true

# End Cycle now: the remaining sub-cycles of this Cycle pass at once (construction due in them finishes), then the
# Cycle ends.
func end_cycle() -> bool:
	if not can_advance(): return false
	while sub() + 1 < subs():
		G.sub = sub() + 1
		Colonies.finish_due()
	return _cycle()

func _cycle() -> bool:
	Audio.sfx("cycle")
	Ships.tick_maint()
	Trade.tick()
	Missions.tick()
	Economy.tick()
	Economy.record()
	Ships.repair()
	Research.tick()
	AI.tick()
	Battle.check_factions()
	G.cycle += 1
	G.sub = 0
	Colonies.finish_due()
	Achievements.check()
	State.save()
	changed.emit()
	if G.get("over") and not over_shown:
		over_shown = true
		game_over.emit(G.over)
	return true

func new_game() -> void:
	over_shown = false
	State.new_game()
	State.save()
	changed.emit()

func start_with(id: String) -> bool:
	if not State.set_difficulty(id): return false
	State.save()
	changed.emit()
	return true

func boot() -> void:
	if State.load_game():
		if G.get("over"): over_shown = true
	else:
		new_game()

# Battles: enemy ships (and yours on Auto) act one at a time so you can follow along (DATA.battlePace).
func _process(delta: float) -> void:
	if G.is_empty(): return
	_save_t += delta
	if _save_t > 10.0:
		_save_t = 0.0
		State.save()
	var b = G.get("battle")
	if not b: return
	if b.phase == "over" and G.battleQueue.size() and not locked:
		_over_ticks += 1
		if _over_ticks >= 180:   # about 3 s: the next battle starts on its own
			_over_ticks = 0
			Battle.close()
			State.save()
			changed.emit()
		return
	_over_ticks = 0
	if b.phase != "fight" or not battle_screen_open or locked: return
	var now := Time.get_ticks_msec()
	if not is_same(_hold_for, b):
		_hold_for = b
		_hold_until = now + int(D.battleStartMs)
	if now < _hold_until: return
	var bt = b.get("beat")
	if bt and now < bt.t + bt.ms: return
	if Battle.step():
		State.save()
		changed.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED: State.save()
