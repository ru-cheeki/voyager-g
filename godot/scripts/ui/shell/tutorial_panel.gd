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
	%Text.text = Kit.html_to_bb(fill(text_of(st)))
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

# The text for this version: the 3D map's own (text3d) in a 3D galaxy, else the Godot port's (godot), else the
# browser game's.
func text_of(st: Dictionary) -> String:
	if Galaxy.is_3d() and st.has("text3d"): return st.text3d
	return st.get("godot", st.text)

# Numbers from DATA in the text (as js/tutorial.js does).
func fill(s: String) -> String:
	var D: Dictionary = DB.D
	var pct := func(x: float) -> String: return str(roundi(x * 100))
	var subs := {
		"{survey}": U.cost_text(State.cost(D.survey.cost)),
		"{colonize}": U.cost_text(State.cost(D.colonize.cost, "colonize")),
		"{raids}": AI.raid_rule(),
		"{hangar}": str(D.hangar.base),
		"{build}": str(D.construction.cycles),
		"{techmax}": str(D.techMax),
		"{offlane}": str(D.offLaneHit),
		"{adv}": str(D.sizeAdvantage),
		"{disadv}": str(D.sizeDisadvantage),
		"{restore}": "%s %% of its shields and %s %% of its hull" % [pct.call(D.restore.shield), pct.call(D.restore.hull)],
		"{repair}": pct.call(D.repairPerCycle),
		"{subs}": str(D.clock.subCycles),
		"{secs}": str(D.clock.subSeconds),
	}
	for k in subs: s = s.replace(k, subs[k])
	return s

