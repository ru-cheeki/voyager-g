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

func end_cycle() -> bool:
	if G.is_empty() or G.get("over") or locked or State.sandboxed: return false
	if G.get("battle") and G.battle.phase == "over": Battle.close()
	if G.get("battle"): return false   # finish the battle first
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
