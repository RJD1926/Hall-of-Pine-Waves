extends Control
## Mobile Controller Download & Setup Hub (honest APK status, zero fake downloads).

var status_lbl: Label
var apk_path := "res://exports/android/karate-arena-3d.apk"

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = KarateUITheme.BG_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 500)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var title := Label.new()
	title.text = "MOBILE PC CONTROLLER & APK DOWNLOAD"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(title)

	var desc := Label.new()
	desc.text = "The Android APK includes two independent modes:\n•  PLAY GAME — Full standalone karate game on your phone (no PC needed)\n•  PC CONTROLLER — Wireless gamepad connecting to your PC via QR code over Wi-Fi"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(desc)

	var abs_apk := ProjectSettings.globalize_path(apk_path)
	var exists := FileAccess.file_exists(apk_path)

	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.06, 0.06, 0.08, 0.90), KarateUITheme.ACCENT_RED if not exists else Color(0.22, 0.72, 0.35), 6))
	vb.add_child(box)

	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 6)
	box.add_child(bvb)

	var st_title := Label.new()
	st_title.text = "ANDROID APK STATUS: %s" % ("READY TO INSTALL" if exists else "NOT BUILT YET (Phase 5 Required)")
	st_title.add_theme_font_size_override("font_size", 15)
	st_title.add_theme_color_override("font_color", Color(0.35, 0.90, 0.45) if exists else KarateUITheme.ACCENT_GOLD)
	bvb.add_child(st_title)

	var st_body := Label.new()
	if exists:
		st_body.text = "APK found at:\n%s\nTransfer to your Android phone and install." % abs_apk
	else:
		st_body.text = "Target build path: %s\nTo compile a real installable APK on this PC, OpenJDK 17, Android SDK, and Godot 4.8 Export Templates must be installed first (Phase 5).\nLive QR pairing & WebSocket multi-phone rooms arrive in Phases 6–7." % abs_apk
	st_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st_body.add_theme_font_size_override("font_size", 12)
	st_body.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	bvb.add_child(st_body)

	status_lbl = Label.new()
	status_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(status_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var dl_btn := Button.new()
	dl_btn.text = "⬇  DOWNLOAD / OPEN ANDROID CONTROLLER APK"
	dl_btn.custom_minimum_size = Vector2(0, 44)
	KarateUITheme.style_menu_button(dl_btn, true)
	dl_btn.pressed.connect(func():
		var folder := ProjectSettings.globalize_path("res://exports/android")
		DirAccess.make_dir_recursive_absolute(folder)
		if FileAccess.file_exists(apk_path):
			OS.shell_open(folder)
			status_lbl.text = "Opened APK folder! Copy karate-arena-3d.apk to your Android phone."
		else:
			OS.shell_open(folder)
			status_lbl.text = "APK is not built yet — opened exports/android folder. Build it in Phase 5 after installing Android SDK + OpenJDK 17."
	)
	vb.add_child(dl_btn)

	var client_btn := Button.new()
	client_btn.text = "🎮  OPEN PC CONTROLLER MODE (CONNECT TO PC HOST)"
	client_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(client_btn, false)
	client_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/controller/pc_controller_client.tscn"))
	vb.add_child(client_btn)

	var back_btn := Button.new()
	back_btn.text = "← BACK TO MAIN MENU"
	back_btn.custom_minimum_size = Vector2(0, 40)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	vb.add_child(back_btn)
