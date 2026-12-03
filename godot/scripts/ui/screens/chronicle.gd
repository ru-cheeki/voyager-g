# Voyager — the Chronicle: everything that happened, newest first.
extends ScrollContainer

func refresh() -> void:
	Kit.clear(%Lines)
	Txt.log_rows(%Lines, 200)
