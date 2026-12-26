extends Control
## Layar loading (D01-H16): art candi malam (login_background.gd —
## candi bentar, menara berundak, lentera, kabut) + panel navy-emas di
## bawah berisi status nyata (menghubungi server / memeriksa akun /
## menyiapkan dunia), bar progres emas, dan tips bermain yang berganti
## tiap TIP_SECONDS detik dengan fade. Menggantikan keadaan lama:
## masuk dunia menampilkan HUD melayang di layar kosong gelap selama
## menunggu welcome server.
## Bar jujur: tanpa persen karangan — mode tak tentu (segmen emas
## berjalan) selama menunggu server; set_progress(0..1) hanya bila
## tahapnya benar-benar terukur. Overlay menelan klik (STOP) agar
## tombol di belakangnya tidak tertekan selama memuat.

const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")
const LoginBackgroundScript := preload("res://scripts/login_background.gd")

const TIP_SECONDS := 4.5
const TIPS := [
	"Klik Tetua Wirya bertanda (!) di alun-alun untuk mengambil quest pertamamu.",
	"Klik musuh untuk memilih target — serangan berlanjut otomatis selama target dalam jangkauan.",
	"Potion memulihkan 40% HP maksimum. Simpan untuk saat HP di bawah separuh.",
	"Macan Kumbang di hutan timur jauh lebih kuat dari Tuyul. Naikkan level dulu sebelum memburunya.",
	"Arahkan kursor ke tombol Serang, Skill, atau Potion untuk melihat tooltip statnya.",
	"Tekan Enter untuk membuka chat dan menyapa pemain lain di desa.",
	"Pendekar menyerang dari dekat dan cepat; Dukun dan Pemburu menjaga jarak dengan serangan jauh.",
	"Kalau tumbang, kamu bangun di alun-alun dan kehilangan sebagian gold. Mundur juga strategi.",
]

var tip_index := 0
var status_text := ""

var _status_label: Label
var _tip_label: Label
var _tip_dots: Control
var _bar_track: Panel
var _segments: Array = []
var _fill: ColorRect
var _progress := -1.0 # -1 = tak tentu (menunggu server)
var _phase := 0.0
var _tip_elapsed := 0.0
var _fade: Tween


## Indikator titik tips: belah ketupat kecil, yang aktif emas terang.
class TipDots:
	extends Control
	const Pal := preload("res://scripts/palette.gd")
	var count := 0
	var active := 0

	func _init(n: int) -> void:
		count = n
		custom_minimum_size = Vector2(n * 16 - 6, 10)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in count:
			var c := Vector2(5.0 + float(i) * 16.0, 5.0)
			var r := 5.0 if i == active else 3.5
			var col: Color = Pal.GOLD_BRIGHT if i == active else Pal.GOLD_BRONZE
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -r), c + Vector2(r, 0),
				c + Vector2(0, r), c + Vector2(-r, 0)]), col)


func _init() -> void:
	visible = false
	mouse_filter = MOUSE_FILTER_STOP
	theme = UiThemeScript.build()
	# Art candi yang sama dengan layar login (konsisten, bukan gambar baru).
	var art: Control = LoginBackgroundScript.new()
	art.set_anchors_preset(PRESET_FULL_RECT)
	add_child(art)
	# Redup tipis agar panel + judul terbaca di atas art.
	var dim := ColorRect.new()
	dim.color = Color(Palette.NAVY_ABYSS, 0.22)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(dim)
	_build_title()
	_build_panel()
	set_process(false)


func _build_title() -> void:
	var title := Label.new()
	title.text = "MYSTIC NUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.offset_left = -400
	title.offset_right = 400
	title.offset_top = 44
	title.offset_bottom = 112
	title.add_theme_font_override("font", UiThemeScript.title_font(700))
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	title.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	title.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(title)
	var sub := Label.new()
	sub.text = "N U S A N T A R A   M M O R P G"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.anchor_left = 0.5
	sub.anchor_right = 0.5
	sub.offset_left = -400
	sub.offset_right = 400
	sub.offset_top = 112
	sub.offset_bottom = 140
	sub.add_theme_font_override("font", UiThemeScript.body_bold_font())
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Palette.GOLD_PALE)
	sub.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	sub.add_theme_constant_override("shadow_offset_x", 2)
	sub.add_theme_constant_override("shadow_offset_y", 2)
	sub.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(sub)


func _build_panel() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -380
	panel.offset_right = 380
	panel.offset_top = -184
	panel.offset_bottom = -34
	add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)
	_status_label = Label.new()
	_status_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_status_label.add_theme_font_size_override("font_size", 19)
	_status_label.add_theme_color_override("font_color", Palette.GOLD_PALE)
	_status_label.mouse_filter = MOUSE_FILTER_IGNORE
	vbox.add_child(_status_label)
	# Bar progres: cekungan navy berbingkai perunggu; segmen emas berjalan
	# (tak tentu) atau isian penuh sebanding progres terukur.
	_bar_track = Panel.new()
	_bar_track.custom_minimum_size.y = 18
	_bar_track.mouse_filter = MOUSE_FILTER_IGNORE
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Palette.NAVY_ABYSS
	track_style.border_color = Palette.GOLD_BRONZE
	track_style.set_border_width_all(2)
	track_style.set_corner_radius_all(0)
	_bar_track.add_theme_stylebox_override("panel", track_style)
	vbox.add_child(_bar_track)
	_fill = ColorRect.new()
	_fill.color = Palette.GOLD
	_fill.mouse_filter = MOUSE_FILTER_IGNORE
	_fill.visible = false
	_bar_track.add_child(_fill)
	var seg_colors := [Palette.GOLD_DEEP, Palette.GOLD_BRONZE, Palette.GOLD,
		Palette.GOLD_BRIGHT, Palette.GOLD]
	for i in seg_colors.size():
		var seg := ColorRect.new()
		seg.color = seg_colors[i]
		seg.mouse_filter = MOUSE_FILTER_IGNORE
		_bar_track.add_child(seg)
		_segments.append(seg)
	_tip_label = Label.new()
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip_label.custom_minimum_size = Vector2(712, 44)
	_tip_label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	_tip_label.mouse_filter = MOUSE_FILTER_IGNORE
	vbox.add_child(_tip_label)
	_tip_dots = TipDots.new(TIPS.size())
	_tip_dots.size_flags_horizontal = SIZE_SHRINK_CENTER
	vbox.add_child(_tip_dots)


func show_loading(status: String, tip := -1) -> void:
	visible = true
	_progress = -1.0
	_phase = 0.0
	_tip_elapsed = 0.0
	tip_index = (tip % TIPS.size()) if tip >= 0 else randi() % TIPS.size()
	_apply_tip(false)
	set_status(status)
	set_process(true)
	queue_redraw()


func hide_loading() -> void:
	visible = false
	set_process(false)
	if _fade:
		_fade.kill()


func set_status(text: String) -> void:
	status_text = text
	_status_label.text = text


## f < 0: tak tentu (segmen berjalan). 0..1: isian sebanding.
func set_progress(f: float) -> void:
	_progress = clampf(f, -1.0, 1.0)
	_update_bar()


func next_tip() -> void:
	tip_index = (tip_index + 1) % TIPS.size()
	_tip_elapsed = 0.0
	_apply_tip(true)


func _apply_tip(fade: bool) -> void:
	_tip_label.text = "Tips: " + TIPS[tip_index]
	_tip_dots.active = tip_index
	_tip_dots.queue_redraw()
	if _fade:
		_fade.kill()
	if fade and is_inside_tree():
		_tip_label.modulate.a = 0.25
		_fade = create_tween()
		_fade.tween_property(_tip_label, "modulate:a", 1.0, 0.45)
	else:
		_tip_label.modulate.a = 1.0


func _process(delta: float) -> void:
	_phase += delta
	_tip_elapsed += delta
	if _tip_elapsed >= TIP_SECONDS:
		next_tip()
	# Titik status berdenyut: "Memuat" -> "Memuat." -> ".." -> "..."
	var dots := int(_phase / 0.4) % 4
	_status_label.text = status_text + ".".repeat(dots)
	_update_bar()


func _update_bar() -> void:
	if not _bar_track:
		return
	# Visibilitas diatur walau layout belum terukur (size masih 0).
	_fill.visible = _progress >= 0.0
	if _progress >= 0.0:
		for seg in _segments:
			seg.visible = false
	if _bar_track.size.x < 10.0:
		if _progress < 0.0:
			for seg in _segments:
				seg.visible = true
		return
	var inner := Rect2(Vector2(3, 3), _bar_track.size - Vector2(6, 6))
	if _progress >= 0.0:
		_fill.position = inner.position
		_fill.size = Vector2(inner.size.x * _progress, inner.size.y)
		return
	# Segmen 46px berjarak 8px meluncur kiri->kanan, membungkus tepi.
	var seg_w := 46.0
	var step := seg_w + 8.0
	var span := inner.size.x + step * float(_segments.size())
	var head := fmod(_phase * 190.0, span)
	for i in _segments.size():
		var seg: ColorRect = _segments[i]
		var x := inner.position.x + head - float(i) * step - seg_w
		# Potong segmen di tepi cekungan agar tidak keluar bingkai.
		var x0 := maxf(x, inner.position.x)
		var x1 := minf(x + seg_w, inner.position.x + inner.size.x)
		seg.visible = x1 > x0
		if seg.visible:
			seg.position = Vector2(x0, inner.position.y)
			seg.size = Vector2(x1 - x0, inner.size.y)
