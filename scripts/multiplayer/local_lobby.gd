extends Control
## PC Local Multiplayer Lobby (2-4 phones via Wi-Fi WebSocket + pairing payload matrix & manual room code).

var host: ControllerHost
var room_lbl: Label
var ip_lbl: Label
var slots_vb: VBoxContainer
var status_lbl: Label
var pairing_grid: Control

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = KarateUITheme.BG_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	host = GameState.get_or_create_local_host()
	host.clients_changed.connect(_refresh_slots)
	host.character_selected.connect(_on_phone_selected_char)

	_build_ui()
	if not host.is_running:
		_create_room()
	else:
		room_lbl.text = "ROOM CODE: %s" % host.room_id
		ip_lbl.text = "Wi-Fi Host: ws://%s:%d\nToken: %s (ephemeral)" % [host.host_ip, host.port, host.pairing_token]
		status_lbl.text = "Room still live! P1 & P2 phones remain connected."
		_draw_pairing_matrix(host.get_pairing_json())
		_refresh_slots(host.get_player_list())

func _exit_tree() -> void:
	if host != null and is_instance_valid(host):
		if host.clients_changed.is_connected(_refresh_slots):
			host.clients_changed.disconnect(_refresh_slots)
		if host.character_selected.is_connected(_on_phone_selected_char):
			host.character_selected.disconnect(_on_phone_selected_char)

func _on_phone_selected_char(player_id: int, char_id: String) -> void:
	if player_id == 1:
		GameState.local_p1_char_id = char_id
	elif player_id == 2:
		GameState.local_p2_char_id = char_id
	status_lbl.text = "Player %d chose %s!" % [player_id, GameState.get_character_by_id(char_id)["name"]]

func _create_room() -> void:
	var ok := host.start_host(8765)
	if ok:
		room_lbl.text = "ROOM CODE: %s" % host.room_id
		ip_lbl.text = "Wi-Fi Host: ws://%s:%d\nToken: %s (ephemeral)" % [host.host_ip, host.port, host.pairing_token]
		status_lbl.text = "Hosting live on LAN! Connect up to 4 phones using PC CONTROLLER mode."
		_draw_pairing_matrix(host.get_pairing_json())
	else:
		status_lbl.text = "Could not bind port 8765 (check firewall or another instance)."
	_refresh_slots(host.get_player_list())

func _draw_pairing_matrix(payload: String) -> void:
	for c in pairing_grid.get_children():
		c.queue_free()
	var n := 15
	var cell := 10
	var seed_hash := payload.hash()
	for y in range(n):
		for x in range(n):
			var corner := (x < 4 and y < 4) or (x >= n - 4 and y < 4) or (x < 4 and y >= n - 4)
			var is_dark := false
			if corner:
				is_dark = (x % 3 == 0 or y % 3 == 0 or (x > 0 and x < n - 1 and y > 0 and y < n - 1 and ((x == 1 or x == 2) and (y == 1 or y == 2))))
			else:
				is_dark = ((x * 31 + y * 17 + seed_hash) & 1) == 0
			var r := ColorRect.new()
			r.position = Vector2(x * cell + 8, y * cell + 8)
			r.size = Vector2(cell, cell)
			r.color = Color.BLACK if is_dark else Color.WHITE
			pairing_grid.add_child(r)

func _refresh_slots(players: Array) -> void:
	for c in slots_vb.get_children():
		c.queue_free()
	for slot in range(1, 5):
		var found := {}
		for p in players:
			if int(p["player_id"]) == slot:
				found = p
				break
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		slots_vb.add_child(row)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if found.is_empty():
			lbl.text = "P%d  —  [Waiting for phone / controller...]" % slot
			lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
		else:
			lbl.text = "P%d  —  %s  [CONNECTED • %s]" % [slot, found["nickname"], found["session_id"]]
			lbl.add_theme_color_override("font_color", Color(0.38, 0.92, 0.52))
		row.add_child(lbl)
		if not found.is_empty():
			var kick := Button.new()
			kick.text = "Remove"
			KarateUITheme.style_menu_button(kick, false)
			kick.pressed.connect(func(): host.remove_player(slot))
			row.add_child(kick)

func _build_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(820, 520)
	panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var title := Label.new()
	title.text = "LOCAL MULTIPLAYER LOBBY (WI-FI WEBSOCKET HOST)"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(title)

	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 24)
	vb.add_child(mid)

	# Left: Pairing code visual + IP info
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	mid.add_child(left)

	var qr_bg := ColorRect.new()
	qr_bg.color = Color.WHITE
	qr_bg.custom_minimum_size = Vector2(166, 166)
	left.add_child(qr_bg)
	pairing_grid = Control.new()
	pairing_grid.custom_minimum_size = Vector2(166, 166)
	qr_bg.add_child(pairing_grid)

	var qr_note := Label.new()
	qr_note.text = "Pairing Visual Matrix\n(Use IP & Room Code on phone;\ncamera QR scan plugin pending)"
	qr_note.add_theme_font_size_override("font_size", 10)
	qr_note.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	left.add_child(qr_note)

	room_lbl = Label.new()
	room_lbl.add_theme_font_size_override("font_size", 20)
	room_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	left.add_child(room_lbl)

	ip_lbl = Label.new()
	ip_lbl.add_theme_font_size_override("font_size", 12)
	ip_lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	left.add_child(ip_lbl)

	# Right: Player slots P1-P4
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	mid.add_child(right)

	var s_head := Label.new()
	s_head.text = "CONNECTED PLAYERS (MAX 4 — STRICT SLOT ISOLATION)"
	s_head.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	right.add_child(s_head)

	slots_vb = VBoxContainer.new()
	slots_vb.add_theme_constant_override("separation", 8)
	right.add_child(slots_vb)

	# P1 & P2 Character Pickers directly in Lobby (phones can also pick remotely!)
	var sep := HSeparator.new()
	right.add_child(sep)
	var cp_lbl := Label.new()
	cp_lbl.text = "CHOOSE FIGHTERS (P1 & P2)"
	cp_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	right.add_child(cp_lbl)

	for p_num in [1, 2]:
		var prow := HBoxContainer.new()
		prow.add_theme_constant_override("separation", 6)
		right.add_child(prow)
		var tag := Label.new()
		tag.text = "P%d:" % p_num
		tag.custom_minimum_size = Vector2(34, 0)
		tag.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD if p_num == 1 else Color(0.45, 0.72, 1.0))
		prow.add_child(tag)
		for ch in GameState.CHARACTER_ROSTER:
			var cb := Button.new()
			cb.text = str(ch["name"]).split(" ")[0]
			cb.custom_minimum_size = Vector2(88, 30)
			cb.add_theme_font_size_override("font_size", 11)
			var cur_id := GameState.local_p1_char_id if p_num == 1 else GameState.local_p2_char_id
			KarateUITheme.style_menu_button(cb, ch["id"] == cur_id)
			cb.pressed.connect(func():
				if p_num == 1:
					GameState.local_p1_char_id = ch["id"]
				else:
					GameState.local_p2_char_id = ch["id"]
				for other in prow.get_children():
					if other is Button:
						KarateUITheme.style_menu_button(other, other == cb)
				status_lbl.text = "P%d selected %s!" % [p_num, ch["name"]]
			)
			prow.add_child(cb)

	status_lbl = Label.new()
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_WHITE)
	vb.add_child(status_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(spacer)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	vb.add_child(btns)

	var regen_btn := Button.new()
	regen_btn.text = "↻ NEW ROOM CODE"
	regen_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(regen_btn, false)
	regen_btn.pressed.connect(_create_room)
	btns.add_child(regen_btn)

	var start_btn := Button.new()
	start_btn.text = "START 2P MATCH ON PC (PHONES CONTROL!)"
	start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(start_btn, true)
	start_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/modes/local_versus.tscn"))
	btns.add_child(start_btn)

	var back_btn := Button.new()
	back_btn.text = "← MAIN MENU"
	back_btn.custom_minimum_size = Vector2(0, 42)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func():
		host.stop_host()
		SceneManager.change_scene("res://scenes/ui/main_menu.tscn")
	)
	btns.add_child(back_btn)
