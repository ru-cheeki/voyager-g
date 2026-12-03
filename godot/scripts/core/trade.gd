# Voyager — trading posts (js/trade.js). Some newly charted systems hold one: a Black Market, an Exchange Hub, an
# Independent Station or an Arms Dealer. Each offers its speciality and one other service. Posts live in G.trade.
extends Node

var D: Dictionary:
	get: return DB.D
var G: Dictionary:
	get: return State.G

func maybe_spawn(s: Dictionary, force: bool = false):
	var T: Dictionary = D.trade
	if s.id == G.homeId or (s.owner and s.owner != "player") or not s.planets.size() or at(s.id): return null
	if not force and randf() >= T.chance: return null
	var kind: String = U.pick(T.kinds.keys())
	var used := {}
	for t in G.trade: used[t.name] = true
	var name := ""
	for i in 20:
		name = U.pick(T.names)
		if not used.has(name): break
	var services := pick_services(kind)
	var post := {"id": G.nextTradeId, "sys": s.id, "planet": U.pick(s.planets).idx, "kind": kind, "name": name, "services": services, "next": 0}
	G.nextTradeId += 1
	G.trade.append(post)
	restock(post)
	Log.add("⚖ %s hides a trading post: %s, on %s. It offers %s. Open Trade to deal with it." % [s.name, title(post), Colonies.planet_name(s, s.planets[post.planet]), ", ".join(services.map(func(k): return T.services[k].name.to_lower()))], "good")
	return post

func pick_services(kind: String, keep: Array = []) -> Array:
	var T: Dictionary = D.trade
	var sp: String = T.kinds[kind].special
	var others: Array = keep.filter(func(k): return k != sp and T.services.has(k))
	others += U.shuffle(T.services.keys().filter(func(k): return k != sp and not keep.has(k)))
	return ([sp] + others).slice(0, int(T.servicesPerPost))

func title(post: Dictionary) -> String: return "%s – %s" % [D.trade.kinds[post.kind].name, post.name]
func at(sys_id: int):
	for t in G.get("trade", []):
		if t.sys == sys_id: return t
	return null
func post_by_id(id: int):
	for t in G.trade:
		if t.id == id: return t
	return null
func is_open(post: Dictionary) -> bool:
	var s: Dictionary = G.systems[post.sys]
	return not s.owner or s.owner == "player"

func restock(post: Dictionary) -> void:
	var T: Dictionary = D.trade
	var K: Dictionary = T.kinds[post.kind]
	post.next = G.cycle + int(T.restock)
	post.ships = []
	if post.services.has("ships"):
		for i in randi_range(int(T.shipOffers[0]), int(T.shipOffers[1])):
			var rarity := Ships.roll_rarity(K.shipBias)
			var size: String = U.pick(["S", "S", "M", "M", "L"])
			var stock := maxi(1, randi_range(int(T.shipStock[0]), int(T.shipStock[1])) - (0 if rarity == "normal" else (1 if rarity == "strong" else 2)))
			post.ships.append({"rarity": rarity, "size": size, "stock": stock, "price": ship_price(rarity, size, K.priceMult)})
	post.rates = []
	post.sell = []
	if post.services.has("exchange"):
		var offer := func(from: String, to: String) -> Dictionary:
			var l: float = K.loss[0] + randf() * (K.loss[1] - K.loss[0])
			var give: float = T.lot
			var fair: float = give * T.value[from] / T.shardValue if to == "crypto" else give * T.value[from] / T.value[to]
			var got: float = max(0.01, floor(fair * (1 - l) * 100) / 100.0) if to == "crypto" else max(1.0, floor(fair * (1 - l)))
			return {"from": from, "to": to, "give": give, "get": got, "loss": int(round(l * 100)), "stock": int(T.exchangeStock)}
		for list in [T.gathered, T.crafted]:
			for a in list:
				for b in list:
					if a != b: post.rates.append(offer.call(a, b))
		for k in T.gathered + T.crafted: post.sell.append(offer.call(k, "crypto"))
	post.weapons = weapon_stock(K) if post.services.has("weapons") else []
	post.officer = null
	if post.services.has("officers"):
		var legends := Officers.legends_left()
		if legends.size() and randf() < T.legendChance:
			post.officer = {"def": Officers.legend_def(U.pick(legends)), "price": round(T.legendPrice * K.priceMult * 100) / 100.0}
			return
		var o: Dictionary = Officers.generate(1).o1
		var names := {}
		for x in State.officers_def().values(): names[x.name] = true
		for i in 10:
			if not names.has(o.name): break
			o = Officers.generate(1).o1
		post.officer = {"def": o, "price": round((T.officerPrice[0] + randf() * (T.officerPrice[1] - T.officerPrice[0])) * K.priceMult * 100) / 100.0}

# Weapons for sale: rolled weapons, one of each, at least Strong; many of them special (✦).
func weapon_stock(K: Dictionary) -> Array:
	var T: Dictionary = D.trade
	var specials: Array = D.weaponModels.keys().filter(func(k): return D.weaponModels[k].kind == "special" and D.weaponModels[k].weight > 0)
	var out := []
	for i in randi_range(int(T.weaponOffers[0]), int(T.weaponOffers[1])):
		var size: String = U.pick(["S", "M", "M", "L"])
		var rarity := Ships.roll_rarity(K.get("weaponBias", T.weaponBias))
		if rarity == "normal": rarity = "strong"
		var model := ""
		if randf() < T.specialChance:
			var tot := 0.0
			for k in specials: tot += D.weaponModels[k].weight
			var r := randf() * tot
			model = specials[-1]
			for k in specials:
				r -= D.weaponModels[k].weight
				if r <= 0:
					model = k
					break
			var from: String = D.weaponModels[model].get("from", "normal")
			if Ships.rarity_idx(rarity) < Ships.rarity_idx(from): rarity = from
		var w := Ships.make_weapon(size, rarity, "", model)
		var price: float = T.weaponPrice[rarity] * T.weaponSizePrice[size] * (T.specialPrice if w.kind == "special" else 1.0) * K.priceMult * (0.9 + randf() * 0.2)
		out.append({"w": w, "price": max(0.05, round(price * 100) / 100.0), "sold": false})
	return out

func ship_price(rarity: String, size: String, mult: float = 1.0) -> float:
	var T: Dictionary = D.trade
	return round(T.shipPrice[rarity] * T.sizePrice[size] * mult * (0.9 + randf() * 0.2) * 100) / 100.0

func migrate() -> void:
	for p in G.get("trade", []):
		if p.get("sell") == null: restock(p)

func tick() -> void:
	for p in G.trade:
		if G.cycle >= p.next: restock(p)

func _pay_crypto(price: float) -> void: G.res.crypto = round((G.res.crypto - price) * 100) / 100.0
func _deal(stat: String) -> void:
	if stat: G.stats[stat] = G.stats.get(stat, 0) + 1
	G.stats.deals = G.stats.get("deals", 0) + 1

func buy_ship_blocker(post: Dictionary, i: int) -> String:
	if i >= post.ships.size() or post.ships[i].stock <= 0: return "Sold out"
	if not is_open(post): return "Closed"
	if G.res.crypto < post.ships[i].price - 1e-9: return "Not enough Crypto Shards"
	if Ships.hangar_free() <= 0 and not Ships.roomy_fleet(): return "Hangar full"
	return ""
func buy_ship(post_id: int, i: int):
	var post = post_by_id(post_id)
	if not post or buy_ship_blocker(post, i) != "": return null
	var offer: Dictionary = post.ships[i]
	_pay_crypto(offer.price)
	offer.stock -= 1
	_deal("shipsBought")
	var sh := Ships.make(U.pick(Ships.types_of(offer.size)), {"rarity": offer.rarity})
	sh.paid = {"crypto": offer.price}
	G.ships[sh.id] = sh
	var f = Ships.roomy_fleet()
	if f: f.ships.append(sh.id)
	Log.add("⚖ Bought a %s %s, \"%s\", at %s%s." % [D.shipRarities[sh.rarity].name, D.shipTypes[sh.type].name, sh.name, title(post), ("; it joins " + f.name) if f else ""], "" if sh.rarity == "normal" else "good")
	return sh

func offer_list(post: Dictionary, list: String) -> Array: return post.get("sell", []) if list == "sell" else post.get("rates", [])
func exchange_blocker(post: Dictionary, i: int, times: int = 1, list: String = "rates") -> String:
	var l := offer_list(post, list)
	if i >= l.size(): return "No offer"
	var r: Dictionary = l[i]
	if r.stock < times: return ("Only %d left" % r.stock) if r.stock > 0 else "Sold out"
	if not is_open(post): return "Closed"
	if G.res.get(r.from, 0.0) < r.give * times: return "Not enough " + D.resources[r.from].name
	return ""
func exchange(post_id: int, i: int, times: int = 1, list: String = "rates") -> bool:
	var post = post_by_id(post_id)
	if not post or exchange_blocker(post, i, times, list) != "": return false
	var r: Dictionary = offer_list(post, list)[i]
	G.res[r.from] -= r.give * times
	r.stock -= times
	G.res[r.to] = round((G.res[r.to] + r.get * times) * 100) / 100.0
	_deal("")
	Log.add("⚖ Traded %d %s for %s %s at %s." % [r.give * times, D.resources[r.from].name, U.amount(r.to, r.get * times), D.resources[r.to].name, title(post)])
	return true

func buy_weapon_blocker(post: Dictionary, i: int) -> String:
	var ws: Array = post.get("weapons", [])
	if i >= ws.size() or ws[i].sold: return "Sold"
	if not is_open(post): return "Closed"
	if G.res.crypto < ws[i].price - 1e-9: return "Not enough Crypto Shards"
	return ""
func buy_weapon(post_id: int, i: int):
	var post = post_by_id(post_id)
	if not post or buy_weapon_blocker(post, i) != "": return null
	var o: Dictionary = post.weapons[i]
	_pay_crypto(o.price)
	o.sold = true
	var w: Dictionary = o.w.duplicate(true)
	w.id = "w%d" % G.nextWeaponId
	G.nextWeaponId += 1
	G.armory.append(w)
	_deal("weaponsBought")
	Log.add("⚖ Bought a %s %s %s at %s. It waits in the armory: fit it in a ship's details in the Hangar." % [D.shipRarities[w.rarity].name, D.sizes[w.size].name, w.name, title(post)], "good")
	return w

func officer_blocker(post: Dictionary) -> String:
	if not post.get("officer"): return "Nobody for hire"
	if not is_open(post): return "Closed"
	if G.res.crypto < post.officer.price - 1e-9: return "Not enough Crypto Shards"
	return ""
func hire_officer(post_id: int):
	var post = post_by_id(post_id)
	if not post or officer_blocker(post) != "": return null
	var def: Dictionary = post.officer.def
	_pay_crypto(post.officer.price)
	var n: int = G.officerDefs.size() + 1
	var key := "o%d" % n
	while G.officerDefs.has(key):
		n += 1
		key = "o%d" % n
	G.officerDefs[key] = def
	G.officers[key] = true
	post.officer = null
	_deal("officersHired")
	Log.add("⚖ %s %s, %s, signs on at %s. Assign them to a fleet in the Hangar." % [def.rank, def.name, def.title, title(post)], "good")
	return key
