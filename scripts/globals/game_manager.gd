extends Node

# Game manager handles tree play/pause logic and background music

enum Sfx { ALARM, UI_SELECT, WAVE_COMPLETE, FADE_IN, DETONATION, BUTTON_PRESS }

const SFX_STREAMS := {
	Sfx.ALARM: preload("res://assets/sound_fx/sound_fx/alarm.wav"),
	Sfx.UI_SELECT: preload("res://assets/sound_fx/sound_fx/ui_select.wav"),
	Sfx.WAVE_COMPLETE: preload("res://assets/sound_fx/sound_fx/wave_complete.wav"),
	Sfx.FADE_IN: preload("res://assets/sound_fx/sound_fx/fade_in.wav"),
	Sfx.DETONATION: preload("res://assets/sound_fx/sound_fx/detonation.wav"),
	Sfx.BUTTON_PRESS: preload("res://assets/sound_fx/sound_fx/button_press.wav"),
}

const SFX_SEMITONES := {
	Sfx.UI_SELECT: -2.0,
}

const SFX_BUS := &"SFX"
const MUSIC_BUS := &"Music"
const MUSIC_STREAM := preload("res://assets/sound_fx/music/game_music.wav")
const MUSIC_VOLUME_DB := -10.0
const MUSIC_DUCK_DB := -12.0
const MUSIC_DUCK_FADE_IN := 0.4
const MUSIC_DUCK_FADE_OUT := 0.8
const SFX_POOL_SIZE := 8

var can_pause := false
signal pause_state_changed(is_paused: bool)
signal stop_level

var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _music_ducked := false
var _music_duck_tween: Tween
var _music_fade_tween: Tween
var _music_duck_amount := 0.0
var _music_fade_gain := 1.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_sfx_pool()
	_setup_music()
	get_tree().node_added.connect(_on_node_added)
	_connect_existing_buttons.call_deferred(get_tree().root)

func _unhandled_input(event: InputEvent) -> void:
	if not can_pause:
		return
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause() -> void:
	var new_pause: bool = not get_tree().paused
	get_tree().paused = new_pause
	pause_state_changed.emit(new_pause)

func stop_level_request() -> void:
	set_game_state_active(false)
	pause_state_changed.emit(false)
	stop_level.emit()

func set_game_state_active(active: bool) -> void:
	can_pause = active
	get_tree().paused = false

func play_sfx(sfx: Sfx, volume_db := 0.0, pitch_scale := 1.0) -> void:
	var player := _get_free_sfx_player()
	player.stream = SFX_STREAMS[sfx]
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale * pow(2.0, SFX_SEMITONES.get(sfx, 0.0) / 12.0)
	player.play()

func _setup_music() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = MUSIC_STREAM
	_music_player.bus = MUSIC_BUS
	_music_player.volume_db = MUSIC_VOLUME_DB
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_player)
	_music_player.play()

func set_music_ducked(ducked: bool) -> void:
	if ducked == _music_ducked or not _music_player:
		return
	_music_ducked = ducked
	if _music_duck_tween:
		_music_duck_tween.kill()
	var duration := MUSIC_DUCK_FADE_IN if ducked else MUSIC_DUCK_FADE_OUT
	_music_duck_tween = create_tween()
	_music_duck_tween.tween_method(_set_music_duck_amount, _music_duck_amount, 1.0 if ducked else 0.0, duration)

func fade_music(gain: float, duration: float) -> void:
	if not _music_player:
		return
	if _music_fade_tween:
		_music_fade_tween.kill()
	_music_fade_tween = create_tween()
	_music_fade_tween.tween_method(_set_music_fade_gain, _music_fade_gain, clampf(gain, 0.0, 1.0), maxf(duration, 0.001))
	await _music_fade_tween.finished

func _set_music_duck_amount(value: float) -> void:
	_music_duck_amount = value
	_update_music_volume()

func _set_music_fade_gain(value: float) -> void:
	_music_fade_gain = value
	_update_music_volume()

func _update_music_volume() -> void:
	var fade_db := linear_to_db(_music_fade_gain) if _music_fade_gain > 0.0001 else -80.0
	_music_player.volume_db = maxf(MUSIC_VOLUME_DB + _music_duck_amount * MUSIC_DUCK_DB + fade_db, -80.0)

func _setup_sfx_pool() -> void:
	for i in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = SFX_BUS
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_sfx_players.append(player)

func _get_free_sfx_player() -> AudioStreamPlayer:
	for player in _sfx_players:
		if not player.playing:
			return player
	var oldest := _sfx_players[0]
	for player in _sfx_players:
		if player.get_playback_position() > oldest.get_playback_position():
			oldest = player
	return oldest

func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(_on_ui_button_pressed):
		node.pressed.connect(_on_ui_button_pressed)

func _connect_existing_buttons(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_connect_existing_buttons(child)

func _on_ui_button_pressed() -> void:
	play_sfx(Sfx.UI_SELECT)
