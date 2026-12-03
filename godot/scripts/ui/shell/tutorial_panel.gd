# Voyager — the tutorial (DATA.tutorial): one step at a time in the bottom-right corner, opening the screen it talks about.
extends PanelContainer

var step := -1

func _ready() -> void:
	UI.tutorial = self
	%Skip.pressed.connect(finish)
	%Back.pressed.connect(func(): show_step(step - 1))
	%Next.pressed.connect(func(): show_step(step + 1))

func show_step(i: int) -> void:
	var steps: Array = DB.D.tutorial
	if i < 0 or i >= steps.size():
		finish()
		return
	step = i
	var st: Dictionary = steps[i]
	var scr = st.get("screen")
	if scr and (scr != "battle" or State.G.get("battle")): UI.go(scr)
	%Title.text = st.title
	%Step.text = "%d / %d" % [i + 1, steps.size()]
	%Text.text = Kit.html_to_bb(st.get("text3d", st.text) if Galaxy.is_3d() else st.text)  # the 3D map has its own text
	%Back.visible = i > 0
	%Next.text = "Next ▶" if i < steps.size() - 1 else "Begin"
	visible = true
	UI.update_lock()
	reset_size()
	await get_tree().process_frame
	var vs := get_viewport_rect().size
	position = Vector2(vs.x - size.x - 16, vs.y - size.y - 30)

func finish() -> void:
	visible = false
	step = -1
	UI.update_lock()
	UI.cfg.set_value("tutorial", "done", true)
	UI.save_cfg()
	if not State.G.get("battle"): UI.go(UI.DEFAULT_SCREEN)  # back to the Hangar beside the star map
	UI.refresh()
	if UI.flow: UI.flow.next_step()
