extends Control

# Small mouse helper that slide lef to right to make it super obv

const GREEN := Color(0.35686275, 0.99215686, 0.45490196, 1)
const BG := Color(0.02, 0.08, 0.03, 1) 
const DISTANCE := 45.0
const SPEED := 3.0

var _start_x: float

func _ready() -> void:
	_start_x = position.x

func _process(_delta: float) -> void:
	position.x = _start_x + sin(Time.get_ticks_msec() / 1000.0 * SPEED) * DISTANCE

func _draw() -> void:
	draw_rect(Rect2(-11, -16, 22, 32), BG)
	draw_rect(Rect2(-11, -16, 11, 12), GREEN)
	draw_rect(Rect2(-11, -16, 22, 32), GREEN, false, 3.0)
	draw_line(Vector2(-11, -4), Vector2(11, -4), GREEN, 3.0)
	draw_line(Vector2(0, -16), Vector2(0, -4), GREEN, 3.0)
