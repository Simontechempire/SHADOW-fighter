extends Node2D
class_name ShadowFighter

var is_player := false
var health := 100.0
var max_health := 100.0
var facing := 1
var pose := "idle"
var pose_time := 0.0
var hit_flash := 0.0
var walk_phase := 0.0
var power := 12.0
var guarding := false

func _process(delta: float) -> void:
	pose_time = maxf(0.0, pose_time - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	if pose_time <= 0.0 and pose in ["punch", "kick", "hurt", "jump"]:
		pose = "idle"
	queue_redraw()

func set_pose(value: String, duration: float = 0.22) -> void:
	pose = value
	pose_time = duration

func _draw() -> void:
	var ink := Color(0.015, 0.012, 0.025) if not is_player else Color(0.035, 0.025, 0.065)
	var edge := Color(0.72, 0.22, 1.0) if is_player else Color(1.0, 0.20, 0.25)
	if hit_flash > 0.0:
		ink = Color(0.9, 0.85, 1.0)
	var s := float(facing)
	var head := Vector2(0, -83)
	draw_circle(head, 13, ink)
	draw_arc(head, 13, PI, TAU, 24, edge, 2.0)
	draw_line(Vector2(0, -69), Vector2(0, -32), ink, 13.0, true)
	if guarding:
		draw_line(Vector2(2, -61), Vector2(20 * s, -82), edge, 7.0, true)
	elif pose == "punch":
		draw_line(Vector2(0, -61), Vector2(42 * s, -54), ink, 9.0, true)
		draw_circle(Vector2(45 * s, -54), 6, edge)
	elif pose == "kick":
		draw_line(Vector2(0, -32), Vector2(39 * s, -17), ink, 10.0, true)
		draw_circle(Vector2(42 * s, -17), 6, edge)
	else:
		draw_line(Vector2(0, -60), Vector2(-18, -43), ink, 8.0, true)
		draw_line(Vector2(0, -60), Vector2(18, -43), ink, 8.0, true)
	var stride := sin(walk_phase) * 10.0 if pose == "walk" else 0.0
	draw_line(Vector2(-2, -32), Vector2(-13 + stride, 0), ink, 11.0, true)
	draw_line(Vector2(2, -32), Vector2(13 - stride, 0), ink, 11.0, true)
	draw_circle(Vector2(0, -83), 3.0, edge)
	if guarding:
		draw_arc(Vector2(0, -50), 48, -1.0, 1.0, 18, edge, 2.0)
