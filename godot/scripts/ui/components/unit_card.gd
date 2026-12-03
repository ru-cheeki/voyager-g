# Voyager — a ship (or planetary defenses) on the battle board: lane, sprite, shield and hull, effects, combat text.
extends PanelContainer

signal clicked(index: int)
var index := -1

func _ready() -> void:
	gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and mouse_filter == Control.MOUSE_FILTER_STOP:
			clicked.emit(index))

func show_unit(b: Dictionary, i: int, acting: bool, targeted: bool, owner: String) -> void:
	var D: Dictionary = DB.D
	var u: Dictionary = b.units[i]
	index = i
	%Lane.text = "L%d" % (u.lane + 1) if u.lane != null else ""
	%Size.text = u.size
	var is_def := Battle.is_def(u)
	var tex: Texture2D = null if is_def else Art.ship(u.type, "player" if u.side == "player" else owner, u.get("variant", 0))
	%Sprite.visible = tex != null
	%Defense.visible = tex == null
	%Defense.add_theme_color_override("font_color", Color("#7aa6e0"))
	if tex:
		%Sprite.texture = tex
		%Sprite.flip_v = u.side == "enemy"
		%Sprite.modulate = Color(0.3, 0.3, 0.3, 0.6) if u.dead else Color.WHITE
	%Name.text = u.name
	%Name.add_theme_color_override("font_color", Color(D.shipRarities.get(u.rarity, {"color": "#d8c8a0"}).color))
	%Dead.visible = u.dead
	for n in [%Shield, %Hull, %Numbers, %Effects]: n.visible = not u.dead
	%Shield.max_value = max(0.001, u.shieldMax)
	%Shield.value = u.shield
	%Hull.max_value = max(0.001, u.hullMax)
	%Hull.value = u.hull
	%Numbers.text = "⛉%d ✚%d" % [int(u.shield), int(u.hull)]
	var eff := []
	for e in u.effects:
		if Battle.live(e) and D.battleEffects.has(e.key): eff.append(D.battleEffects[e.key].icon)
	%Effects.text = " ".join(eff)
	%Effects.visible = not u.dead and eff.size() > 0
	Kit.clear(%Fx)
	var now := Time.get_ticks_msec()
	for f in b.fx:
		if f.unit != i or now - f.t >= D.battleFxMs: continue
		var txt := ""
		match f.kind:
			"miss": txt = "MISS"
			"hit": txt = ("−%d" % f.hu) if f.get("hu", 0) > 0 else ("⛉−%d" % int(f.get("sh", 0)))
			"restore": txt = "RESTORED"
			_: txt = f.get("label", f.kind.to_upper())
		%Fx.add_child(Kit.lbl(txt, Kit.C_BAD if f.kind == "hit" else Kit.C_WARN, 18))
	theme_type_variation = &"ActingCard" if acting else (&"TargetCard" if targeted else &"")
	var aimable: bool = u.side == "enemy" and not u.dead
	mouse_filter = Control.MOUSE_FILTER_STOP if aimable else Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if aimable else Control.CURSOR_ARROW
	tooltip_text = "Click to target" if aimable else ""
