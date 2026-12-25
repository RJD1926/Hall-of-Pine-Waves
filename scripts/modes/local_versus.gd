extends Node3D
## Playable 2-Player PC/Laptop Match controlled directly by 2 Android phones over Wi-Fi WebSocket!
## Includes seamless keyboard fallback if a phone slot is not yet connected.

const ROUND_TIME := 99.0
const ROUNDS_TO_WIN := 2

var host: ControllerHost
var p1: CombatFighter
var p2: CombatFighter
var camera: Camera3D

var p1_wins: int = 0
var p2_wins: int = 0
var current_round: int = 1
var round_timer: float = ROUND_TIME
var match_active: bool = false
var match_over: bool = false
var round_end_delay: float = 0.0

var latest_inputs: Dictionary = {} # player_id (1 or 2) -> Dictionary

var hp_p1: ProgressBar
var hp_p2: ProgressBar
var st_p1: ProgressBar
var st_p2: ProgressBar
var timer_lbl: Label
var banner_lbl: Label
var info_lbl: Label
var score_p1_lbl: Label
var score_p2_lbl: Label
var result_panel: PanelContainer
var result_title: Label
var result_sub: Label

func _ready() -> void:
	host = GameState.get_or_create_local_host()
	host.input_received.connect(_on_phone_input)

	var dojo_scene := load(GameState.selected_arena_path) as PackedScene
	if dojo_scene != null:
		add_child(dojo_scene.instantiate())

	_spawn_fighters()

	camera = Camera3D.new()
	camera.fov = 44.0
	add_child(camera)
	camera.current = true

	_build_hud()
	_start_round(1)

func _exit_tree() -> void:
	if host != null and is_instance_valid(host) and host.input_received.is_connected(_on_phone_input):
		host.input_received.disconnect(_on_phone_input)

func _on_phone_input(player_id: int, input_state: Dictionary) -> void:
	# Strict channel isolation: P1 phone only drives P1, P2 phone only drives P2
	if player_id == 1 or player_id == 2:
		latest_inputs[player_id] = input_state

func _has_phone(player_id: int) -> bool:
	for p in host.get_player_list():
		if int(p["player_id"]) == player_id:
			return true
	return false

func _spawn_fighters() -> void:
	var c1 := GameState.get_character_by_id(GameState.local_p1_char_id)
	c1["belt_color"] = GameState.get_belt_color_by_index(0) # White/Gold P1 visual
	var c2 := GameState.get_character_by_id(GameState.local_p2_char_id)
	c2["belt_color"] = GameState.get_belt_color_by_index(7) # Black P2 contrast

	p1 = _create_fighter("PhonePlayer1", c1)
	p2 = _create_fighter("PhonePlayer2", c2)
	p1.is_player_controlled = false # Driven explicitly below by Phone 1 (or KB fallback)
	p2.is_player_controlled = false # Driven explicitly below by Phone 2 (or KB fallback)
	p1.opponent = p2
	p2.opponent = p1

	p1.hit_landed.connect(_on_hit)
	p2.hit_landed.connect(_on_hit)
	p1.defeated.connect(_on_defeated)
	p2.defeated.connect(_on_defeated)

func _create_fighter(node_name: String, char_data: Dictionary) -> CombatFighter:
	var f := CombatFighter.new()
	f.name = node_name
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.72
	cs.shape = cap
	cs.position = Vector3(0, 0.86, 0)
	f.add_child(cs)
	var vis := FighterVisual.new()
	vis.name = "FighterVisual"
	f.add_child(vis)
	add_child(f)
	f.setup_character(char_data)
	return f

func _apply_phone_or_kb_inputs() -> void:
	# Player 1: Phone #1 OR PC Keyboard WASD + J/K/L/U/Shift/Space
	if _has_phone(1) and latest_inputs.has(1):
		var m1: Dictionary = latest_inputs[1]
		p1.input_move = Vector2(float(m1.get("move_x", 0.0)), float(m1.get("move_y", 0.0)))
		p1.input_block = bool(m1.get("block", false))
		if bool(m1.get("punch", false)): p1.input_punch = true
		if bool(m1.get("kick", false)): p1.input_kick = true
		if bool(m1.get("jump", false)): p1.input_jump = true
		if bool(m1.get("dodge", false)): p1.input_dodge = true
		if bool(m1.get("special", false)): p1.input_special = true
	else:
		p1.input_move = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		p1.input_block = Input.is_action_pressed("action_block")
		if Input.is_action_just_pressed("action_punch"): p1.input_punch = true
		if Input.is_action_just_pressed("action_kick"): p1.input_kick = true
		if Input.is_action_just_pressed("action_jump"): p1.input_jump = true
		if Input.is_action_just_pressed("action_dodge"): p1.input_dodge = true
		if Input.is_action_just_pressed("action_special"): p1.input_special = true

	# Player 2: Phone #2 OR Arrow keys + I/O/P
	if _has_phone(2) and latest_inputs.has(2):
		var m2: Dictionary = latest_inputs[2]
		p2.input_move = Vector2(float(m2.get("move_x", 0.0)), float(m2.get("move_y", 0.0)))
		p2.input_block = bool(m2.get("block", false))
		if bool(m2.get("punch", false)): p2.input_punch = true
		if bool(m2.get("kick", false)): p2.input_kick = true
		if bool(m2.get("jump", false)): p2.input_jump = true
		if bool(m2.get("dodge", false)): p2.input_dodge = true
		if bool(m2.get("special", false)): p2.input_special = true
	else:
		var mx := 0.0
		if Input.is_key_pressed(KEY_LEFT): mx -= 1.0
		if Input.is_key_pressed(KEY_RIGHT): mx += 1.0
		var my := 0.0
		if Input.is_key_pressed(KEY_UP): my -= 1.0
		if Input.is_key_pressed(KEY_DOWN): my += 1.0
		p2.input_move = Vector2(mx, my)
		p2.input_block = Input.is_key_pressed(KEY_P)
		if Input.is_key_pressed(KEY_I): p2.input_punch = true
		if Input.is_key_pressed(KEY_O): p2.input_kick = true

func _start_round(round_num: int) -> void:
	current_round = round_num
	round_timer = ROUND_TIME
	match_over = false
	round_end_delay = 0.0
	result_panel.visible = false
	p1.reset_for_round(Vector3(-1.85, 0.15, 0.6))
	p2.reset_for_round(Vector3(1.85, 0.15, 0.6))
	p1.rotation_degrees = Vector3(0, -90, 0)
	p2.rotation_degrees = Vector3(0, 90, 0)
	p1.controls_enabled = false
	p2.controls_enabled = false
	match_active = false
	banner_lbl.text = "ROUND %d — HAJIME!" % current_round
	banner_lbl.visible = true
	AudioManager.play_named_sfx("hajime", 1.5)
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	banner_lbl.visible = false
	p1.controls_enabled = true
	p2.controls_enabled = true
	match_active = true

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause_game"):
		SceneManager.change_scene("res://scenes/multiplayer/local_lobby.tscn")
		return

	if match_active:
		_apply_phone_or_kb_inputs()
		round_timer = maxf(0.0, round_timer - delta)
		if round_timer <= 0.0:
			_finish_round(p1 if p1.hp >= p2.hp else p2, "TIME UP!")
	elif round_end_delay > 0.0 and not match_over:
		round_end_delay -= delta
		if round_end_delay <= 0.0:
			_start_round(current_round + 1)

	if p1 != null and p2 != null and camera != null:
		var mid := (p1.global_position + p2.global_position) * 0.5
		var dist := p1.global_position.distance_to(p2.global_position)
		var cam_z := clampf(4.6 + dist * 0.62, 4.9, 8.8)
		camera.position = camera.position.lerp(Vector3(clampf(mid.x, -4.0, 4.0), 1.88, clampf(mid.z + cam_z, 3.0, 8.8)), 7.0 * delta)
		camera.look_at(Vector3(mid.x, 1.18, mid.z), Vector3.UP)

	hp_p1.value = p1.hp
	hp_p2.value = p2.hp
	st_p1.value = p1.stamina
	st_p2.value = p2.stamina
	timer_lbl.text = "%02d" % int(ceilf(round_timer))
	score_p1_lbl.text = "●".repeat(p1_wins) + "○".repeat(ROUNDS_TO_WIN - p1_wins)
	score_p2_lbl.text = "●".repeat(p2_wins) + "○".repeat(ROUNDS_TO_WIN - p2_wins)

func _on_hit(attacker: CombatFighter, _defender: CombatFighter, move: Dictionary, blocked: bool, dmg: int) -> void:
	info_lbl.text = "%s → %s [%s • %d DMG]" % [attacker.fighter_name, move["name"], "BLOCKED" if blocked else "HIT", dmg]

func _on_defeated(loser: CombatFighter) -> void:
	if not match_active:
		return
	_finish_round(p2 if loser == p1 else p1, "IPPON! K.O.!")

func _finish_round(winner: CombatFighter, reason: String) -> void:
	match_active = false
	p1.controls_enabled = false
	p2.controls_enabled = false
	if winner == p1: p1_wins += 1
	else: p2_wins += 1
	banner_lbl.text = "%s\n%s WINS ROUND %d" % [reason, winner.fighter_name.to_upper(), current_round]
	banner_lbl.visible = true
	AudioManager.play_named_sfx("ko", 2.0)
	if p1_wins >= ROUNDS_TO_WIN or p2_wins >= ROUNDS_TO_WIN:
		match_over = true
		await get_tree().create_timer(1.3).timeout
		if not is_inside_tree():
			return
		banner_lbl.visible = false
		AudioManager.play_named_sfx("victory", 1.0)
		result_title.text = "%s WINS!" % ("PLAYER 1" if p1_wins >= ROUNDS_TO_WIN else "PLAYER 2")
		result_sub.text = "Final Score: %d - %d\nPhones stay connected for Rematch!" % [p1_wins, p2_wins]
		result_panel.visible = true
	else:
		round_end_delay = 2.0

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var top := HBoxContainer.new()
	top.anchor_left = 0.0
	top.anchor_right = 1.0
	top.offset_left = 24
	top.offset_right = -24
	top.offset_top = 18
	top.offset_bottom = 112
	top.add_theme_constant_override("separation", 18)
	layer.add_child(top)

	var p1b := VBoxContainer.new()
	p1b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(p1b)
	var p1n := Label.new()
	p1n.text = "P1: %s [%s]" % [p1.fighter_name.to_upper(), "PHONE 1" if _has_phone(1) else "KB: WASD/JKL"]
	p1n.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p1b.add_child(p1n)
	hp_p1 = _bar(p1b, 26, Color(0.84, 0.16, 0.16))
	st_p1 = _bar(p1b, 10, Color(0.24, 0.62, 0.96))
	score_p1_lbl = Label.new()
	score_p1_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p1b.add_child(score_p1_lbl)

	var mid := VBoxContainer.new()
	mid.custom_minimum_size = Vector2(96, 0)
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(mid)
	timer_lbl = Label.new()
	timer_lbl.text = "99"
	timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_lbl.add_theme_font_size_override("font_size", 42)
	mid.add_child(timer_lbl)
	var tag := Label.new()
	tag.text = "2P VERSUS"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	mid.add_child(tag)

	var p2b := VBoxContainer.new()
	p2b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(p2b)
	var p2n := Label.new()
	p2n.text = "P2: %s [%s]" % [p2.fighter_name.to_upper(), "PHONE 2" if _has_phone(2) else "KB: ARROWS/IOP"]
	p2n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p2b.add_child(p2n)
	hp_p2 = _bar(p2b, 26, Color(0.22, 0.42, 0.88))
	st_p2 = _bar(p2b, 10, Color(0.24, 0.62, 0.96))
	score_p2_lbl = Label.new()
	score_p2_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_p2_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p2b.add_child(score_p2_lbl)

	info_lbl = Label.new()
	info_lbl.anchor_left = 0.0
	info_lbl.anchor_right = 1.0
	info_lbl.offset_top = 114
	info_lbl.offset_bottom = 140
	info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(info_lbl)

	banner_lbl = Label.new()
	banner_lbl.set_anchors_preset(Control.PRESET_CENTER)
	banner_lbl.offset_left = -360
	banner_lbl.offset_right = 360
	banner_lbl.offset_top = -60
	banner_lbl.offset_bottom = 60
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_font_size_override("font_size", 42)
	banner_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	banner_lbl.visible = false
	layer.add_child(banner_lbl)

	result_panel = PanelContainer.new()
	result_panel.set_anchors_preset(Control.PRESET_CENTER)
	result_panel.offset_left = -220
	result_panel.offset_right = 220
	result_panel.offset_top = -140
	result_panel.offset_bottom = 140
	result_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	result_panel.visible = false
	layer.add_child(result_panel)

	var rvb := VBoxContainer.new()
	rvb.alignment = BoxContainer.ALIGNMENT_CENTER
	rvb.add_theme_constant_override("separation", 12)
	result_panel.add_child(rvb)
	result_title = Label.new()
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_title.add_theme_font_size_override("font_size", 32)
	result_title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	rvb.add_child(result_title)
	result_sub = Label.new()
	result_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rvb.add_child(result_sub)

	var rematch := Button.new()
	rematch.text = "REMATCH (P1 vs P2)"
	KarateUITheme.style_menu_button(rematch, true)
	rematch.pressed.connect(func():
		p1_wins = 0
		p2_wins = 0
		_start_round(1)
	)
	rvb.add_child(rematch)

	var lobby := Button.new()
	lobby.text = "← BACK TO LOBBY / PICK CHARACTERS"
	KarateUITheme.style_menu_button(lobby, false)
	lobby.pressed.connect(func(): SceneManager.change_scene("res://scenes/multiplayer/local_lobby.tscn"))
	rvb.add_child(lobby)

func _bar(parent: Control, h: float, fill: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.max_value = 100.0
	b.value = 100.0
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, h)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.10, 0.12)
	bg.border_color = KarateUITheme.ACCENT_GOLD
	bg.set_border_width_all(1)
	var fl := StyleBoxFlat.new()
	fl.bg_color = fill
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fl)
	parent.add_child(b)
	return b
