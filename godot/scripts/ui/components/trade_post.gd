# Voyager — a trading post: ships, material exchange, selling for Crypto Shards, weapons and an officer for hire.
extends PanelContainer

func show_post(post: Dictionary) -> void:
	var D: Dictionary = DB.D
	var s: Dictionary = State.G.systems[post.sys]
	%Title.text = "⚖ " + Trade.title(post)
	%System.text = s.name
	%System.pressed.connect(func(): UI.go("system", s.id))
	%Desc.text = D.trade.kinds[post.kind].desc
	var open := Trade.is_open(post)
	%Closed.visible = not open
	%Restock.visible = open
	for box in [%ShipsBox, %RatesBox, %SellBox, %WeaponsBox, %OfficerBox]: box.visible = false
	if not open: return
	%Restock.text = "Restocks in %s" % Txt.plural(max(0, post.next - State.G.cycle), "Cycle")
	%ShipsBox.visible = post.get("ships", []).size() > 0
	for i in post.get("ships", []).size():
		var o: Dictionary = post.ships[i]
		var row := Kit.hbox()
		row.add_child(Kit.rich_line("[color=%s]%s[/color] %s hull · %d in stock" % [Txt.rarity_col(o.rarity), D.shipRarities[o.rarity].name, D.sizes[o.size].name, o.stock]))
		row.add_child(Kit.spacer())
		row.add_child(Kit.rich_line(Txt.res("crypto", o.price)))
		row.add_child(Kit.btn("Buy", func():
			var sh = Trade.buy_ship(post.id, i)
			if sh: NewShipDialog.open(sh)
			Game.changed.emit(), Trade.buy_ship_blocker(post, i)))
		%Ships.add_child(row)
	for list in ["rates", "sell"]:
		var offers := Trade.offer_list(post, list)
		var box: Control = %RatesBox if list == "rates" else %SellBox
		var grid: Control = %Rates if list == "rates" else %Sell
		box.visible = offers.size() > 0
		for i in offers.size():
			var o: Dictionary = offers[i]
			var row := Kit.hbox()
			row.add_child(Kit.rich_line("%s → %s  [color=#8a7f6a]−%d%% · %d left[/color]" % [Txt.res(o.from, o.give), Txt.res(o.to, o.get), o.loss, o.stock]))
			row.add_child(Kit.spacer())
			for times in [1, 5]:
				row.add_child(Kit.btn("×%d" % times, func(): if Trade.exchange(post.id, i, times, list): Game.changed.emit(), Trade.exchange_blocker(post, i, times, list)))
			grid.add_child(row)
	%WeaponsBox.visible = post.get("weapons", []).size() > 0
	for i in post.get("weapons", []).size():
		var o: Dictionary = post.weapons[i]
		if o.get("sold"): continue
		var w: Dictionary = o.get("w", o)
		var row := Kit.hbox()
		row.add_child(Kit.rich_line(Txt.weapon(w)))
		row.add_child(Kit.spacer())
		row.add_child(Kit.rich_line(Txt.res("crypto", o.get("price", 0.0))))
		row.add_child(Kit.btn("Buy", func(): if Trade.buy_weapon(post.id, i): Game.changed.emit(), Trade.buy_weapon_blocker(post, i)))
		%Weapons.add_child(row)
	var off = post.get("officer")
	%OfficerBox.visible = off != null
	if off:
		%Portrait.texture = Art.portrait(off.def.face)
		%Info.show_officer(off.def)
		%Price.text = Txt.res("crypto", off.price)
		Kit.set_why(%Hire, Trade.officer_blocker(post))
		%Hire.pressed.connect(func(): if Trade.hire_officer(post.id): Game.changed.emit())
