extends Node2D

const Fighter = preload("res://scripts/fighter.gd")
const FLOOR_Y := 438.0
const ARENA_LEFT := 70.0
const ARENA_RIGHT := 890.0

var player: ShadowFighter
var enemy: ShadowFighter
var player_speed := 270.0
var player_power := 14.0
var player_max_health := 100.0
var enemy_speed := 145.0
var level := 1
var coins := 0
var wins := 0
var game_over := false
var message_time := 0.0
var enemy_attack_cd := 0.0
var player_attack_cd := 0.0
var enemy_stun := 0.0
var player_stun := 0.0
var player_dodge_time := 0.0
var round_time := 99.0
var player_y_velocity := 0.0
var enemy_y_velocity := 0.0
var held := {"left": false, "right": false, "block": false}
var hud: Label
var enemy_hud: Label
var status: Label
var menu_layer: Control
var control_layer: Control
var save := ConfigFile.new()

func _ready() -> void:
	_load_progress()
	_create_fighters()
	_create_ui()
	_show_home_dashboard()

func _load_progress() -> void:
	if save.load("user://faceless_shadow_save.cfg") == OK:
		coins = int(save.get_value("progress", "coins", 0))
		wins = int(save.get_value("progress", "wins", 0))
		player_power = float(save.get_value("progress", "power", 14.0))
		player_max_health = float(save.get_value("progress", "max_health", 100.0))
		level = int(save.get_value("progress", "level", 1))

func _save_progress() -> void:
	save.set_value("progress", "coins", coins)
	save.set_value("progress", "wins", wins)
	save.set_value("progress", "power", player_power)
	save.set_value("progress", "max_health", player_max_health)
	save.set_value("progress", "level", level)
	save.save("user://faceless_shadow_save.cfg")

func _create_fighters() -> void:
	player = Fighter.new()
	player.is_player = true
	player.power = player_power
	player.max_health = player_max_health
	player.health = player_max_health
	player.position = Vector2(300, FLOOR_Y)
	add_child(player)
	enemy = Fighter.new()
	enemy.position = Vector2(660, FLOOR_Y)
	enemy.facing = -1
	enemy.max_health = 100.0 + float(level - 1) * 13.0
	enemy.health = enemy.max_health
	enemy.power = 9.0 + float(level - 1) * 1.5
	add_child(enemy)

func _create_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	control_layer = Control.new()
	control_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(control_layer)
	hud = Label.new()
	hud.position = Vector2(24, 16)
	hud.add_theme_font_size_override("font_size", 19)
	hud.add_theme_color_override("font_color", Color(0.88, 0.72, 1))
	control_layer.add_child(hud)
	enemy_hud = Label.new()
	enemy_hud.position = Vector2(690, 16)
	enemy_hud.size = Vector2(245, 48)
	enemy_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	enemy_hud.add_theme_font_size_override("font_size", 19)
	enemy_hud.add_theme_color_override("font_color", Color(1, 0.48, 0.5))
	control_layer.add_child(enemy_hud)
	status = Label.new()
	status.position = Vector2(300, 72)
	status.size = Vector2(360, 42)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 25)
	status.add_theme_color_override("font_color", Color(1, 0.88, 0.65))
	control_layer.add_child(status)
	var left_group := HBoxContainer.new()
	left_group.position = Vector2(22, 420)
	left_group.add_theme_constant_override("separation", 8)
	control_layer.add_child(left_group)
	_add_hold_button(left_group, "◀", "left")
	_add_hold_button(left_group, "▶", "right")
	var right_group := HBoxContainer.new()
	right_group.anchor_left = 1.0
	right_group.anchor_right = 1.0
	right_group.offset_left = -360
	right_group.offset_top = 414
	right_group.offset_right = -18
	right_group.offset_bottom = -12
	right_group.alignment = BoxContainer.ALIGNMENT_END
	right_group.add_theme_constant_override("separation", 8)
	control_layer.add_child(right_group)
	_add_action_button(right_group, "BLOCK", _block_down, _block_up)
	_add_action_button(right_group, "JUMP", _jump)
	_add_action_button(right_group, "PUNCH", _punch)
	_add_action_button(right_group, "KICK", _kick)
	_add_action_button(right_group, "HEAVY", _heavy_attack)
	_add_action_button(right_group, "DODGE", _dodge)
	_add_action_button(right_group, "SWORD", _sword_attack)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.position = Vector2(458, 18)
	pause.custom_minimum_size = Vector2(48, 38)
	pause.pressed.connect(_toggle_menu)
	control_layer.add_child(pause)
	_update_hud()

func _style_button(button: Button) -> void:
	button.custom_minimum_size = Vector2(68, 58)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color(0.96, 0.91, 1))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.12, 0.07, 0.19, 0.92)
	normal.border_color = Color(0.62, 0.22, 0.86)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.35, 0.12, 0.48)
	button.add_theme_stylebox_override("pressed", pressed)

func _add_hold_button(parent: Control, caption: String, key: String) -> void:
	var b := Button.new()
	b.text = caption
	_style_button(b)
	b.button_down.connect(func(): held[key] = true)
	b.button_up.connect(func(): held[key] = false)
	parent.add_child(b)

func _add_action_button(parent: Control, caption: String, down: Callable, up: Callable = Callable()) -> void:
	var b := Button.new()
	b.text = caption
	_style_button(b)
	b.button_down.connect(down)
	if up.is_valid():
		b.button_up.connect(up)
	parent.add_child(b)

func _process(delta: float) -> void:
	if game_over:
		return
	message_time = maxf(0.0, message_time - delta)
	round_time = maxf(0.0, round_time - delta)
	if round_time <= 0.0:
		_end_round(player.health >= enemy.health)
		return
	if message_time <= 0.0:
		status.text = ""
	_update_hud()
	_update_player(delta)
	_update_enemy(delta)
	_update_combat(delta)
	queue_redraw()

func _update_player(delta: float) -> void:
	if player_stun > 0.0:
		player_stun -= delta
		return
	var direction := 0.0
	if held.left or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction -= 1.0
	if held.right or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction += 1.0
	player.facing = 1 if enemy.position.x > player.position.x else -1
	if held.block or Input.is_key_pressed(KEY_L):
		player.guarding = true
		player.pose = "block"
	else:
		player.guarding = false
		player.position.x += direction * player_speed * delta
		if direction != 0.0:
			player.pose = "walk"
			player.walk_phase += delta * 12.0
		elif player.pose == "walk":
			player.pose = "idle"
	player.position.x = clampf(player.position.x, ARENA_LEFT, ARENA_RIGHT)
	if (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE)) and player.position.y >= FLOOR_Y - 1:
		_jump()
	if Input.is_key_pressed(KEY_J):
		_punch()
	if Input.is_key_pressed(KEY_K):
		_kick()

func _update_enemy(delta: float) -> void:
	if enemy_stun > 0.0:
		enemy_stun -= delta
		return
	enemy.facing = 1 if player.position.x > enemy.position.x else -1
	var distance := absf(player.position.x - enemy.position.x)
	if distance > 83.0:
		enemy.position.x += signf(player.position.x - enemy.position.x) * enemy_speed * delta
		enemy.pose = "walk"
		enemy.walk_phase += delta * 8.0
	else:
		enemy.guarding = player.pose in ["punch", "kick", "heavy"] and randf() < 0.55
		enemy.pose = "block" if enemy.guarding else "idle"
		enemy_attack_cd -= delta
		if enemy_attack_cd <= 0.0:
			_enemy_attack()
			enemy_attack_cd = randf_range(0.85, 1.45) * maxf(0.65, 1.0 - float(level - 1) * 0.025)
	enemy.position.x = clampf(enemy.position.x, ARENA_LEFT, ARENA_RIGHT)

func _update_combat(delta: float) -> void:
	player_dodge_time = maxf(0.0, player_dodge_time - delta)
	player_attack_cd = maxf(0.0, player_attack_cd - delta)
	if player.position.y < FLOOR_Y:
		player_y_velocity += 900.0 * delta
		player.position.y = minf(FLOOR_Y, player.position.y + player_y_velocity * delta)
		if player.position.y >= FLOOR_Y:
			player_y_velocity = 0.0
	if enemy.position.y < FLOOR_Y:
		enemy_y_velocity += 900.0 * delta
		enemy.position.y = minf(FLOOR_Y, enemy.position.y + enemy_y_velocity * delta)
		if enemy.position.y >= FLOOR_Y:
			enemy_y_velocity = 0.0
	if player.health <= 0.0:
		_end_round(false)
	elif enemy.health <= 0.0:
		_end_round(true)

func _punch() -> void:
	if game_over or player_attack_cd > 0.0 or player_stun > 0.0:
		return
	player.guarding = false
	player.set_pose("punch", 0.24)
	player_attack_cd = 0.42
	_try_player_hit(17.0, 92.0)

func _kick() -> void:
	if game_over or player_attack_cd > 0.0 or player_stun > 0.0:
		return
	player.guarding = false
	player.set_pose("kick", 0.32)
	player_attack_cd = 0.62
	_try_player_hit(24.0, 112.0)

func _heavy_attack() -> void:
	if game_over or player_attack_cd > 0.0 or player_stun > 0.0:
		return
	player.guarding = false
	player.set_pose("heavy", 0.48)
	player_attack_cd = 0.82
	_try_player_hit(34.0, 118.0)

func _sword_attack() -> void:
	if game_over or player_attack_cd > 0.0 or player_stun > 0.0:
		return
	player.guarding = false
	player.set_pose("slash", 0.42)
	player_attack_cd = 0.72
	_try_player_hit(30.0, 150.0)

func _dodge() -> void:
	if game_over or player_dodge_time > 0.0 or player_stun > 0.0:
		return
	player_dodge_time = 0.62
	player.set_pose("dodge", 0.42)
	player.position.x = clampf(player.position.x - float(player.facing) * 92.0, ARENA_LEFT, ARENA_RIGHT)

func _try_player_hit(damage: float, reach: float) -> void:
	var delta_x := enemy.position.x - player.position.x
	if absf(delta_x) <= reach and signf(delta_x) == player.facing and absf(enemy.position.y - player.position.y) < 48.0:
		var actual := damage + player_power - 14.0
		if enemy.guarding:
			actual *= 0.28
		enemy.health = maxf(0.0, enemy.health - actual)
		enemy.hit_flash = 0.12
		enemy_stun = 0.16
		enemy.set_pose("hurt", 0.18)
		enemy.position.x += player.facing * 12.0

func _enemy_attack() -> void:
	if game_over:
		return
	var use_kick := randf() < 0.35
	enemy.guarding = false
	enemy.set_pose("kick" if use_kick else "punch", 0.32 if use_kick else 0.25)
	var attack_reach := 118.0 if use_kick else 100.0
	if absf(player.position.x - enemy.position.x) <= attack_reach and player_dodge_time <= 0.0:
		var damage := enemy.power * (1.3 if use_kick else 1.0)
		if player.guarding:
			damage *= 0.18
		player.health = maxf(0.0, player.health - damage)
		if not player.guarding:
			player.hit_flash = 0.12
			player_stun = 0.14
			player.set_pose("hurt", 0.18)

func _jump() -> void:
	if game_over or player.position.y < FLOOR_Y - 1.0:
		return
	player_y_velocity = -430.0
	player.set_pose("jump", 0.28)

func _block_down() -> void:
	held.block = true

func _block_up() -> void:
	held.block = false
	player.guarding = false

func _end_round(won: bool) -> void:
	game_over = true
	if won:
		coins += 35 + level * 5
		wins += 1
		_show_message("VICTORY  •  +%d COINS" % (35 + level * 5), 0.0)
	else:
		_show_message("DEFEATED  •  TRAIN AND RETURN", 0.0)
	_save_progress()
	_show_result_menu(won)

func _show_message(message: String, duration: float) -> void:
	status.text = message
	message_time = duration

func _update_hud() -> void:
	if is_instance_valid(player) and is_instance_valid(enemy):
		hud.text = "FACELESS  •  LV %d\nHP  %d/%d   •   COINS %d" % [level, int(player.health), int(player.max_health), coins]
		enemy_hud.text = "RIVAL %d\nHP  %d/%d" % [level, int(enemy.health), int(enemy.max_health)]

func _toggle_menu() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()
		menu_layer = null
		get_tree().paused = false
		return
	_show_menu("PAUSED", false)

func _show_home_dashboard() -> void:
	game_over = true
	_show_menu("SHADOW FIGHTER", false, true)

func _show_result_menu(won: bool) -> void:
	_show_menu("VICTORY" if won else "DEFEAT", true)

func _show_menu(title_text: String, result: bool, home: bool = false) -> void:
	get_tree().paused = true
	menu_layer = Control.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	control_layer.add_child(menu_layer)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.008, 0.03, 0.9)
	menu_layer.add_child(shade)
	var panel := VBoxContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -190
	panel.offset_top = -190 if home else -145
	panel.offset_right = 190
	panel.offset_bottom = 190 if home else 145
	panel.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_theme_constant_override("separation", 12)
	menu_layer.add_child(panel)
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 31)
	title.add_theme_color_override("font_color", Color(0.85, 0.42, 1))
	panel.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "FACELESS TECH  •  ENTER THE SHADOW ARENA" if home else ("LEVEL %d   •   WINS %d   •   COINS %d" % [level, wins, coins])
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", Color(0.78, 0.72, 0.85))
	panel.add_child(subtitle)
	if home:
		_add_menu_button(panel, "START FIGHT", _start_fight)
		_add_menu_button(panel, "UPGRADE POWER  •  50 COINS", _upgrade_power)
		_add_menu_button(panel, "UPGRADE HEALTH  •  50 COINS", _upgrade_health)
		var stats := Label.new()
		stats.text = "PLAYER LEVEL %d     WINS %d\nCOINS %d     ATTACK POWER %d" % [level, wins, coins, int(player_power)]
		stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats.add_theme_color_override("font_color", Color(0.72, 0.66, 0.82))
		panel.add_child(stats)
	elif not result:
		_add_menu_button(panel, "UPGRADE POWER  •  50 COINS", _upgrade_power)
		_add_menu_button(panel, "UPGRADE HEALTH  •  50 COINS", _upgrade_health)
		_add_menu_button(panel, "RESUME", _toggle_menu)
		_add_menu_button(panel, "MAIN DASHBOARD", _return_home)
	else:
		_add_menu_button(panel, "NEXT FIGHT" if enemy.health <= 0.0 else "TRY AGAIN", _next_fight if enemy.health <= 0.0 else _restart_round)
		_add_menu_button(panel, "MAIN DASHBOARD", _return_home)

func _add_menu_button(parent: Control, caption: String, action: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(340, 44)
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", Color(0.96, 0.91, 1))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.07, 0.19, 0.98)
	style.border_color = Color(0.62, 0.22, 0.86)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	b.add_theme_stylebox_override("normal", style)
	b.pressed.connect(action)
	parent.add_child(b)

func _start_fight() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()
		menu_layer = null
	game_over = false
	get_tree().paused = false
	player.health = player_max_health
	enemy.health = enemy.max_health
	enemy_attack_cd = 0.8
	round_time = 99.0
	_show_message("ROUND %d  •  FIGHT!" % level, 1.8)

func _return_home() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()
		menu_layer = null
	game_over = true
	player.health = player_max_health
	enemy.health = enemy.max_health
	player.position = Vector2(300, FLOOR_Y)
	enemy.position = Vector2(660, FLOOR_Y)
	get_tree().paused = false
	_show_home_dashboard()

func _upgrade_power() -> void:
	if coins < 50:
		_show_message("NOT ENOUGH COINS", 1.4)
		return
	coins -= 50
	player_power += 3.0
	player.power = player_power
	_save_progress()
	_show_message("POWER UPGRADED", 1.4)
	_refresh_menu()

func _upgrade_health() -> void:
	if coins < 50:
		_show_message("NOT ENOUGH COINS", 1.4)
		return
	coins -= 50
	player_max_health += 20.0
	player.max_health = player_max_health
	player.health = player_max_health
	_save_progress()
	_show_message("HEALTH UPGRADED", 1.4)
	_refresh_menu()

func _refresh_menu() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()
		menu_layer = null
	_show_home_dashboard()

func _restart_round() -> void:
	if is_instance_valid(menu_layer):
		menu_layer.queue_free()
		menu_layer = null
	game_over = false
	player.health = player_max_health
	player.max_health = player_max_health
	enemy.health = enemy.max_health
	player.position = Vector2(300, FLOOR_Y)
	enemy.position = Vector2(660, FLOOR_Y)
	player_stun = 0.0
	enemy_stun = 0.0
	player_attack_cd = 0.0
	enemy_attack_cd = 0.8
	round_time = 99.0
	get_tree().paused = false
	_show_message("FIGHT!", 1.2)

func _next_fight() -> void:
	level += 1
	_save_progress()
	enemy.max_health = 100.0 + float(level - 1) * 13.0
	enemy.power = 9.0 + float(level - 1) * 1.5
	_restart_round()
	enemy.health = enemy.max_health
	_show_message("LEVEL %d  •  NEW RIVAL" % level, 1.8)
 
func _draw() -> void:
	# Layered dusk sky and moonlit mountain arena.
	draw_rect(Rect2(0, 0, 960, 540), Color("#090714"))
	draw_rect(Rect2(0, 0, 960, 335), Color("#15102a"))
	draw_circle(Vector2(760, 112), 66, Color(0.72, 0.45, 0.88, 0.12))
	draw_circle(Vector2(760, 112), 43, Color("#d9b5ed"))
	draw_circle(Vector2(775, 101), 43, Color("#21152f"))
	for i in range(34):
		var sx := float((i * 137 + 43) % 950)
		var sy := float((i * 71 + 19) % 275)
		draw_circle(Vector2(sx, sy), 1.0 + float(i % 2), Color(0.86, 0.73, 1.0, 0.45))
	# Distant mountain layers.
	draw_colored_polygon(PackedVector2Array([Vector2(0,300),Vector2(115,190),Vector2(205,274),Vector2(340,160),Vector2(470,286),Vector2(610,185),Vector2(760,282),Vector2(870,174),Vector2(960,255),Vector2(960,438),Vector2(0,438)]), Color("#21172f"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,355),Vector2(155,260),Vector2(280,350),Vector2(425,235),Vector2(570,348),Vector2(720,248),Vector2(875,350),Vector2(960,285),Vector2(960,438),Vector2(0,438)]), Color("#100d1d"))
	# Temple gate, pillars, roof and hanging lanterns.
	draw_rect(Rect2(355, 205, 250, 233), Color("#080710"))
	draw_rect(Rect2(374, 226, 212, 212), Color("#21142b"))
	draw_rect(Rect2(398, 250, 164, 188), Color("#0c0914"))
	draw_colored_polygon(PackedVector2Array([Vector2(320,215),Vector2(480,158),Vector2(640,215),Vector2(617,230),Vector2(480,185),Vector2(343,230)]), Color("#080610"))
	draw_line(Vector2(342, 215), Vector2(618, 215), Color("#8d4b9e", 0.7), 3.0)
	for px in [365.0, 595.0]:
		draw_rect(Rect2(px, 214, 13, 224), Color("#080610"))
		draw_rect(Rect2(px - 5, 210, 23, 8), Color("#9b5ba7"))
		draw_line(Vector2(px + 6, 240), Vector2(px + 6, 438), Color("#57305f"), 2.0)
	# Foreground bamboo and broken fencing.
	for bx in [34.0, 70.0, 900.0, 936.0]:
		draw_line(Vector2(bx, 195), Vector2(bx + 7, 438), Color("#07060d"), 8.0)
		for by in [250.0, 315.0, 380.0]:
			draw_line(Vector2(bx - 3, by), Vector2(bx + 9, by + 3), Color("#30203a"), 2.0)
	# Arena floor, perspective boards and glowing boundary.
	draw_rect(Rect2(0, FLOOR_Y, 960, 102), Color("#08070e"))
	draw_rect(Rect2(0, FLOOR_Y, 960, 4), Color("#9a4dc0"))
	draw_line(Vector2(0, FLOOR_Y + 5), Vector2(960, FLOOR_Y + 5), Color(0.83, 0.4, 1.0, 0.45), 2.0)
	for i in range(19):
		var x := float(i) * 54.0
		draw_line(Vector2(x, FLOOR_Y + 8), Vector2(x - 55, 540), Color(0.36, 0.19, 0.44, 0.32), 1.0)
	for y in [466.0, 495.0, 524.0]:
		draw_line(Vector2(0, y), Vector2(960, y), Color(0.26, 0.14, 0.32, 0.35), 1.0)
	# HUD plates, round timer and health bars.
	draw_rect(Rect2(18, 12, 300, 78), Color(0.025, 0.018, 0.04, 0.86))
	draw_rect(Rect2(642, 12, 300, 78), Color(0.025, 0.018, 0.04, 0.86))
	draw_rect(Rect2(18, 12, 300, 3), Color("#a84bd0"))
	draw_rect(Rect2(642, 12, 300, 3), Color("#d84b61"))
	if is_instance_valid(player) and is_instance_valid(enemy):
		var p_ratio := clampf(player.health / maxf(1.0, player.max_health), 0.0, 1.0)
		var e_ratio := clampf(enemy.health / maxf(1.0, enemy.max_health), 0.0, 1.0)
		draw_rect(Rect2(28, 72, 270, 9), Color("#29172e"))
		draw_rect(Rect2(28, 72, 270 * p_ratio, 9), Color("#a943d2"))
		draw_rect(Rect2(662, 72, 270, 9), Color("#35171e"))
		draw_rect(Rect2(662 + 270 * (1.0 - e_ratio), 72, 270 * e_ratio, 9), Color("#df465b"))
		draw_circle(Vector2(480, 47), 28, Color("#21152e"))
		draw_arc(Vector2(480, 47), 28, 0.0, TAU, 48, Color("#a75ac6"), 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(469, 53), "VS", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f4d8ff"))
		draw_string(ThemeDB.fallback_font, Vector2(462, 88), "%02d" % int(ceil(round_time)), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f4d8ff"))
	# Soft stage lights.
	draw_circle(Vector2(260, 280), 100, Color(0.48, 0.12, 0.68, 0.045))
	draw_circle(Vector2(700, 275), 100, Color(0.75, 0.12, 0.2, 0.04))
