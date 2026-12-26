extends Node2D
## Satu karakter di world (diri sendiri atau pemain lain), digambar prosedural.
## Warna per kelas; nama + bar HP di atas kepala. Pemain lain diinterpolasi
## menuju posisi terakhir dari server agar geraknya halus.
const UiThemeScript := preload("res://scripts/ui_theme.gd")

const CLASS_COLORS := {
	"pendekar": Color(0.78, 0.25, 0.2),
	"dukun": Color(0.45, 0.3, 0.75),
	"pemburu": Color(0.2, 0.55, 0.3),
}

var character_id := 0
var char_name := ""
var char_class := "pendekar"
var level := 1
var hp := 100
var max_hp := 100
var is_self := false
var dir := "down"
var target_pos := Vector2.ZERO
var _walk_phase := 0.0
var _attack_flash := 0.0

func flash_attack() -> void:
	_attack_flash = 1.0
	queue_redraw()

func setup(data: Dictionary, self_entity: bool) -> void:
	character_id = int(data.get("characterId", data.get("id", 0)))
	char_name = str(data.get("name", "?"))
	char_class = str(data.get("class", "pendekar"))
	level = int(data.get("level", 1))
	hp = int(data.get("hp", 100))
	max_hp = int(data.get("max_hp", 100))
	is_self = self_entity
	position = Vector2(float(data.get("x", data.get("pos_x", 800))), float(data.get("y", data.get("pos_y", 600))))
	target_pos = position
	dir = str(data.get("dir", "down"))
	queue_redraw()

func set_target(pos: Vector2, new_dir: String) -> void:
	target_pos = pos
	dir = new_dir

func _process(delta: float) -> void:
	if _attack_flash > 0.0:
		_attack_flash = maxf(0.0, _attack_flash - delta * 4.0)
		queue_redraw()
	if not is_self and position.distance_to(target_pos) > 1.0:
		position = position.lerp(target_pos, clampf(delta * 10.0, 0.0, 1.0))
		_walk_phase += delta * 10.0
		queue_redraw()

func tick_walk(delta: float, moving: bool) -> void:
	if moving:
		_walk_phase += delta * 10.0
		queue_redraw()

func _draw() -> void:
	var color: Color = CLASS_COLORS.get(char_class, Color.GRAY)
	var bob := sin(_walk_phase) * 2.0
	# bayangan
	draw_ellipse(Vector2(0, 16), Vector2(16, 6), Color(0, 0, 0, 0.3))
	# badan (jubah) + ikat pinggang emas
	draw_circle(Vector2(0, bob), 15.0, color)
	draw_arc(Vector2(0, bob), 15.0, 0.0, TAU, 32, color.darkened(0.35), 2.0)
	draw_line(Vector2(-11, 6 + bob), Vector2(11, 6 + bob), Color(0.85, 0.65, 0.1), 3.0)
	# kepala + ikat kepala
	draw_circle(Vector2(0, -16 + bob), 9.0, Color(0.93, 0.76, 0.6))
	draw_arc(Vector2(0, -18 + bob), 9.0, PI, TAU, 16, color.darkened(0.2), 5.0)
	# ayunan senjata saat menyerang (busur putih searah hadap)
	if _attack_flash > 0.0:
		var swing := (1.0 - _attack_flash) * PI * 0.9
		draw_arc(Vector2(0, bob), 26.0, -swing - 0.4, -swing + 0.5, 16,
			Color(1, 1, 1, _attack_flash * 0.9), 4.0)
	# penunjuk arah hadap
	var facing := Vector2.DOWN
	match dir:
		"up": facing = Vector2.UP
		"left": facing = Vector2.LEFT
		"right": facing = Vector2.RIGHT
	draw_circle(facing * 13.0 + Vector2(0, bob), 3.5, Color(1, 1, 1, 0.9))
	if is_self:
		draw_arc(Vector2(0, 14), 18.0, 0.0, TAU, 32, Color(1, 0.85, 0.2, 0.8), 2.0)
	# nama + level
	var font := UiThemeScript.body_bold_font()
	var label := "%s  Lv.%d" % [char_name, level]
	var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	draw_string(font, Vector2(-text_size.x / 2.0 + 1, -33), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.7))
	draw_string(font, Vector2(-text_size.x / 2.0, -34), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	# bar HP
	var ratio := clampf(float(hp) / float(maxi(max_hp, 1)), 0.0, 1.0)
	draw_rect(Rect2(-18, -30, 36, 5), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(-17, -29, 34.0 * ratio, 3), Color(0.35, 0.85, 0.4))

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y))
	draw_colored_polygon(points, color)
