extends Node2D
## World 2D top-down MVP: tanah/petak/pohon/kolam digambar prosedural,
## gerak WASD/panah atau ketuk-klik tujuan (mobile), kamera mengikuti pemain.
## Posisi dikirim ke server 10x/detik; server yang memvalidasi (anti-teleport).

const EntityScript := preload("res://scripts/entity.gd")
const EnemyScript := preload("res://scripts/enemy.gd")
const NpcScript := preload("res://scripts/npc.gd")
const Palette := preload("res://scripts/palette.gd")
const LanternScript := preload("res://scripts/lantern.gd")
const AmbientParticlesScript := preload("res://scripts/ambient_particles.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")

signal npc_clicked(npc_id: String)
signal target_changed(enemy_name: String)
const WORLD_SIZE := Vector2(1600, 1200)
const SPEED := 200.0 # di bawah batas server 230 px/detik
const TILE := 64
## Titik kunci lentera (D01-H18): empat sisi alun-alun, jalan
## barat/timur, gerbang hutan utara, jalan selatan, tepi kolam,
## hutan timur, mulut + dalam reruntuhan. Posisi tetap agar semua
## client melihat pencahayaan yang sama.
const LANTERN_POSITIONS: Array[Vector2] = [
	Vector2(704, 600), Vector2(896, 600), Vector2(800, 504), Vector2(800, 696),
	Vector2(240, 556), Vector2(1360, 556), Vector2(756, 200), Vector2(844, 1010),
	Vector2(428, 392), Vector2(1150, 150), Vector2(1052, 812), Vector2(1330, 960),
]

var net: Node
var self_entity: Node2D
var entities: Dictionary = {} # character_id -> entity
var enemies: Dictionary = {} # enemy_id -> enemy node
var npcs: Dictionary = {} # npc_id -> npc node
var target_enemy: Node2D
var auto_attack := false
var attack_range := 78.0
var _attack_timer := 0.0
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
	# Senja biru (D01-H18): CanvasModulate meredupkan kanvas dunia
	# saja (UI CanvasLayer tidak ikut) agar PointLight2D lentera
	# hangat terbaca melawan biru malam, sesuai arah palet.
	var dusk := CanvasModulate.new()
	dusk.color = Palette.NIGHT_SKY.lerp(Palette.MOON, 0.58)
	add_child(dusk)
	for i in LANTERN_POSITIONS.size():
		var lantern: Node2D = LanternScript.new()
		lantern.position = LANTERN_POSITIONS[i]
		# ritme kedip beda per lentera; 4 lentera alun-alun lebih redup
		# agar cahayanya yang tumpang tindih tidak membakar tengah plaza
		lantern.setup(float(i) * 1.618, 0.62 if i < 4 else 1.0)
		add_child(lantern)
	# Partikel ambient (D01-H19): debu emas + kunang-kunang,
	# murni visual client di atas kanvas dunia yang bersenja.
	var ambient: Node2D = AmbientParticlesScript.new()
	ambient.setup(WORLD_SIZE)
	add_child(ambient)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	add_child(camera)
	camera.make_current()

## Posisi pohon deterministik untuk minimap (D01-H13).
func tree_positions() -> Array[Vector2]:
	return _trees


func setup(p_net: Node, welcome: Dictionary) -> void:
	net = p_net
	_spawn(welcome.get("self", {}), true)
	for player in welcome.get("players", []):
		_spawn(player, false)
	for enemy in welcome.get("enemies", []):
		_spawn_enemy(enemy)
	for npc in welcome.get("npcs", []):
		_spawn_npc(npc)
	set_quest_marker(welcome.get("quest", {}))
	if net == null:
		return
	net.player_joined.connect(func(player: Dictionary) -> void: _spawn(player, false))
	net.player_left.connect(_on_player_left)
	net.player_moved.connect(_on_player_moved)
	net.correction.connect(_on_correction)
	net.enemies_state.connect(_on_enemies_state)
	net.enemy_spawned.connect(_spawn_enemy)
	net.enemy_died.connect(_on_enemy_died)
	net.combat.connect(_on_combat)
	net.player_hp.connect(_on_player_hp)
	net.player_died.connect(_on_player_died)
	net.quest_update.connect(set_quest_marker)

func _spawn_enemy(data: Dictionary) -> void:
	var id := str(data.get("id", ""))
	if id == "" or enemies.has(id):
		return
	var e: Node2D = EnemyScript.new()
	e.setup(data)
	add_child(e)
	enemies[id] = e

func _spawn_npc(data: Dictionary) -> void:
	var id := str(data.get("id", ""))
	if id == "" or npcs.has(id):
		return
	var n: Node2D = NpcScript.new()
	n.setup(data)
	add_child(n)
	npcs[id] = n

func set_quest_marker(quest: Dictionary) -> void:
	var marker := ""
	match str(quest.get("status", "")):
		"available", "ready":
			marker = "!"
		"active":
			marker = "?"
	for n in npcs.values():
		n.set_marker(marker)

func _on_enemies_state(list: Array) -> void:
	for data in list:
		var id := str(data.get("id", ""))
		if enemies.has(id):
			enemies[id].apply_state(data)
		else:
			_spawn_enemy(data)

func _on_enemy_died(data: Dictionary) -> void:
	var id := str(data.get("enemyId", ""))
	if enemies.has(id):
		_float_text(Vector2(float(data.get("x", 0)), float(data.get("y", 0)) - 30),
			"+%d XP  +%d gold" % [int(data.get("xp", 0)), int(data.get("gold", 0))],
			Color(1, 0.9, 0.4), 16)
		if target_enemy == enemies[id]:
			target_enemy = null
			auto_attack = false
			target_changed.emit("")
		enemies[id].queue_free()
		enemies.erase(id)

func _on_combat(data: Dictionary) -> void:
	var pos := Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	var dmg := int(data.get("damage", 0))
	var crit := bool(data.get("crit", false))
	if str(data.get("attacker", "")) == "player":
		var id := str(data.get("enemyId", ""))
		if enemies.has(id):
			enemies[id].on_hit(int(data.get("targetHp", 0)))
		if self_entity:
			self_entity.flash_attack()
		_float_text(pos + Vector2(0, -44), str(dmg) + ("!" if crit else ""),
			Color(1, 0.55, 0.2) if crit else Color.WHITE, 24 if crit else 18)
	else:
		var id := str(data.get("enemyId", ""))
		if enemies.has(id):
			enemies[id].on_attack()
		var cid := int(data.get("characterId", 0))
		if entities.has(cid):
			entities[cid].hp = int(data.get("targetHp", entities[cid].hp))
			entities[cid].queue_redraw()
		_float_text(pos + Vector2(0, -44), "-%d" % dmg, Color(1, 0.35, 0.3), 18)

func _on_player_hp(character_id: int, hp: int, max_hp: int, level: int) -> void:
	if entities.has(character_id):
		entities[character_id].hp = hp
		entities[character_id].max_hp = max_hp
		entities[character_id].level = level
		entities[character_id].queue_redraw()

func _on_player_died(data: Dictionary) -> void:
	var cid := int(data.get("characterId", 0))
	if entities.has(cid):
		entities[cid].position = Vector2(float(data.get("x", 800)), float(data.get("y", 600)))
		entities[cid].target_pos = entities[cid].position
	if self_entity and cid == self_entity.character_id:
		auto_attack = false
		target_enemy = null
		_tap_target = Vector2.INF

func _float_text(pos: Vector2, text: String, color: Color, size: int) -> void:
	var label := Label.new()
	label.text = text
	label.position = pos - Vector2(40, 10)
	label.custom_minimum_size.x = 80
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Angka damage = font judul pixel + outline navy agar terbaca di
	# atas rumput terang (label ini di luar root theme CanvasLayer).
	label.add_theme_font_override("font", UiThemeScript.title_font(700))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Palette.NAVY_LINE)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.z_index = 50
	add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 46.0, 0.9)
	tween.tween_property(label, "modulate:a", 0.0, 0.9).set_delay(0.25)
	tween.chain().tween_callback(label.queue_free)

func attack_pressed() -> void:
	# Tombol serang / hotkey: serang target, atau musuh terdekat dalam 260px.
	if target_enemy == null or not is_instance_valid(target_enemy):
		target_enemy = _nearest_enemy(300.0)
		if target_enemy:
			_select(target_enemy)
	if target_enemy:
		auto_attack = true
		_attack_timer = 0.0

func _nearest_enemy(max_dist: float) -> Node2D:
	if self_entity == null:
		return null
	var best: Node2D = null
	var bd := max_dist
	for e in enemies.values():
		var d: float = self_entity.position.distance_to(e.position)
		if d < bd:
			bd = d
			best = e
	return best

func _select(e: Node2D) -> void:
	if target_enemy and is_instance_valid(target_enemy):
		target_enemy.selected = false
		target_enemy.queue_redraw()
	target_enemy = e
	if e:
		e.selected = true
		e.queue_redraw()
		target_changed.emit(e.enemy_name)
	else:
		target_changed.emit("")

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
	var clicked := Vector2.INF
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked = get_global_mouse_position()
	elif event is InputEventScreenTouch and event.pressed:
		clicked = get_canvas_transform().affine_inverse() * event.position
	elif event is InputEventKey and event.pressed and not event.echo \
			and (event.keycode == KEY_SPACE or event.keycode == KEY_F):
		attack_pressed()
		return
	if clicked == Vector2.INF:
		return
	# klik NPC -> dialog; klik musuh -> target + auto-attack; selain itu gerak
	for n in npcs.values():
		if clicked.distance_to(n.position) < 42.0:
			npc_clicked.emit(n.npc_id)
			return
	var best: Node2D = null
	var bd := 46.0
	for e in enemies.values():
		var d: float = clicked.distance_to(e.position)
		if d < bd:
			bd = d
			best = e
	if best:
		_select(best)
		auto_attack = true
		_attack_timer = 0.0
	else:
		auto_attack = false
		_tap_target = clicked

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
	if auto_attack and target_enemy and is_instance_valid(target_enemy) and input_dir == Vector2.ZERO:
		# kejar target sampai dalam jangkauan, lalu serang berkala
		# (server tetap memvalidasi range + cooldown).
		var to_enemy: Vector2 = target_enemy.position - self_entity.position
		if to_enemy.length() > attack_range * 0.8:
			var step := to_enemy.normalized()
			self_entity.position += step * SPEED * delta
			self_entity.dir = _dir_name(step)
			moving = true
		else:
			self_entity.dir = _dir_name(to_enemy)
			_attack_timer -= delta
			if _attack_timer <= 0.0:
				_attack_timer = 0.45
				if net:
					net.send_attack(target_enemy.enemy_id)
	elif input_dir != Vector2.ZERO:
		auto_attack = false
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
	# zona hutan (utara) & reruntuhan (tenggara): tanah lebih gelap + label
	draw_rect(Rect2(0, 0, WORLD_SIZE.x, 430), Color(0.05, 0.16, 0.08, 0.35))
	draw_rect(Rect2(1020, 780, 580, 420), Color(0.32, 0.3, 0.28, 0.4))
	for i in 7: # puing reruntuhan deterministik
		var rx := 1080.0 + float((i * 173) % 440)
		var ry := 840.0 + float((i * 131) % 300)
		draw_rect(Rect2(rx, ry, 34, 22), Color(0.45, 0.44, 0.42))
		draw_rect(Rect2(rx, ry, 34, 6), Color(0.58, 0.57, 0.54))
	var font := UiThemeScript.title_font(600) # label zona = font judul pixel
	draw_string(font, Vector2(120, 70), "HUTAN DESA", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1, 1, 1, 0.35))
	draw_string(font, Vector2(1170, 830), "RERUNTUHAN", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1, 1, 1, 0.4))
	draw_string(font, Vector2(716, 520), "DESA", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, 0.35))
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
