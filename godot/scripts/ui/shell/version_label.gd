# Voyager — the version in the bottom-right corner.
extends Label

func _ready() -> void: text = "v" + DB.VERSION.number
