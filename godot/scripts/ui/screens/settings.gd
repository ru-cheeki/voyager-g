# Voyager — Settings: sound, commander, tutorial, saving, export / import, new game.
extends ScrollContainer

func _ready() -> void:
	%Sfx.button_pressed = Audio.enabled
	%Sfx.toggled.connect(func(on):
		Audio.enabled = on
		UI.cfg.set_value("audio", "sfx", on)
		UI.save_cfg())
	%Volume.value = Audio.volume
	%Volume.value_changed.connect(func(x):
		Audio.volume = x
		UI.cfg.set_value("audio", "volume", x)
		UI.save_cfg())
	%EditCommander.pressed.connect(func(): CommanderDialog.open(false))
	%Tutorial.pressed.connect(func(): UI.tutorial.show_step(0))
	%Save.pressed.connect(func():
		State.save()
		UI.toast("Saved.", Kit.C_GOOD))
	%Export.pressed.connect(SaveTextDialog.export_save)
	%Import.pressed.connect(SaveTextDialog.import_save)
	%NewGame.pressed.connect(func(): UI.confirm("Abandon this game and start a new one?", func(): UI.flow.new_game()))
	%About.text = "Voyager %s — a Godot port of the browser game. The game saves itself every Cycle and every few seconds." % DB.VERSION.number

func refresh() -> void: pass
