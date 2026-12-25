extends Node
## Klien REST API backend. Semua panggilan async, hasil: {status:int, json:Dictionary}

func request(method: HTTPClient.Method, path: String, body: Dictionary = {}, token: String = "") -> Dictionary:
	var http := HTTPRequest.new()
	add_child(http)
	var headers := PackedStringArray(["Content-Type: application/json"])
	if token != "":
		headers.append("Authorization: Bearer " + token)
	var payload := "" if body.is_empty() else JSON.stringify(body)
	var err := http.request(GameConfig.api_base() + path, headers, method, payload)
	if err != OK:
		http.queue_free()
		return {"status": 0, "json": {"error": "gagal menghubungi server (%s)" % err}}
	var result: Array = await http.request_completed
	http.queue_free()
	var status: int = result[1]
	var text: String = (result[3] as PackedByteArray).get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(text)
	return {"status": status, "json": parsed if parsed is Dictionary else {}}

func register(username: String, email: String, password: String) -> Dictionary:
	return await request(HTTPClient.METHOD_POST, "/api/auth/register",
		{"username": username, "email": email, "password": password})

func login(username: String, password: String) -> Dictionary:
	return await request(HTTPClient.METHOD_POST, "/api/auth/login",
		{"username": username, "password": password})

func list_characters(token: String) -> Dictionary:
	return await request(HTTPClient.METHOD_GET, "/api/characters", {}, token)

func create_character(token: String, char_name: String, char_class: String) -> Dictionary:
	return await request(HTTPClient.METHOD_POST, "/api/characters",
		{"name": char_name, "class": char_class}, token)

func save_character(token: String, character_id: int, pos: Vector2, hp: int) -> Dictionary:
	return await request(HTTPClient.METHOD_PATCH, "/api/characters/%d/save" % character_id,
		{"pos_x": pos.x, "pos_y": pos.y, "hp": hp}, token)
