extends Node3D
## Character Selection with live rotating 3D fighter preview and stat display.

var preview: FighterVisual
var info_name: Label
var info_style: Label
var info_bio: Label
var info_stats: Label
var selected_idx: int = 0

func _ready() -> void:
	for i in range(GameState.CHARACTER_ROSTER.size()):
		if GameState.CHARACTER_ROSTER[i]["id"] == GameState.selected_character_id:
			selected_idx = i

	var dojo_scene := load("res://scenes/arenas/traditional_dojo.tscn") as PackedScene
	if dojo_scene != null:
		add_child(dojo_scene.instantiate())

	preview = FighterVisual.new()
	preview.position = Vector3(1.2, 0.08, 0.9)
	add_child(preview)

	var cam := Camera3D.new()
	cam.position = Vector3(0.4, 1.85, 4.35)
	cam.fov = 46.0
	add_child(cam)
	cam.current = true
	cam.look_at(Vector3(0.85, 1.15, 0.6), Vector3.UP)

	_build_ui()
	_refresh_preview()

func _process(delta: float) -> void:
	if preview != null:
		preview.rotation.y += delta * 0.65

func _refresh_preview() -> void:
	var c: Dictionary = GameState.CHARACTER_ROSTER[selected_idx].duplicate()
	# Always preview the fighter wearing the player's actual earned belt rank color!
	var b_idx := GameState.get_player_belt_index()
	c["belt_color"] = GameState.get_belt_color_by_index(b_idx)
	GameState.selected_character_id = c["id"]
	SaveManager.data["selected_character"] = c["id"]
	SaveManager.save_game()
	if preview != null:
		preview.apply_character_data(c)
	info_name.text = c["name"].to_upper()
	info_style.text = "%s  •  LV.%d  %s" % [c["style"], GameState.get_player_level(), GameState.BELT_RANKS[b_idx]]
	info_bio.text = c["bio"]
	info_stats.text = "SPEED: %d/10    STRENGTH: %d/10\nDEFENSE: %d/10    STAMINA: %d/10" % [
		c["speed"], c["strength"], c["defense"], c["stamina"]
	]

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(36, 48)
	panel.custom_minimum_size = Vector2(440, 560)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	layer.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var header := Label.new()
	header.text = "CHARACTER SELECTION"
	header.add_theme_font_size_override("font_size", 24)
	header.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(header)

	for i in range(GameState.CHARACTER_ROSTER.size()):
		var c: Dictionary = GameState.CHARACTER_ROSTER[i]
		var btn := Button.new()
		btn.text = "%s  —  %s" % [c["name"], c["style"]]
		btn.custom_minimum_size = Vector2(0, 42)
		KarateUITheme.style_menu_button(btn, i == selected_idx)
		btn.pressed.connect(func():
			selected_idx = i
			_refresh_preview()
		)
		vb.add_child(btn)

	var sep := HSeparator.new()
	vb.add_child(sep)

	info_name = Label.new()
	info_name.add_theme_font_size_override("font_size", 22)
	info_name.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(info_name)

	info_style = Label.new()
	info_style.add_theme_font_size_override("font_size", 14)
	info_style.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(info_style)

	info_bio = Label.new()
	info_bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_bio.add_theme_font_size_override("font_size", 13)
	info_bio.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	vb.add_child(info_bio)

	info_stats = Label.new()
	info_stats.add_theme_font_size_override("font_size", 14)
	info_stats.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(info_stats)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var enter_btn := Button.new()
	enter_btn.text = "ENTER DOJO WITH SELECTED FIGHTER"
	enter_btn.custom_minimum_size = Vector2(0, 44)
	KarateUITheme.style_menu_button(enter_btn, true)
	enter_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/modes/dojo_sandbox.tscn"))
	vb.add_child(enter_btn)

	var back_btn := Button.new()
	back_btn.text = "← BACK TO MAIN MENU"
	back_btn.custom_minimum_size = Vector2(0, 40)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	vb.add_child(back_btn)
