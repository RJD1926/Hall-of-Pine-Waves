class_name CombatFighter
extends CharacterBody3D
## Playable or AI-driven Shotokan karate fighter with full 60 Hz frame data, HP, stamina, blocking, combos, and knockback.

signal hit_landed(attacker: CombatFighter, defender: CombatFighter, move: Dictionary, blocked: bool, dmg: int)
signal state_changed(text: String)
signal defeated(fighter: CombatFighter)

enum FighterState { IDLE, MOVE, ATTACK, BLOCK, DODGE, HITSTUN, BLOCKSTUN, KO }

const MAX_HP := 100.0
const MAX_STAMINA := 100.0
const GRAVITY := 18.5
const WALK_SPEED := 4.2
const JUMP_VELOCITY := 6.8
const DODGE_SPEED := 10.5
const HIT_CONE_DOT := 0.25 # ~75 deg frontal arc

@export var fighter_name: String = "Kenji Kuroda"
@export var is_player_controlled: bool = true

var visual: FighterVisual
var opponent: CombatFighter = null
var ai_driver: Node = null

var hp: float = MAX_HP
var stamina: float = MAX_STAMINA
var state: FighterState = FighterState.IDLE
var facing_dir: Vector3 = Vector3(1, 0, 0)

# Frame counters (60 Hz)
var active_move_id: String = ""
var active_move: Dictionary = {}
var move_frame: int = 0
var move_has_hit: bool = false
var last_move_id: String = ""
var same_move_cooldown: int = 0
var stun_frames: int = 0
var dodge_frames: int = 0
var dodge_dir: Vector3 = Vector3.ZERO
var hitstop_frames: int = 0
var combo_count: int = 0
var combo_reset_timer: float = 0.0
var controls_enabled: bool = true

# Unified input state (filled by human keyboard OR AI driver!)
var input_move: Vector2 = Vector2.ZERO
var input_punch: bool = false
var input_kick: bool = false
var input_block: bool = false
var input_jump: bool = false
var input_dodge: bool = false
var input_special: bool = false

var _prev_punch_time: float = -10.0
var _sim_time: float = 0.0

func _ready() -> void:
	visual = $FighterVisual as FighterVisual

func setup_character(char_data: Dictionary) -> void:
	fighter_name = str(char_data.get("name", fighter_name))
	if visual != null:
		visual.apply_character_data(char_data)

func reset_for_round(spawn_pos: Vector3) -> void:
	global_position = spawn_pos
	velocity = Vector3.ZERO
	hp = MAX_HP
	stamina = MAX_STAMINA
	state = FighterState.IDLE
	active_move_id = ""
	active_move = {}
	move_frame = 0
	move_has_hit = false
	stun_frames = 0
	dodge_frames = 0
	hitstop_frames = 0
	combo_count = 0
	combo_reset_timer = 0.0
	controls_enabled = true
	if visual != null:
		visual.set_combat_pose("")
		visual.anim_state = "stance"

func _clear_one_shot_inputs() -> void:
	input_punch = false
	input_kick = false
	input_jump = false
	input_dodge = false
	input_special = false

func _poll_human_input() -> void:
	input_move = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	input_block = Input.is_action_pressed("action_block")
	if Input.is_action_just_pressed("action_punch"):
		input_punch = true
	if Input.is_action_just_pressed("action_kick"):
		input_kick = true
	if Input.is_action_just_pressed("action_jump"):
		input_jump = true
	if Input.is_action_just_pressed("action_dodge"):
		input_dodge = true
	if Input.is_action_just_pressed("action_special"):
		input_special = true

func _physics_process(delta: float) -> void:
	_sim_time += delta
	if combo_reset_timer > 0.0:
		combo_reset_timer -= delta
		if combo_reset_timer <= 0.0:
			combo_count = 0

	if same_move_cooldown > 0:
		same_move_cooldown -= 1

	# Hitstop freeze-frame
	if hitstop_frames > 0:
		hitstop_frames -= 1
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if state == FighterState.KO:
		velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)
		if visual != null:
			visual.set_combat_pose("ko")
		move_and_slide()
		return

	# Auto-face opponent in 1v1
	if opponent != null and state in [FighterState.IDLE, FighterState.MOVE, FighterState.BLOCK]:
		var to_opp := opponent.global_position - global_position
		to_opp.y = 0.0
		if to_opp.length() > 0.15:
			facing_dir = to_opp.normalized()
			var target_yaw := atan2(-facing_dir.x, -facing_dir.z)
			rotation.y = lerp_angle(rotation.y, target_yaw, 14.0 * delta)

	# Gather input
	if controls_enabled:
		if is_player_controlled:
			_poll_human_input()
		elif ai_driver != null and ai_driver.has_method("compute_input"):
			ai_driver.compute_input(self, opponent, delta)
	else:
		input_move = Vector2.ZERO
		input_block = false
		_clear_one_shot_inputs()

	match state:
		FighterState.HITSTUN, FighterState.BLOCKSTUN:
			stun_frames -= 1
			velocity.x = move_toward(velocity.x, 0.0, 16.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 16.0 * delta)
			if visual != null:
				visual.set_combat_pose("hit" if state == FighterState.HITSTUN else "block")
			if stun_frames <= 0:
				state = FighterState.IDLE
				if visual != null:
					visual.set_combat_pose("")
			_clear_one_shot_inputs()
			move_and_slide()
			return

		FighterState.DODGE:
			dodge_frames -= 1
			velocity.x = dodge_dir.x * DODGE_SPEED
			velocity.z = dodge_dir.z * DODGE_SPEED
			if visual != null:
				visual.set_combat_pose("")
				visual.anim_state = "dodge"
			if dodge_frames <= 0:
				state = FighterState.IDLE
			_clear_one_shot_inputs()
			move_and_slide()
			return

		FighterState.ATTACK:
			_process_attack(delta)
			_clear_one_shot_inputs()
			move_and_slide()
			return

	# Check stamina regeneration
	if state == FighterState.IDLE:
		stamina = minf(MAX_STAMINA, stamina + 18.0 * delta)
	elif state == FighterState.MOVE:
		stamina = minf(MAX_STAMINA, stamina + 9.0 * delta)
	elif state == FighterState.BLOCK:
		stamina = minf(MAX_STAMINA, stamina + 3.0 * delta)

	# Block state
	if input_block and is_on_floor():
		state = FighterState.BLOCK
		velocity.x = move_toward(velocity.x, 0.0, 26.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 26.0 * delta)
		if visual != null:
			visual.set_combat_pose("block")
		_clear_one_shot_inputs()
		move_and_slide()
		return

	# Attack triggers
	if input_special and _try_start_move("kiai_special"):
		_clear_one_shot_inputs()
		move_and_slide()
		return
	elif input_punch:
		var chosen := _choose_punch_move()
		if _try_start_move(chosen):
			_prev_punch_time = _sim_time
			_clear_one_shot_inputs()
			move_and_slide()
			return
	elif input_kick:
		var chosen_k := _choose_kick_move()
		if _try_start_move(chosen_k):
			_clear_one_shot_inputs()
			move_and_slide()
			return

	# Dodge
	if input_dodge and is_on_floor() and stamina >= 12.0:
		stamina -= 12.0
		state = FighterState.DODGE
		dodge_frames = 14
		var mv := Vector3(input_move.x, 0.0, input_move.y)
		dodge_dir = mv.normalized() if mv.length() > 0.15 else -facing_dir
		state_changed.emit("Dodge Step")
		_clear_one_shot_inputs()
		move_and_slide()
		return

	# Jump
	if input_jump and is_on_floor():
		velocity.y = JUMP_VELOCITY
		state_changed.emit("Jump")

	# Movement
	var move_vec := Vector3(input_move.x, 0.0, input_move.y)
	if move_vec.length() > 0.12:
		move_vec = move_vec.normalized()
		velocity.x = move_vec.x * WALK_SPEED
		velocity.z = move_vec.z * WALK_SPEED
		state = FighterState.MOVE
		if visual != null:
			visual.set_combat_pose("")
			visual.anim_state = "walk" if is_on_floor() else "jump"
	else:
		velocity.x = move_toward(velocity.x, 0.0, 28.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 28.0 * delta)
		state = FighterState.IDLE
		if visual != null:
			visual.set_combat_pose("")
			visual.anim_state = "stance" if is_on_floor() else "jump"

	_clear_one_shot_inputs()
	move_and_slide()

func _choose_punch_move() -> String:
	if (_sim_time - _prev_punch_time) < 0.55 and last_move_id == "kizami_zuki":
		return "gyaku_zuki"
	if input_move.y < -0.4:
		return "oi_zuki"
	if input_move.y > 0.4:
		return "shuto_uchi"
	if absf(input_move.x) > 0.5:
		return "uraken_uchi"
	return "kizami_zuki"

func _choose_kick_move() -> String:
	# Tap K repeatedly to chain Mae-geri -> Mawashi-geri -> Ura Mawashi-geri!
	if last_move_id == "mawashi_geri" and same_move_cooldown <= 1:
		return "ura_mawashi_geri"
	if last_move_id == "mae_geri" and same_move_cooldown <= 1:
		return "mawashi_geri"
	if Input.is_key_pressed(KEY_Q):
		return "ura_mawashi_geri"
	if input_move.y < -0.4:
		return "yoko_geri"
	if input_move.y > 0.4:
		return "ushiro_geri"
	if absf(input_move.x) > 0.5:
		return "mawashi_geri"
	return "mae_geri"

func _try_start_move(move_id: String) -> bool:
	var mv := MoveData.get_move(move_id)
	var cost := float(mv.get("stamina", 10))
	if stamina < cost:
		state_changed.emit("Low Stamina!")
		return false
	if move_id == last_move_id and same_move_cooldown > 0:
		return false

	stamina -= cost
	state = FighterState.ATTACK
	active_move_id = move_id
	active_move = mv
	move_frame = 0
	move_has_hit = false
	last_move_id = move_id
	same_move_cooldown = 10
	state_changed.emit(mv["name"])
	AudioManager.play_named_sfx("whoosh", -2.0)
	if visual != null:
		visual.set_combat_pose(mv["pose"])
	return true

func _process_attack(delta: float) -> void:
	move_frame += 1
	var startup := int(active_move["startup"])
	var active := int(active_move["active"])
	var total := startup + active + int(active_move["recovery"])

	# Small forward lunge during startup/active
	if move_frame >= startup - 2 and move_frame <= startup + active:
		var lunge := 2.4 if active_move["type"] == "punch" else 1.8
		if active_move_id == "kiai_special":
			lunge = 4.6
		velocity.x = facing_dir.x * lunge
		velocity.z = facing_dir.z * lunge
	else:
		velocity.x = move_toward(velocity.x, 0.0, 24.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 24.0 * delta)

	# Hitbox active window
	if not move_has_hit and move_frame >= startup and move_frame <= startup + active:
		_check_hit_opponent()

	if move_frame >= total:
		state = FighterState.IDLE
		active_move_id = ""
		if visual != null:
			visual.set_combat_pose("")

func _check_hit_opponent() -> void:
	if opponent == null or opponent.state == FighterState.KO:
		return
	if opponent.state == FighterState.DODGE and opponent.dodge_frames >= 6:
		return # Invulnerability frames!

	var to_opp := opponent.global_position - global_position
	to_opp.y = 0.0
	var dist := to_opp.length()
	var max_range := float(active_move["range"])
	if dist > max_range:
		return
	if dist > 0.1 and facing_dir.dot(to_opp.normalized()) < HIT_CONE_DOT:
		return

	move_has_hit = true
	var blocked := opponent.state == FighterState.BLOCK
	var dmg := int(active_move["chip"]) if blocked else int(active_move["damage"])
	var kb := float(active_move["knockback"]) * (0.45 if blocked else 1.0)
	var hs := int(active_move["hitstop"])

	opponent.hp = maxf(0.0, opponent.hp - float(dmg))
	opponent.velocity.x = facing_dir.x * kb
	opponent.velocity.z = facing_dir.z * kb
	opponent.hitstop_frames = hs
	hitstop_frames = hs

	if blocked:
		opponent.stamina = maxf(0.0, opponent.stamina - 5.0)
		opponent.state = FighterState.BLOCKSTUN
		opponent.stun_frames = 7
		AudioManager.play_named_sfx("block", 0.0)
	else:
		combo_count += 1
		combo_reset_timer = 1.6
		opponent.state = FighterState.HITSTUN
		opponent.stun_frames = 12 if active_move["type"] == "punch" else 16
		if active_move_id == "kiai_special":
			AudioManager.play_named_sfx("special_hit", 2.0)
		elif active_move["type"] == "kick":
			AudioManager.play_named_sfx("kick_hit", 1.0)
		else:
			AudioManager.play_named_sfx("punch_hit", 0.5)

	hit_landed.emit(self, opponent, active_move, blocked, dmg)

	if opponent.hp <= 0.0:
		opponent.state = FighterState.KO
		if opponent.visual != null:
			opponent.visual.set_combat_pose("ko")
		opponent.defeated.emit(opponent)
