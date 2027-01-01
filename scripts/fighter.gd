extends Node2D
class_name ShadowFighter

var is_player := false
var health := 100.0
var max_health := 100.0
var facing := 1
var pose := "idle"
var pose_time := 0.0
var pose_duration := 0.22
var hit_flash := 0.0
var walk_phase := 0.0
var power := 12.0
var guarding := false
var attack_variant := 0
var breathing := 0.0

func _process(delta: float) -> void:
	breathing += delta
	pose_time = maxf(0.0, pose_time - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	if pose_time <= 0.0 and pose in ["punch", "kick", "hurt", "jump", "heavy", "dodge"]:
		pose = "idle"
	queue_redraw()

func set_pose(value: String, duration: float = 0.22) -> void:
	pose = value
	pose_time = duration
	pose_duration = maxf(0.01, duration)
	if value in ["punch", "kick", "heavy", "slash"]:
		attack_variant = (attack_variant + 1) % 3

func _draw() -> void:
	var ink := Color(0.012, 0.009, 0.022) if not is_player else Color(0.026, 0.016, 0.045)
	var edge := Color(0.76, 0.25, 1.0) if is_player else Color(1.0, 0.19, 0.25)
	if hit_flash > 0.0:
		ink = Color(0.86, 0.78, 1.0)
	var f := float(facing)
	var bob := sin(breathing * 2.2) * 1.5 if pose == "idle" else 0.0
	var stride := sin(walk_phase) if pose == "walk" else 0.0
	var attack_motion := sin((1.0 - pose_time / pose_duration) * PI) if pose in ["punch", "kick", "heavy", "slash"] else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(f, 1))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_set_transform(Vector2(0, 5), 0.0, Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, 35, Color(0.0, 0.0, 0.0, 0.48))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(f, 1))
	draw_circle(Vector2(0, -47), 54, Color(edge.r, edge.g, edge.b, 0.035))
	if pose == "hurt":
		draw_arc(Vector2(0, -55), 39, 3.2, 5.8, 22, Color(1.0, 0.25, 0.3, 0.55), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(f, 1))
	var back_hip := Vector2(-7, -35 + bob)
	var front_hip := Vector2(7, -35 + bob)
	var back_knee := Vector2(-15 - stride * 10.0, -17)
	var front_knee := Vector2(15 + stride * 10.0, -17)
	var back_foot := Vector2(-21 - stride * 14.0, -2)
	var front_foot := Vector2(21 + stride * 14.0, -2)
	if pose == "kick":
		front_knee = Vector2(24 + attack_motion * 10.0, -28)
		front_foot = Vector2(58 + attack_motion * 20.0, -19)
	elif pose == "jump":
		back_knee = Vector2(-25, -8)
		front_knee = Vector2(24, -10)
		back_foot = Vector2(-38, -1)
		front_foot = Vector2(39, -2)
	elif pose == "dodge":
		back_knee = Vector2(-26, -12)
		front_knee = Vector2(22, -12)
		back_foot = Vector2(-34, -2)
		front_foot = Vector2(34, -2)
	draw_line(back_hip, back_knee, ink, 13, true)
	draw_line(back_knee, back_foot, ink, 10, true)
	draw_line(front_hip, front_knee, ink, 14, true)
	draw_line(front_knee, front_foot, ink, 11, true)
	draw_circle(back_knee, 5, ink)
	draw_circle(front_knee, 5, ink)
	draw_colored_polygon(PackedVector2Array([Vector2(-13,-68+bob),Vector2(10,-70+bob),Vector2(17,-43+bob),Vector2(10,-31+bob),Vector2(-11,-31+bob),Vector2(-18,-46+bob)]), ink)
	draw_line(Vector2(-12, -51 + bob), Vector2(13, -46 + bob), edge.darkened(0.45), 3, true)
	draw_line(Vector2(-11, -34 + bob), Vector2(13, -34 + bob), edge, 3, true)
	draw_circle(Vector2(0, -83 + bob), 12, ink)
	draw_colored_polygon(PackedVector2Array([Vector2(-10,-89+bob),Vector2(-4,-102+bob),Vector2(7,-97+bob),Vector2(12,-87+bob),Vector2(5,-91+bob),Vector2(-3,-87+bob)]), ink)
	draw_arc(Vector2(0, -83 + bob), 12, 3.25, 5.8, 18, edge, 1.6)
	draw_line(Vector2(-9, -77 + bob), Vector2(8, -77 + bob), edge.darkened(0.25), 2, true)
	draw_colored_polygon(PackedVector2Array([Vector2(-12,-66+bob),Vector2(12,-67+bob),Vector2(21,-58+bob),Vector2(5,-55+bob),Vector2(-15,-58+bob)]), ink)
	var scarf_wave := sin(breathing * 5.0) * 5.0 + attack_motion * 8.0
	draw_line(Vector2(-9, -64 + bob), Vector2(-29 - scarf_wave, -56 + bob), edge, 4, true)
	draw_line(Vector2(-29 - scarf_wave, -56 + bob), Vector2(-43 - scarf_wave, -62 + bob), ink, 5, true)
	var shoulder := Vector2(11, -62 + bob)
	var rear_shoulder := Vector2(-10, -61 + bob)
	var elbow := Vector2(24, -48)
	var fist := Vector2(31, -39)
	if guarding:
		elbow = Vector2(20, -71)
		fist = Vector2(10, -87)
	elif pose == "punch":
		elbow = Vector2(30, -56)
		fist = Vector2(31 + attack_motion * 34.0, -54)
	elif pose == "heavy":
		elbow = Vector2(40, -38)
		fist = Vector2(38 + attack_motion * 22.0, -20)
	elif pose == "slash":
		elbow = Vector2(26 + attack_motion * 12.0, -72)
		fist = Vector2(45 + attack_motion * 15.0, -62)
	elif pose == "hurt":
		elbow = Vector2(2, -43)
		fist = Vector2(-8, -39)
	draw_line(rear_shoulder, Vector2(-22, -47), ink, 8, true)
	draw_line(Vector2(-22, -47), Vector2(-25, -38), ink, 7, true)
	draw_line(shoulder, elbow, ink, 10, true)
	draw_line(elbow, fist, ink, 9, true)
	draw_circle(fist, 6, ink)
	if pose in ["punch", "heavy"]:
		draw_arc(fist, 17, -0.9, 0.9, 16, Color(edge.r, edge.g, edge.b, 0.85), 2.2)
	if pose == "slash":
		var blade_base := fist + Vector2(1, 0)
		var blade_tip := fist + Vector2(62 + attack_motion * 12.0, -43)
		draw_line(blade_base, blade_tip, Color("#d8d4e8"), 5.0, true)
		draw_line(blade_base + Vector2(0, 3), blade_tip + Vector2(0, 3), edge, 2.0, true)
		draw_arc(Vector2(32, -58), 74, -1.25, 0.65, 28, Color(edge.r, edge.g, edge.b, 0.85), 3.0)
	if guarding:
		draw_arc(Vector2(8, -57), 43, -1.2, 1.1, 24, edge, 2.5)
	draw_line(front_knee + Vector2(-5, 5), front_knee + Vector2(5, 2), edge.darkened(0.3), 2, true)
	draw_set_transform(Vector2.ZERO)
