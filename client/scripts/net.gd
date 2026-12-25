extends Node
## Koneksi realtime WebSocket ke backend (WebSocketPeer — jalan di Web & mobile).
## Protokol pesan JSON: lihat docs/ARCHITECTURE.md.

signal welcome(data: Dictionary)
signal player_joined(player: Dictionary)
signal player_left(character_id: int)
signal player_moved(character_id: int, pos: Vector2, dir: String)
signal chat_received(char_name: String, text: String)
signal system_message(text: String)
signal correction(pos: Vector2)
signal disconnected

var _peer: WebSocketPeer
var _token := ""
var _character_id := 0
var _authed := false

func connect_to_server(token: String, character_id: int) -> void:
	_token = token
	_character_id = character_id
	_authed = false
	_peer = WebSocketPeer.new()
	var err := _peer.connect_to_url(GameConfig.ws_url())
	if err != OK:
		system_message.emit("Gagal konek WebSocket (%s)" % err)

func disconnect_from_server() -> void:
	if _peer:
		_peer.close()
	_peer = null
	_authed = false

func is_connected_to_server() -> bool:
	return _peer != null and _peer.get_ready_state() == WebSocketPeer.STATE_OPEN and _authed

func send_move(pos: Vector2, dir: String) -> void:
	_send({"type": "move", "x": pos.x, "y": pos.y, "dir": dir})

func send_chat(text: String) -> void:
	_send({"type": "chat", "text": text})

func _send(data: Dictionary) -> void:
	if _peer and _peer.get_ready_state() == WebSocketPeer.STATE_OPEN:
		_peer.send_text(JSON.stringify(data))

func _process(_delta: float) -> void:
	if _peer == null:
		return
	_peer.poll()
	var state := _peer.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and not _authed:
		_authed = true
		_send({"type": "auth", "token": _token, "characterId": _character_id})
	while _peer.get_available_packet_count() > 0:
		var text := _peer.get_packet().get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(text)
		if parsed is Dictionary:
			_handle(parsed)
	if state == WebSocketPeer.STATE_CLOSED:
		_peer = null
		_authed = false
		disconnected.emit()

func _handle(msg: Dictionary) -> void:
	match str(msg.get("type", "")):
		"welcome":
			welcome.emit(msg)
		"player_joined":
			player_joined.emit(msg.get("player", {}))
		"player_left":
			player_left.emit(int(msg.get("characterId", 0)))
		"player_moved":
			player_moved.emit(int(msg.get("characterId", 0)),
				Vector2(float(msg.get("x", 0)), float(msg.get("y", 0))), str(msg.get("dir", "down")))
		"chat":
			chat_received.emit(str(msg.get("name", "?")), str(msg.get("text", "")))
		"system":
			system_message.emit(str(msg.get("text", "")))
		"correction":
			correction.emit(Vector2(float(msg.get("x", 0)), float(msg.get("y", 0))))
