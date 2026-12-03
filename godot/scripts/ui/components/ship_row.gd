# Voyager — a ship in a fleet (with its lane and ▲▼ / To hangar) or in the hangar (Add to fleet / New fleet).
extends PanelContainer

func show_ship(sh: Dictionary, f, lane: int = -1) -> void:
	var G: Dictionary = State.G
	%Lane.visible = lane >= 0
	%Lane.text = "L%d" % (lane + 1)
	%Icon.texture = Art.ship(sh.type, "player", sh.get("variant", 0))
	%Icon.tooltip_text = Txt.ship_tip(sh)
	%Title.text = Txt.ship_title(sh)
	var ws := []
	for w in sh.weapons:
		if w: ws.append("[color=%s]%s[/color]" % [Txt.rarity_col(w.rarity), w.name])
	%Stats.text = "⛉%d ✚%d/%d ➤%d ◌%d · pow %d · %s%s" % [sh.shield, int(sh.get("hullNow", sh.hull)), sh.hull, sh.speed, sh.maneuver, Ships.power(sh),
		", ".join(ws) if ws.size() else "[color=#e06a5a]unarmed[/color]", (" · [color=#e0b050]⚙ maint %d[/color]" % sh.maint) if Ships.in_maint(sh) else ""]
	var in_fleet: bool = f != null and lane >= 0 and not f.get("mission")
	for b in [%Up, %Down, %ToHangar]: b.visible = in_fleet
	%AddTo.visible = false
	%NewFleet.visible = false
	if in_fleet:
		Kit.set_why(%Up, "" if lane > 0 else "First lane")
		Kit.set_why(%Down, "" if lane < f.ships.size() - 1 else "Last lane")
		Kit.set_why(%ToHangar, "" if Ships.hangar_free() > 0 else "Hangar full")
		%Up.pressed.connect(func(): if Ships.shift(sh.id, -1): Game.changed.emit())
		%Down.pressed.connect(func(): if Ships.shift(sh.id, 1): Game.changed.emit())
		%ToHangar.pressed.connect(func(): if Ships.assign(sh.id, null): Game.changed.emit())
	elif f == null:
		var targets: Array = G.fleets.filter(func(x): return not x.get("mission") and Ships.fits(x, sh))
		if targets.size():
			%AddTo.visible = true
			%AddTo.clear()
			%AddTo.add_item("Add to fleet…")
			for x in targets: %AddTo.add_item(x.name)
			%AddTo.item_selected.connect(func(i): if i > 0 and Ships.assign(sh.id, targets[i - 1].id): Game.changed.emit())
		elif Ships.can_new_fleet():
			%NewFleet.visible = true
			%NewFleet.pressed.connect(func():
				var nf := Ships.new_fleet()
				nf.keep = true
				Ships.assign(sh.id, nf.id)
				Game.changed.emit())
	%Details.pressed.connect(func(): ShipDialog.open(sh.id))
