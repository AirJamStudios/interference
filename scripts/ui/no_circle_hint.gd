extends Control

# "Don't turn in circles icon!!

const GREEN := Color(0.35686275, 0.99215686, 0.45490196, 1)
const RED := Color("#FF3B30")

func _draw() -> void:
	# Two arcs with arrows
	for start_deg in [20.0, 200.0]:
		var start: float = deg_to_rad(start_deg)
		var end: float = start + deg_to_rad(140.0)
		draw_arc(Vector2.ZERO, 14.0, start, end, 16, GREEN, 3.0)
		var tip := Vector2.from_angle(end) * 14.0
		var along := Vector2.from_angle(end + PI / 2.0)
		var out := Vector2.from_angle(end)
		draw_line(tip, tip - along * 7.0 + out * 5.0, GREEN, 3.0)  
		draw_line(tip, tip - along * 7.0 - out * 8.0, GREEN, 3.0)  #inner wider so its clear

	# Red circle with a slash on top
	draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 32, RED, 3.0)
	var d := Vector2(1, 1).normalized() * 24.0
	draw_line(-d, d, RED, 3.0)
