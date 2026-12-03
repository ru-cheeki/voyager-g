# Voyager — one difficulty in the picker.
extends PanelContainer

signal chosen(id: String)

func show_difficulty(id: String, d: Dictionary) -> void:
	%Name.text = d.name
	%Tag.text = "· " + d.get("tag", "")
	%Desc.text = State.diff_text(id, d.get("desc", ""))
	var pts := []
	for p in d.get("points", []): pts.append("• " + State.diff_text(id, p))
	%Points.text = "\n".join(pts)
	%Choose.disabled = d.get("locked", false)
	%Choose.tooltip_text = "Locked" if d.get("locked", false) else ""
	%Choose.pressed.connect(func(): chosen.emit(id))
