extends Node
## Centralized scene navigation with smooth fade transitions.

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _is_transitioning: bool = false

func _ready() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.03, 0.03, 0.05, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)

func change_scene(path: String) -> void:
	if _is_transitioning:
		return
	if not ResourceLoader.exists(path):
		push_error("SceneManager: Scene does not exist: %s" % path)
		return
	_is_transitioning = true
	var tw := create_tween()
	tw.tween_property(_fade_rect, "color:a", 1.0, 0.2)
	await tw.finished
	get_tree().change_scene_to_file(path)
	var tw_in := create_tween()
	tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.25)
	await tw_in.finished
	_is_transitioning = false
