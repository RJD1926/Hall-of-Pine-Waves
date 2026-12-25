class_name ControllerHost
extends Node
## Real LAN Wi-Fi WebSocket server hosting up to 4 isolated mobile phone controllers (P1-P4).

signal clients_changed(players: Array)
signal input_received(player_id: int, input_state: Dictionary)
signal character_selected(player_id: int, char_id: String)

const DEFAULT_PORT := 8765
const MAX_PLAYERS := 4

var tcp_server: TCPServer = TCPServer.new()
var port: int = DEFAULT_PORT
var room_id: String = ""
var pairing_token: String = ""
var host_ip: String = "127.0.0.1"
var is_running: bool = false

# session_id -> { peer: WebSocketPeer, player_id: int, nickname: String, ready: bool, last_input: Dictionary }
var clients: Dictionary = {}
var _pending: Array[Dictionary] = []
var _next_session_num: int = 1
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func start_host(listen_port: int = DEFAULT_PORT) -> bool:
	stop_host()
	port = listen_port
	host_ip = detect_lan_ip()
	room_id = "KRT-%04d" % _rng.randi_range(1000, 9999)
	pairing_token = "%06x%06x" % [_rng.randi(), _rng.randi()]
	var err := tcp_server.listen(port)
	if err != OK:
		push_warning("ControllerHost: Failed to listen on port %d (err %d)" % [port, err])
		is_running = false
		return false
	is_running = true
	return true

func stop_host() -> void:
	for sid in clients.keys():
		var peer: WebSocketPeer = clients[sid]["peer"]
		peer.close()
	clients.clear()
	_pending.clear()
	if tcp_server.is_listening():
		tcp_server.stop()
	is_running = false
	clients_changed.emit([])

func get_pairing_payload() -> Dictionary:
	return {
		"host": host_ip,
		"port": port,
		"session_id": room_id,
		"token": pairing_token,
		"proto": "ws"
	}

func get_pairing_json() -> String:
	return JSON.stringify(get_pairing_payload())

func get_player_list() -> Array:
	var list: Array = []
	for sid in clients.keys():
		var c: Dictionary = clients[sid]
		list.append({
			"session_id": sid,
			"player_id": c["player_id"],
			"nickname": c["nickname"],
			"ready": c["ready"]
		})
	list.sort_custom(func(a, b): return int(a["player_id"]) < int(b["player_id"]))
	return list

func remove_player(player_id: int) -> void:
	for sid in clients.keys():
		if int(clients[sid]["player_id"]) == player_id:
			var peer: WebSocketPeer = clients[sid]["peer"]
			peer.close()
			clients.erase(sid)
			clients_changed.emit(get_player_list())
			return

func _allocate_slot() -> int:
	var used: Array[int] = []
	for sid in clients.keys():
		used.append(int(clients[sid]["player_id"]))
	for slot in range(1, MAX_PLAYERS + 1):
		if not slot in used:
			return slot
	return -1

static func detect_lan_ip() -> String:
	var addrs := IP.get_local_addresses()
	for a in addrs:
		if a.begins_with("192.168.") or a.begins_with("10.") or a.begins_with("172."):
			return a
	for a in addrs:
		if "." in a and a != "127.0.0.1":
			return a
	return "127.0.0.1"

func _process(_delta: float) -> void:
	if not is_running:
		return

	while tcp_server.is_connection_available():
		var stream := tcp_server.take_connection()
		var ws := WebSocketPeer.new()
		if ws.accept_stream(stream) == OK:
			_pending.append({"peer": ws, "joined": false})

	# Poll pending handshakes
	for i in range(_pending.size() - 1, -1, -1):
		var ws: WebSocketPeer = _pending[i]["peer"]
		ws.poll()
		var st := ws.get_ready_state()
		if st == WebSocketPeer.STATE_OPEN:
			var slot := _allocate_slot()
			if slot == -1:
				ws.send_text(JSON.stringify({"type": "error", "msg": "Room full (4/4 players)"}))
				ws.close()
			else:
				var sid := "S%03d" % _next_session_num
				_next_session_num += 1
				clients[sid] = {
					"peer": ws,
					"player_id": slot,
					"nickname": "Player %d" % slot,
					"ready": true,
					"last_input": {}
				}
				ws.send_text(JSON.stringify({
					"type": "welcome",
					"session_id": sid,
					"player_id": slot,
					"room_id": room_id
				}))
				clients_changed.emit(get_player_list())
			_pending.remove_at(i)
		elif st == WebSocketPeer.STATE_CLOSED:
			_pending.remove_at(i)

	# Poll active isolated player slots
	var disconnected: Array[String] = []
	for sid in clients.keys():
		var entry: Dictionary = clients[sid]
		var ws: WebSocketPeer = entry["peer"]
		ws.poll()
		var st := ws.get_ready_state()
		if st == WebSocketPeer.STATE_CLOSED:
			disconnected.append(sid)
			continue
		if st != WebSocketPeer.STATE_OPEN:
			continue
		while ws.get_available_packet_count() > 0:
			var raw := ws.get_packet().get_string_from_utf8()
			var msg = JSON.parse_string(raw)
			if typeof(msg) != TYPE_DICTIONARY:
				continue
			match str(msg.get("type", "")):
				"join":
					var req_room := str(msg.get("room_id", ""))
					if req_room != "" and req_room != room_id:
						ws.send_text(JSON.stringify({"type": "error", "msg": "Invalid room code"}))
						ws.close()
						continue
					entry["nickname"] = str(msg.get("nickname", entry["nickname"])).substr(0, 18)
					entry["ready"] = bool(msg.get("ready", true))
					clients_changed.emit(get_player_list())
				"input":
					# Strict slot isolation: always use server-assigned player_id for this session!
					var pid := int(entry["player_id"])
					entry["last_input"] = msg
					input_received.emit(pid, msg)
				"select_char":
					var pid_c := int(entry["player_id"])
					var cid := str(msg.get("char_id", "kenji_kuroda"))
					entry["char_id"] = cid
					character_selected.emit(pid_c, cid)
					clients_changed.emit(get_player_list())

	if disconnected.size() > 0:
		for sid in disconnected:
			clients.erase(sid)
		clients_changed.emit(get_player_list())
