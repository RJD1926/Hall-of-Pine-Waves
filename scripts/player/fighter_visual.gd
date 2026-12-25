class_name FighterVisual
extends Node3D
## Anatomically aligned procedural Shotokan karate fighter rig.
## Coordinate contract (Godot right-hand rule):
##   Forward = -Z, Up = +Y, Character's Right = +X, Left = -X
##   Rotation around +X:
##     +angle sends a downward limb (0, -1, 0) FORWARD (-Z)  [shoulder raise, elbow flex, hip flex, high kick]
##     -angle sends a downward limb (0, -1, 0) BACKWARD (+Z) [knee bend, leg swing back]

@export var gi_color: Color = Color(0.87, 0.85, 0.81)
@export var belt_color: Color = Color(0.11, 0.11, 0.14)
@export var accent_color: Color = Color(0.76, 0.13, 0.13)
@export var hair_color: Color = Color(0.09, 0.08, 0.11)
@export var skin_color: Color = Color(0.92, 0.76, 0.63)

var hips: Node3D
var torso: Node3D
var head: Node3D
var left_shoulder: Node3D
var left_elbow: Node3D
var right_shoulder: Node3D
var right_elbow: Node3D
var left_hip: Node3D
var left_knee: Node3D
var right_hip: Node3D
var right_knee: Node3D
var belt_tail_l: Node3D
var belt_tail_r: Node3D

var _time: float = 0.0
var anim_state: String = "stance" # stance, walk, run, jump, dodge
var combat_pose: String = ""
var _action_flash_timer: float = 0.0
var _action_flash_type: String = ""

func set_combat_pose(pose_name: String) -> void:
	combat_pose = pose_name

func _ready() -> void:
	build_rig()

func apply_character_data(char_data: Dictionary) -> void:
	var raw_gi: Color = char_data.get("gi_color", gi_color)
	# Slightly soften pure whites so lighting & shading stay crisp instead of blowing out
	gi_color = Color(raw_gi.r * 0.91, raw_gi.g * 0.90, raw_gi.b * 0.89)
	belt_color = char_data.get("belt_color", belt_color)
	accent_color = char_data.get("accent_color", accent_color)
	hair_color = char_data.get("hair_color", hair_color)
	for c in get_children():
		c.queue_free()
	build_rig()

func trigger_preview_action(action_name: String) -> void:
	_action_flash_type = action_name
	_action_flash_timer = 0.34

func _make_mat(color: Color, roughness: float = 0.72, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _add_part(parent: Node3D, part_name: String, mesh: Mesh, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, scale_vec: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scale_vec
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b

func _cyl(top_r: float, bot_r: float, h: float, radial_segs: int = 16) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bot_r
	c.height = h
	c.radial_segments = radial_segs
	return c

func _sphere(r: float, h: float = -1.0, segs: int = 16) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = h if h > 0.0 else r * 2.0
	s.radial_segments = segs
	s.rings = segs / 2
	return s

func _cap(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	return c

func build_rig() -> void:
	var gi_mat := _make_mat(gi_color, 0.82)
	var gi_shade_mat := _make_mat(gi_color.darkened(0.10), 0.86)
	var belt_mat := _make_mat(belt_color, 0.65)
	var accent_mat := _make_mat(accent_color, 0.58)
	var hair_mat := _make_mat(hair_color, 0.56)
	var skin_mat := _make_mat(skin_color, 0.62)
	var mouth_mat := _make_mat(Color(0.55, 0.31, 0.25), 0.72)
	var eye_white := _make_mat(Color(0.95, 0.95, 0.97), 0.28)
	var iris_mat := _make_mat(Color(0.13, 0.20, 0.32), 0.22)
	var dark_mat := _make_mat(Color(0.05, 0.05, 0.07), 0.22)
	var glint_mat := StandardMaterial3D.new()
	glint_mat.albedo_color = Color.WHITE
	glint_mat.emission_enabled = true
	glint_mat.emission = Color.WHITE
	glint_mat.emission_energy_multiplier = 0.6

	# =========================================================
	# HIPS / PELVIS (y = 0.91 m matching locked GDD)
	# =========================================================
	hips = Node3D.new()
	hips.name = "Hips"
	hips.position = Vector3(0, 0.91, 0)
	add_child(hips)

	# Smooth pelvis + gi jacket lower skirt
	_add_part(hips, "Pelvis", _cyl(0.165, 0.175, 0.20, 18), Vector3(0, 0.0, 0), gi_mat, Vector3.ZERO, Vector3(1.12, 1.0, 0.78))
	_add_part(hips, "GiSkirt", _cyl(0.176, 0.208, 0.20, 18), Vector3(0, -0.09, 0), gi_shade_mat, Vector3.ZERO, Vector3(1.12, 1.0, 0.80))

	# Snug obi belt wrapped cleanly around waist (slightly darker trim shade so White Belt stays crisp over white gi!)
	var belt_shade_mat := _make_mat(belt_color.darkened(0.08) if belt_color.get_luminance() > 0.78 else belt_color, 0.62)
	var belt_seam_mat := _make_mat(belt_color.darkened(0.28), 0.78)
	_add_part(hips, "BeltBand", _cyl(0.181, 0.181, 0.072, 20), Vector3(0, 0.085, 0), belt_shade_mat, Vector3.ZERO, Vector3(1.14, 1.0, 0.81))
	_add_part(hips, "BeltTrimTop", _cyl(0.183, 0.183, 0.010, 20), Vector3(0, 0.118, 0), belt_seam_mat, Vector3.ZERO, Vector3(1.14, 1.0, 0.81))
	_add_part(hips, "BeltTrimBot", _cyl(0.183, 0.183, 0.010, 20), Vector3(0, 0.052, 0), belt_seam_mat, Vector3.ZERO, Vector3(1.14, 1.0, 0.81))
	_add_part(hips, "BeltKnot", _sphere(0.044, 0.076, 12), Vector3(0, 0.082, -0.148), belt_shade_mat, Vector3.ZERO, Vector3(1.25, 1.0, 0.78))

	# Hanging belt tails tucked flush to front skirt
	belt_tail_l = Node3D.new()
	belt_tail_l.position = Vector3(-0.025, 0.062, -0.152)
	hips.add_child(belt_tail_l)
	_add_part(belt_tail_l, "TailL", _box(Vector3(0.044, 0.24, 0.016)), Vector3(-0.016, -0.12, -0.008), belt_shade_mat, Vector3(4, 0, -11))

	belt_tail_r = Node3D.new()
	belt_tail_r.position = Vector3(0.025, 0.062, -0.152)
	hips.add_child(belt_tail_r)
	_add_part(belt_tail_r, "TailR", _box(Vector3(0.044, 0.22, 0.016)), Vector3(0.016, -0.11, -0.008), belt_shade_mat, Vector3(4, 0, 11))

	# =========================================================
	# TORSO / KARATEGI JACKET (proper V-neck!)
	# =========================================================
	torso = Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0, 0.11, 0)
	hips.add_child(torso)

	# Tapered athletic chest/ribcage
	_add_part(torso, "Chest", _cyl(0.198, 0.165, 0.42, 18), Vector3(0, 0.21, 0), gi_mat, Vector3.ZERO, Vector3(1.18, 1.0, 0.72))
	# Rounded shoulder line / upper chest cap
	_add_part(torso, "ShoulderBar", _cap(0.095, 0.46), Vector3(0, 0.39, 0), gi_mat, Vector3(0, 0, 90), Vector3(1.0, 1.0, 1.15))

	# V-neck skin chest opening (facing -Z)
	_add_part(torso, "VNeckSkin", _cyl(0.072, 0.012, 0.24, 12), Vector3(0, 0.32, -0.122), skin_mat, Vector3(0, 0, 0), Vector3(1.0, 1.0, 0.35))

	# Correct Shotokan V-neck lapel: wide at TOP (shoulders), meeting at BOTTOM (belt)
	# Around +Z: Left lapel (x<0) leans bottom-right (+20°), Right lapel (x>0) leans bottom-left (-20°)
	_add_part(torso, "CollarL", _box(Vector3(0.036, 0.31, 0.032)), Vector3(-0.056, 0.26, -0.136), accent_mat, Vector3(0, 0, 20))
	_add_part(torso, "CollarR", _box(Vector3(0.036, 0.31, 0.032)), Vector3(0.056, 0.26, -0.136), accent_mat, Vector3(0, 0, -20))
	# Outer white gi fold framing the crimson trim
	_add_part(torso, "GiFoldL", _box(Vector3(0.030, 0.29, 0.026)), Vector3(-0.082, 0.265, -0.131), gi_shade_mat, Vector3(0, 0, 20))
	_add_part(torso, "GiFoldR", _box(Vector3(0.030, 0.29, 0.026)), Vector3(0.082, 0.265, -0.131), gi_shade_mat, Vector3(0, 0, -20))

	# =========================================================
	# HEAD & FACE (smooth cohesive anime head facing -Z)
	# =========================================================
	head = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.46, 0)
	torso.add_child(head)

	# Neck seated seamlessly into shoulders
	_add_part(head, "Neck", _cyl(0.058, 0.068, 0.13, 14), Vector3(0, 0.01, 0.0), skin_mat)

	# Smooth ovoid anime head (taller, slightly narrower, clean silhouette)
	_add_part(head, "Skull", _sphere(0.118, 0.275, 20), Vector3(0, 0.185, -0.005), skin_mat, Vector3.ZERO, Vector3(0.95, 1.0, 1.04))
	# Softly blended chin cone tucked smoothly inside the lower face
	_add_part(head, "Chin", _sphere(0.068, 0.110, 14), Vector3(0, 0.092, -0.024), skin_mat, Vector3(12, 0, 0), Vector3(1.05, 1.0, 0.92))

	# Ears
	_add_part(head, "EarL", _sphere(0.024, 0.062, 10), Vector3(-0.108, 0.165, 0.008), skin_mat, Vector3(0, 0, -10), Vector3(0.55, 1.0, 0.85))
	_add_part(head, "EarR", _sphere(0.024, 0.062, 10), Vector3(0.108, 0.165, 0.008), skin_mat, Vector3(0, 0, 10), Vector3(0.55, 1.0, 0.85))

	# Subtle anime nose bridge & determined mouth (flush on face)
	_add_part(head, "Nose", _box(Vector3(0.016, 0.036, 0.024)), Vector3(0, 0.132, -0.118), skin_mat, Vector3(-18, 0, 0))
	_add_part(head, "Mouth", _box(Vector3(0.046, 0.007, 0.010)), Vector3(0, 0.095, -0.106), mouth_mat)

	# Symmetrical anime eyes (flush against skull front at -Z)
	for side in [-1.0, 1.0]:
		var sx: float = side
		var ex: float = sx * 0.044
		var rot_y: float = sx * -16.0
		_add_part(head, "Sclera_%s" % str(sx), _box(Vector3(0.042, 0.026, 0.010)), Vector3(ex, 0.164, -0.111), eye_white, Vector3(0, rot_y, 0))
		_add_part(head, "Iris_%s" % str(sx), _box(Vector3(0.023, 0.024, 0.012)), Vector3(ex * 0.94, 0.163, -0.114), iris_mat, Vector3(0, rot_y, 0))
		_add_part(head, "Pupil_%s" % str(sx), _box(Vector3(0.012, 0.015, 0.013)), Vector3(ex * 0.94, 0.163, -0.116), dark_mat, Vector3(0, rot_y, 0))
		_add_part(head, "Glint_%s" % str(sx), _box(Vector3(0.007, 0.007, 0.014)), Vector3(ex * 0.94 - 0.004, 0.170, -0.117), glint_mat, Vector3(0, rot_y, 0))
		_add_part(head, "Lash_%s" % str(sx), _box(Vector3(0.047, 0.009, 0.013)), Vector3(ex, 0.179, -0.113), dark_mat, Vector3(0, rot_y, sx * 7))
		_add_part(head, "Brow_%s" % str(sx), _box(Vector3(0.049, 0.011, 0.014)), Vector3(ex, 0.197, -0.114), hair_mat, Vector3(0, rot_y, sx * 12))

	# Snug Hachimaki headband wrapped seamlessly around upper forehead
	_add_part(head, "Headband", _cyl(0.123, 0.121, 0.036, 20), Vector3(0, 0.228, 0.004), accent_mat, Vector3.ZERO, Vector3(0.96, 1.0, 1.06))
	_add_part(head, "BandKnot", _sphere(0.028, 0.042, 10), Vector3(0, 0.228, 0.130), accent_mat)
	_add_part(head, "BandTailL", _box(Vector3(0.032, 0.18, 0.012)), Vector3(-0.022, 0.155, 0.155), accent_mat, Vector3(22, 0, -14))
	_add_part(head, "BandTailR", _box(Vector3(0.032, 0.16, 0.012)), Vector3(0.022, 0.162, 0.158), accent_mat, Vector3(26, 0, 14))

	# Cohesive layered anime hair (zero gaps!)
	_add_part(head, "HairCap", _sphere(0.124, 0.155, 18), Vector3(0, 0.258, 0.012), hair_mat, Vector3.ZERO, Vector3(0.98, 1.0, 1.07))
	_add_part(head, "HairBack", _sphere(0.116, 0.175, 16), Vector3(0, 0.195, 0.068), hair_mat, Vector3(12, 0, 0), Vector3(0.96, 1.0, 0.85))
	# Side locks framing temples
	_add_part(head, "SideL", _box(Vector3(0.036, 0.11, 0.056)), Vector3(-0.108, 0.195, -0.042), hair_mat, Vector3(6, 16, 8))
	_add_part(head, "SideR", _box(Vector3(0.036, 0.11, 0.056)), Vector3(0.108, 0.195, -0.042), hair_mat, Vector3(6, -16, -8))
	# Swept-back anime spikes
	_add_part(head, "SpikeTop", _cyl(0.008, 0.048, 0.145, 8), Vector3(0, 0.345, 0.035), hair_mat, Vector3(-34, 0, 0))
	_add_part(head, "SpikeL", _cyl(0.008, 0.042, 0.125, 8), Vector3(-0.075, 0.320, 0.045), hair_mat, Vector3(-28, 10, 28))
	_add_part(head, "SpikeR", _cyl(0.008, 0.042, 0.125, 8), Vector3(0.075, 0.320, 0.045), hair_mat, Vector3(-28, -10, -28))
	_add_part(head, "SpikeBack", _cyl(0.010, 0.052, 0.135, 8), Vector3(0, 0.275, 0.128), hair_mat, Vector3(-58, 0, 0))

	# =========================================================
	# ARMS (seamless rounded shoulder/elbow joints!)
	# =========================================================
	left_shoulder = Node3D.new()
	left_shoulder.name = "LeftShoulder"
	left_shoulder.position = Vector3(-0.255, 0.375, 0)
	torso.add_child(left_shoulder)
	_add_part(left_shoulder, "DeltoidL", _sphere(0.088, 0.165, 14), Vector3(0, -0.02, 0), gi_mat)
	_add_part(left_shoulder, "UpperArmL", _cyl(0.078, 0.068, 0.28, 14), Vector3(0, -0.15, 0), gi_mat)

	left_elbow = Node3D.new()
	left_elbow.name = "LeftElbow"
	left_elbow.position = Vector3(0, -0.28, 0)
	left_shoulder.add_child(left_elbow)
	_add_part(left_elbow, "ElbowCapL", _sphere(0.058, 0.11, 12), Vector3.ZERO, skin_mat)
	_add_part(left_elbow, "ForearmL", _cyl(0.054, 0.044, 0.24, 14), Vector3(0, -0.12, 0), skin_mat)
	_add_part(left_elbow, "FistL", _sphere(0.050, 0.095, 12), Vector3(0, -0.26, 0), skin_mat, Vector3.ZERO, Vector3(0.95, 1.0, 1.1))

	right_shoulder = Node3D.new()
	right_shoulder.name = "RightShoulder"
	right_shoulder.position = Vector3(0.255, 0.375, 0)
	torso.add_child(right_shoulder)
	_add_part(right_shoulder, "DeltoidR", _sphere(0.088, 0.165, 14), Vector3(0, -0.02, 0), gi_mat)
	_add_part(right_shoulder, "UpperArmR", _cyl(0.078, 0.068, 0.28, 14), Vector3(0, -0.15, 0), gi_mat)

	right_elbow = Node3D.new()
	right_elbow.name = "RightElbow"
	right_elbow.position = Vector3(0, -0.28, 0)
	right_shoulder.add_child(right_elbow)
	_add_part(right_elbow, "ElbowCapR", _sphere(0.058, 0.11, 12), Vector3.ZERO, skin_mat)
	_add_part(right_elbow, "ForearmR", _cyl(0.054, 0.044, 0.24, 14), Vector3(0, -0.12, 0), skin_mat)
	_add_part(right_elbow, "FistR", _sphere(0.050, 0.095, 12), Vector3(0, -0.26, 0), skin_mat, Vector3.ZERO, Vector3(0.95, 1.0, 1.1))

	# =========================================================
	# LEGS & BARE FEET (seamless hip/knee joints!)
	# =========================================================
	left_hip = Node3D.new()
	left_hip.name = "LeftHip"
	left_hip.position = Vector3(-0.105, -0.04, 0)
	hips.add_child(left_hip)
	_add_part(left_hip, "HipCapL", _sphere(0.098, 0.18, 12), Vector3.ZERO, gi_mat)
	_add_part(left_hip, "ThighL", _cyl(0.096, 0.082, 0.42, 14), Vector3(0, -0.21, 0), gi_mat)

	left_knee = Node3D.new()
	left_knee.name = "LeftKnee"
	left_knee.position = Vector3(0, -0.42, 0)
	left_hip.add_child(left_knee)
	_add_part(left_knee, "KneeCapL", _sphere(0.080, 0.15, 12), Vector3.ZERO, gi_mat)
	_add_part(left_knee, "ShinL", _cyl(0.080, 0.068, 0.39, 14), Vector3(0, -0.195, 0), gi_mat)
	_add_part(left_knee, "AnkleL", _cyl(0.046, 0.042, 0.07, 12), Vector3(0, -0.40, 0), skin_mat)
	_add_part(left_knee, "FootL", _box(Vector3(0.092, 0.055, 0.21)), Vector3(0, -0.435, -0.05), skin_mat)

	right_hip = Node3D.new()
	right_hip.name = "RightHip"
	right_hip.position = Vector3(0.105, -0.04, 0)
	hips.add_child(right_hip)
	_add_part(right_hip, "HipCapR", _sphere(0.098, 0.18, 12), Vector3.ZERO, gi_mat)
	_add_part(right_hip, "ThighR", _cyl(0.096, 0.082, 0.42, 14), Vector3(0, -0.21, 0), gi_mat)

	right_knee = Node3D.new()
	right_knee.name = "RightKnee"
	right_knee.position = Vector3(0, -0.42, 0)
	right_hip.add_child(right_knee)
	_add_part(right_knee, "KneeCapR", _sphere(0.080, 0.15, 12), Vector3.ZERO, gi_mat)
	_add_part(right_knee, "ShinR", _cyl(0.080, 0.068, 0.39, 14), Vector3(0, -0.195, 0), gi_mat)
	_add_part(right_knee, "AnkleR", _cyl(0.046, 0.042, 0.07, 12), Vector3(0, -0.40, 0), skin_mat)
	_add_part(right_knee, "FootR", _box(Vector3(0.092, 0.055, 0.21)), Vector3(0, -0.435, -0.05), skin_mat)

func _process(delta: float) -> void:
	if hips == null:
		return
	_time += delta
	if _action_flash_timer > 0.0:
		_action_flash_timer = maxf(0.0, _action_flash_timer - delta)

	var breath := sin(_time * 2.8)
	# Subtle front belt sway
	belt_tail_l.rotation_degrees.x = -3.0 + sin(_time * 3.8) * 3.0
	belt_tail_r.rotation_degrees.x = -3.0 + cos(_time * 3.5) * 3.0

	# Remember right-hand rule:
	#   +X on shoulder/hip = swing FORWARD (-Z)
	#   +X on elbow        = bend forearm FORWARD/UP
	#   -X on knee         = bend shin BACKWARD (anatomically correct!)
	match anim_state:
		"walk":
			var s := sin(_time * 8.0)
			hips.position.y = 0.90 + absf(s) * 0.03
			torso.rotation_degrees = Vector3(-5, s * 6.0, 0)
			head.rotation_degrees = Vector3(5, -s * 4.0, 0)
			left_hip.rotation_degrees = Vector3(s * 24.0, 0, -2)
			left_knee.rotation_degrees = Vector3(-maxf(0.0, s * 22.0) - 8.0, 0, 0)
			right_hip.rotation_degrees = Vector3(-s * 24.0, 0, 2)
			right_knee.rotation_degrees = Vector3(-maxf(0.0, -s * 22.0) - 8.0, 0, 0)
			left_shoulder.rotation_degrees = Vector3(32.0 - s * 16.0, 0, -10)
			left_elbow.rotation_degrees = Vector3(72, 0, 0)
			right_shoulder.rotation_degrees = Vector3(24.0 + s * 16.0, 0, 10)
			right_elbow.rotation_degrees = Vector3(84, 0, 0)
		"run":
			var r := sin(_time * 12.5)
			hips.position.y = 0.89 + absf(r) * 0.05
			torso.rotation_degrees = Vector3(-12, r * 9.0, 0)
			head.rotation_degrees = Vector3(12, 0, 0)
			left_hip.rotation_degrees = Vector3(r * 38.0, 0, -2)
			left_knee.rotation_degrees = Vector3(-maxf(0.0, -r * 45.0) - 12.0, 0, 0)
			right_hip.rotation_degrees = Vector3(-r * 38.0, 0, 2)
			right_knee.rotation_degrees = Vector3(-maxf(0.0, r * 45.0) - 12.0, 0, 0)
			left_shoulder.rotation_degrees = Vector3(45.0 - r * 28.0, 0, -10)
			left_elbow.rotation_degrees = Vector3(88, 0, 0)
			right_shoulder.rotation_degrees = Vector3(45.0 + r * 28.0, 0, 10)
			right_elbow.rotation_degrees = Vector3(88, 0, 0)
		"jump":
			hips.position.y = 0.96
			torso.rotation_degrees = Vector3(-6, 0, 0)
			head.rotation_degrees = Vector3(6, 0, 0)
			left_hip.rotation_degrees = Vector3(34, 0, -4)
			left_knee.rotation_degrees = Vector3(-52, 0, 0)
			right_hip.rotation_degrees = Vector3(-16, 0, 4)
			right_knee.rotation_degrees = Vector3(-28, 0, 0)
			left_shoulder.rotation_degrees = Vector3(58, 0, -18)
			left_elbow.rotation_degrees = Vector3(72, 0, 0)
			right_shoulder.rotation_degrees = Vector3(42, 0, 18)
			right_elbow.rotation_degrees = Vector3(84, 0, 0)
		"dodge":
			hips.position.y = 0.80
			torso.rotation_degrees = Vector3(-16, -16, 0)
			head.rotation_degrees = Vector3(14, 16, 0)
			left_hip.rotation_degrees = Vector3(32, 0, -8)
			left_knee.rotation_degrees = Vector3(-42, 0, 0)
			right_hip.rotation_degrees = Vector3(-26, 0, 8)
			right_knee.rotation_degrees = Vector3(-34, 0, 0)
			left_shoulder.rotation_degrees = Vector3(48, 0, -8)
			left_elbow.rotation_degrees = Vector3(98, 0, 0)
			right_shoulder.rotation_degrees = Vector3(48, 0, 8)
			right_elbow.rotation_degrees = Vector3(98, 0, 0)
		_:
			# Classic balanced Shotokan Kamae (Fudo-dachi fighting stance)
			hips.position.y = 0.87 + breath * 0.018
			torso.rotation_degrees = Vector3(-4 + breath * 1.2, -14, 0)
			head.rotation_degrees = Vector3(4, 14, 0)
			# Lead (left) leg slightly forward, rear (right) leg back — knees bend naturally (-X)
			left_hip.rotation_degrees = Vector3(20, 0, -6)
			left_knee.rotation_degrees = Vector3(-24, 0, 0)
			right_hip.rotation_degrees = Vector3(-18, 0, 6)
			right_knee.rotation_degrees = Vector3(-18, 0, 0)
			# Guard arms up in FRONT (+X shoulder, +X elbow!)
			left_shoulder.rotation_degrees = Vector3(52 + breath * 2.5, -10, -10)
			left_elbow.rotation_degrees = Vector3(72, 0, 0)
			right_shoulder.rotation_degrees = Vector3(26 - breath * 2.0, 8, 12)
			right_elbow.rotation_degrees = Vector3(98, 0, 0)

	# Driven combat pose (Quick Fight / AI / Multiplayer) or Phase 1 pose preview
	var active_pose := combat_pose if combat_pose != "" else (_action_flash_type if _action_flash_timer > 0.0 else "")
	if active_pose != "":
		match active_pose:
			"kizami":
				torso.rotation_degrees = Vector3(-5, -18, 0)
				head.rotation_degrees = Vector3(5, 16, 0)
				left_shoulder.rotation_degrees = Vector3(92, 0, -4)
				left_elbow.rotation_degrees = Vector3(4, 0, 0)
				right_shoulder.rotation_degrees = Vector3(24, 0, 14)
				right_elbow.rotation_degrees = Vector3(106, 0, 0)
			"punch", "gyaku":
				torso.rotation_degrees = Vector3(-6, 22, 0)
				head.rotation_degrees = Vector3(6, -18, 0)
				right_shoulder.rotation_degrees = Vector3(90, 0, 0)
				right_elbow.rotation_degrees = Vector3(2, 0, 0)
				left_shoulder.rotation_degrees = Vector3(-22, 0, -14)
				left_elbow.rotation_degrees = Vector3(110, 0, 0)
			"uraken":
				torso.rotation_degrees = Vector3(-4, -14, 0)
				left_shoulder.rotation_degrees = Vector3(84, -22, -16)
				left_elbow.rotation_degrees = Vector3(18, 0, 0)
				right_shoulder.rotation_degrees = Vector3(22, 0, 14)
				right_elbow.rotation_degrees = Vector3(102, 0, 0)
			"shuto":
				torso.rotation_degrees = Vector3(-6, 16, 0)
				right_shoulder.rotation_degrees = Vector3(86, 26, 12)
				right_elbow.rotation_degrees = Vector3(12, 0, 0)
				left_shoulder.rotation_degrees = Vector3(38, 0, -14)
				left_elbow.rotation_degrees = Vector3(94, 0, 0)
			"kick":
				# Crisp Mae-geri front snap kick (high front leg, leaning counter-balance)
				hips.position.y = 0.89
				torso.rotation_degrees = Vector3(14, -8, 0)
				head.rotation_degrees = Vector3(-12, 8, 0)
				left_hip.rotation_degrees = Vector3(-6, 0, -6)
				left_knee.rotation_degrees = Vector3(-12, 0, 0)
				right_hip.rotation_degrees = Vector3(96, 0, 0)
				right_knee.rotation_degrees = Vector3(0, 0, 0)
				left_shoulder.rotation_degrees = Vector3(44, 0, -24)
				right_shoulder.rotation_degrees = Vector3(36, 0, 26)
			"mawashi":
				# Wide sweeping Mawashi-geri roundhouse kick (full hip pivot!)
				hips.position.y = 0.91
				torso.rotation_degrees = Vector3(14, -44, -18)
				head.rotation_degrees = Vector3(-8, 42, 10)
				left_hip.rotation_degrees = Vector3(-4, 0, -10)
				right_hip.rotation_degrees = Vector3(84, 34, 48)
				right_knee.rotation_degrees = Vector3(-6, 0, 0)
				left_shoulder.rotation_degrees = Vector3(52, 0, -28)
				right_shoulder.rotation_degrees = Vector3(30, 0, 32)
			"ura_mawashi":
				# High spinning Ura Mawashi-geri (hook roundhouse whip kick!)
				hips.position.y = 0.93
				torso.rotation_degrees = Vector3(16, 46, 18)
				head.rotation_degrees = Vector3(-10, -44, -10)
				right_hip.rotation_degrees = Vector3(-8, 0, 10)
				left_hip.rotation_degrees = Vector3(94, -36, -52)
				left_knee.rotation_degrees = Vector3(-14, 0, 0)
				left_shoulder.rotation_degrees = Vector3(26, 0, -34)
				right_shoulder.rotation_degrees = Vector3(54, 0, 28)
			"yoko":
				# Powerful Yoko-geri side thrust kick (deep bladed torso!)
				hips.position.y = 0.90
				torso.rotation_degrees = Vector3(14, -62, -22)
				head.rotation_degrees = Vector3(-8, 56, 10)
				right_hip.rotation_degrees = Vector3(18, 0, 92)
				right_knee.rotation_degrees = Vector3(0, 0, 0)
				left_shoulder.rotation_degrees = Vector3(48, 0, -20)
				right_shoulder.rotation_degrees = Vector3(42, 0, 22)
			"ushiro":
				# Explosive Ushiro-geri back thrust kick (forward lean, rear leg drive!)
				hips.position.y = 0.88
				torso.rotation_degrees = Vector3(-34, 24, 0)
				head.rotation_degrees = Vector3(22, -22, 0)
				right_hip.rotation_degrees = Vector3(-92, 0, 0)
				right_knee.rotation_degrees = Vector3(0, 0, 0)
			"block":
				left_shoulder.rotation_degrees = Vector3(88, -18, -8)
				left_elbow.rotation_degrees = Vector3(78, 0, 0)
				right_shoulder.rotation_degrees = Vector3(88, 18, 8)
				right_elbow.rotation_degrees = Vector3(78, 0, 0)
			"hit":
				hips.position.y = 0.86
				torso.rotation_degrees = Vector3(18, -8, 0)
				head.rotation_degrees = Vector3(18, 0, 0)
				left_shoulder.rotation_degrees = Vector3(24, 0, -24)
				right_shoulder.rotation_degrees = Vector3(24, 0, 24)
			"ko":
				hips.position.y = 0.24
				torso.rotation_degrees = Vector3(78, 0, 10)
				head.rotation_degrees = Vector3(22, 0, 0)
				left_hip.rotation_degrees = Vector3(18, 0, -14)
				left_knee.rotation_degrees = Vector3(-28, 0, 0)
				right_hip.rotation_degrees = Vector3(12, 0, 14)
				right_knee.rotation_degrees = Vector3(-16, 0, 0)
				left_shoulder.rotation_degrees = Vector3(32, 0, -38)
				right_shoulder.rotation_degrees = Vector3(32, 0, 38)
			"special":
				torso.rotation_degrees = Vector3(-10, 26, 0)
				right_shoulder.rotation_degrees = Vector3(94, -10, 0)
				right_elbow.rotation_degrees = Vector3(0, 0, 0)
				left_shoulder.rotation_degrees = Vector3(82, 14, 0)
				left_elbow.rotation_degrees = Vector3(16, 0, 0)
