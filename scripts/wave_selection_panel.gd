class_name WaveSelectionPanel
extends Node3D

signal minus_pressed
signal plus_pressed
signal left_pressed
signal right_pressed

@export var left_button: PressButton3D
@export var right_button: PressButton3D
@export var minus_button: PressButton3D
@export var plus_button: PressButton3D

@export_group("Plus Hint")
@export var glow_strength: float = 1.5
@export var glow_pulses_per_sec: float = 1.0

var _plus_materials: Array[StandardMaterial3D] = []


func _ready() -> void:
	left_button.pressed.connect(func(): left_pressed.emit())
	right_button.pressed.connect(func(): right_pressed.emit())
	minus_button.pressed.connect(func(): minus_pressed.emit())
	plus_button.pressed.connect(func(): plus_pressed.emit())

	# Copy into glow meshes
	for child in plus_button.get_children():
		if child is MeshInstance3D:
			var mat := child.get_surface_override_material(0) as StandardMaterial3D
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = 0.0
			_plus_materials.append(mat)

# Pulse glow
func set_plus_glow(on: bool) -> void:
	var energy := 0.0
	if on:
		var t := Time.get_ticks_msec() / 1000.0
		energy = glow_strength * (0.5 + 0.5 * sin(t * TAU * glow_pulses_per_sec))
	for mat in _plus_materials:
		mat.emission_energy_multiplier = energy
