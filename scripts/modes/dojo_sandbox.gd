extends Node3D
## Playable Phase 1 dojo sandbox with player fighter, follow camera, and minimal HUD.

var fighter: KarateFighter
var camera: Camera3D
var status_label: Label

func _ready() -> void:
	var dojo_scene := load(GameState.selected_arena_path) as PackedScene
	if dojo_scene != null:
		add_child(dojo_scene.instantiate())

	var fighter_scene := load("res://scenes/characters/karate_fighter.tscn") as PackedScene
	fighter = fighter_scene.instantiate() as KarateFighter
	fighter.position = Vector3(0, 0.2, 2.2)
	add_child(fighter)
	fighter.status_updated.connect(_on_fighter_status)

	camera = Camera3D.new()
	camera.name = "FollowCamera"
	camera.position = Vector3(0, 3.1, 7.6)
	camera.fov = 52.0
	add_child(camera)
	camera.current = true

	_build_hud()
	var touch := TouchControls.new()
	add_child(touch)

func _process(delta: float) -> void:
	if fighter == null or camera == null:
		return
	var desired := fighter.position + Vector3(0.0, 2.7, 5.8)
	desired.x = clampf(desired.x, -5.2, 5.2)
	desired.z = clampf(desired.z, -2.5, 8.2)
	camera.position = camera.position.lerp(desired, 5.5 * delta)
	camera.look_at(fighter.position + Vector3(0, 1.05, 0), Vector3.UP)

	if Input.is_action_just_pressed("pause_game"):
		SceneManager.change_scene("res://scenes/ui/main_menu.tscn")

func _on_fighter_status(text: String) -> void:
	if status_label != null:
		status_label.text = "Action: %s" % text

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var char_data := GameState.get_selected_character()

	# Top-left fighter badge
	var top_panel := PanelContainer.new()
	top_panel.position = Vector2(20, 18)
	top_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	layer.add_child(top_panel)

	var top_vb := VBoxContainer.new()
	top_panel.add_child(top_vb)

	var title := Label.new()
	title.text = "%s  •  %s" % [char_data["name"].to_upper(), SaveManager.data.get("belt_rank", "White Belt")]
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	top_vb.add_child(title)

	status_label = Label.new()
	status_label.text = "Action: Stance (Kamae) — Traditional Dojo (Phase 1)"
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	top_vb.add_child(status_label)

	# Top-right back button
	var back_btn := Button.new()
	back_btn.text = "← MAIN MENU (ESC)"
	back_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	back_btn.offset_left = -224
	back_btn.offset_top = 20
	back_btn.offset_right = -20
	back_btn.offset_bottom = 60
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	layer.add_child(back_btn)

	# Bottom controls legend
	var ctrl_panel := PanelContainer.new()
	ctrl_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	ctrl_panel.offset_left = 20
	ctrl_panel.offset_top = -70
	ctrl_panel.offset_right = 860
	ctrl_panel.offset_bottom = -20
	ctrl_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.06, 0.06, 0.08, 0.78), Color(0.82, 0.14, 0.14, 0.8), 6))
	layer.add_child(ctrl_panel)

	var hint := Label.new()
	hint.text = "WASD / Arrows: Move   |   Space: Jump   |   Shift: Dodge   |   J: Punch   |   K: Kick   |   L: Block   |   U: Special"
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	ctrl_panel.add_child(hint)
