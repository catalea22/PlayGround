extends Node
## Music and sound effects, all generated originally for this game.

var music_volume := 0.8
var sfx_volume := 0.9
var current_music := ""
var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0
var _cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)
	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		sfx_players.append(p)


func _stream(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path)
	_cache[path] = s
	return s


func play_music(name: String, force: bool = false) -> void:
	if name == "" or (name == current_music and music_player.playing and not force):
		return
	var path := "res://assets/audio/music/%s.ogg" % name
	var s := _stream(path)
	if s == null:
		return
	current_music = name
	music_player.stream = s
	music_player.volume_db = linear_to_db(maxf(music_volume, 0.001)) - 4.0
	music_player.play()


func stop_music() -> void:
	current_music = ""
	music_player.stop()


func sfx(name: String, pitch: float = 1.0, volume: float = 1.0) -> void:
	var path := "res://assets/audio/sfx/%s.wav" % name
	var s := _stream(path)
	if s == null:
		return
	var p := sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % sfx_players.size()
	p.stream = s
	p.pitch_scale = pitch
	p.volume_db = linear_to_db(clampf(sfx_volume * volume, 0.001, 1.0)) - 2.0
	p.play()


func apply_volumes(music: float, sfx_amount: float) -> void:
	music_volume = clampf(music, 0.0, 1.0)
	sfx_volume = clampf(sfx_amount, 0.0, 1.0)
	if music_player:
		music_player.volume_db = linear_to_db(maxf(music_volume, 0.001)) - 4.0
