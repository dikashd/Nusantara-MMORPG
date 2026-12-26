extends PanelContainer
## Minimap berbingkai navy-emas (D01-H13): peta seluruh dunia 1600x1200
## (geometri zona/kolam/jalan/alun-alun mencerminkan world.gd _draw),
## penanda diri (belah ketupat emas berdenyut + arah hadap), pemain lain
## (lingkaran biru), musuh (titik merah, target berlingkar emas), NPC
## (belah ketupat emas + tanda !/? quest), kotak area pandang kamera,
## kompas utara, nama zona posisi pemain, dan legenda bentuk+warna.
## Redraw dibatasi ~12x/detik (posisi entitas berubah terus; panel kecil).

const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")

const WORLD_SIZE := Vector2(1600, 1200) # = world.gd WORLD_SIZE
const MAP_SIZE := Vector2(188, 141) # rasio 4:3 sama dengan dunia
const FOREST_H := 430.0
const RUINS_RECT := Rect2(1020, 780, 580, 420)
const POND_POS := Vector2(300, 300)
const POND_R := 110.0
const PLAZA_POS := Vector2(800, 600)
const PLAZA_R := 70.0
const VIEW_SIZE := Vector2(1152, 648) # viewport referensi project.godot

var _world: Node2D
var _canvas: Control
var _zone_label: Label
var _phase := 0.0
var _redraw_timer := 0.0


class LegendMark:
	extends Control
	var kind := "self" # self | player | enemy | npc

	func _init(p_kind: String) -> void:
		kind = p_kind
		custom_minimum_size = Vector2(12, 12)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		match kind:
			"self", "npc":
				var r := 5.0 if kind == "self" else 4.0
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -r), c + Vector2(r, 0),
					c + Vector2(0, r), c + Vector2(-r, 0)]), Palette.GOLD_BRIGHT)
			"player":
				draw_circle(c, 4.0, Palette.MP)
				draw_arc(c, 4.0, 0.0, TAU, 16, Palette.MOON, 1.0)
			"enemy":
				draw_circle(c, 3.5, Palette.DANGER)
				draw_arc(c, 3.5, 0.0, TAU, 16, Palette.NAVY_LINE, 1.0)


func _init() -> void:
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)
	# header: judul pixel + nama zona posisi pemain
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)
	var title := Label.new()
	title.text = "PETA"
	title.add_theme_font_override("font", UiThemeScript.title_font(700))
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	header.add_child(title)
	_zone_label = Label.new()
	_zone_label.text = "Desa"
	_zone_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_zone_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_zone_label.add_theme_font_size_override("font_size", 13)
	_zone_label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	header.add_child(_zone_label)
	_canvas = Control.new()
	_canvas.custom_minimum_size = MAP_SIZE
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_map)
	vbox.add_child(_canvas)
	# legenda bentuk+warna (warna saja tidak cukup sebagai sinyal)
	var legend := HBoxContainer.new()
	legend.add_theme_constant_override("separation", 4)
	legend.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(legend)
	for entry in [["self", "Kamu"], ["player", "Pemain"], ["enemy", "Musuh"], ["npc", "NPC"]]:
		legend.add_child(LegendMark.new(entry[0]))
		var label := Label.new()
		label.text = entry[1]
		label.add_theme_font_size_override("font_size", 11)
		label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
		legend.add_child(label)


func set_world(world: Node2D) -> void:
	_world = world
	_canvas.queue_redraw()


func _process(delta: float) -> void:
	_phase += delta
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 0.08
		_canvas.queue_redraw()


func _to_map(pos: Vector2) -> Vector2:
	return Vector2(pos.x / WORLD_SIZE.x, pos.y / WORLD_SIZE.y) * MAP_SIZE


func _zone_name(pos: Vector2) -> String:
	if RUINS_RECT.has_point(pos):
		return "Reruntuhan"
	if pos.y < FOREST_H:
		return "Hutan Desa"
	return "Desa"


func _draw_map() -> void:
	var s := MAP_SIZE
	# medan: dasar hutan gelap, zona hutan utara, reruntuhan tenggara
	_canvas.draw_rect(Rect2(Vector2.ZERO, s), Color(Palette.MOSS, 0.85))
	_canvas.draw_rect(Rect2(0, 0, s.x, FOREST_H / WORLD_SIZE.y * s.y),
		Color(Palette.FOREST_DEEP, 0.55))
	var ruins := Rect2(_to_map(RUINS_RECT.position), _to_map(RUINS_RECT.size))
	_canvas.draw_rect(ruins, Color(Palette.STONE_SHADOW, 0.85))
	# jalan tanah menyilang + kolam + alun-alun (cermin world.gd)
	var road_w := 64.0 / WORLD_SIZE.x * s.x
	_canvas.draw_rect(Rect2(0, _to_map(Vector2(0, 568)).y, s.x, road_w),
		Color(Palette.STONE_LIGHT, 0.5))
	_canvas.draw_rect(Rect2(_to_map(Vector2(768, 0)).x, 0, road_w, s.y),
		Color(Palette.STONE_LIGHT, 0.5))
	_canvas.draw_circle(_to_map(POND_POS), POND_R / WORLD_SIZE.x * s.x, Palette.MP_DARK)
	_canvas.draw_circle(_to_map(POND_POS), POND_R * 0.8 / WORLD_SIZE.x * s.x, Palette.MP)
	_canvas.draw_circle(_to_map(PLAZA_POS), PLAZA_R / WORLD_SIZE.x * s.x,
		Color(Palette.STONE_LIGHT, 0.75))
	_canvas.draw_arc(_to_map(PLAZA_POS), PLAZA_R / WORLD_SIZE.x * s.x,
		0.0, TAU, 24, Palette.GOLD, 1.0)
	if _world and is_instance_valid(_world):
		for p in _world.tree_positions():
			_canvas.draw_circle(_to_map(p), 1.6, Color(Palette.LEAF_HIGHLIGHT, 0.75))
		_draw_entities()
	# bingkai dalam + kompas utara di pojok kanan atas peta
	_canvas.draw_rect(Rect2(Vector2.ZERO, s), Palette.GOLD_BRONZE, false, 1.0)
	var compass := Vector2(s.x - 11, 13)
	_canvas.draw_colored_polygon(PackedVector2Array([
		compass + Vector2(0, -7), compass + Vector2(3.5, 2), compass + Vector2(-3.5, 2)]),
		Palette.GOLD_BRIGHT)
	_canvas.draw_string(UiThemeScript.body_bold_font(), compass + Vector2(-3.5, 12),
		"U", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Palette.GOLD_BRIGHT)


func _draw_entities() -> void:
	var self_entity: Node2D = _world.self_entity
	# kotak area pandang kamera (kamera mengikuti pemain)
	if self_entity:
		var view := Rect2(_to_map(self_entity.position - VIEW_SIZE * 0.5),
			_to_map(VIEW_SIZE))
		view = view.intersection(Rect2(Vector2.ZERO, MAP_SIZE))
		_canvas.draw_rect(view, Color(Palette.MIST, 0.45), false, 1.0)
		_zone_label.text = _zone_name(self_entity.position)
	# musuh: titik merah; yang ditarget berlingkar emas
	for e in _world.enemies.values():
		var p := _to_map(e.position)
		_canvas.draw_circle(p, 3.0, Palette.DANGER)
		_canvas.draw_arc(p, 3.0, 0.0, TAU, 12, Palette.NAVY_LINE, 1.0)
		if e.selected:
			_canvas.draw_arc(p, 5.5, 0.0, TAU, 16, Palette.GOLD_BRIGHT, 1.5)
	# pemain lain: lingkaran biru bertepi terang
	for entity in _world.entities.values():
		if entity.is_self:
			continue
		var p := _to_map(entity.position)
		_canvas.draw_circle(p, 3.5, Palette.MP)
		_canvas.draw_arc(p, 3.5, 0.0, TAU, 12, Palette.MOON, 1.0)
	# NPC: belah ketupat emas + tanda quest di atasnya
	for n in _world.npcs.values():
		var p := _to_map(n.position)
		_canvas.draw_colored_polygon(PackedVector2Array([
			p + Vector2(0, -4.5), p + Vector2(4.5, 0),
			p + Vector2(0, 4.5), p + Vector2(-4.5, 0)]), Palette.GOLD)
		if n.marker != "":
			_canvas.draw_string(UiThemeScript.body_bold_font(), p + Vector2(-2.5, -6),
				n.marker, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Palette.GOLD_BRIGHT)
	# diri sendiri terakhir (paling atas): cincin berdenyut + panah arah hadap
	if self_entity:
		var p := _to_map(self_entity.position)
		var pulse := 6.0 + sin(_phase * 4.0) * 1.5
		_canvas.draw_arc(p, pulse, 0.0, TAU, 20, Color(Palette.GOLD_BRIGHT, 0.75), 1.5)
		var dir_vec := Vector2.DOWN
		match self_entity.dir:
			"up":
				dir_vec = Vector2.UP
			"left":
				dir_vec = Vector2.LEFT
			"right":
				dir_vec = Vector2.RIGHT
		var side := dir_vec.orthogonal()
		_canvas.draw_colored_polygon(PackedVector2Array([
			p + dir_vec * 6.0, p + side * 4.0 - dir_vec * 3.0,
			p - side * 4.0 - dir_vec * 3.0]), Palette.GOLD_BRIGHT)
		_canvas.draw_circle(p, 1.8, Palette.NAVY_LINE)
