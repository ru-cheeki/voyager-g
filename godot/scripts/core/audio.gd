# Voyager — sound. Plays the recorded effects in assets/sfx (construct, cycle, evade, explode, hull, shield); the other
# effects of js/sfx.js (synthesised in the browser), the music engine (js/music.js) and the ship's voice (js/voice.js)
# are not ported yet: their calls land here and are ignored, so they can be filled in later without touching the rules.
extends Node

var enabled := true
var volume := 0.6
var _players: Array[AudioStreamPlayer] = []
var _streams := {}
const FILES := {"construct": "construct", "cycle": "cycle", "miss": "evade", "explode": "explode", "hull": "hull", "shield": "shield"}

func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	for k in FILES:
		var path := "res://assets/sfx/%s.mp3" % FILES[k]
		if ResourceLoader.exists(path): _streams[k] = load(path)

func sfx(key: String, rate: float = 1.0) -> void:
	if not enabled or not _streams.has(key): return
	for p in _players:
		if not p.playing:
			p.stream = _streams[key]
			p.pitch_scale = rate
			p.volume_db = linear_to_db(volume)
			p.play()
			return

func voice(_key: String) -> void: pass
func music_battle(_level: float) -> void: pass
