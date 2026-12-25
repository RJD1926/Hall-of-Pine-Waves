extends Node3D
## Animated 3D Main Menu with live dojo, breathing karate fighter, and all 12 navigation actions.

var camera: Camera3D
var hero_visual: FighterVisual
var _cam_time: float = 0.0
var _profile_name_lbl: Label
var _name_overlay: ColorRect

func _ready() -> void:
	_setup_background_3d()
	_build_ui()

func _setup_background_3d() -> void:
	var dojo_scene := load("res://scenes/arenas/traditional_dojo.tscn") as PackedScene
	if dojo_scene != null:
		add_child(dojo_scene.instantiate())

	hero_visual = FighterVisual.new()
	hero_visual.name = "MenuHero"
	hero_visual.position = Vector3(1.15, 0.08, 1.35)
	# Fighter forward is -Z; -162 deg faces hero toward the camera with heroic 3/4 angle
	hero_visual.rotation_degrees = Vector3(0, -162, 0)
	add_child(hero_visual)
	hero_visual.apply_character_data(GameState.get_selected_character())

	# Soft warm portrait key light on hero face (no blowout)
	var face_light := OmniLight3D.new()
	face_light.position = Vector3(0.55, 2.05, 3.0)
	face_light.light_color = Color(1.0, 0.90, 0.78)
	face_light.light_energy = 0.65
	face_light.omni_range = 6.0
	add_child(face_light)

	camera = Camera3D.new()
	camera.name = "MenuCamera"
	camera.position = Vector3(0.42, 1.72, 4.35)
	camera.fov = 40.0
	add_child(camera)
	camera.current = true
	camera.look_at(Vector3(0.68, 1.38, 0.8), Vector3.UP)

func _process(delta: float) -> void:
	_cam_time += delta
	if camera != null:
		camera.position.x = 0.42 + sin(_cam_time * 0.42) * 0.24
		camera.position.y = 1.72 + cos(_cam_time * 0.34) * 0.07
		camera.position.z = 4.35 + sin(_cam_time * 0.22) * 0.14
		camera.look_at(Vector3(0.68, 1.38, 0.8), Vector3.UP)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# Cinematic widescreen letterbox bars
	var bar_top := ColorRect.new()
	bar_top.anchor_left = 0.0
	bar_top.anchor_right = 1.0
	bar_top.anchor_top = 0.0
	bar_top.anchor_bottom = 0.0
	bar_top.offset_bottom = 18
	bar_top.color = Color(0.02, 0.02, 0.03, 0.92)
	bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bar_top)

	var bar_bot := ColorRect.new()
	bar_bot.anchor_left = 0.0
	bar_bot.anchor_right = 1.0
	bar_bot.anchor_top = 1.0
	bar_bot.anchor_bottom = 1.0
	bar_bot.offset_top = -18
	bar_bot.color = Color(0.02, 0.02, 0.03, 0.92)
	bar_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bar_bot)

	# Subtle left gradient vignette for crisp typography contrast
	var vignette := ColorRect.new()
	vignette.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	vignette.custom_minimum_size = Vector2(470, 0)
	vignette.color = Color(0.03, 0.03, 0.05, 0.62)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(vignette)

	var scroll := ScrollContainer.new()
	scroll.anchor_left = 0.0
	scroll.anchor_top = 0.0
	scroll.anchor_right = 0.0
	scroll.anchor_bottom = 1.0
	scroll.offset_left = 36
	scroll.offset_top = 24
	scroll.offset_right = 396
	scroll.offset_bottom = -24
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layer.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)

	# Title block
	var title := Label.new()
	title.text = "KARATE ARENA 3D"
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vbox.add_child(title)

	var tagline := Label.new()
	tagline.text = "TRAIN. FIGHT. MASTER."
	tagline.add_theme_font_size_override("font_size", 13)
	tagline.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vbox.add_child(tagline)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = KarateUITheme.ACCENT_RED
	vbox.add_child(divider)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	vbox.add_child(spacer)

	# All 12 required menu items
	var items := [
		["1.  CONTINUE", true, _on_continue],
		["2.  STORY MODE", false, _on_story_mode],
		["3.  QUICK FIGHT", false, _on_quick_fight],
		["4.  TRAINING MODE", false, _on_training_mode],
		["5.  TOURNAMENT", false, _on_tournament],
		["6.  LOCAL MULTIPLAYER", false, _on_local_multiplayer],
		["7.  ONLINE MULTIPLAYER", false, _on_online_multiplayer],
		["8.  CHARACTER SELECTION", false, _on_character_select],
		["9.  KATA ACADEMY", false, _on_kata_academy],
		["10. PLAYER PROFILE", false, _on_player_profile],
		["11. SETTINGS", false, _on_settings],
		["12. EXIT", false, _on_exit]
	]

	for item in items:
		var btn := Button.new()
		btn.text = item[0]
		btn.custom_minimum_size = Vector2(310, 39)
		btn.add_theme_font_size_override("font_size", 14)
		KarateUITheme.style_menu_button(btn, item[1])
		btn.pressed.connect(item[2])
		vbox.add_child(btn)

	# Right-bottom AI Difficulty selector (applies to Quick Fight immediately)
	var diff_panel := PanelContainer.new()
	diff_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	diff_panel.offset_left = -332
	diff_panel.offset_top = -152
	diff_panel.offset_right = -28
	diff_panel.offset_bottom = -104
	diff_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.06, 0.06, 0.08, 0.82), KarateUITheme.ACCENT_RED, 6))
	layer.add_child(diff_panel)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 5)
	diff_row.alignment = BoxContainer.ALIGNMENT_CENTER
	diff_panel.add_child(diff_row)

	var diff_lbl := Label.new()
	diff_lbl.text = "AI:"
	diff_lbl.add_theme_font_size_override("font_size", 11)
	diff_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	diff_row.add_child(diff_lbl)

	for m_name in ["EASY", "NORMAL", "HARD", "EXPERT"]:
		var mb := Button.new()
		mb.text = m_name
		mb.custom_minimum_size = Vector2(62, 28)
		mb.add_theme_font_size_override("font_size", 10)
		KarateUITheme.style_menu_button(mb, m_name == GameState.selected_ai_difficulty)
		mb.pressed.connect(func():
			GameState.selected_ai_difficulty = m_name
			for child in diff_row.get_children():
				if child is Button:
					KarateUITheme.style_menu_button(child, child.text == m_name)
		)
		diff_row.add_child(mb)

	# Right-bottom platform & profile badge
	var badge := PanelContainer.new()
	badge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	badge.offset_left = -320
	badge.offset_top = -96
	badge.offset_right = -28
	badge.offset_bottom = -24
	badge.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.06, 0.06, 0.08, 0.78), KarateUITheme.ACCENT_GOLD, 6))
	layer.add_child(badge)

	var bvb := VBoxContainer.new()
	badge.add_child(bvb)

	var b_idx := GameState.get_player_belt_index()
	var b_color := GameState.get_belt_color_by_index(b_idx)
	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 8)
	bvb.add_child(b_row)

	var b_swatch := ColorRect.new()
	b_swatch.color = b_color
	b_swatch.custom_minimum_size = Vector2(26, 12)
	b_row.add_child(b_swatch)

	var b_name := Label.new()
	b_name.text = "%s  •  LV.%d  %s" % [
		SaveManager.data.get("username", "Kenji"),
		GameState.get_player_level(),
		GameState.BELT_RANKS[b_idx]
	]
	b_name.add_theme_font_size_override("font_size", 13)
	b_name.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	_profile_name_lbl = b_name
	b_row.add_child(b_name)

	var b_plat := Label.new()
	b_plat.text = "XP: %d / %d  •  %s" % [
		int(SaveManager.data.get("xp", 0)),
		GameState.get_next_belt_xp(),
		PlatformManager.get_platform_name()
	]
	b_plat.add_theme_font_size_override("font_size", 11)
	b_plat.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	bvb.add_child(b_plat)

	# Right-top quick action: Mobile PC Controller & APK Download
	var ctrl_btn := Button.new()
	ctrl_btn.text = "⬇ MOBILE CONTROLLER APK"
	ctrl_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	ctrl_btn.offset_left = -268
	ctrl_btn.offset_top = 24
	ctrl_btn.offset_right = -28
	ctrl_btn.offset_bottom = 62
	ctrl_btn.add_theme_font_size_override("font_size", 12)
	KarateUITheme.style_menu_button(ctrl_btn, true)
	ctrl_btn.pressed.connect(_on_mobile_controller)
	layer.add_child(ctrl_btn)

	# First-launch Player Name prompt (works identically on PC & Android!)
	if not bool(SaveManager.data.get("profile_initialized", false)):
		_build_name_prompt(layer)

func _build_name_prompt(layer: CanvasLayer) -> void:
	_name_overlay = ColorRect.new()
	_name_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_name_overlay.color = Color(0.02, 0.02, 0.04, 0.84)
	layer.add_child(_name_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_name_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 250)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var t := Label.new()
	t.text = "WELCOME TO KARATE ARENA 3D"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 22)
	t.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(t)

	var sub := Label.new()
	sub.text = "Enter your fighter name (saved for PC & Mobile):"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(sub)

	var input := LineEdit.new()
	input.placeholder_text = "e.g. Aryan, Kenji, Akira..."
	input.text = str(SaveManager.data.get("username", ""))
	input.max_length = 20
	input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	input.custom_minimum_size = Vector2(0, 42)
	vb.add_child(input)

	var save_fn := func():
		var entered := input.text.strip_edges()
		if entered == "":
			entered = "Fighter"
		SaveManager.data["username"] = entered
		SaveManager.data["profile_initialized"] = true
		SaveManager.save_game()
		if _profile_name_lbl != null:
			var b_idx := GameState.get_player_belt_index()
			_profile_name_lbl.text = "%s  •  LV.%d  %s" % [entered, GameState.get_player_level(), GameState.BELT_RANKS[b_idx]]
		if _name_overlay != null:
			_name_overlay.queue_free()
			_name_overlay = null

	input.text_submitted.connect(func(_txt): save_fn.call())

	var ok_btn := Button.new()
	ok_btn.text = "CONFIRM & ENTER DOJO"
	ok_btn.custom_minimum_size = Vector2(0, 44)
	KarateUITheme.style_menu_button(ok_btn, true)
	ok_btn.pressed.connect(save_fn)
	vb.add_child(ok_btn)
	input.grab_focus()

func _on_continue() -> void:
	GameState.current_mode = GameState.GameMode.TRAINING
	SceneManager.change_scene("res://scenes/modes/dojo_sandbox.tscn")

func _on_story_mode() -> void:
	GameState.current_mode = GameState.GameMode.STORY
	SceneManager.change_scene("res://scenes/modes/story_mode.tscn")

func _on_quick_fight() -> void:
	GameState.current_mode = GameState.GameMode.QUICK_FIGHT
	SceneManager.change_scene("res://scenes/modes/quick_fight.tscn")

func _on_training_mode() -> void:
	GameState.current_mode = GameState.GameMode.TRAINING
	SceneManager.change_scene("res://scenes/modes/dojo_sandbox.tscn")

func _on_tournament() -> void:
	GameState.current_mode = GameState.GameMode.TOURNAMENT
	GameState.set_hub_info(
		"TOURNAMENT MODE",
		"8-player knockout bracket: Quarter-finals, Semi-finals & Finals.",
		"Scheduled for Phase 10",
		[
			"Round-by-round 1v1 bracket progression",
			"Champion podium & belt XP rewards",
			"Works with AI, local controllers, or online players"
		]
	)
	SceneManager.change_scene("res://scenes/ui/mode_hub.tscn")

func _on_local_multiplayer() -> void:
	GameState.current_mode = GameState.GameMode.LOCAL_MULTIPLAYER
	SceneManager.change_scene("res://scenes/multiplayer/local_lobby.tscn")

func _on_online_multiplayer() -> void:
	GameState.current_mode = GameState.GameMode.ONLINE_MULTIPLAYER
	GameState.set_hub_info(
		"ONLINE MULTIPLAYER",
		"Cross-platform PC vs Android matchmaking & private rooms.",
		"Node.js / Express / PostgreSQL Backend arriving in Phase 9",
		[
			"Server-authoritative match validation & JWT authentication",
			"Public matchmaking, room codes & match history",
			"Cross-platform parity across Windows & Android"
		]
	)
	SceneManager.change_scene("res://scenes/ui/mode_hub.tscn")

func _on_character_select() -> void:
	SceneManager.change_scene("res://scenes/ui/character_select.tscn")

func _on_kata_academy() -> void:
	GameState.current_mode = GameState.GameMode.KATA_ACADEMY
	GameState.set_hub_info(
		"SHOTOKAN KATA ACADEMY",
		"Step-by-step authentic Shotokan kata training & stance scoring.",
		"Scheduled for Phase 10",
		[
			"Heian Shodan, Nidan, Sandan, Yondan, Godan",
			"Tekki Shodan & Bassai Dai",
			"Direction indicators, timing feedback & best-score history"
		]
	)
	SceneManager.change_scene("res://scenes/ui/mode_hub.tscn")

func _on_player_profile() -> void:
	SceneManager.change_scene("res://scenes/ui/profile_screen.tscn")

func _on_settings() -> void:
	SceneManager.change_scene("res://scenes/ui/settings_screen.tscn")

func _on_mobile_controller() -> void:
	GameState.current_mode = GameState.GameMode.CONTROLLER_MODE
	SceneManager.change_scene("res://scenes/controller/mobile_controller_hub.tscn")

func _on_exit() -> void:
	SaveManager.save_game()
	get_tree().quit()
