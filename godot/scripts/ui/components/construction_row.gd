# Voyager — a construction site: what is being built, when it finishes (Cycle and sub-cycle) and how far along it is.
extends HBoxContainer

func show_site(c: Dictionary, name: String) -> void:
	%Icon.texture = Art.building(c.key) if DB.D.buildings.has(c.key) else null
	%Name.text = "⚒ %s — ready on %s" % [name, Txt.ready_at(c)]
	var total: int = int(c.total) * Game.subs()
	%Progress.max_value = max(1, total)
	%Progress.value = total - Colonies.subs_left(c)
