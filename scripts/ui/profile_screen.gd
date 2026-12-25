extends Control
## Player Profile screen showing username, stats, XP, and fictional in-game belt progression.

var name_edit: LineEdit
var saved_lbl: Label

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = KarateUITheme.BG_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(580, 500)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var header := Label.new()
	header.text = "PLAYER PROFILE"
	header.add_theme_font_size_override("font_size", 26)
	header.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(header)

	var row := HBoxContainer.new()
	vb.add_child(row)
	var u_lbl := Label.new()
	u_lbl.text = "Fighter Name: "
	row.add_child(u_lbl)
	name_edit = LineEdit.new()
	name_edit.text = str(SaveManager.data.get("username", "Kenji"))
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_edit)

	var belt_idx := GameState.get_player_belt_index()
	var stats := Label.new()
	stats.text = "Level: %d   •   Current Rank: %s (Worn on 3D Waist)\nXP: %d / %d to next belt   |   Wins: %d   |   Losses: %d" % [
		GameState.get_player_level(),
		GameState.BELT_RANKS[belt_idx],
		int(SaveManager.data.get("xp", 0)),
		GameState.get_next_belt_xp(),
		int(SaveManager.data.get("wins", 0)),
		int(SaveManager.data.get("losses", 0))
	]
	stats.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(stats)

	var belt_title := Label.new()
	belt_title.text = "Belt Progression Path (Fictional In-Game Ranks):"
	belt_title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(belt_title)

	var belt_rows := VBoxContainer.new()
	belt_rows.add_theme_constant_override("separation", 4)
	vb.add_child(belt_rows)
	for i in range(GameState.BELT_RANKS.size()):
		var brow := HBoxContainer.new()
		brow.add_theme_constant_override("separation", 10)
		belt_rows.add_child(brow)
		var sw := ColorRect.new()
		sw.color = GameState.get_belt_color_by_index(i)
		sw.custom_minimum_size = Vector2(36, 14)
		brow.add_child(sw)
		var mark := "★ CURRENT (WORN)" if i == belt_idx else ("✓ UNLOCKED" if i < belt_idx else "Locked (%d XP)" % GameState.BELT_XP_THRESHOLDS[i])
		var bl := Label.new()
		bl.text = "%d. %s  —  %s" % [i + 1, GameState.BELT_RANKS[i], mark]
		bl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD if i == belt_idx else KarateUITheme.TEXT_MUTED)
		brow.add_child(bl)

	saved_lbl = Label.new()
	saved_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(saved_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	vb.add_child(btns)

	var save_btn := Button.new()
	save_btn.text = "SAVE PROFILE"
	save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(save_btn, true)
	save_btn.pressed.connect(func():
		SaveManager.data["username"] = name_edit.text.strip_edges() if name_edit.text.strip_edges() != "" else "Kenji"
		SaveManager.save_game()
		saved_lbl.text = "Profile saved locally!"
	)
	btns.add_child(save_btn)

	var back_btn := Button.new()
	back_btn.text = "← MAIN MENU"
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	btns.add_child(back_btn)
