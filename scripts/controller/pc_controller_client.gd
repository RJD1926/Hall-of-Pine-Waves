extends Control
## Real WebSocket Mobile-as-PC-Controller client (connects Android APK or second PC to ControllerHost).

var ws: WebSocketPeer = WebSocketPeer.new()
var connected: bool = false
var assigned_player_id: int = 0
var session_id: String = ""

var ip_edit: LineEdit
var room_edit: LineEdit
var nick_edit: LineEdit
var status_lbl: Label
var connect_panel: PanelContainer
var pad_root: Control
var pad_info_lbl: Label
var _seq: int = 0
var _send_accum: float = 0.0

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = KarateUITheme.BG_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_build_connect_ui()
	_build_pad_ui()

func _build_connect_ui() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	connect_panel = PanelContainer.new()
	connect_panel.custom_minimum_size = Vector2(520, 420)
	connect_panel.add_theme_stylebox_override("panel", KarateUITheme.make_panel_style())
	center.add_child(connect_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	connect_panel.add_child(vb)

	var t := Label.new()
	t.text = "PC CONTROLLER MODE (WI-FI)"
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	vb.add_child(t)

	ip_edit = LineEdit.new()
	ip_edit.placeholder_text = "PC Host IP (e.g. 192.168.1.10)"
	ip_edit.text = "127.0.0.1"
	vb.add_child(ip_edit)

	room_edit = LineEdit.new()
	room_edit.placeholder_text = "Room Code (e.g. KRT-1234)"
	vb.add_child(room_edit)

	nick_edit = LineEdit.new()
	nick_edit.placeholder_text = "Your Nickname"
	nick_edit.text = str(SaveManager.data.get("username", "Player"))
	vb.add_child(nick_edit)

	status_lbl = Label.new()
	status_lbl.text = "Enter the PC Host IP & Room Code shown on the PC Lobby screen."
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_lbl.add_theme_color_override("font_color", KarateUITheme.TEXT_MUTED)
	vb.add_child(status_lbl)

	var conn_btn := Button.new()
	conn_btn.text = "CONNECT TO PC HOST"
	conn_btn.custom_minimum_size = Vector2(0, 44)
	KarateUITheme.style_menu_button(conn_btn, true)
	conn_btn.pressed.connect(_connect_to_pc)
	vb.add_child(conn_btn)

	var back_btn := Button.new()
	back_btn.text = "← BACK"
	back_btn.custom_minimum_size = Vector2(0, 38)
	KarateUITheme.style_menu_button(back_btn, false)
	back_btn.pressed.connect(func(): SceneManager.change_scene("res://scenes/controller/mobile_controller_hub.tscn"))
	vb.add_child(back_btn)

func _build_pad_ui() -> void:
	pad_root = Control.new()
	pad_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad_root.visible = false
	add_child(pad_root)

	pad_info_lbl = Label.new()
	pad_info_lbl.position = Vector2(24, 18)
	pad_info_lbl.add_theme_font_size_override("font_size", 20)
	pad_info_lbl.add_theme_color_override("font_color", KarateUITheme.ACCENT_GOLD)
	pad_root.add_child(pad_info_lbl)

	var disc := Button.new()
	disc.text = "DISCONNECT"
	disc.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	disc.offset_left = -168
	disc.offset_top = 18
	disc.offset_right = -20
	disc.offset_bottom = 58
	KarateUITheme.style_menu_button(disc, false)
	disc.pressed.connect(_disconnect)
	pad_root.add_child(disc)

	# Remote character picker right on the phone controller!
	var c_row := HBoxContainer.new()
	c_row.anchor_left = 0.5
	c_row.anchor_right = 0.5
	c_row.offset_left = -165
	c_row.offset_right = 165
	c_row.offset_top = 18
	c_row.offset_bottom = 52
	c_row.add_theme_constant_override("separation", 6)
	pad_root.add_child(c_row)
	for ch in GameState.CHARACTER_ROSTER:
		var cb := Button.new()
		cb.text = str(ch["name"]).split(" ")[0]
		cb.custom_minimum_size = Vector2(96, 32)
		cb.add_theme_font_size_override("font_size", 12)
		KarateUITheme.style_menu_button(cb, false)
		cb.pressed.connect(func():
			if connected and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
				ws.send_text(JSON.stringify({"type": "select_char", "char_id": ch["id"]}))
				pad_info_lbl.text = "P%d (%s) • PICKED %s" % [assigned_player_id, session_id, str(ch["name"]).to_upper()]
				PlatformManager.trigger_haptic(25)
		)
		c_row.add_child(cb)

	# Full landscape controller buttons (also drive real Input actions sent via WS!)
	var tc := TouchControls.new()
	tc.force_show = true
	pad_root.add_child(tc)

func _connect_to_pc() -> void:
	var url := "ws://%s:8765" % ip_edit.text.strip_edges()
	var err := ws.connect_to_url(url)
	if err == OK:
		status_lbl.text = "Connecting to %s ..." % url
	else:
		status_lbl.text = "Failed to connect (error %d)." % err

func _disconnect() -> void:
	ws.close()
	connected = false
	assigned_player_id = 0
	pad_root.visible = false
	connect_panel.visible = true
	status_lbl.text = "Disconnected."

func _process(delta: float) -> void:
	ws.poll()
	var st := ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN:
		if not connected:
			connected = true
			ws.send_text(JSON.stringify({
				"type": "join",
				"room_id": room_edit.text.strip_edges(),
				"nickname": nick_edit.text.strip_edges()
			}))
		while ws.get_available_packet_count() > 0:
			var msg = JSON.parse_string(ws.get_packet().get_string_from_utf8())
			if typeof(msg) == TYPE_DICTIONARY and msg.get("type") == "welcome":
				assigned_player_id = int(msg.get("player_id", 1))
				session_id = str(msg.get("session_id", ""))
				connect_panel.visible = false
				pad_root.visible = true
				pad_info_lbl.text = "CONNECTED  •  PLAYER %d (%s)  •  %s" % [assigned_player_id, session_id, msg.get("room_id", "")]
			elif typeof(msg) == TYPE_DICTIONARY and msg.get("type") == "error":
				status_lbl.text = "Server error: %s" % msg.get("msg", "")
				_disconnect()

		_send_accum += delta
		if _send_accum >= 0.033 and assigned_player_id > 0:
			_send_accum = 0.0
			_seq += 1
			var mv := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
			ws.send_text(JSON.stringify({
				"type": "input",
				"seq": _seq,
				"move_x": mv.x,
				"move_y": mv.y,
				"punch": Input.is_action_pressed("action_punch"),
				"kick": Input.is_action_pressed("action_kick"),
				"block": Input.is_action_pressed("action_block"),
				"jump": Input.is_action_pressed("action_jump"),
				"dodge": Input.is_action_pressed("action_dodge"),
				"special": Input.is_action_pressed("action_special")
			}))
	elif st == WebSocketPeer.STATE_CLOSED and connected:
		_disconnect()
