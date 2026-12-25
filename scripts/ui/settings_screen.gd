extends Control
## Settings screen with live graphics preset, fullscreen, and audio volume controls.

var preset_opt: OptionButton
var fs_check: CheckButton
var master_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider
var status_lbl: Label

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = KarateUITheme.BG_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 480)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var header := Label.new()
	header.text = "SETTINGS"
	header.add_theme_font_size_override("font_size", 26)
	header.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(header)

	# Graphics preset
	var p_row := HBoxContainer.new()
	vb.add_child(p_row)
	var p_lbl := Label.new()
	p_lbl.text = "Graphics Preset"
	p_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_row.add_child(p_lbl)
	preset_opt = OptionButton.new()
	preset_opt.add_item("Low (Entry Android)", 0)
	preset_opt.add_item("Medium (Balanced)", 1)
	preset_opt.add_item("High (PC / Flagship)", 2)
	match SettingsManager.graphics_preset:
		"low": preset_opt.select(0)
		"medium": preset_opt.select(1)
		_: preset_opt.select(2)
	p_row.add_child(preset_opt)

	# Fullscreen toggle
	fs_check = CheckButton.new()
	fs_check.text = "Fullscreen Mode (Desktop)"
	fs_check.button_pressed = SettingsManager.fullscreen
	vb.add_child(fs_check)

	master_slider = _make_slider_row(vb, "Master Volume", SettingsManager.master_volume)
	music_slider = _make_slider_row(vb, "Music Volume", SettingsManager.music_volume)
	sfx_slider = _make_slider_row(vb, "SFX Volume", SettingsManager.sfx_volume)

	status_lbl = Label.new()
	status_lbl.text = "Platform: %s" % PlatformManager.get_platform_name()
	status_lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	vb.add_child(status_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.text = "SAVE & APPLY"
	save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(save_btn, true)
	save_btn.pressed.connect(_on_save)
	btn_row.add_child(save_btn)

	var back_btn := Button.new()
	back_btn.text = "← MAIN MENU"
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	btn_row.add_child(back_btn)

func _make_slider_row(parent: VBoxContainer, label_text: String, value: float) -> HSlider:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(180, 0)
	row.add_child(lbl)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = value
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sl)
	return sl

func _on_save() -> void:
	match preset_opt.selected:
		0: SettingsManager.graphics_preset = "low"
		1: SettingsManager.graphics_preset = "medium"
		_: SettingsManager.graphics_preset = "high"
	SettingsManager.fullscreen = fs_check.button_pressed
	SettingsManager.master_volume = master_slider.value
	SettingsManager.music_volume = music_slider.value
	SettingsManager.sfx_volume = sfx_slider.value
	SettingsManager.apply_settings()
	SettingsManager.save_settings()
	status_lbl.text = "Settings saved & applied!"
	status_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
