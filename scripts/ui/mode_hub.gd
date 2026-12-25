extends Control
## Honest mode-status hub for features scheduled across Phases 2–10.

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = KarateUITheme.BG_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 420)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var title := Label.new()
	title.text = GameState.pending_hub_title if GameState.pending_hub_title != "" else "MODE OVERVIEW"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(title)

	var sub := Label.new()
	sub.text = GameState.pending_hub_subtitle
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(sub)

	var phase_badge := Label.new()
	phase_badge.text = "Status: %s" % GameState.pending_hub_phase
	phase_badge.add_theme_font_size_override("font_size", 13)
	phase_badge.add_theme_color_override("font_color", KarateUITheme.ACCENT_RED)
	vb.add_child(phase_badge)

	var bullets := VBoxContainer.new()
	bullets.add_theme_constant_override("separation", 6)
	vb.add_child(bullets)
	for b in GameState.pending_hub_bullets:
		var lbl := Label.new()
		lbl.text = "•  %s" % b
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
		bullets.add_child(lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	vb.add_child(row)

	var dojo_btn := Button.new()
	dojo_btn.text = "ENTER PLAYABLE DOJO (PHASE 1)"
	dojo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dojo_btn.custom_minimum_size = Vector2(0, 44)
	KarateUITheme.style_menu_button(dojo_btn, true)
	dojo_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/modes/dojo_sandbox.tscn"))
	row.add_child(dojo_btn)

	var back_btn := Button.new()
	back_btn.text = "← MAIN MENU"
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 44)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	row.add_child(back_btn)
