# Voyager — the Achievements screen.
extends ScrollContainer

const CARD := preload("res://scenes/components/achievement_card.tscn")

func refresh() -> void:
	%NotAllowed.visible = not State.achievements_allowed()
	var unl := Achievements.load_unlocks()
	%Count.text = "%d / %d unlocked (kept across games)" % [unl.size(), Achievements.list.size()]
	Kit.clear(%Grid)
	for id in Achievements.list:
		var c := CARD.instantiate()
		%Grid.add_child(c)
		c.show_achievement(id, unl.has(id))
