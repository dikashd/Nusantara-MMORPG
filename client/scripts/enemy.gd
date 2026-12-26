extends Node2D
## Musuh di world (Tuyul/Hantu/Macan), digambar prosedural per jenis.
## Posisi & HP dari server (interpolasi); flash putih + lunge saat kena/nyerang.
const UiThemeScript := preload("res://scripts/ui_theme.gd")

var enemy_id := ""
var kind := "tuyul"
var enemy_name := "Tuyul"
var hp := 10
var max_hp := 10
var state := "idle"
var target_pos := Vector2.ZERO
var selected := false
var _flash := 0.0
var _lunge := 0.0
var _phase := 0.0

func setup(data: Dictionary) -> void:
	enemy_id = str(data.get("id", ""))
	kind = str(data.get("kind", "tuyul"))
	enemy_name = str(data.get("name", kind.capitalize()))
	hp = int(data.get("hp", 10))
	max_hp = int(data.get("max_hp", 10))
	state = str(data.get("state", "idle"))
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	target_pos = position
	_phase = randf() * TAU
	queue_redraw()

func apply_state(data: Dictionary) -> void:
	target_pos = Vector2(float(data.get("x", target_pos.x)), float(data.get("y", target_pos.y)))
	hp = int(data.get("hp", hp))
	max_hp = int(data.get("max_hp", max_hp))
	state = str(data.get("state", state))
	queue_redraw()

func on_hit(new_hp: int) -> void:
	hp = new_hp
	_flash = 1.0
	queue_redraw()

func on_attack() -> void:
	_lunge = 1.0

func _process(delta: float) -> void:
	_phase += delta * 6.0
	if position.distance_to(target_pos) > 1.0:
		position = position.lerp(target_pos, clampf(delta * 8.0, 0.0, 1.0))
		queue_redraw()
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 5.0)
		queue_redraw()
	if _lunge > 0.0:
		_lunge = maxf(0.0, _lunge - delta * 4.0)
		queue_redraw()
	if kind == "hantu":
		queue_redraw() # melayang naik-turun

func _tint(c: Color) -> Color:
	return c.lerp(Color.WHITE, _flash * 0.8)

func _draw() -> void:
	var bob := sin(_phase) * 2.0
	var lunge := sin(_lunge * PI) * 8.0
	if selected:
		draw_arc(Vector2(0, 14), 24.0, 0.0, TAU, 40, Color(1, 0.3, 0.25, 0.9), 2.5)
	draw_ellipse(Vector2(0, 16), Vector2(16, 6), Color(0, 0, 0, 0.3))
	match kind:
		"tuyul":
			# anak kecil pucat botak, mata besar, kain cokelat
			draw_circle(Vector2(lunge, 4 + bob * 0.5), 11.0, _tint(Color(0.55, 0.42, 0.28)))
			draw_circle(Vector2(lunge, -10 + bob * 0.5), 11.0, _tint(Color(0.92, 0.85, 0.72)))
			draw_circle(Vector2(lunge - 4, -11 + bob * 0.5), 2.4, Color(0.1, 0.08, 0.08))
			draw_circle(Vector2(lunge + 4, -11 + bob * 0.5), 2.4, Color(0.1, 0.08, 0.08))
			draw_arc(Vector2(lunge, -5 + bob * 0.5), 4.0, 0.15 * PI, 0.85 * PI, 12, Color(0.4, 0.25, 0.2), 1.8)
		"hantu":
			# sosok putih tembus pandang melayang, tepi bawah bergelombang
			var hover := -8.0 + sin(_phase * 0.7) * 4.0
			var body := PackedVector2Array()
			for i in 17:
				var a := PI + PI * float(i) / 16.0
				body.append(Vector2(lunge + cos(a) * 15.0, hover + sin(a) * 16.0))
			for i in 7:
				var x := 15.0 - float(i) * 5.0
				body.append(Vector2(lunge + x, hover + 16.0 + (4.0 if i % 2 == 0 else -2.0)))
			draw_colored_polygon(body, _tint(Color(0.92, 0.95, 1.0, 0.78)))
			draw_circle(Vector2(lunge - 5, hover - 4), 2.6, Color(0.08, 0.1, 0.2))
			draw_circle(Vector2(lunge + 5, hover - 4), 2.6, Color(0.08, 0.1, 0.2))
			draw_ellipse(Vector2(lunge, hover + 5), Vector2(3.5, 5.0), Color(0.08, 0.1, 0.2, 0.85))
		"macan":
			# macan kumbang: badan oranye loreng hitam, kepala + telinga, ekor
			var body_c := _tint(Color(0.88, 0.52, 0.16))
			draw_line(Vector2(-18 + lunge, 2), Vector2(-28 + lunge, -8 + bob), body_c, 5.0)
			draw_ellipse(Vector2(lunge, 4), Vector2(21, 12), body_c)
			for sx in [-12.0, -4.0, 4.0]:
				draw_line(Vector2(lunge + sx, -6), Vector2(lunge + sx + 3, 12), Color(0.12, 0.1, 0.1), 3.0)
			for lx in [-13.0, 11.0]:
				draw_line(Vector2(lunge + lx, 12), Vector2(lunge + lx, 19), body_c.darkened(0.15), 5.0)
			draw_circle(Vector2(19 + lunge, -4 + bob * 0.5), 10.0, body_c)
			draw_circle(Vector2(13 + lunge, -13 + bob * 0.5), 4.0, body_c)
			draw_circle(Vector2(24 + lunge, -13 + bob * 0.5), 4.0, body_c)
			draw_circle(Vector2(22 + lunge, -5 + bob * 0.5), 1.8, Color(0.1, 0.08, 0.08))
			draw_line(Vector2(26 + lunge, 1 + bob * 0.5), Vector2(30 + lunge, 3 + bob * 0.5), Color(0.5, 0.15, 0.15), 2.0)
	# nama + bar HP
	var font := UiThemeScript.body_bold_font()
	var text_size := font.get_string_size(enemy_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	var top := -38.0 if kind != "hantu" else -46.0
	draw_string(font, Vector2(-text_size.x / 2.0 + 1, top + 1), enemy_name,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.7))
	draw_string(font, Vector2(-text_size.x / 2.0, top), enemy_name,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.75, 0.7))
	var ratio := clampf(float(hp) / float(maxi(max_hp, 1)), 0.0, 1.0)
	draw_rect(Rect2(-19, top + 4, 38, 6), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(-18, top + 5, 36.0 * ratio, 4), Color(0.9, 0.3, 0.25))

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 28:
		var a := TAU * float(i) / 28.0
		points.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y))
	draw_colored_polygon(points, color)
