extends Node

## Tiny audio manager. All sounds are original CC0 files made by tools/make_audio.py.

const MUSIC_PATH := "res://assets/audio/music_loop.wav"
const SFX_NAMES := ["click", "add", "remove", "success", "fail", "bell", "page"]

var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _music_started := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music = AudioStreamPlayer.new()
	_music.name = "Music"
	add_child(_music)
	var music_stream := load(MUSIC_PATH)
	if music_stream is AudioStreamWAV:
		var wav := music_stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var frames := int(wav.get_length() * wav.mix_rate)
		if frames <= 0:
			frames = wav.data.size() / 2
		wav.loop_end = frames
	elif music_stream is AudioStreamOggVorbis:
		(music_stream as AudioStreamOggVorbis).loop = true
	_music.stream = music_stream
	for i in 6:
		var player := AudioStreamPlayer.new()
		player.name = "Sfx%d" % i
		add_child(player)
		_sfx.append(player)
	for sfx_name in SFX_NAMES:
		_streams[sfx_name] = load("res://assets/audio/%s.wav" % sfx_name)
	GameState.settings_changed.connect(_apply_settings)
	_apply_settings()
	set_process_unhandled_input(true)


func _unhandled_input(event: InputEvent) -> void:
	# Browsers only allow audio after a user gesture; the first input unlocks it.
	if not _music_started:
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
			play_music()


func play_music() -> void:
	_music_started = true
	if _music.stream == null:
		return
	if not _music.playing:
		_music.play()
	_music.stream_paused = bool(GameState.get_setting("muted", false))


func play_sfx(sfx_name: String) -> void:
	if bool(GameState.get_setting("muted", false)):
		return
	var stream: AudioStream = _streams.get(sfx_name)
	if stream == null:
		return
	for player in _sfx:
		if not player.playing:
			player.stream = stream
			player.volume_db = _linear_to_db(float(GameState.get_setting("sfx", 0.8))) - 2.0
			player.pitch_scale = randf_range(0.98, 1.02)
			player.play()
			return


func _apply_settings() -> void:
	if _music == null:
		return
	var music_volume := clampf(float(GameState.get_setting("music", 0.65)), 0.001, 1.0)
	_music.volume_db = _linear_to_db(music_volume) - 7.0
	_music.stream_paused = bool(GameState.get_setting("muted", false))


func _linear_to_db(value: float) -> float:
	return linear_to_db(clampf(value, 0.001, 1.0))
