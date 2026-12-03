# Voyager — officers rolled for each new game: name, rank, title, type, story, portrait spec, two passives and an
# ability (js/officers.js). The rolled officers live in G.officerDefs.
extends Node

var G: Dictionary:
	get: return State.G

const FIRST := ["Vashti", "Oren", "Iszra", "Malachai", "Severa", "Dravin", "Ilse", "Corvin", "Thessaly", "Bastian", "Nerys", "Kasimir", "Odile",
	"Varro", "Seraphine", "Aldric", "Yara", "Lucan", "Mireth", "Tobias", "Halvard", "Ysolde", "Caius", "Petra", "Ezra", "Rhosyn", "Gideon", "Anouk"]
const LAST := ["Kroll", "Sable", "Voss", "Harrow", "Kade", "Mournt", "Thale", "Grieve", "Ashcombe", "Vael", "Corran", "Steelwright", "Duskmere", "Ravik",
	"Halloran", "Orsk", "Brannoch", "Quill", "Venn", "Calder", "Marrow", "Strand", "Ironside", "Lethe", "Morrow", "Blackwood"]
const RANKS := ["Admiral", "Vice Admiral", "Commodore", "Commander", "Captain", "Fleet Augur", "Wing Commander", "Lord Captain", "Fleet Marshal"]
const TITLE_A := ["The Iron", "The Grey", "The Last", "The Hollow", "The Burning", "The Silent", "The Red", "The Pale", "The Black", "The Broken", "The Patient", "The Drowned"]
const TITLE_B := ["Matron", "Wolf", "Saint", "Lantern", "Widow", "Hound", "Oracle", "Butcher", "Shepherd", "Choir", "Knife", "Anchor", "Crown"]
const PASTS := [
	"Forty years at the helm and not one ship surrendered.",
	"Officially died at Tharsis. Unofficially, nobody who saw it there lived to file the report.",
	"Gave both eyes to the warp-choirs and got something better back.",
	"Rose from the reactor decks after the mutiny on the Penitent Star.",
	"Held the Caldera gate for nine days with three frigates and a prayer.",
	"Born on a prison hulk; earned a commission by sinking the hulk's captors.",
	"The only survivor of the Ninth Expedition, and does not speak of it.",
	"Was a smuggler until the Covenant made a better offer.",
	"Trained by the old admiralty, and outlived every one of them.",
	"Wears the ashes of a lost fleet in a locket and visits the memorial every Cycle.",
]
const QUIRKS := [
	"Does not raise their voice; does not need to.",
	"Counts every shell fired and every one that missed.",
	"Prays before every jump and never says to whom.",
	"Keeps a deck of cards and plays one hand before each battle.",
	"Sleeps on the bridge, if at all.",
	"Has never lost a duel, at cards or at range.",
	"The crews call it luck. It calls it arithmetic.",
	"Hums old hymns over the open channel during the worst of it.",
]
# passives: [stat, low, high, text template]; values rolled between low and high. %p = percent, %v = value
const PASSIVES := [
	["hull", 0.08, 0.14, "+%p % hull for every ship"],
	["dmgL", 0.10, 0.16, "+%p % damage for Large ships"],
	["evade", 4, 8, "+%v evasion for every ship"],
	["speedS", 1, 3, "+%v speed for Small ships"],
	["acc", 0.04, 0.07, "+%p % hit chance"],
	["energy", 0.10, 0.15, "+%p % damage with energy weapons"],
	["physical", 0.10, 0.15, "+%p % damage with physical weapons"],
	["shield", 0.10, 0.18, "+%p % shields for every ship"],
	["dmgS", 0.12, 0.18, "+%p % damage for Small ships"],
	["dmgM", 0.10, 0.16, "+%p % damage for Medium ships"],
	["speed", 1, 2, "+%v speed for every ship"],
]
const TYPES := {
	"holdline": {"name": "Line Admiral", "passive": "speed"},
	"smoke": {"name": "Trickster", "passive": "evade"},
	"ruin": {"name": "Augur", "passive": "energy"},
	"broadside": {"name": "Gunnery Master", "passive": "physical"},
	"repairs": {"name": "Chief Engineer", "passive": "hull"},
	"strike": {"name": "Strike Leader", "passive": "dmgM"},
	"evasive": {"name": "Ace Pilot", "passive": "speedS"},
	"jam": {"name": "Spymaster", "passive": "acc"},
	"mark": {"name": "Huntmaster", "passive": "dmgL"},
	"brace": {"name": "Iron Warden", "passive": "shield"},
	"fervor": {"name": "War Chaplain", "passive": "dmgS"},
	"boarding": {"name": "Marine Commander", "passive": "hull"},
	"snare": {"name": "Void Warden", "passive": "acc"},
}
const ABILITIES := {
	"holdline": {"name": "Hold the Line", "text": "Every ship of yours regains 30 % of its max shields."},
	"smoke": {"name": "Smoke and Mirrors", "text": "Until the end of the round, enemy shots have half their hit chance."},
	"ruin": {"name": "Prophecy of Ruin", "text": "The ship your active ship targets loses all its shields."},
	"broadside": {"name": "Full Broadside", "text": "Your active ship's weapons recharge at once, and its next shot does +50 % damage."},
	"repairs": {"name": "Emergency Repairs", "text": "Every ship of yours regains 20 % of its max hull."},
	"strike": {"name": "Coordinated Strike", "text": "Until the end of the round, your ships do +40 % damage."},
	"evasive": {"name": "Evasive Pattern", "text": "For the rest of the battle, your ships get +12 evasion."},
	"jam": {"name": "Jam Fire Control", "text": "Every enemy ship loses its next shot while its weapons reset."},
	"mark": {"name": "Mark the Prey", "text": "The ship your active ship targets takes +35 % damage for the rest of the battle."},
	"brace": {"name": "Brace for Impact", "text": "Until the end of the round, your ships take half damage."},
	"fervor": {"name": "Sermon of Fire", "text": "For the rest of the battle, your ships do +15 % damage; ships in maintenance shake off their fatigue."},
	"boarding": {"name": "Boarding Party", "text": "Marines storm the ship your active ship targets: it loses 25 % of its max hull, shields or not."},
	"snare": {"name": "Gravity Snare", "text": "The ship your active ship targets loses all its evasion and 3 speed for the rest of the battle."},
}
const PALETTE := {
	"skin": ["#f0d0b4", "#ecc8a8", "#e0b090", "#d0a080", "#c89a78", "#b08870", "#a87858", "#8a5a3c", "#6e4630", "#5e3c28", "#d8c0a8", "#b0a090", "#a0b0a0", "#9890b0"],
	"hair": ["#1c1410", "#3a2a20", "#6a4024", "#a06030", "#c08040", "#d0b080", "#c0b8b0", "#e8e0d0", "#602020", "#2a3040", "#405030"],
	"trim": ["#d0a040", "#c8a040", "#b0b0b8", "#c07040", "#a04040"],
}
# Face part names (js/faces.js Faces.parts), for random portrait specs; Faces.rare are re-rolled most of the time.
const FACE_PARTS := {"bg": ["plain", "banner", "stars", "halo", "none", "grid", "planet", "bridge", "embers", "rays", "stripes"], "outfit": ["uniform", "admiral", "coat", "robe", "armor", "jumpsuit", "pilot", "noble", "cloak", "vest", "labcoat", "fur"], "head": ["oval", "square", "long", "gaunt", "round", "heart", "wide", "slim", "heavy"], "eyes": ["normal", "narrow", "wide", "closed", "cyber", "small", "sleepy", "sideways", "tired", "glowing", "mismatched"], "brows": ["flat", "stern", "raised", "heavy", "none", "arched", "angry", "thin", "bushy", "split"], "nose": ["straight", "hooked", "broad", "none", "small", "upturned", "beak", "broken"], "mouth": ["neutral", "grim", "frown", "smirk", "snarl", "smile", "grin", "thin", "pout", "wide", "sneer", "shout"], "hair": ["bald", "short", "crop", "slick", "bun", "long", "mohawk", "braids", "buzz", "receding", "fringe", "shaggy", "spiky", "curly", "sidecut", "topknot", "ponytail", "dreads", "wavy", "afro"], "beard": ["none", "stubble", "full", "goatee", "moustache", "chinstrap", "mutton", "long", "braided", "soulpatch", "handlebar"], "headgear": ["none", "hood", "cap", "helmet", "circlet", "visor", "beret", "crown", "bandana", "headset", "goggles", "tricorn", "widebrim", "implant", "horns"], "marks": ["scar", "eyepatch", "bandage", "thirdeye", "tattoo", "wrinkles", "cyberjaw", "monocle", "earring", "visor", "freckles", "mole", "warpaint", "burn", "nosering", "piercings", "veins", "tearlines", "blush", "sigil"]}
const FACE_RARE := ["crown", "horns", "glowing", "mismatched", "sigil", "veins", "tearlines", "afro", "stripes"]

# Legends: ten hand-made officers; a trading post that recruits sometimes offers one.
var legends := {
	"thorne": {"name": "Maren Thorne", "rank": "Admiral", "title": "The Unbroken Wall", "type": "brace", "passives": [["shield", 0.18], ["hull", 0.14]],
		"flavor": "Held the Ninefold Gate for forty days while the Chorus sang at her hull. Nine ships went in. Nine came out, every one of them scorched black. She has never once ordered a retreat.",
		"face": {"head": "square", "eyes": "narrow", "brows": "heavy", "nose": "broad", "mouth": "grim", "hair": "crop", "beard": "none", "headgear": "helmet", "outfit": "armor", "marks": ["scar", "wrinkles"], "bg": "banner",
			"colors": {"skin": "#c89a78", "hair": "#c0b8b0", "iris": "#7a9ab0", "cloth": "#3a3c44", "cloth2": "#a8a8b0", "trim": "#b0b0b8", "metal": "#4a4c54", "bg": "#2a1a14", "glow": "#f0c060"}}},
	"okonkwo": {"name": "Kaz Okonkwo-Vell", "rank": "Commodore", "title": "The Thunder Choir", "type": "broadside", "passives": [["physical", 0.15], ["acc", 0.07]],
		"flavor": "Tunes his batteries by ear and conducts a broadside like a hymn. Deaf in one ear, and swears it improved his aim.",
		"face": {"head": "oval", "eyes": "wide", "brows": "raised", "nose": "broad", "mouth": "smirk", "hair": "short", "beard": "full", "headgear": "cap", "outfit": "uniform", "marks": ["earring"], "bg": "plain",
			"colors": {"skin": "#6e4630", "hair": "#1c1410", "iris": "#c08040", "cloth": "#3a2a20", "cloth2": "#d0b080", "trim": "#d0a040", "metal": "#4a3a2a", "bg": "#3a1c10", "glow": "#ffb050"}}},
	"ilvane": {"name": "Sister Ilvane", "rank": "Fleet Augur", "title": "The Red Hymnal", "type": "fervor", "passives": [["dmgS", 0.18], ["speed", 2]],
		"flavor": "Preaches from the gunnery deck with a censer in one hand and a firing key in the other. Her crews do not fear death; they find it rude to keep it waiting.",
		"face": {"head": "long", "eyes": "closed", "brows": "none", "nose": "straight", "mouth": "neutral", "hair": "bald", "beard": "none", "headgear": "hood", "outfit": "robe", "marks": ["tattoo", "thirdeye"], "bg": "halo",
			"colors": {"skin": "#d8c0a8", "iris": "#ff5040", "cloth": "#5a1418", "cloth2": "#d8c8a0", "trim": "#c07040", "metal": "#3a2020", "bg": "#24080a", "glow": "#ff6040"}}},
	"merrow": {"name": "Dax Merrow", "rank": "Wing Commander", "title": "The Laughing Comet", "type": "evasive", "passives": [["speedS", 3], ["evade", 8]],
		"flavor": "Flew a lifeboat through the Shardveil on a bet and came back with the pot and three new scars. Grins when the alarms go off.",
		"face": {"head": "oval", "eyes": "normal", "brows": "raised", "nose": "straight", "mouth": "smirk", "hair": "mohawk", "beard": "stubble", "headgear": "visor", "outfit": "coat", "marks": ["scar", "freckles"], "bg": "stars",
			"colors": {"skin": "#ecc8a8", "hair": "#c04020", "iris": "#40c0f0", "cloth": "#26303a", "cloth2": "#a06030", "trim": "#c07040", "metal": "#3a4450", "bg": "#0c1420", "glow": "#40d0ff"}}},
	"arden": {"name": "Nyx Arden", "rank": "Lord Captain", "title": "The Cartographer of Lies", "type": "jam", "passives": [["acc", 0.07], ["evade", 7]],
		"flavor": "Keeps three star charts: the true one, the one she sells, and the one she lets the enemy steal. Nobody has seen her sleep, or blink.",
		"face": {"head": "gaunt", "eyes": "cyber", "brows": "flat", "nose": "hooked", "mouth": "neutral", "hair": "slick", "beard": "none", "headgear": "none", "outfit": "coat", "marks": ["monocle"], "bg": "stars",
			"colors": {"skin": "#b0a090", "hair": "#2a3040", "iris": "#a0ff80", "cloth": "#1a1e24", "cloth2": "#5a6a74", "trim": "#8a8a94", "metal": "#2a3038", "bg": "#081014", "glow": "#80ff90"}}},
	"rusk": {"name": "Halcyon Rusk", "rank": "Captain", "title": "The Patient Wrench", "type": "repairs", "passives": [["hull", 0.14], ["shield", 0.15]],
		"flavor": "Rebuilt the Penitent Star from three wrecks and a stubborn prayer. Talks to reactors the way other people talk to children.",
		"face": {"head": "square", "eyes": "narrow", "brows": "heavy", "nose": "broad", "mouth": "neutral", "hair": "short", "beard": "moustache", "headgear": "cap", "outfit": "uniform", "marks": ["cyberjaw", "wrinkles"], "bg": "plain",
			"colors": {"skin": "#e0b090", "hair": "#e8e0d0", "iris": "#6a9a70", "cloth": "#4a3a24", "cloth2": "#c8a060", "trim": "#c08040", "metal": "#5a5048", "bg": "#201a10", "glow": "#f0d070"}}},
	"vask": {"name": "Ottoline Vask", "rank": "Vice Admiral", "title": "The Hound of Tessaly", "type": "mark", "passives": [["dmgL", 0.16], ["acc", 0.06]],
		"flavor": "Has chased the same Remnant dreadnought across eleven systems. When she finally catches it, she intends to say something polite.",
		"face": {"head": "long", "eyes": "narrow", "brows": "stern", "nose": "hooked", "mouth": "frown", "hair": "braids", "beard": "none", "headgear": "none", "outfit": "admiral", "marks": ["eyepatch"], "bg": "banner",
			"colors": {"skin": "#f0d0b4", "hair": "#3a2a20", "iris": "#c0a040", "cloth": "#2a2030", "cloth2": "#b0a0c0", "trim": "#d0a040", "metal": "#3a3040", "bg": "#1a1024", "glow": "#e0c060"}}},
	"baal": {"name": "Grigor Baal", "rank": "Commander", "title": "The Anchor", "type": "boarding", "passives": [["hull", 0.14], ["dmgM", 0.15]],
		"flavor": "Has boarded forty-one ships and left with every one of them. Carries the anchor chain of the first around his shoulders; it has not been cleaned.",
		"face": {"head": "square", "eyes": "normal", "brows": "heavy", "nose": "broad", "mouth": "snarl", "hair": "bald", "beard": "full", "headgear": "none", "outfit": "armor", "marks": ["scar", "tattoo"], "bg": "plain",
			"colors": {"skin": "#a87858", "hair": "#602020", "iris": "#c06040", "cloth": "#3a2a20", "cloth2": "#8a7060", "trim": "#a04040", "metal": "#4a4040", "bg": "#200c08", "glow": "#ff7040"}}},
	"veyra": {"name": "Veyra of the Deep", "rank": "Fleet Marshal", "title": "The Drowned Star", "type": "snare", "passives": [["acc", 0.07], ["energy", 0.15]],
		"flavor": "Came back from a collapsed warp lane with her ship, her crew and nine minutes nobody can account for. Gravity bends a little when she is angry.",
		"face": {"head": "gaunt", "eyes": "wide", "brows": "none", "nose": "none", "mouth": "neutral", "hair": "long", "beard": "none", "headgear": "circlet", "outfit": "robe", "marks": ["visor", "tattoo"], "bg": "halo",
			"colors": {"skin": "#9890b0", "hair": "#e8e0d0", "iris": "#70e0ff", "cloth": "#14243a", "cloth2": "#6aa0c0", "trim": "#b0b0b8", "metal": "#243040", "bg": "#060c18", "glow": "#70e0ff"}}},
	"rook": {"name": "Tamsin Rook", "rank": "Admiral", "title": "The Old Clock", "type": "strike", "passives": [["dmgM", 0.16], ["speed", 2]],
		"flavor": "Times every salvo to the tick of a brass pocket watch older than the Ark. Seventy-nine years old, and the watch has never once been late.",
		"face": {"head": "oval", "eyes": "narrow", "brows": "stern", "nose": "straight", "mouth": "grim", "hair": "bun", "beard": "none", "headgear": "none", "outfit": "admiral", "marks": ["wrinkles", "monocle"], "bg": "banner",
			"colors": {"skin": "#e0b090", "hair": "#e8e0d0", "iris": "#8090a0", "cloth": "#1e2a3a", "cloth2": "#c8c0b0", "trim": "#d0a040", "metal": "#3a4050", "bg": "#3a2a10", "glow": "#f0d070"}}},
}

func passive_text(stat: String, v: float) -> String:
	for p in PASSIVES:
		if p[0] == stat:
			return p[3].replace("%p", str(int(round(v * 100)))).replace("%v", str(int(v)) if v == floor(v) else str(v))
	return stat

func ability(key: String) -> Dictionary:
	var a: Dictionary = ABILITIES[key].duplicate()
	a.key = key
	return a

# A legend as an officer definition (the same shape as a rolled officer).
func legend_def(key: String) -> Dictionary:
	var L: Dictionary = legends[key]
	var ps := []
	for pv in L.passives: ps.append({"stat": pv[0], "value": pv[1], "text": passive_text(pv[0], pv[1])})
	return {"name": L.name, "rank": L.rank, "title": L.title, "type": TYPES[L.type].name, "legend": key, "flavor": L.flavor,
		"face": L.face.duplicate(true), "passives": ps, "ability": ability(L.type)}

# Legends not yet in this game (hired, or on offer at a post).
func legends_left() -> Array:
	var taken := {}
	for d in G.get("officerDefs", {}).values():
		if d.get("legend"): taken[d.legend] = true
	for p in G.get("trade", []):
		var o = p.get("officer")
		if o and o.get("def") and o.def.get("legend"): taken[o.def.legend] = true
	return legends.keys().filter(func(k): return not taken.has(k))

func type_of(o) -> String:
	if not o: return ""
	if o.get("type"): return o.type
	var ak: String = o.get("ability", {}).get("key", "")
	return TYPES[ak].name if TYPES.has(ak) else ""

func _hsl(h: float, s: float, l: float) -> String:
	return "#" + _hsl_hex(h, s, l)

func _hsl_hex(h: float, s: float, l: float) -> String:
	h = fmod(fmod(h, 360.0) + 360.0, 360.0)
	var c: float = (1.0 - abs(2.0 * l - 1.0)) * s
	var x: float = c * (1.0 - abs(fmod(h / 60.0, 2.0) - 1.0))
	var m: float = l - c / 2.0
	var rgb: Array
	if h < 60: rgb = [c, x, 0]
	elif h < 120: rgb = [x, c, 0]
	elif h < 180: rgb = [0, c, x]
	elif h < 240: rgb = [0, x, c]
	elif h < 300: rgb = [x, 0, c]
	else: rgb = [c, 0, x]
	return Color(rgb[0] + m, rgb[1] + m, rgb[2] + m).to_html(false)

# A random portrait spec (eye-catching parts are re-rolled most of the time, so they stay special).
func face() -> Dictionary:
	var r := func(s: String) -> String:
		var k: String = U.pick(FACE_PARTS[s])
		if FACE_RARE.has(k) and randf() < 0.75: k = U.pick(FACE_PARTS[s])
		return k
	var h := randf() * 360.0
	var marks: Array = FACE_PARTS.marks.filter(func(m): return randf() < (0.02 if FACE_RARE.has(m) else 0.06))
	marks.shuffle()
	return {
		"head": r.call("head"), "eyes": r.call("eyes"), "brows": r.call("brows"), "nose": r.call("nose"), "mouth": r.call("mouth"), "hair": r.call("hair"),
		"beard": "none" if randf() < 0.6 else r.call("beard"), "headgear": "none" if randf() < 0.55 else r.call("headgear"), "outfit": r.call("outfit"),
		"marks": marks.slice(0, 3), "bg": r.call("bg"),
		"colors": {"skin": U.pick(PALETTE.skin), "hair": U.pick(PALETTE.hair), "iris": _hsl(randf() * 360, 0.45, 0.5), "cloth": _hsl(h, 0.3, 0.2),
			"cloth2": _hsl(h, 0.15, 0.6), "trim": U.pick(PALETTE.trim), "metal": _hsl(h, 0.08, 0.35), "glow": _hsl(randf() * 360, 0.85, 0.62), "bg": _hsl(randf() * 360, 0.35, 0.1)},
	}

# n officers with different names and one ability each (the first leads the Home Guard).
func generate(n: int = 3) -> Dictionary:
	var out := {}
	var abil: Array = U.shuffle(TYPES.keys())
	var lists := [FIRST, LAST, RANKS, TITLE_A, TITLE_B, PASTS, QUIRKS].map(func(a): return U.shuffle(a.duplicate()))
	for i in n:
		var ak: String = abil[i % abil.size()]
		var sig: Array = PASSIVES.filter(func(p): return p[0] == TYPES[ak].passive)[0]
		var others: Array = U.shuffle(PASSIVES.filter(func(p): return p != sig))
		var ps := []
		for p in [sig, others[0]]:
			var value: float
			if p[1] is int and p[2] is int: value = randi_range(p[1], p[2])
			else: value = round((p[1] + randf() * (p[2] - p[1])) * 100.0) / 100.0
			ps.append({"stat": p[0], "value": value, "text": passive_text(p[0], value)})
		out["o%d" % (i + 1)] = {
			"name": "%s %s" % [lists[0][i % lists[0].size()], lists[1][i % lists[1].size()]],
			"rank": lists[2][i % lists[2].size()],
			"title": "%s %s" % [lists[3][i % lists[3].size()], lists[4][i % lists[4].size()]],
			"type": TYPES[ak].name,
			"flavor": "%s %s" % [lists[5][i % lists[5].size()], lists[6][i % lists[6].size()]],
			"passives": ps, "ability": ability(ak), "face": face(),
		}
	return out
