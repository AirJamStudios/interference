class_name Oscilloscope
extends Node3D

# The enemy wave that was matched, so the level manager defeats that exact one
signal attack_completed(matched_wave: CompositeWave)

@export_group("References")
@export var enemy_wave : EnemyWave
@export var user_wave : UserWave

# Animate the wave on complete
var _completing_attack: bool = false
var _frozen: bool = false

func _ready() -> void:
	user_wave.target_reached.connect(_on_user_target_reached)
	user_wave.setup()

func set_enemy_wave(wave : CompositeWave) -> void:
	enemy_wave.set_wave(wave)
	# Update score also when new enemy wave
	user_wave.calc_score()

func clear_user_wave() -> void:
	user_wave.clear()

func clear_enemy_wave() -> void:
	enemy_wave.clear()
	# Reset the score bar now that there is nothing to match
	user_wave.calc_score()

func clear_waves() -> void:
	clear_user_wave()
	clear_enemy_wave()

# Frozen while paused, in dialogue or outside a level, no knob input, no drift, no matching
func set_frozen(frozen: bool) -> void:
	if frozen == _frozen:
		return
	_frozen = frozen
	user_wave.is_frozen = frozen
	# A match that happened while frozen is picked up as soon as play resumes
	if not frozen:
		user_wave.calc_score()

# User and enemy wave overlap higher than score!
# Plays animation of 3 flashes
func _on_user_target_reached() -> void:
	if _completing_attack:
		return
	var matched_wave: CompositeWave = enemy_wave.total_wave
	if matched_wave == null:
		return
	_completing_attack = true
	enemy_wave.is_locked = true
	GameManager.play_sfx(GameManager.Sfx.WAVE_COMPLETE)
	await user_wave.play_validation_flash()
	enemy_wave.is_locked = false
	_completing_attack = false
	attack_completed.emit(matched_wave)
