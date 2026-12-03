# Voyager — what happens around the screens: the start of a game (tutorial → difficulty → commander), the game-over
# and battle-report dialogs, and toasts for news and achievements.
extends Node

func _ready() -> void:
	UI.flow = self
	Game.game_over.connect(func(result): GameOverDialog.open(result))
	Battle.report.connect(func(rep): ReportDialog.open(rep))
	Log.added.connect(_on_log)
	Achievements.unlocked.connect(func(id): UI.toast("★ Achievement: " + Achievements.list[id][0], Kit.C_WARN))

func start() -> void:
	if not UI.cfg.get_value("tutorial", "done", false): UI.tutorial.show_step(0)
	else: next_step()

# After the tutorial (or straight away): choose a difficulty, then make your commander.
func next_step() -> void:
	if State.G.difficulty == null: DifficultyDialog.open()
	elif State.G.commander == null: CommanderDialog.open(true)

func new_game() -> void:
	Game.new_game()
	UI.sel.erase("system")  # a new galaxy: start at the new capital
	UI.sel.planet = -1
	start()

func _on_log(e: Dictionary) -> void:
	if e.cls in ["bad", "good"] and not Battle.quiet and not State.sandboxed:
		UI.toast(e.t, Kit.C_BAD if e.cls == "bad" else Kit.C_GOOD)
