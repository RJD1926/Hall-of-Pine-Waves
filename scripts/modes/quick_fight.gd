extends Node3D
## Playable Quick Fight (Best of 3) against a Shotokan AI Computer Opponent.

const ROUND_TIME := 99.0
const ROUNDS_TO_WIN := 2

var player: CombatFighter
var cpu: CombatFighter
var ai: AIController
var camera: Camera3D

var player_wins: int = 0
var cpu_wins: int = 0
var current_round: int = 1
var round_timer: float = ROUND_TIME
var match_active: bool = false
var round_end_delay: float = 0.0
var match_over: bool = false
var difficulty_name: String = "NORMAL"

# HUD elements
var hp_p1: ProgressBar
var hp_p2: ProgressBar
var st_p1: ProgressBar
var st_p2: ProgressBar
var timer_lbl: Label
var banner_lbl: Label
var info_lbl: Label
var score_p1_lbl: Label
var score_p2_lbl: Label
var combo_lbl: Label
var result_panel: PanelContainer
var result_title: Label
var result_sub: Label
var diff_opt: OptionButton

func _ready() -> void:
	var dojo_scene := load(GameState.selected_arena_path) as PackedScene
	if dojo_scene != null:
		add_child(dojo_scene.instantiate())

	_spawn_fighters()

	camera = Camera3D.new()
	camera.fov = 44.0
	add_child(camera)
	camera.current = true

	_build_hud()
	var touch := TouchControls.new()
	add_child(touch)
	_start_round(1)

func _spawn_fighters() -> void:
	var p_data := GameState.get_selected_character()
	# Pick a distinct rival character for Computer AI, wearing belt matching difficulty!
	var cpu_data: Dictionary = GameState.CHARACTER_ROSTER[1].duplicate()
	for c in GameState.CHARACTER_ROSTER:
		if c["id"] != p_data["id"]:
			cpu_data = c.duplicate()
			break
	difficulty_name = GameState.selected_ai_difficulty
	var cpu_belt_idx := GameState.get_belt_index_for_difficulty(difficulty_name)
	cpu_data["belt_color"] = GameState.get_belt_color_by_index(cpu_belt_idx)

	player = _create_fighter("PlayerFighter", p_data, true)
	cpu = _create_fighter("CPUFighter", cpu_data, false)
	player.opponent = cpu
	cpu.opponent = player

	ai = AIController.new()
	ai.name = "AIController"
	ai.set_difficulty_by_name(difficulty_name)
	cpu.add_child(ai)
	cpu.ai_driver = ai

	player.hit_landed.connect(_on_hit_landed)
	cpu.hit_landed.connect(_on_hit_landed)
	player.defeated.connect(_on_fighter_defeated)
	cpu.defeated.connect(_on_fighter_defeated)

func _create_fighter(node_name: String, char_data: Dictionary, is_human: bool) -> CombatFighter:
	var f := CombatFighter.new()
	f.name = node_name
	f.is_player_controlled = is_human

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

func _start_round(round_num: int) -> void:
	current_round = round_num
	round_timer = ROUND_TIME
	match_over = false
	round_end_delay = 0.0
	result_panel.visible = false

	player.reset_for_round(Vector3(-1.85, 0.15, 0.6))
	cpu.reset_for_round(Vector3(1.85, 0.15, 0.6))
	player.rotation_degrees = Vector3(0, -90, 0)
	cpu.rotation_degrees = Vector3(0, 90, 0)
	player.controls_enabled = false
	cpu.controls_enabled = false
	match_active = false

	_show_banner("ROUND %d — HAJIME!" % current_round)
	AudioManager.play_named_sfx("hajime", 1.5)
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree():
		return
	banner_lbl.visible = false
	player.controls_enabled = true
	cpu.controls_enabled = true
	match_active = true

func _process(delta: float) -> void:
	_update_camera(delta)
	_update_hud()

	if Input.is_action_just_pressed("pause_game"):
		SceneManager.change_scene("res://scenes/ui/main_menu.tscn")
		return

	if match_active:
		round_timer = maxf(0.0, round_timer - delta)
		if round_timer <= 0.0:
			_finish_round(player if player.hp >= cpu.hp else cpu, "TIME UP!")
	elif round_end_delay > 0.0 and not match_over:
		round_end_delay -= delta
		if round_end_delay <= 0.0:
			_start_round(current_round + 1)

func _update_camera(delta: float) -> void:
	if player == null or cpu == null or camera == null:
		return
	var mid := (player.global_position + cpu.global_position) * 0.5
	var dist := player.global_position.distance_to(cpu.global_position)
	var cam_z := clampf(4.6 + dist * 0.62, 4.9, 8.8)
	var desired := Vector3(clampf(mid.x, -4.0, 4.0), 1.85, clampf(mid.z + cam_z, 3.0, 8.8))
	camera.position = camera.position.lerp(desired, 7.0 * delta)
	camera.look_at(Vector3(mid.x, 1.15, mid.z), Vector3.UP)

func _update_hud() -> void:
	hp_p1.value = player.hp
	hp_p2.value = cpu.hp
	st_p1.value = player.stamina
	st_p2.value = cpu.stamina
	timer_lbl.text = "%02d" % int(ceilf(round_timer))
	score_p1_lbl.text = "●".repeat(player_wins) + "○".repeat(ROUNDS_TO_WIN - player_wins)
	score_p2_lbl.text = "●".repeat(cpu_wins) + "○".repeat(ROUNDS_TO_WIN - cpu_wins)
	if player.combo_count >= 2:
		combo_lbl.text = "%d HIT COMBO!" % player.combo_count
		combo_lbl.visible = true
	else:
		combo_lbl.visible = false

func _on_hit_landed(attacker: CombatFighter, defender: CombatFighter, move: Dictionary, blocked: bool, dmg: int) -> void:
	var tag := "BLOCKED" if blocked else "HIT"
	info_lbl.text = "%s → %s  [%s • %d DMG]" % [attacker.fighter_name, move["name"], tag, dmg]
	_spawn_hit_spark((attacker.global_position + defender.global_position) * 0.5 + Vector3(0, 1.25, 0), blocked)

func _spawn_hit_spark(pos: Vector3, blocked: bool) -> void:
	var p := CPUParticles3D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 10 if blocked else 18
	p.lifetime = 0.28
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	var mesh := SphereMesh.new()
	mesh.radius = 0.04
	mesh.height = 0.08
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.55, 0.80, 1.0) if blocked else Color(1.0, 0.72, 0.18)
	mesh.material = mat
	p.mesh = mesh
	add_child(p)
	p.emitting = true
	get_tree().create_timer(0.45).timeout.connect(p.queue_free)

func _on_fighter_defeated(loser: CombatFighter) -> void:
	if not match_active:
		return
	var winner := cpu if loser == player else player
	_finish_round(winner, "IPPON! K.O.!")

func _finish_round(winner: CombatFighter, reason: String) -> void:
	match_active = false
	player.controls_enabled = false
	cpu.controls_enabled = false

	if winner == player:
		player_wins += 1
	else:
		cpu_wins += 1

	_show_banner("%s\n%s WINS ROUND %d" % [reason, winner.fighter_name.to_upper(), current_round])
	AudioManager.play_named_sfx("ko", 2.0)

	if player_wins >= ROUNDS_TO_WIN or cpu_wins >= ROUNDS_TO_WIN:
		match_over = true
		var did_win := player_wins >= ROUNDS_TO_WIN
		var promo_msg := _record_match_result(did_win)
		await get_tree().create_timer(1.5).timeout
		if not is_inside_tree():
			return
		banner_lbl.visible = false
		AudioManager.play_named_sfx("victory" if did_win else "defeat", 1.0)
		result_title.text = "VICTORY!" if did_win else "DEFEAT"
		result_title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD if did_win else KarateUITheme.ACCENT_RED)
		result_sub.text = "Final Score: %d - %d  •  AI: %s\nXP Earned: %s  •  LV.%d  %s%s" % [
			player_wins, cpu_wins, ai.get_difficulty_name(),
			"+120 XP" if did_win else "+40 XP",
			GameState.get_player_level(),
			SaveManager.data.get("belt_rank", "White Belt"),
			promo_msg
		]
		result_panel.visible = true
	else:
		round_end_delay = 2.0

func _record_match_result(did_win: bool) -> String:
	var old_belt_idx := GameState.get_player_belt_index()
	var xp_gain := 120 if did_win else 40
	var new_xp := int(SaveManager.data.get("xp", 0)) + xp_gain
	SaveManager.data["xp"] = new_xp
	if did_win:
		SaveManager.data["wins"] = int(SaveManager.data.get("wins", 0)) + 1
	else:
		SaveManager.data["losses"] = int(SaveManager.data.get("losses", 0)) + 1
	var belt_idx := GameState.get_belt_index_for_xp(new_xp)
	SaveManager.data["belt_index"] = belt_idx
	SaveManager.data["belt_rank"] = GameState.BELT_RANKS[belt_idx]
	SaveManager.data["level"] = GameState.get_player_level()
	var col := GameState.get_belt_color_by_index(belt_idx)
	SaveManager.data["belt_color"] = [col.r, col.g, col.b]
	SaveManager.save_game()

	# Immediately update player's 3D waist belt if promoted!
	if belt_idx > old_belt_idx:
		player.setup_character(GameState.get_selected_character())
		return "\n★ BELT PROMOTED → %s! ★" % GameState.BELT_RANKS[belt_idx].to_upper()
	return ""

func _show_banner(text: String) -> void:
	banner_lbl.text = text
	banner_lbl.visible = true

func _rematch() -> void:
	player_wins = 0
	cpu_wins = 0
	_set_difficulty(diff_opt.get_item_text(diff_opt.selected))
	_start_round(1)

func _set_difficulty(new_diff: String) -> void:
	difficulty_name = new_diff.to_upper()
	GameState.selected_ai_difficulty = difficulty_name
	if ai != null:
		ai.set_difficulty_by_name(difficulty_name)
	# Also update CPU fighter's 3D waist belt color to match new difficulty!
	if cpu != null:
		var cpu_data := GameState.CHARACTER_ROSTER[1].duplicate()
		for c in GameState.CHARACTER_ROSTER:
			if c["id"] != GameState.selected_character_id:
				cpu_data = c.duplicate()
				break
		cpu_data["belt_color"] = GameState.get_belt_color_by_index(GameState.get_belt_index_for_difficulty(difficulty_name))
		cpu.setup_character(cpu_data)
	if info_lbl != null:
		info_lbl.text = "AI Difficulty set to: %s" % difficulty_name
	if diff_opt != null:
		for i in range(diff_opt.item_count):
			if diff_opt.get_item_text(i) == difficulty_name:
				diff_opt.select(i)
				break

func _make_bar_style(bg: Color, fill: Color) -> Array[StyleBoxFlat]:
	var s_bg := StyleBoxFlat.new()
	s_bg.bg_color = bg
	s_bg.border_color = Color(0.90, 0.72, 0.24, 0.85)
	s_bg.set_border_width_all(1)
	s_bg.set_corner_radius_all(3)
	var s_fill := StyleBoxFlat.new()
	s_fill.bg_color = fill
	s_fill.set_corner_radius_all(2)
	return [s_bg, s_fill]

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# Top combat HUD bar
	var top := HBoxContainer.new()
	top.anchor_left = 0.0
	top.anchor_right = 1.0
	top.offset_left = 24
	top.offset_right = -24
	top.offset_top = 18
	top.offset_bottom = 112
	top.add_theme_constant_override("separation", 18)
	layer.add_child(top)

	# P1 column
	var p1_box := VBoxContainer.new()
	p1_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(p1_box)
	var p1_name := Label.new()
	p1_name.text = "%s (YOU)" % player.fighter_name.to_upper()
	p1_name.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p1_box.add_child(p1_name)
	hp_p1 = _create_bar(p1_box, 26, Color(0.12, 0.12, 0.14), Color(0.84, 0.16, 0.16))
	st_p1 = _create_bar(p1_box, 10, Color(0.08, 0.08, 0.10), Color(0.24, 0.62, 0.96))
	score_p1_lbl = Label.new()
	score_p1_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p1_box.add_child(score_p1_lbl)

	# Timer center
	var mid := VBoxContainer.new()
	mid.custom_minimum_size = Vector2(96, 0)
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(mid)
	timer_lbl = Label.new()
	timer_lbl.text = "99"
	timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_lbl.add_theme_font_size_override("font_size", 42)
	timer_lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	mid.add_child(timer_lbl)
	var vs_lbl := Label.new()
	vs_lbl.text = "VS CPU • %s" % difficulty_name
	vs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vs_lbl.add_theme_font_size_override("font_size", 11)
	vs_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	mid.add_child(vs_lbl)

	# Live AI Difficulty switcher bar (bottom-right)
	var d_panel := PanelContainer.new()
	d_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	d_panel.offset_left = -336
	d_panel.offset_top = -62
	d_panel.offset_right = -20
	d_panel.offset_bottom = -16
	d_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.06, 0.06, 0.08, 0.82), KarateUITheme.ACCENT_GOLD, 6))
	layer.add_child(d_panel)

	var d_bar := HBoxContainer.new()
	d_bar.add_theme_constant_override("separation", 6)
	d_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	d_panel.add_child(d_bar)

	var d_tag := Label.new()
	d_tag.text = "AI:"
	d_tag.add_theme_font_size_override("font_size", 12)
	d_tag.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	d_bar.add_child(d_tag)

	for mode_name in ["EASY", "NORMAL", "HARD", "EXPERT"]:
		var db := Button.new()
		db.text = mode_name
		db.custom_minimum_size = Vector2(64, 28)
		db.add_theme_font_size_override("font_size", 11)
		KarateUITheme.style_menu_button(db, mode_name == difficulty_name)
		db.pressed.connect(func():
			_set_difficulty(mode_name)
			vs_lbl.text = "VS CPU • %s" % mode_name
			for child in d_bar.get_children():
				if child is Button:
					KarateUITheme.style_menu_button(child, child.text == mode_name)
		)
		d_bar.add_child(db)

	# CPU column
	var p2_box := VBoxContainer.new()
	p2_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(p2_box)
	var p2_name := Label.new()
	p2_name.text = "%s (CPU)" % cpu.fighter_name.to_upper()
	p2_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p2_name.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	p2_box.add_child(p2_name)
	hp_p2 = _create_bar(p2_box, 26, Color(0.12, 0.12, 0.14), Color(0.22, 0.42, 0.88))
	st_p2 = _create_bar(p2_box, 10, Color(0.08, 0.08, 0.10), Color(0.24, 0.62, 0.96))
	score_p2_lbl = Label.new()
	score_p2_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_p2_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p2_box.add_child(score_p2_lbl)

	# Technique feed & combo
	info_lbl = Label.new()
	info_lbl.anchor_left = 0.0
	info_lbl.anchor_right = 1.0
	info_lbl.offset_top = 114
	info_lbl.offset_bottom = 142
	info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_lbl.add_theme_font_size_override("font_size", 14)
	info_lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	layer.add_child(info_lbl)

	combo_lbl = Label.new()
	combo_lbl.offset_left = 28
	combo_lbl.offset_top = 146
	combo_lbl.add_theme_font_size_override("font_size", 26)
	combo_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	combo_lbl.visible = false
	layer.add_child(combo_lbl)

	# Round / KO banner
	banner_lbl = Label.new()
	banner_lbl.set_anchors_preset(Control.PRESET_CENTER)
	banner_lbl.offset_left = -360
	banner_lbl.offset_right = 360
	banner_lbl.offset_top = -70
	banner_lbl.offset_bottom = 70
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_font_size_override("font_size", 42)
	banner_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	banner_lbl.visible = false
	layer.add_child(banner_lbl)

	# Bottom controls legend
	var ctrl_panel := PanelContainer.new()
	ctrl_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	ctrl_panel.offset_left = 20
	ctrl_panel.offset_top = -62
	ctrl_panel.offset_right = 930
	ctrl_panel.offset_bottom = -16
	ctrl_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.06, 0.06, 0.08, 0.78), KarateUITheme.ACCENT_RED, 6))
	layer.add_child(ctrl_panel)
	var hint := Label.new()
	hint.text = "WASD: Move  |  J: Jab/Combo  |  W+J: Oi-zuki  |  K: Mae-geri  |  A/D+K: Mawashi  |  L (Hold): Block  |  Shift: Dodge  |  U: Special  |  ESC: Menu"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	ctrl_panel.add_child(hint)

	# Match Result / Rematch overlay
	result_panel = PanelContainer.new()
	result_panel.set_anchors_preset(Control.PRESET_CENTER)
	result_panel.offset_left = -240
	result_panel.offset_right = 240
	result_panel.offset_top = -170
	result_panel.offset_bottom = 170
	result_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	result_panel.visible = false
	layer.add_child(result_panel)

	var rvb := VBoxContainer.new()
	rvb.alignment = BoxContainer.ALIGNMENT_CENTER
	rvb.add_theme_constant_override("separation", 12)
	result_panel.add_child(rvb)

	result_title = Label.new()
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_title.add_theme_font_size_override("font_size", 36)
	rvb.add_child(result_title)

	result_sub = Label.new()
	result_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_sub.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	rvb.add_child(result_sub)

	var drow := HBoxContainer.new()
	drow.alignment = BoxContainer.ALIGNMENT_CENTER
	rvb.add_child(drow)
	var dlbl := Label.new()
	dlbl.text = "AI Difficulty:  "
	drow.add_child(dlbl)
	diff_opt = OptionButton.new()
	diff_opt.add_item("EASY")
	diff_opt.add_item("NORMAL")
	diff_opt.add_item("HARD")
	diff_opt.add_item("EXPERT")
	match difficulty_name:
		"EASY": diff_opt.select(0)
		"HARD": diff_opt.select(2)
		"EXPERT": diff_opt.select(3)
		_: diff_opt.select(1)
	drow.add_child(diff_opt)

	var rematch_btn := Button.new()
	rematch_btn.text = "REMATCH VS COMPUTER"
	rematch_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(rematch_btn, true)
	rematch_btn.pressed.connect(_rematch)
	rvb.add_child(rematch_btn)

	var menu_btn := Button.new()
	menu_btn.text = "← MAIN MENU"
	menu_btn.custom_minimum_size = Vector2(0, 40)
	KarateUITheme.style_menu_button(menu_btn, false)
	menu_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	rvb.add_child(menu_btn)

func _create_bar(parent: Control, h: float, bg: Color, fill: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, h)
	var st := _make_bar_style(bg, fill)
	bar.add_theme_stylebox_override("background", st[0])
	bar.add_theme_stylebox_override("fill", st[1])
	parent.add_child(bar)
	return bar
