extends Control
## Overlay layar (D01-H17): dua peran dalam satu script, dipilih `mode`.
##
## - "atmosphere": vignette navy + kabut melayang di tepi layar, digambar
##   di atas dunia tapi DI BAWAH HUD/chat/minimap (dipasang sebelum
##   game_ui di ui_layer) agar teks UI tidak ikut gelap/berkabut.
##   Hanya aktif di world; layar login/karakter sudah punya vignette +
##   kabut sendiri di login_background.gd.
## - "fade": transisi fade antar scene, paling atas (di atas loading).
##   fade_in() membuka layar dari gelap, fade_out() menutup, pulse()
##   denyut gelap sesaat (tumbang -> bangun di alun-alun). Selama
##   alpha > 0,03 overlay menelan klik agar tidak ada input nyasar
##   di tengah transisi.
##
## Semua warna token palette.gd. Anchors full-rect WAJIB sebelum
## add_child ke CanvasLayer (pelajaran D01-H09).

const Palette := preload("res://scripts/palette.gd")

var mode := "atmosphere"

# --- atmosphere ---
var _vignette_tex: GradientTexture2D
var _banks: Array = [] # gumpalan kabut tepi: {edge, pos, rx, ry, speed, phase, alpha}
var _time := 0.0

# --- fade ---
var fade_alpha := 0.0:
	set(value):
		fade_alpha = clampf(value, 0.0, 1.0)
		mouse_filter = MOUSE_FILTER_STOP if fade_alpha > 0.03 else MOUSE_FILTER_IGNORE
		queue_redraw()
var fade_color := Palette.NAVY_ABYSS
var _fade_tween: Tween

signal fade_out_finished


func _init(p_mode := "atmosphere") -> void:
	mode = p_mode
	mouse_filter = MOUSE_FILTER_IGNORE
	if mode == "atmosphere":
		_build_vignette()
		_build_banks()
		visible = false
		set_process(false)
	else:
		# Mulai tertutup: main.gd memanggil fade_in() untuk pembuka.
		fade_alpha = 1.0


func _process(delta: float) -> void:
	if mode == "atmosphere" and visible:
		_time += delta
		queue_redraw()


# ---------- atmosphere ----------

func set_atmosphere_active(active: bool) -> void:
	visible = active
	set_process(active)
	if active:
		queue_redraw()


func _build_vignette() -> void:
	# Radial: bening di tengah (area main), NAVY_ABYSS alpha 0,46 di sudut.
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 0.82, 1.0])
	gradient.colors = PackedColorArray([
		Color(Palette.NAVY_ABYSS, 0.0),
		Color(Palette.NAVY_ABYSS, 0.0),
		Color(Palette.NAVY_ABYSS, 0.20),
		Color(Palette.NAVY_ABYSS, 0.46),
	])
	_vignette_tex = GradientTexture2D.new()
	_vignette_tex.gradient = gradient
	_vignette_tex.fill = GradientTexture2D.FILL_RADIAL
	_vignette_tex.fill_from = Vector2(0.5, 0.5)
	_vignette_tex.fill_to = Vector2(1.0, 0.5)
	_vignette_tex.width = 512
	_vignette_tex.height = 288


func _build_banks() -> void:
	# Pusat gumpalan di LUAR layar; hanya ekor lembutnya masuk tepi.
	# Bawah paling tebal (kabut tanah), atas paling tipis. pos = posisi
	# sepanjang tepi (0..1), drift pelan + napas alpha per fase.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1717 # deterministik: screenshot antar run konsisten
	var plan := [
		# edge, jumlah, alpha dasar
		["bottom", 6, 0.20],
		["left", 3, 0.14],
		["right", 3, 0.14],
		["top", 3, 0.09],
	]
	for row in plan:
		for i in int(row[1]):
			_banks.append({
				"edge": row[0],
				"pos": rng.randf(),
				"rx": rng.randf_range(180.0, 320.0),
				"ry": rng.randf_range(46.0, 78.0),
				"speed": rng.randf_range(0.004, 0.010) * (1.0 if rng.randf() < 0.5 else -1.0),
				"phase": rng.randf() * TAU,
				"alpha": float(row[2]) * rng.randf_range(0.75, 1.15),
			})


func _draw_atmosphere() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_texture_rect(_vignette_tex, rect, false)
	for bank in _banks:
		var drift := fposmod(float(bank.pos) + _time * float(bank.speed), 1.3) - 0.15
		var breathe := 0.78 + 0.22 * sin(_time * 0.35 + float(bank.phase))
		var alpha := float(bank.alpha) * breathe
		var center := Vector2.ZERO
		match str(bank.edge):
			"bottom":
				center = Vector2(drift * size.x, size.y + float(bank.ry) * 0.15)
			"top":
				center = Vector2(drift * size.x, -float(bank.ry) * 0.45)
			"left":
				center = Vector2(-float(bank.rx) * 0.45, drift * size.y)
			"right":
				center = Vector2(size.x + float(bank.rx) * 0.45, drift * size.y)
		# 4 lapis elips konsentris: terbesar paling tipis (tepi lembut,
		# aturan alpha kabut palet 0,12-0,25 untuk total tumpukan).
		for layer in 4:
			var t := 1.0 - float(layer) * 0.22
			draw_set_transform(center, 0.0,
				Vector2(float(bank.rx) * t, float(bank.ry) * t))
			draw_circle(Vector2.ZERO, 1.0,
				Color(Palette.FOG, alpha * (0.32 + 0.20 * float(layer))))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------- fade ----------

## Buka layar dari gelap (awal aplikasi, sesudah loading sembunyi).
func fade_in(duration := 0.45) -> void:
	_kill_tween()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "fade_alpha", 0.0, duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Tutup layar ke gelap; sinyal fade_out_finished saat selesai.
func fade_out(duration := 0.35) -> void:
	_kill_tween()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "fade_alpha", 1.0, duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_fade_tween.tween_callback(func() -> void: fade_out_finished.emit())


## Denyut gelap sesaat tanpa pindah scene (tumbang -> respawn).
func pulse(color: Color, peak := 0.72, out_duration := 0.30,
		hold := 0.25, in_duration := 0.65) -> void:
	_kill_tween()
	fade_color = color
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "fade_alpha", peak, out_duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_fade_tween.tween_interval(hold)
	_fade_tween.tween_property(self, "fade_alpha", 0.0, in_duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_fade_tween.tween_callback(func() -> void: fade_color = Palette.NAVY_ABYSS)


func _kill_tween() -> void:
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null


func _draw() -> void:
	if mode == "atmosphere":
		_draw_atmosphere()
	elif fade_alpha > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(fade_color, fade_alpha))
