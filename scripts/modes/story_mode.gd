extends Node3D
## Playable 4-Chapter Story Mode rooted in the real history of Shotokan Karate (1936 Tokyo & Okinawa).
## Features the 1936 Shotokan dojo courtyard backdrop, framed founder portrait, playable 1v1 fights, XP & belt upgrades.

const CHAPTERS: Array[Dictionary] = [
	{
		"num": 1,
		"title": "CHAPTER 1 — ROOTS IN OKINAWA",
		"era": "Okinawa → Mainland Japan (1922)",
		"story": "Long before Shotokan became known around the world, Master Gichin Funakoshi was born and trained in Okinawa. In 1922, he brought the art of karate-do to mainland Japan, teaching discipline, humility, and pure technique.",
		"opponent_name": "Dojo Sempai (Okinawa)",
		"difficulty": "EASY",
		"rival_id": "ren_takahashi",
		"rival_belt": 1,
		"xp_reward": 120
	},
	{
		"num": 2,
		"title": "CHAPTER 2 — THE 1936 SHOTOKAN HALL",
		"era": "Zoshigaya, Mejiro — Tokyo, Japan (1936)",
		"story": "In 1936, Funakoshi's students funded and built his first dedicated training hall in Zoshigaya, Mejiro (Toshima Ward), Tokyo. Above the wooden entrance they hung a plaque reading 松濤館 — 'Shotokan', the Hall of Pine Waves, honoring Funakoshi's poetry pen name 'Shōtō'.",
		"opponent_name": "Ren Takahashi",
		"difficulty": "NORMAL",
		"rival_id": "ren_takahashi",
		"rival_belt": 3,
		"xp_reward": 160
	},
	{
		"num": 3,
		"title": "CHAPTER 3 — SPIRIT OF PINE WAVES",
		"era": "Tokyo Training Hall — Mastery of Form",
		"story": "The style was never meant to be just a fighting trick — 'Shōtō' evokes the sound of wind rushing through pine needles on the mountain. Now you face Hana Sato, a precision prodigy who guards the inner hall.",
		"opponent_name": "Hana Sato",
		"difficulty": "HARD",
		"rival_id": "hana_sato",
		"rival_belt": 6,
		"xp_reward": 220
	},
	{
		"num": 4,
		"title": "CHAPTER 4 — GUARDIAN OF SHOTOKAN",
		"era": "Grand Dojo Exam — Championship Finale",
		"story": "Beneath the framed tribute portrait and the 1936 plaque, only one final test remains. Defeat the dojo's senior master using everything you have learned to prove yourself worthy of the Shotokan hall.",
		"opponent_name": "Master Kenjiro (Boss)",
		"difficulty": "EXPERT",
		"rival_id": "kenji_kuroda",
		"rival_belt": 7,
		"xp_reward": 350
	}
]

var chapter_idx: int = 0
var player: CombatFighter
var cpu: CombatFighter
var ai: AIController
var camera: Camera3D
var fight_active: bool = false

# UI refs
var intro_layer: CanvasLayer
var intro_title: Label
var intro_era: Label
var intro_story: Label
var intro_opp: Label
var fight_layer: CanvasLayer
var hp_p1: ProgressBar
var hp_p2: ProgressBar
var st_p1: ProgressBar
var st_p2: ProgressBar
var status_lbl: Label
var banner_lbl: Label
var result_panel: PanelContainer
var result_title: Label
var result_sub: Label
var next_btn: Button

func _ready() -> void:
	chapter_idx = clampi(int(SaveManager.data.get("story_chapter", 1)) - 1, 0, CHAPTERS.size() - 1)

	var dojo_scene := load("res://scenes/arenas/traditional_dojo.tscn") as PackedScene
	if dojo_scene != null:
		add_child(dojo_scene.instantiate())

	camera = Camera3D.new()
	camera.fov = 44.0
	camera.position = Vector3(0, 2.0, 6.2)
	add_child(camera)
	camera.current = true

	_spawn_fighters()
	_build_intro_ui()
	_build_fight_ui()
	var touch := TouchControls.new()
	add_child(touch)
	_show_chapter_intro(chapter_idx)

func _spawn_fighters() -> void:
	player = _create_fighter("StoryPlayer", GameState.get_selected_character(), true)
	cpu = _create_fighter("StoryRival", GameState.CHARACTER_ROSTER[1], false)
	player.opponent = cpu
	cpu.opponent = player

	ai = AIController.new()
	cpu.add_child(ai)
	cpu.ai_driver = ai

	player.hit_landed.connect(_on_hit)
	cpu.hit_landed.connect(_on_hit)
	player.defeated.connect(_on_defeated)
	cpu.defeated.connect(_on_defeated)

func _create_fighter(node_name: String, char_data: Dictionary, is_human: bool) -> CombatFighter:
	var f := CombatFighter.new()
	f.name = node_name
	f.is_player_controlled = is_human

	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.72
	cs.shape = cap
	cs.position = Vector3(0, 0.86, 0)
	f.add_child(cs)

	var vis := FighterVisual.new()
	vis.name = "FighterVisual"
	f.add_child(vis)

	add_child(f)
	f.setup_character(char_data)
	return f

func _show_chapter_intro(idx: int) -> void:
	chapter_idx = clampi(idx, 0, CHAPTERS.size() - 1)
	var ch: Dictionary = CHAPTERS[chapter_idx]
	fight_active = false
	player.controls_enabled = false
	cpu.controls_enabled = false
	fight_layer.visible = false
	result_panel.visible = false
	intro_layer.visible = true

	intro_title.text = ch["title"]
	intro_era.text = ch["era"]
	intro_story.text = ch["story"]
	intro_opp.text = "OPPONENT: %s  •  DIFFICULTY: %s  •  REWARD: +%d XP" % [ch["opponent_name"], ch["difficulty"], ch["xp_reward"]]

	# Stage fighters respectfully facing each other in the Shotokan hall behind the intro card
	player.setup_character(GameState.get_selected_character())
	player.reset_for_round(Vector3(-1.85, 0.15, 0.8))
	player.rotation_degrees = Vector3(0, -90, 0)

	var rival_data := _get_rival_data(ch)
	cpu.setup_character(rival_data)
	cpu.reset_for_round(Vector3(1.85, 0.15, 0.8))
	cpu.rotation_degrees = Vector3(0, 90, 0)
	ai.set_difficulty_by_name(ch["difficulty"])

func _get_rival_data(ch: Dictionary) -> Dictionary:
	var base := GameState.CHARACTER_ROSTER[1].duplicate()
	for c in GameState.CHARACTER_ROSTER:
		if c["id"] == ch["rival_id"]:
			base = c.duplicate()
			break
	base["name"] = ch["opponent_name"]
	base["belt_color"] = GameState.get_belt_color_by_index(int(ch["rival_belt"]))
	return base

func _start_chapter_fight() -> void:
	intro_layer.visible = false
	result_panel.visible = false
	fight_layer.visible = true
	player.reset_for_round(Vector3(-1.85, 0.15, 0.8))
	cpu.reset_for_round(Vector3(1.85, 0.15, 0.8))
	player.controls_enabled = false
	cpu.controls_enabled = false
	banner_lbl.text = "CHAPTER %d — HAJIME!" % CHAPTERS[chapter_idx]["num"]
	banner_lbl.visible = true
	AudioManager.play_named_sfx("hajime", 1.5)
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	banner_lbl.visible = false
	player.controls_enabled = true
	cpu.controls_enabled = true
	fight_active = true

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause_game"):
		SceneManager.change_scene("res://scenes/ui/main_menu.tscn")
		return

	if player != null and cpu != null and camera != null:
		var mid := (player.global_position + cpu.global_position) * 0.5
		var dist := player.global_position.distance_to(cpu.global_position)
		var cam_z := clampf(4.9 + dist * 0.62, 5.2, 8.8)
		var desired := Vector3(clampf(mid.x, -3.8, 3.8), 1.92, clampf(mid.z + cam_z, 3.2, 8.8))
		camera.position = camera.position.lerp(desired, 6.5 * delta)
		camera.look_at(Vector3(mid.x, 1.45, mid.z - 0.5), Vector3.UP)

	if fight_layer.visible:
		hp_p1.value = player.hp
		hp_p2.value = cpu.hp
		st_p1.value = player.stamina
		st_p2.value = cpu.stamina

func _on_hit(attacker: CombatFighter, _defender: CombatFighter, move: Dictionary, blocked: bool, dmg: int) -> void:
	status_lbl.text = "%s → %s [%s • %d DMG]" % [attacker.fighter_name, move["name"], "BLOCKED" if blocked else "HIT", dmg]

func _on_defeated(loser: CombatFighter) -> void:
	if not fight_active:
		return
	fight_active = false
	player.controls_enabled = false
	cpu.controls_enabled = false
	var won := loser == cpu
	var ch: Dictionary = CHAPTERS[chapter_idx]

	var promo := ""
	if won:
		var old_b := GameState.get_player_belt_index()
		var new_xp := int(SaveManager.data.get("xp", 0)) + int(ch["xp_reward"])
		SaveManager.data["xp"] = new_xp
		SaveManager.data["wins"] = int(SaveManager.data.get("wins", 0)) + 1
		var new_b := GameState.get_belt_index_for_xp(new_xp)
		SaveManager.data["belt_index"] = new_b
		SaveManager.data["belt_rank"] = GameState.BELT_RANKS[new_b]
		SaveManager.data["level"] = GameState.get_player_level()
		if chapter_idx + 1 < CHAPTERS.size():
			SaveManager.data["story_chapter"] = maxi(int(SaveManager.data.get("story_chapter", 1)), chapter_idx + 2)
		SaveManager.save_game()
		if new_b > old_b:
			promo = "\n★ BELT PROMOTED → %s! ★" % GameState.BELT_RANKS[new_b].to_upper()

	result_title.text = "CHAPTER COMPLETE!" if won else "DEFEATED — TRY AGAIN"
	AudioManager.play_named_sfx("ko", 2.0)
	AudioManager.play_named_sfx("victory" if won else "defeat", 1.0)
	result_title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD if won else KarateUITheme.ACCENT_RED)
	result_sub.text = "%s\n%s%s" % [
		ch["title"],
		"Reward: +%d XP  •  LV.%d  %s" % [int(ch["xp_reward"]), GameState.get_player_level(), SaveManager.data.get("belt_rank", "White Belt")] if won else "Train your blocks & combos and challenge again.",
		promo
	]
	next_btn.visible = won and (chapter_idx + 1 < CHAPTERS.size())
	result_panel.visible = true

func _build_intro_ui() -> void:
	intro_layer = CanvasLayer.new()
	add_child(intro_layer)

	# Historic 1936 Shotokan Hall courtyard backdrop photo
	var photo := TextureRect.new()
	photo.set_anchors_preset(Control.PRESET_FULL_RECT)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/textures/shotokan_1936_dojo.jpg"):
		photo.texture = load("res://assets/textures/shotokan_1936_dojo.jpg")
	photo.modulate = Color(0.55, 0.48, 0.42, 0.88)
	intro_layer.add_child(photo)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.03, 0.025, 0.03, 0.56)
	intro_layer.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	intro_layer.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 440)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.07, 0.06, 0.06, 0.90), KarateUITheme.ACCENT_GOLD, 10))
	center.add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	panel.add_child(row)

	# Framed founder portrait inside the Story card
	var portrait_frame := PanelContainer.new()
	portrait_frame.custom_minimum_size = Vector2(210, 270)
	portrait_frame.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.14, 0.09, 0.06, 1.0), KarateUITheme.ACCENT_GOLD, 6))
	row.add_child(portrait_frame)

	var p_vb := VBoxContainer.new()
	portrait_frame.add_child(p_vb)
	if ResourceLoader.exists("res://assets/textures/shotokan_founder_portrait.png"):
		var p_tex := TextureRect.new()
		p_tex.custom_minimum_size = Vector2(180, 220)
		p_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_tex.texture = load("res://assets/textures/shotokan_founder_portrait.png")
		p_vb.add_child(p_tex)
	else:
		var plaque := PanelContainer.new()
		plaque.custom_minimum_size = Vector2(180, 212)
		plaque.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style(Color(0.86, 0.80, 0.68, 1.0), Color(0.28, 0.16, 0.08), 4))
		p_vb.add_child(plaque)
		var pl_lbl := Label.new()
		pl_lbl.text = "松濤館\n\nSHŌTŌ\n\nGichin\nFunakoshi\n1868–1957\n\nTokyo • 1936"
		pl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pl_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pl_lbl.add_theme_font_size_override("font_size", 14)
		pl_lbl.add_theme_color_override("font_color", Color(0.16, 0.11, 0.08))
		plaque.add_child(pl_lbl)
	var p_cap := Label.new()
	p_cap.text = "Gichin Funakoshi\n(松濤 • Shotokan)"
	p_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_cap.add_theme_font_size_override("font_size", 11)
	p_cap.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p_vb.add_child(p_cap)

	# Story text & controls
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 12)
	row.add_child(vb)

	var ch_tag := Label.new()
	ch_tag.text = "SHOTOKAN KARATE — STORY MODE"
	ch_tag.add_theme_font_size_override("font_size", 12)
	ch_tag.add_theme_color_override("font_color", KarateUITheme.ACCENT_RED)
	vb.add_child(ch_tag)

	intro_title = Label.new()
	intro_title.add_theme_font_size_override("font_size", 24)
	intro_title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	intro_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(intro_title)

	intro_era = Label.new()
	intro_era.add_theme_font_size_override("font_size", 13)
	intro_era.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	vb.add_child(intro_era)

	intro_story = Label.new()
	intro_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_story.add_theme_font_size_override("font_size", 14)
	intro_story.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(intro_story)

	intro_opp = Label.new()
	intro_opp.add_theme_font_size_override("font_size", 13)
	intro_opp.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(intro_opp)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var ch_sel := HBoxContainer.new()
	ch_sel.add_theme_constant_override("separation", 6)
	vb.add_child(ch_sel)
	for i in range(CHAPTERS.size()):
		var cb := Button.new()
		cb.text = "CH %d" % (i + 1)
		cb.custom_minimum_size = Vector2(62, 32)
		KarateUITheme.style_menu_button(cb, i == chapter_idx)
		cb.pressed.connect(func(): _show_chapter_intro(i))
		ch_sel.add_child(cb)

	var fight_btn := Button.new()
	fight_btn.text = "FIGHT CHAPTER INSIDE SHOTOKAN HALL"
	fight_btn.custom_minimum_size = Vector2(0, 44)
	KarateUITheme.style_menu_button(fight_btn, true)
	fight_btn.pressed.connect(_start_chapter_fight)
	vb.add_child(fight_btn)

	var back_btn := Button.new()
	back_btn.text = "← MAIN MENU"
	back_btn.custom_minimum_size = Vector2(0, 38)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	vb.add_child(back_btn)

func _build_fight_ui() -> void:
	fight_layer = CanvasLayer.new()
	add_child(fight_layer)

	var top := HBoxContainer.new()
	top.anchor_left = 0.0
	top.anchor_right = 1.0
	top.offset_left = 24
	top.offset_right = -24
	top.offset_top = 18
	top.offset_bottom = 96
	top.add_theme_constant_override("separation", 24)
	fight_layer.add_child(top)

	var p1b := VBoxContainer.new()
	p1b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(p1b)
	var p1n := Label.new()
	p1n.text = "%s (YOU)" % player.fighter_name.to_upper()
	p1n.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	p1b.add_child(p1n)
	hp_p1 = _make_bar(p1b, 24, Color(0.84, 0.16, 0.16))
	st_p1 = _make_bar(p1b, 9, Color(0.24, 0.62, 0.96))

	var p2b := VBoxContainer.new()
	p2b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(p2b)
	var p2n := Label.new()
	p2n.text = "STORY RIVAL"
	p2n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	p2b.add_child(p2n)
	hp_p2 = _make_bar(p2b, 24, Color(0.22, 0.42, 0.88))
	st_p2 = _make_bar(p2b, 9, Color(0.24, 0.62, 0.96))

	status_lbl = Label.new()
	status_lbl.anchor_left = 0.0
	status_lbl.anchor_right = 1.0
	status_lbl.offset_top = 100
	status_lbl.offset_bottom = 128
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	fight_layer.add_child(status_lbl)

	banner_lbl = Label.new()
	banner_lbl.set_anchors_preset(Control.PRESET_CENTER)
	banner_lbl.offset_left = -360
	banner_lbl.offset_right = 360
	banner_lbl.offset_top = -50
	banner_lbl.offset_bottom = 50
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_font_size_override("font_size", 40)
	banner_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	banner_lbl.visible = false
	fight_layer.add_child(banner_lbl)

	result_panel = PanelContainer.new()
	result_panel.set_anchors_preset(Control.PRESET_CENTER)
	result_panel.offset_left = -250
	result_panel.offset_right = 250
	result_panel.offset_top = -150
	result_panel.offset_bottom = 150
	result_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	result_panel.visible = false
	fight_layer.add_child(result_panel)

	var rvb := VBoxContainer.new()
	rvb.alignment = BoxContainer.ALIGNMENT_CENTER
	rvb.add_theme_constant_override("separation", 12)
	result_panel.add_child(rvb)

	result_title = Label.new()
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_title.add_theme_font_size_override("font_size", 32)
	rvb.add_child(result_title)

	result_sub = Label.new()
	result_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rvb.add_child(result_sub)

	next_btn = Button.new()
	next_btn.text = "NEXT CHAPTER →"
	next_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(next_btn, true)
	next_btn.pressed.connect(func(): _show_chapter_intro(chapter_idx + 1))
	rvb.add_child(next_btn)

	var retry_btn := Button.new()
	retry_btn.text = "REPLAY CHAPTER"
	retry_btn.custom_minimum_size = Vector2(0, 38)
	KarateUITheme.style_menu_button(retry_btn, false)
	retry_btn.pressed.connect(_start_chapter_fight)
	rvb.add_child(retry_btn)

	var menu_btn := Button.new()
	menu_btn.text = "← MAIN MENU"
	menu_btn.custom_minimum_size = Vector2(0, 38)
	KarateUITheme.style_menu_button(menu_btn, false)
	menu_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/ui/main_menu.tscn"))
	rvb.add_child(menu_btn)

func _make_bar(parent: Control, h: float, fill: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.max_value = 100.0
	b.value = 100.0
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, h)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.10, 0.12)
	bg.border_color = KarateUITheme.ACCENT_GOLD
	bg.set_border_width_all(1)
	var fl := StyleBoxFlat.new()
	fl.bg_color = fill
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fl)
	parent.add_child(b)
	return b
