class_name TouchControls
extends CanvasLayer
## Landscape multi-touch fighting controls for standalone Android APK gameplay.
## Automatically shown on Android (or forced with force_show for PC testing).

@export var force_show: bool = false

func _ready() -> void:
	layer = 40
	if not PlatformManager.is_mobile and not force_show:
		visible = false
		return
	visible = true
	_build_controls()

func _make_action_btn(label_text: String, action_name: String, pos: Vector2, btn_size: Vector2, bg: Color) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.position = pos
	btn.custom_minimum_size = btn_size
	btn.size = btn_size
	btn.focus_mode = Control.FOCUS_NONE
	var s_norm := StyleBoxFlat.new()
	s_norm.bg_color = bg
	s_norm.border_color = KarateUITheme.ACCENT_GOLD
	s_norm.set_border_width_all(2)
	s_norm.set_corner_radius_all(int(minf(btn_size.x, btn_size.y) * 0.5))
	var s_press := s_norm.duplicate() as StyleBoxFlat
	s_press.bg_color = bg.lightened(0.32)
	btn.add_theme_stylebox_override("normal", s_norm)
	btn.add_theme_stylebox_override("pressed", s_press)
	btn.add_theme_stylebox_override("hover", s_norm)
	btn.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	btn.add_theme_font_size_override("font_size", 13)
	btn.button_down.connect(func():
		Input.action_press(action_name)
		PlatformManager.trigger_haptic(22)
	)
	btn.button_up.connect(func():
		Input.action_release(action_name)
	)
	return btn

func _build_controls() -> void:
	# Left-side directional pad (movement)
	var left_root := Control.new()
	left_root.anchor_left = 0.0
	left_root.anchor_right = 0.0
	left_root.anchor_top = 1.0
	left_root.anchor_bottom = 1.0
	left_root.offset_left = 28
	left_root.offset_top = -230
	left_root.offset_right = 240
	left_root.offset_bottom = -20
	add_child(left_root)

	var d_col := Color(0.10, 0.10, 0.14, 0.72)
	left_root.add_child(_make_action_btn("▲", "move_forward", Vector2(72, 0), Vector2(64, 64), d_col))
	left_root.add_child(_make_action_btn("▼", "move_backward", Vector2(72, 132), Vector2(64, 64), d_col))
	left_root.add_child(_make_action_btn("◄", "move_left", Vector2(4, 66), Vector2(64, 64), d_col))
	left_root.add_child(_make_action_btn("►", "move_right", Vector2(140, 66), Vector2(64, 64), d_col))

	# Right-side Shotokan combat buttons
	var right_root := Control.new()
	right_root.anchor_left = 1.0
	right_root.anchor_right = 1.0
	right_root.anchor_top = 1.0
	right_root.anchor_bottom = 1.0
	right_root.offset_left = -310
	right_root.offset_top = -235
	right_root.offset_right = -24
	right_root.offset_bottom = -20
	add_child(right_root)

	right_root.add_child(_make_action_btn("PUNCH", "action_punch", Vector2(12, 84), Vector2(82, 82), Color(0.78, 0.14, 0.14, 0.80)))
	right_root.add_child(_make_action_btn("KICK", "action_kick", Vector2(108, 118), Vector2(82, 82), Color(0.82, 0.36, 0.12, 0.80)))
	right_root.add_child(_make_action_btn("BLOCK", "action_block", Vector2(198, 72), Vector2(78, 78), Color(0.16, 0.34, 0.72, 0.80)))
	right_root.add_child(_make_action_btn("JUMP", "action_jump", Vector2(118, 22), Vector2(72, 72), Color(0.22, 0.22, 0.28, 0.78)))
	right_root.add_child(_make_action_btn("DODGE", "action_dodge", Vector2(22, 2), Vector2(74, 64), Color(0.20, 0.50, 0.32, 0.78)))
	right_root.add_child(_make_action_btn("KIAI!", "action_special", Vector2(204, -12), Vector2(76, 68), Color(0.82, 0.62, 0.12, 0.86)))
