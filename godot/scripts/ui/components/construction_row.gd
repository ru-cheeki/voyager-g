# Voyager — a construction site: what is being built and how long it still takes.
extends HBoxContainer

func show_site(key: String, eta: int, total: int, name: String) -> void:
	%Icon.texture = Art.building(key) if DB.D.buildings.has(key) else null
	%Name.text = "⚒ %s — ready in %s" % [name, Txt.plural(eta, "Cycle")]
	%Progress.max_value = max(1, total)
	%Progress.value = total - eta
