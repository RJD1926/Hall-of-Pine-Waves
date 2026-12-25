class_name KarateFighter
extends CharacterBody3D
## Playable Phase 1 Karate Fighter controller with smooth 3D movement, jumping, dodging, and pose previews.

signal status_updated(state_text: String)

@export var move_speed: float = 5.4
@export var jump_velocity: float = 6.2
@export var dodge_speed: float = 10.5
@export var turn_speed: float = 12.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var visual: FighterVisual
var _dodge_timer: float = 0.0
var _dodge_dir: Vector3 = Vector3.ZERO
var _last_action_label: String = "Stance (Kamae)"

func _ready() -> void:
	visual = $FighterVisual as FighterVisual
	if visual != null:
		visual.apply_character_data(GameState.get_selected_character())

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if _dodge_timer > 0.0:
		_dodge_timer = maxf(0.0, _dodge_timer - delta)
		velocity.x = _dodge_dir.x * dodge_speed
		velocity.z = _dodge_dir.z * dodge_speed
		if visual != null:
			visual.anim_state = "dodge"
		move_and_slide()
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var move_dir := Vector3(input_vec.x, 0.0, input_vec.y)
	if move_dir.length_squared() > 1.0:
		move_dir = move_dir.normalized()

	if Input.is_action_just_pressed("action_jump") and is_on_floor():
		velocity.y = jump_velocity
		_last_action_label = "Jump"
		status_updated.emit(_last_action_label)

	if Input.is_action_just_pressed("action_dodge") and is_on_floor():
		_dodge_timer = 0.24
		_dodge_dir = move_dir if move_dir.length() > 0.1 else -transform.basis.z
		_last_action_label = "Dodge Step"
		status_updated.emit(_last_action_label)
		return

	if move_dir.length() > 0.08:
		velocity.x = move_dir.x * move_speed
		velocity.z = move_dir.z * move_speed
		var target_yaw := atan2(-move_dir.x, -move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, turn_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 8.0 * delta)

	# Phase 1 pose triggers (full hitboxes, stamina, combos arrive in Phase 2)
	if Input.is_action_just_pressed("action_punch"):
		if visual != null:
			visual.trigger_preview_action("punch")
		_last_action_label = "Oi-zuki Preview (Combat Phase 2)"
		status_updated.emit(_last_action_label)
	elif Input.is_action_just_pressed("action_kick"):
		if visual != null:
			visual.trigger_preview_action("kick")
		_last_action_label = "Mae-geri Preview (Combat Phase 2)"
		status_updated.emit(_last_action_label)
	elif Input.is_action_just_pressed("action_block"):
		if visual != null:
			visual.trigger_preview_action("block")
		_last_action_label = "Age-uke Preview (Combat Phase 2)"
		status_updated.emit(_last_action_label)
	elif Input.is_action_just_pressed("action_special"):
		if visual != null:
			visual.trigger_preview_action("special")
		_last_action_label = "Special Preview (Combat Phase 2)"
		status_updated.emit(_last_action_label)

	if visual != null:
		if not is_on_floor():
			visual.anim_state = "jump"
		elif Vector2(velocity.x, velocity.z).length() > 0.25:
			visual.anim_state = "walk"
		else:
			visual.anim_state = "stance"

	move_and_slide()
