extends Node2D
## World 2D top-down MVP: tanah/petak/pohon/kolam digambar prosedural,
## gerak WASD/panah atau ketuk-klik tujuan (mobile), kamera mengikuti pemain.
## Posisi dikirim ke server 10x/detik; server yang memvalidasi (anti-teleport).

const EntityScript := preload("res://scripts/entity.gd")
const WORLD_SIZE := Vector2(1600, 1200)
const SPEED := 200.0 # di bawah batas server 230 px/detik
const TILE := 64

var net: Node
var self_entity: Node2D
var entities: Dictionary = {} # character_id -> entity
var camera: Camera2D
var _tap_target := Vector2.INF
var _send_timer := 0.0
var _last_sent := Vector2.INF
var _trees: Array[Vector2] = []

func _ready() -> void:
	# pohon deterministik (seed tetap) supaya semua client melihat peta sama
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261225
	for i in 90:
		var p := Vector2(rng.randf_range(60, WORLD_SIZE.x - 60), rng.randf_range(60, WORLD_SIZE.y - 60))
		if p.distance_to(Vector2(800, 600)) > 140.0:
			_trees.append(p)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	add_child(camera)
	camera.make_current()

func setup(p_net: Node, welcome: Dictionary) -> void:
	net = p_net
	_spawn(welcome.get("self", {}), true)
	for player in welcome.get("players", []):
		_spawn(player, false)
	net.player_joined.connect(func(player: Dictionary) -> void: _spawn(player, false))
	net.player_left.connect(_on_player_left)
	net.player_moved.connect(_on_player_moved)
	net.correction.connect(_on_correction)

func _spawn(data: Dictionary, is_self: bool) -> void:
	var id := int(data.get("characterId", 0))
	if entities.has(id):
		return
	var e: Node2D = EntityScript.new()
	e.setup(data, is_self)
	add_child(e)
	entities[id] = e
	if is_self:
		self_entity = e
		camera.position = e.position

func _on_player_left(character_id: int) -> void:
	if entities.has(character_id):
		entities[character_id].queue_free()
		entities.erase(character_id)

func _on_player_moved(character_id: int, pos: Vector2, dir: String) -> void:
	if entities.has(character_id):
		entities[character_id].set_target(pos, dir)

func _on_correction(pos: Vector2) -> void:
	if self_entity:
		self_entity.position = pos
		_tap_target = Vector2.INF

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tap_target = get_global_mouse_position()
	if event is InputEventScreenTouch and event.pressed:
		_tap_target = get_canvas_transform().affine_inverse() * event.position

func _process(delta: float) -> void:
	if self_entity == null:
		return
	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_dir.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_dir.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_dir.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_dir.y += 1
	var moving := false
	if input_dir != Vector2.ZERO:
		_tap_target = Vector2.INF
		input_dir = input_dir.normalized()
		self_entity.position += input_dir * SPEED * delta
		self_entity.dir = _dir_name(input_dir)
		moving = true
	elif _tap_target != Vector2.INF:
		var to_target: Vector2 = _tap_target - self_entity.position
		if to_target.length() > 6.0:
			var step := to_target.normalized()
			self_entity.position += step * SPEED * delta
			self_entity.dir = _dir_name(step)
			moving = true
		else:
			_tap_target = Vector2.INF
	self_entity.position = self_entity.position.clamp(Vector2(24, 24), WORLD_SIZE - Vector2(24, 24))
	self_entity.tick_walk(delta, moving)
	camera.position = self_entity.position
	# kirim posisi 10x/detik bila berubah
	_send_timer -= delta
	if net and _send_timer <= 0.0 and self_entity.position.distance_to(_last_sent) > 1.0:
		_send_timer = 0.1
		_last_sent = self_entity.position
		net.send_move(self_entity.position, self_entity.dir)

func _dir_name(v: Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "right" if v.x > 0 else "left"
	return "down" if v.y > 0 else "up"

func _draw() -> void:
	# petak rumput dua nada
	for ty in int(WORLD_SIZE.y / TILE):
		for tx in int(WORLD_SIZE.x / TILE):
			var c := Color(0.16, 0.32, 0.18) if (tx + ty) % 2 == 0 else Color(0.14, 0.29, 0.16)
			draw_rect(Rect2(tx * TILE, ty * TILE, TILE, TILE), c)
	# jalan tanah menyilang lewat tengah desa
	draw_rect(Rect2(0, 568, WORLD_SIZE.x, 64), Color(0.45, 0.36, 0.24))
	draw_rect(Rect2(768, 0, 64, WORLD_SIZE.y), Color(0.45, 0.36, 0.24))
	# kolam
	draw_circle(Vector2(300, 300), 110.0, Color(0.15, 0.35, 0.55))
	draw_circle(Vector2(300, 300), 96.0, Color(0.2, 0.45, 0.68))
	# alun-alun tengah (titik spawn)
	draw_circle(Vector2(800, 600), 70.0, Color(0.55, 0.47, 0.33))
	draw_arc(Vector2(800, 600), 70.0, 0.0, TAU, 48, Color(0.85, 0.65, 0.1), 3.0)
	# pohon
	for p in _trees:
		draw_circle(p + Vector2(4, 6), 20.0, Color(0, 0, 0, 0.25))
		draw_rect(Rect2(p.x - 3, p.y, 6, 14), Color(0.35, 0.24, 0.14))
		draw_circle(p, 20.0, Color(0.1, 0.4, 0.16))
		draw_circle(p + Vector2(-6, -6), 13.0, Color(0.16, 0.52, 0.2))
	# batas dunia
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color(0.85, 0.65, 0.1, 0.6), false, 4.0)
