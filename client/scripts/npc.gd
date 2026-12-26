extends Node2D
## NPC desa (Tetua Wirya), digambar prosedural. Tanda ! / ? di atas kepala
## mengikuti status quest: ! = ada quest/lapor, ? = quest berjalan.
const UiThemeScript := preload("res://scripts/ui_theme.gd")

var npc_id := ""
var npc_name := ""
var marker := "!" # "!" | "?" | ""
var _phase := 0.0

func setup(data: Dictionary) -> void:
	npc_id = str(data.get("id", ""))
	npc_name = str(data.get("name", "NPC"))
	position = Vector2(float(data.get("x", 0)), float(data.get("y", 0)))
	queue_redraw()

func set_marker(m: String) -> void:
	if marker != m:
		marker = m
		queue_redraw()

func _process(delta: float) -> void:
	_phase += delta * 3.0
	if marker != "":
		queue_redraw()

func _draw() -> void:
	# bayangan + jubah cokelat tua + tongkat
	draw_ellipse(Vector2(0, 16), Vector2(16, 6), Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, 15.0, Color(0.42, 0.3, 0.18))
	draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 32, Color(0.28, 0.19, 0.1), 2.0)
	draw_line(Vector2(-11, 6), Vector2(11, 6), Color(0.85, 0.65, 0.1), 3.0)
	draw_line(Vector2(16, -22), Vector2(18, 16), Color(0.35, 0.24, 0.14), 3.5)
	draw_circle(Vector2(16, -24), 4.0, Color(0.85, 0.65, 0.1))
	# kepala + rambut/jenggot putih tetua
	draw_circle(Vector2(0, -16), 9.0, Color(0.9, 0.72, 0.56))
	draw_arc(Vector2(0, -18), 9.0, PI, TAU, 16, Color(0.92, 0.92, 0.9), 5.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-6, -11), Vector2(6, -11), Vector2(0, 2)]), Color(0.92, 0.92, 0.9))
	var font := UiThemeScript.body_bold_font()
	var label := npc_name
	var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	draw_string(font, Vector2(-text_size.x / 2.0 + 1, -33), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.7))
	draw_string(font, Vector2(-text_size.x / 2.0, -34), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.92, 0.6))
	if marker != "":
		var bounce := sin(_phase) * 3.0
		var col := Color(1, 0.85, 0.2) if marker == "!" else Color(0.75, 0.8, 0.85)
		draw_circle(Vector2(0, -52 + bounce), 11.0, Color(0, 0, 0, 0.45))
		var marker_font := UiThemeScript.title_font(700)
		var ms := marker_font.get_string_size(marker, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
		draw_string(marker_font, Vector2(-ms.x / 2.0, -45 + bounce), marker,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)

func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y))
	draw_colored_polygon(points, color)
