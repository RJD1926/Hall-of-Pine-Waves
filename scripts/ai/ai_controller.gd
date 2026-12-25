class_name AIController
extends Node
## Fair Shotokan AI opponent using the exact same CombatFighter rules & stamina as human players.

enum Difficulty { EASY, NORMAL, HARD, EXPERT }

@export var difficulty: Difficulty = Difficulty.NORMAL

var _think_timer: float = 0.0
var _desired_move: Vector2 = Vector2.ZERO
var _hold_block: bool = false
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func set_difficulty_by_name(diff_name: String) -> void:
	match diff_name.to_lower():
		"easy": difficulty = Difficulty.EASY
		"hard": difficulty = Difficulty.HARD
		"expert": difficulty = Difficulty.EXPERT
		_: difficulty = Difficulty.NORMAL

func get_difficulty_name() -> String:
	match difficulty:
		Difficulty.EASY: return "EASY"
		Difficulty.HARD: return "HARD"
		Difficulty.EXPERT: return "EXPERT"
		_: return "NORMAL"

func compute_input(self_fighter: CombatFighter, opp: CombatFighter, delta: float) -> void:
	if opp == null or opp.state == CombatFighter.FighterState.KO:
		self_fighter.input_move = Vector2.ZERO
		self_fighter.input_block = false
		return

	_think_timer -= delta
	var to_opp := opp.global_position - self_fighter.global_position
	to_opp.y = 0.0
	var dist := to_opp.length()
	var dir_to := to_opp.normalized() if dist > 0.05 else Vector3(-1, 0, 0)

	# Difficulty tuning
	var react_interval := 0.38
	var block_chance := 0.25
	var attack_chance := 0.42
	var special_chance := 0.08
	match difficulty:
		Difficulty.EASY:
			react_interval = 0.52
			block_chance = 0.14
			attack_chance = 0.28
			special_chance = 0.03
		Difficulty.NORMAL:
			react_interval = 0.32
			block_chance = 0.32
			attack_chance = 0.46
			special_chance = 0.10
		Difficulty.HARD:
			react_interval = 0.20
			block_chance = 0.52
			attack_chance = 0.62
			special_chance = 0.18
		Difficulty.EXPERT:
			react_interval = 0.13
			block_chance = 0.68
			attack_chance = 0.75
			special_chance = 0.26

	if _think_timer <= 0.0:
		_think_timer = react_interval * _rng.randf_range(0.75, 1.25)
		_hold_block = false

		# Defensive reaction when player is actively attacking nearby
		if opp.state == CombatFighter.FighterState.ATTACK and dist < 2.25:
			if _rng.randf() < block_chance:
				_hold_block = true
				_desired_move = Vector2.ZERO
			elif _rng.randf() < 0.25 and self_fighter.stamina > 20.0:
				self_fighter.input_dodge = true
				_desired_move = Vector2(-dir_to.x, -dir_to.z)
		# Stamina recovery retreat
		elif self_fighter.stamina < 22.0:
			_desired_move = Vector2(-dir_to.x * 0.8, -dir_to.z * 0.8)
		# Approach if out of strike range
		elif dist > 1.72:
			_desired_move = Vector2(dir_to.x, dir_to.z)
		# Strike inside optimal Shotokan range
		else:
			if _rng.randf() < attack_chance:
				if self_fighter.stamina >= 40.0 and _rng.randf() < special_chance:
					self_fighter.input_special = true
				elif _rng.randf() < 0.52:
					self_fighter.input_punch = true
				else:
					self_fighter.input_kick = true
				_desired_move = Vector2.ZERO
			else:
				# Footsies / slight step
				var strafe := Vector3(-dir_to.z, 0, dir_to.x) * (_rng.randi_range(0, 1) * 2 - 1)
				_desired_move = Vector2(strafe.x * 0.55, strafe.z * 0.55)

	self_fighter.input_move = _desired_move
	self_fighter.input_block = _hold_block
