# Voyager — an achievement: icon, name, what to do, reward and progress.
extends PanelContainer

func show_achievement(id: String, got: bool) -> void:
	var a: Array = Achievements.list[id]
	theme_type_variation = &"ActiveCard" if got else &""
	%Icon.text = a[1]
	%Icon.add_theme_color_override("font_color", Kit.C_WARN if got else Kit.C_DIM)
	%Name.text = a[0]
	%Name.add_theme_color_override("font_color", Kit.C_WARN if got else Kit.C_TEXT)
	%Text.text = a[2]
	%Reward.visible = a[3] > 0
	%Reward.text = "Reward " + Txt.res("crypto", a[3])
	var show_progress: bool = not got and a[5] != null and State.G.size() > 0
	%Progress.visible = show_progress
	if show_progress:
		var pr: Array = a[5].call(State.G)
		%Progress.max_value = max(1, pr[1])
		%Progress.value = pr[0]
