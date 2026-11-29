class_name DialogueManager
extends CanvasLayer

@export_group("References")
@export var portrait_rect: TextureRect
@export var text_label: RichTextLabel

@export_group("Settings")
@export var soldier_portrait: Texture2D
@export var seconds_per_character : float = 0.03
@export var typing_sfx_volume_db : float = -3.0

const TYPING_SFX := preload("res://assets/sound_fx/sound_fx/text_dialog.wav")

var current_lines: Array = []
var current_index: int = 0
var is_typing: bool = false
var _dialogue_active: bool = false
var tween: Tween
var id: String = ""
var _typing_player: AudioStreamPlayer

# Dialogue queue
var _queue: Array[Dictionary] = []

# Set while the help screen / pause menu is open so clicks don't go to dialogue
var input_blocked: bool = false

signal dialogue_completed(id: String)

func _ready() -> void:
	hide()
	_typing_player = AudioStreamPlayer.new()
	_typing_player.stream = TYPING_SFX
	_typing_player.bus = GameManager.SFX_BUS
	_typing_player.volume_db = typing_sfx_volume_db
	add_child(_typing_player)

func reset() -> void:
	if tween:
		tween.kill()
	current_lines = []
	current_index = 0
	_set_typing(false)
	_set_dialogue_active(false)
	id = ""
	_queue.clear()
	hide()

func start_dialogue(lines: Array, p_id: String = "") -> void:
	if _dialogue_active:
		_queue.append({"lines": lines, "id": p_id})
		return
	_begin(lines, p_id)

func _begin(lines: Array, p_id: String) -> void:
	id = p_id
	current_lines = lines
	current_index = 0
	_set_dialogue_active(true)
	show()
	_show_line()

func _show_line() -> void:
	if current_index >= len(current_lines):
		end_dialogue()
		return

	portrait_rect.texture = soldier_portrait
	text_label.text = current_lines[current_index]

	text_label.visible_characters = 0
	_set_typing(true)

	# Animate typing like
	if tween:
		tween.kill()
	tween = create_tween()
	var total_chars = text_label.get_total_character_count()
	var duration = total_chars * seconds_per_character
	tween.tween_property(text_label, "visible_characters", total_chars, duration)
	tween.finished.connect(func(): _set_typing(false))

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if get_tree().paused or input_blocked:
		return

	# To skip forward
	var is_left_click = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	if event.is_action_pressed("ui_accept") or is_left_click:
		get_viewport().set_input_as_handled()
		#Finish typing or skip to next line
		if is_typing:
			tween.kill()
			text_label.visible_characters = -1
			_set_typing(false)
		else:
			current_index += 1
			_show_line()

func end_dialogue() -> void:
	_set_typing(false)
	var finished_id: String = id
	if _queue.is_empty():
		hide()
		_set_dialogue_active(false)
	else:
		# Stay active so the level can't end between queued dialogues
		var next: Dictionary = _queue.pop_front()
		_begin(next["lines"], next["id"])
	dialogue_completed.emit(finished_id)

func _exit_tree() -> void:
	# Scene changed mid-dialogue: don't leave the music ducked
	_set_dialogue_active(false)

func _set_dialogue_active(active: bool) -> void:
	_dialogue_active = active
	GameManager.set_music_ducked(active)

func is_dialogue_active() -> bool:
	return _dialogue_active

func _set_typing(typing: bool) -> void:
	is_typing = typing
	if not _typing_player:
		return
	if typing:
		_typing_player.play()
	else:
		_typing_player.stop()
