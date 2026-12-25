class_name KarateUITheme
extends RefCounted
## Shared martial-arts color palette and stylebox helpers.

const BG_BLACK := Color(0.05, 0.05, 0.07, 1.0)
const BG_CHARCOAL := Color(0.10, 0.10, 0.13, 0.90)
const BG_PANEL := Color(0.08, 0.08, 0.11, 0.86)
const TEXT_WHITE := Color(0.96, 0.95, 0.92, 1.0)
const TEXT_MUTED := Color(0.72, 0.72, 0.76, 1.0)
const ACCENT_RED := Color(0.82, 0.14, 0.14, 1.0)
const ACCENT_RED_DARK := Color(0.55, 0.08, 0.08, 1.0)
const ACCENT_GOLD := Color(0.90, 0.72, 0.24, 1.0)
const ACCENT_BLUE := Color(0.15, 0.28, 0.56, 1.0)

static func make_panel_style(bg: Color = BG_PANEL, border: Color = ACCENT_GOLD, radius: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	return s

static func make_button_style(bg: Color, border: Color, border_left: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = border_left
	s.border_width_right = 1
	s.border_width_top = 1
	s.border_width_bottom = 1
	s.set_corner_radius_all(5)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 9
	s.content_margin_bottom = 9
	return s

static func style_menu_button(btn: Button, primary: bool = false) -> void:
	var normal_bg := Color(0.68, 0.11, 0.11, 0.92) if primary else Color(0.10, 0.10, 0.13, 0.84)
	var hover_bg := Color(0.84, 0.15, 0.15, 0.98) if primary else Color(0.19, 0.15, 0.16, 0.95)
	var press_bg := Color(0.48, 0.07, 0.07, 1.0) if primary else Color(0.75, 0.12, 0.12, 0.95)
	var border_normal := ACCENT_GOLD if primary else Color(0.82, 0.14, 0.14, 0.85)
	btn.add_theme_stylebox_override("normal", make_button_style(normal_bg, border_normal))
	btn.add_theme_stylebox_override("hover", make_button_style(hover_bg, ACCENT_GOLD, 6))
	btn.add_theme_stylebox_override("pressed", make_button_style(press_bg, ACCENT_GOLD, 6))
	btn.add_theme_stylebox_override("focus", make_button_style(hover_bg, ACCENT_GOLD, 6))
	btn.add_theme_color_override("font_color", TEXT_WHITE)
	btn.add_theme_color_override("font_hover_color", ACCENT_GOLD)
	btn.add_theme_color_override("font_pressed_color", TEXT_WHITE)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
