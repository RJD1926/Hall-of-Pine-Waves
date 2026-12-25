extends Node3D
## Procedural 3D Traditional Japanese Dojo environment builder.

const ARENA_HALF_SIZE := 6.8

func _ready() -> void:
	_build_environment()
	_build_floor()
	_build_walls_and_shoji()
	_build_kamiza()
	_build_lanterns()
	_build_cinematic_atmosphere()
	_build_collision_bounds()

func _make_mat(color: Color, roughness: float = 0.75, metallic: float = 0.0, emission_color: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission_color
		m.emission_energy_multiplier = emission_energy
	return m

func _add_box(parent: Node3D, box_name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = box_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.06, 0.045, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.38, 0.30, 0.26)
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.45, 0.28, 0.18)
	env.fog_density = 0.018
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "DojoKeyLight"
	sun.rotation_degrees = Vector3(-34, -36, 0)
	sun.light_color = Color(1.0, 0.84, 0.64)
	sun.light_energy = 1.05
	sun.shadow_enabled = SettingsManager.graphics_preset != "low"
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.name = "DojoRimLight"
	fill.rotation_degrees = Vector3(-22, 148, 0)
	fill.light_color = Color(0.42, 0.60, 0.92)
	fill.light_energy = 0.55
	add_child(fill)

func _build_floor() -> void:
	var floor_root := Node3D.new()
	floor_root.name = "Floor"
	add_child(floor_root)

	# Outer polished dark cedar wood floor
	var wood_mat := _make_mat(Color(0.26, 0.16, 0.09), 0.38, 0.05)
	_add_box(floor_root, "CedarDeck", Vector3(22.0, 0.2, 22.0), Vector3(0, -0.1, 0), wood_mat)

	# Center raised tatami combat zone
	var tatami_a := _make_mat(Color(0.56, 0.53, 0.33), 0.88)
	var tatami_b := _make_mat(Color(0.50, 0.48, 0.30), 0.88)
	var border_mat := _make_mat(Color(0.11, 0.10, 0.12), 0.82)
	var red_line_mat := _make_mat(Color(0.68, 0.13, 0.12), 0.75)

	_add_box(floor_root, "TatamiBorder", Vector3(11.6, 0.04, 11.6), Vector3(0, 0.02, 0), border_mat)

	var tile := 2.2
	for x in range(-2, 3):
		for z in range(-2, 3):
			var mat := tatami_a if (x + z) % 2 == 0 else tatami_b
			_add_box(floor_root, "Tatami_%d_%d" % [x, z], Vector3(tile - 0.06, 0.05, tile - 0.06), Vector3(x * tile, 0.025, z * tile), mat)

	# Fighting ring boundary strips
	_add_box(floor_root, "RingLineN", Vector3(9.6, 0.055, 0.12), Vector3(0, 0.028, -4.8), red_line_mat)
	_add_box(floor_root, "RingLineS", Vector3(9.6, 0.055, 0.12), Vector3(0, 0.028, 4.8), red_line_mat)
	_add_box(floor_root, "RingLineW", Vector3(0.12, 0.055, 9.6), Vector3(-4.8, 0.028, 0), red_line_mat)
	_add_box(floor_root, "RingLineE", Vector3(0.12, 0.055, 9.6), Vector3(4.8, 0.028, 0), red_line_mat)

func _build_walls_and_shoji() -> void:
	var walls := Node3D.new()
	walls.name = "Walls"
	add_child(walls)

	var dark_wood := _make_mat(Color(0.18, 0.11, 0.07), 0.58)
	var hinoki_wood := _make_mat(Color(0.38, 0.25, 0.14), 0.72)
	var wall_plaster := _make_mat(Color(0.76, 0.71, 0.62), 0.92)
	var shoji_glow := _make_mat(Color(0.95, 0.87, 0.70), 0.78, 0.0, Color(0.96, 0.74, 0.44), 0.58)

	# Rear wall behind kamiza (warm 1936 Shotokan plaster + natural wood wainscoting)
	_add_box(walls, "BackWall", Vector3(20.0, 6.4, 0.3), Vector3(0, 3.2, -8.2), wall_plaster)
	_add_box(walls, "BackBaseboard", Vector3(20.0, 1.35, 0.36), Vector3(0, 0.675, -8.16), hinoki_wood)
	_add_box(walls, "BackDadoRail", Vector3(20.0, 0.12, 0.42), Vector3(0, 1.38, -8.14), dark_wood)
	_add_box(walls, "BackTopBeam", Vector3(20.0, 0.45, 0.45), Vector3(0, 6.0, -8.1), dark_wood)

	# Relocated rear pillars strictly to OUTER sides so founder portrait & 1936 photo are 100% unobstructed!
	for x_pos in [-7.8, -6.1, 6.1, 7.8]:
		_add_box(walls, "BackPillar_%s" % str(x_pos), Vector3(0.40, 6.3, 0.40), Vector3(x_pos, 3.15, -8.02), dark_wood)

	# Traditional wooden bo staff rack & makiwara striking post tucked safely in far corners
	_add_box(walls, "RackBaseL", Vector3(0.9, 0.12, 0.32), Vector3(-6.95, 0.06, -7.45), dark_wood)
	_add_box(walls, "RackPostL1", Vector3(0.10, 1.6, 0.10), Vector3(-7.30, 0.85, -7.45), dark_wood)
	_add_box(walls, "RackPostL2", Vector3(0.10, 1.6, 0.10), Vector3(-6.60, 0.85, -7.45), dark_wood)
	for ry in [0.55, 1.05, 1.48]:
		_add_box(walls, "BoStaff_%s" % str(ry), Vector3(1.15, 0.05, 0.05), Vector3(-6.95, ry, -7.38), hinoki_wood)
	_add_box(walls, "MakiwaraPost", Vector3(0.18, 1.55, 0.12), Vector3(6.95, 0.78, -7.25), hinoki_wood)
	_add_box(walls, "MakiwaraPad", Vector3(0.20, 0.36, 0.08), Vector3(6.95, 1.28, -7.16), _make_mat(Color(0.84, 0.78, 0.64), 0.90))

	# Left & right shoji walls
	for side in [-1.0, 1.0]:
		var sx: float = side * 8.2
		_add_box(walls, "SideBase_%s" % str(side), Vector3(0.35, 1.1, 16.4), Vector3(sx, 0.55, 0), dark_wood)
		_add_box(walls, "SideTopBeam_%s" % str(side), Vector3(0.45, 0.45, 16.4), Vector3(sx, 5.9, 0), dark_wood)
		for z_pos in [-4.8, 0.0, 4.8]:
			_add_box(walls, "ShojiPanel_%s_%s" % [str(side), str(z_pos)], Vector3(0.12, 4.2, 3.9), Vector3(sx, 3.3, z_pos), shoji_glow)
			# Lattice vertical ribs
			for offset in [-1.2, 0.0, 1.2]:
				_add_box(walls, "ShojiV", Vector3(0.18, 4.2, 0.08), Vector3(sx, 3.3, z_pos + offset), dark_wood)
			# Lattice horizontal ribs
			for hy in [2.1, 3.3, 4.5]:
				_add_box(walls, "ShojiH", Vector3(0.18, 0.08, 3.9), Vector3(sx, hy, z_pos), dark_wood)
			_add_box(walls, "SidePillar", Vector3(0.42, 6.2, 0.42), Vector3(sx, 3.1, z_pos + 2.2), dark_wood)

	# Exposed ceiling beams for dojo depth
	for z_beam in [-6.0, -2.0, 2.0, 6.0]:
		_add_box(walls, "CeilingBeam_%s" % str(z_beam), Vector3(17.0, 0.35, 0.35), Vector3(0, 5.95, z_beam), dark_wood)

func _build_kamiza() -> void:
	var kamiza := Node3D.new()
	kamiza.name = "Kamiza"
	add_child(kamiza)

	var dark_wood := _make_mat(Color(0.16, 0.09, 0.06), 0.50)
	var gold_mat := _make_mat(Color(0.88, 0.70, 0.24), 0.32, 0.65)
	var crimson_mat := _make_mat(Color(0.68, 0.11, 0.11), 0.72)
	var scroll_paper := _make_mat(Color(0.94, 0.90, 0.80), 0.90)
	var ink_mat := _make_mat(Color(0.07, 0.07, 0.09), 0.85)

	# Raised alcove platform
	_add_box(kamiza, "KamizaPlatform", Vector3(6.8, 0.28, 1.8), Vector3(0, 0.14, -7.2), dark_wood)
	# Hanging traditional crimson banners on left/right (well clear of portraits & scroll)
	_add_box(kamiza, "BannerL", Vector3(0.70, 2.8, 0.06), Vector3(-2.35, 3.15, -7.92), crimson_mat)
	_add_box(kamiza, "BannerR", Vector3(0.70, 2.8, 0.06), Vector3(2.35, 3.15, -7.92), crimson_mat)
	_add_box(kamiza, "BannerTrimL", Vector3(0.76, 0.08, 0.09), Vector3(-2.35, 4.55, -7.92), gold_mat)
	_add_box(kamiza, "BannerTrimR", Vector3(0.76, 0.08, 0.09), Vector3(2.35, 4.55, -7.92), gold_mat)

	# Central crimson scroll sized specifically for the square 1:1 Shotokan tiger emblem (zero stretching!)
	_add_box(kamiza, "ScrollMount", Vector3(2.26, 2.86, 0.06), Vector3(0, 3.15, -7.95), crimson_mat)
	_add_box(kamiza, "ScrollPaper", Vector3(1.94, 2.38, 0.08), Vector3(0, 3.15, -7.93), scroll_paper)

	var logo_mesh := MeshInstance3D.new()
	logo_mesh.name = "ShotokanTigerLogo"
	var logo_quad := QuadMesh.new()
	logo_quad.size = Vector2(1.78, 1.78)
	logo_mesh.mesh = logo_quad
	logo_mesh.position = Vector3(0, 3.15, -7.875)
	var logo_mat := StandardMaterial3D.new()
	logo_mat.roughness = 0.72
	logo_mat.albedo_color = Color(1.0, 1.0, 1.0)
	if ResourceLoader.exists("res://assets/textures/shotokan_tiger_logo.jpg"):
		logo_mat.albedo_texture = load("res://assets/textures/shotokan_tiger_logo.jpg")
	logo_mesh.material_override = logo_mat
	kamiza.add_child(logo_mesh)

	# Gold scroll rods
	_add_box(kamiza, "ScrollRodTop", Vector3(2.50, 0.10, 0.14), Vector3(0, 4.58, -7.92), gold_mat)
	_add_box(kamiza, "ScrollRodBot", Vector3(2.50, 0.10, 0.14), Vector3(0, 1.72, -7.92), gold_mat)

	# Historic wooden Shotokan plaque ("Hall of Pine Waves" - 1936 Tokyo) — 100% unobstructed above the scroll!
	var plaque_wood := _make_mat(Color(0.28, 0.15, 0.08), 0.55)
	_add_box(kamiza, "ShotokanPlaqueFrame", Vector3(3.05, 0.64, 0.12), Vector3(0, 5.26, -7.84), gold_mat)
	_add_box(kamiza, "ShotokanPlaque", Vector3(2.88, 0.50, 0.14), Vector3(0, 5.26, -7.82), plaque_wood)
	var plaque_lbl := Label3D.new()
	plaque_lbl.text = "松濤館  SHOTOKAN  1936"
	plaque_lbl.font_size = 44
	plaque_lbl.modulate = Color(0.98, 0.84, 0.38)
	plaque_lbl.position = Vector3(0, 5.26, -7.72)
	plaque_lbl.pixel_size = 0.0044
	kamiza.add_child(plaque_lbl)

	# Framed Shotokan Founder Tribute Portrait (unobstructed left of kamiza)
	_add_framed_texture(
		kamiza,
		"FounderPortrait",
		"res://assets/textures/shotokan_founder_portrait.png",
		Vector3(-4.15, 3.25, -7.86),
		Vector2(1.50, 1.92),
		dark_wood,
		gold_mat,
		"Gichin Funakoshi\nShotokan Founder"
	)

	# Framed 1936 Historic Shotokan Hall Courtyard Photo (unobstructed right of kamiza)
	_add_framed_texture(
		kamiza,
		"HistoricDojoPhoto",
		"res://assets/textures/shotokan_1936_dojo.jpg",
		Vector3(4.15, 3.25, -7.86),
		Vector2(2.20, 1.52),
		dark_wood,
		gold_mat,
		"Original Shotokan Hall\nZoshigaya, Tokyo (1936)"
	)

func _add_framed_texture(parent: Node3D, node_name: String, tex_path: String, pos: Vector3, frame_size: Vector2, outer_mat: Material, trim_mat: Material, caption: String) -> void:
	var holder := Node3D.new()
	holder.name = node_name
	holder.position = pos
	parent.add_child(holder)

	_add_box(holder, "OuterFrame", Vector3(frame_size.x + 0.22, frame_size.y + 0.22, 0.09), Vector3.ZERO, outer_mat)
	_add_box(holder, "GoldTrim", Vector3(frame_size.x + 0.09, frame_size.y + 0.09, 0.11), Vector3.ZERO, trim_mat)

	var pic := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = frame_size
	pic.mesh = quad
	pic.position = Vector3(0, 0, 0.068)
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.65
	if ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
	else:
		# Clean aged-sepia tribute plaque when portrait image file is not yet placed in assets/textures/
		mat.albedo_color = Color(0.86, 0.80, 0.68)
		var fallback_lbl := Label3D.new()
		fallback_lbl.text = "松濤\nSHŌTŌ\n\nGichin\nFunakoshi\n1868–1957"
		fallback_lbl.font_size = 34
		fallback_lbl.modulate = Color(0.16, 0.11, 0.08)
		fallback_lbl.position = Vector3(0, 0.05, 0.082)
		fallback_lbl.pixel_size = 0.0040
		holder.add_child(fallback_lbl)
	pic.material_override = mat
	holder.add_child(pic)

	var cap_lbl := Label3D.new()
	cap_lbl.text = caption
	cap_lbl.font_size = 26
	cap_lbl.modulate = Color(0.95, 0.88, 0.70)
	cap_lbl.position = Vector3(0, -(frame_size.y * 0.5) - 0.30, 0.07)
	cap_lbl.pixel_size = 0.0040
	holder.add_child(cap_lbl)

func _build_lanterns() -> void:
	var lantern_root := Node3D.new()
	lantern_root.name = "Lanterns"
	add_child(lantern_root)

	var paper_mat := _make_mat(Color(1.0, 0.84, 0.56), 0.6, 0.0, Color(1.0, 0.58, 0.22), 1.6)
	var cap_mat := _make_mat(Color(0.10, 0.08, 0.08), 0.6)

	var positions := [
		Vector3(-4.2, 4.6, -5.6),
		Vector3(4.2, 4.6, -5.6),
		Vector3(-4.2, 4.6, 2.2),
		Vector3(4.2, 4.6, 2.2)
	]

	for i in range(positions.size()):
		var p: Vector3 = positions[i]
		var holder := Node3D.new()
		holder.position = p
		lantern_root.add_child(holder)

		var body := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.32
		sph.height = 0.72
		body.mesh = sph
		body.material_override = paper_mat
		holder.add_child(body)

		_add_box(holder, "CapTop", Vector3(0.32, 0.08, 0.32), Vector3(0, 0.36, 0), cap_mat)
		_add_box(holder, "CapBot", Vector3(0.28, 0.08, 0.28), Vector3(0, -0.36, 0), cap_mat)

		if SettingsManager.graphics_preset != "low":
			var light := OmniLight3D.new()
			light.light_color = Color(1.0, 0.70, 0.36)
			light.light_energy = 1.6
			light.omni_range = 10.5
			light.position = Vector3(0, -0.1, 0)
			holder.add_child(light)

func _build_cinematic_atmosphere() -> void:
	if SettingsManager.graphics_preset == "low":
		return
	var atmo := Node3D.new()
	atmo.name = "CinematicAtmosphere"
	add_child(atmo)

	# Warm golden sunbeam shafts slanting from the shoji screens
	var beam_mat := StandardMaterial3D.new()
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_mat.albedo_color = Color(1.0, 0.74, 0.40, 0.055)

	for z_off in [-3.4, 0.2, 3.6]:
		var beam := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(2.6, 8.8)
		beam.mesh = plane
		beam.material_override = beam_mat
		beam.position = Vector3(-4.4, 2.55, z_off)
		beam.rotation_degrees = Vector3(0, 0, -54)
		atmo.add_child(beam)

	# Floating golden dust motes (CPU particles for universal PC + Android GLES3 support)
	var motes := CPUParticles3D.new()
	motes.name = "DustMotes"
	motes.position = Vector3(0, 2.6, -0.5)
	motes.amount = 64
	motes.lifetime = 6.5
	motes.preprocess = 3.0
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(6.5, 2.4, 6.0)
	motes.direction = Vector3(0.35, 0.25, 0.1)
	motes.spread = 45.0
	motes.gravity = Vector3(0, -0.02, 0)
	motes.initial_velocity_min = 0.08
	motes.initial_velocity_max = 0.28
	motes.scale_amount_min = 0.4
	motes.scale_amount_max = 1.1

	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.026
	mote_mesh.height = 0.052
	var mote_mat := StandardMaterial3D.new()
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mote_mat.albedo_color = Color(1.0, 0.86, 0.56, 0.65)
	mote_mesh.material = mote_mat
	motes.mesh = mote_mesh
	atmo.add_child(motes)

func _build_collision_bounds() -> void:
	var body := StaticBody3D.new()
	body.name = "ArenaCollision"
	add_child(body)

	# Ground collider
	var floor_cs := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(22.0, 0.2, 22.0)
	floor_cs.shape = floor_shape
	floor_cs.position = Vector3(0, -0.05, 0)
	body.add_child(floor_cs)

	# Invisible boundary walls
	var wall_defs := [
		[Vector3(16.0, 4.0, 0.5), Vector3(0, 2.0, -ARENA_HALF_SIZE)],
		[Vector3(16.0, 4.0, 0.5), Vector3(0, 2.0, ARENA_HALF_SIZE)],
		[Vector3(0.5, 4.0, 16.0), Vector3(-ARENA_HALF_SIZE, 2.0, 0)],
		[Vector3(0.5, 4.0, 16.0), Vector3(ARENA_HALF_SIZE, 2.0, 0)]
	]
	for wd in wall_defs:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = wd[0]
		cs.shape = shape
		cs.position = wd[1]
		body.add_child(cs)
