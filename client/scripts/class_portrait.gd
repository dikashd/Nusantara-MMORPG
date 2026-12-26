extends Control
## Portrait pixel 32x40 per kelas (D01-H10): busana Nusantara digambar
## prosedural di grid pixel lalu diskala bilangan bulat (nearest, tegas).
## Dipakai kartu pilih/buat karakter; HUD (D01-H11) memakai ulang.
## Semua warna dari palette.gd; turunan gelap/terang via darkened/lightened.

const Palette := preload("res://scripts/palette.gd")
const GW := 32
const GH := 40

var cls := "pendekar":
	set(value):
		cls = value
		queue_redraw()

func _init(p_cls: String = "pendekar", px_scale: int = 4) -> void:
	cls = p_cls
	custom_minimum_size = Vector2(GW * px_scale, GH * px_scale)
	mouse_filter = MOUSE_FILTER_IGNORE

func class_color() -> Color:
	match cls:
		"dukun":
			return Palette.CLASS_DUKUN
		"pemburu":
			return Palette.CLASS_PEMBURU
		_:
			return Palette.CLASS_PENDEKAR

func _draw() -> void:
	var s := floorf(minf(size.x / GW, size.y / GH))
	if s < 1.0:
		return
	var ox := (size.x - GW * s) * 0.5
	var oy := (size.y - GH * s) * 0.5
	var grid := _build_grid()
	# gabung run horizontal sewarna agar draw_rect sedikit
	for y in GH:
		var x := 0
		while x < GW:
			var c: Color = grid.get(Vector2i(x, y), Color.TRANSPARENT)
			if c.a == 0.0:
				x += 1
				continue
			var x2 := x
			while x2 + 1 < GW and grid.get(Vector2i(x2 + 1, y), Color.TRANSPARENT) == c:
				x2 += 1
			draw_rect(Rect2(ox + x * s, oy + y * s, (x2 - x + 1) * s, s), c)
			x = x2 + 1

# ---------- grid ----------
var _g: Dictionary

func _px(x: int, y: int, c: Color) -> void:
	if x >= 0 and x < GW and y >= 0 and y < GH:
		_g[Vector2i(x, y)] = c

func _rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			_px(xx, yy, c)

func _build_grid() -> Dictionary:
	_g = {}
	var main := class_color()
	var dark := main.darkened(0.38)
	var light := main.lightened(0.28)
	_backdrop(main)
	match cls:
		"dukun":
			_dukun(main, dark, light)
		"pemburu":
			_pemburu(main, dark, light)
		_:
			_pendekar(main, dark, light)
	return _g

func _backdrop(main: Color) -> void:
	# lengkung relung candi: panel terangkat + garis emas tipis + bintang
	for y in GH:
		var inset := 0
		if y < 4:
			inset = 4 - y
		elif y >= GH - 2:
			inset = y - (GH - 3)
		_rect(inset, y, GW - inset * 2, 1, Palette.NAVY_PANEL_2)
		_px(inset, y, Palette.GOLD_BRONZE)
		_px(GW - 1 - inset, y, Palette.GOLD_BRONZE)
	_rect(4, 0, GW - 8, 1, Palette.GOLD_BRONZE)
	_rect(4, GH - 1, GW - 8, 1, Palette.GOLD_BRONZE)
	# halo warna kelas di belakang kepala
	for y in range(2, 16):
		for x in range(6, 26):
			var d := Vector2(x - 15.5, (y - 8.5) * 1.25).length()
			if d < 8.5:
				_px(x, y, main.darkened(0.55))
			elif d < 9.5:
				_px(x, y, main.darkened(0.25))
	# bintang + bulan sabit kecil
	for p in [Vector2i(4, 5), Vector2i(6, 12), Vector2i(27, 14), Vector2i(25, 4), Vector2i(3, 20)]:
		_px(p.x, p.y, Palette.MOON)
	_rect(26, 6, 3, 3, Palette.MOON)
	_rect(27, 6, 2, 3, Palette.NAVY_PANEL_2)
	# lantai batu + bayangan kaki
	_rect(2, 37, GW - 4, 1, Palette.STONE_SHADOW)
	_rect(9, 38, 14, 1, Palette.NAVY_ABYSS)

func _head() -> void:
	_rect(13, 5, 6, 6, Palette.SKIN)          # wajah
	_rect(18, 5, 1, 6, Palette.SKIN_SHADOW)   # sisi bayangan
	_px(12, 7, Palette.SKIN)                  # telinga
	_px(19, 7, Palette.SKIN_SHADOW)
	_px(14, 8, Palette.NAVY_LINE)             # mata
	_px(17, 8, Palette.NAVY_LINE)
	_rect(14, 7, 1, 1, Palette.STONE_CARVED)  # alis
	_rect(17, 7, 1, 1, Palette.STONE_CARVED)
	_px(15, 10, Palette.CLOTH_MAROON)         # mulut
	_px(16, 10, Palette.CLOTH_MAROON)
	_rect(15, 11, 2, 1, Palette.SKIN_SHADOW)  # leher

func _arms(sleeve: Color, sleeve_dark: Color) -> void:
	_rect(9, 13, 2, 5, sleeve)                # lengan kiri
	_rect(21, 13, 2, 5, sleeve_dark)          # lengan kanan
	_rect(9, 18, 2, 3, Palette.SKIN)          # tangan
	_rect(21, 18, 2, 3, Palette.SKIN_SHADOW)
	_rect(9, 17, 2, 1, Palette.GOLD)          # gelang emas
	_rect(21, 17, 2, 1, Palette.GOLD_DEEP)

func _feet() -> void:
	_rect(12, 36, 3, 1, Palette.BRICK_DARK)   # sandal
	_rect(17, 36, 3, 1, Palette.BRICK_DARK)
	_px(11, 36, Palette.BRICK_DARK)
	_px(20, 36, Palette.BRICK_DARK)

func _pendekar(main: Color, dark: Color, light: Color) -> void:
	# ikat kepala merah + simpul samping + ujung menjuntai
	_rect(12, 2, 8, 3, main)
	_rect(12, 2, 8, 1, light)
	_rect(12, 4, 8, 1, dark)
	_px(14, 3, Palette.GOLD_BRIGHT)
	_px(17, 3, Palette.GOLD_BRIGHT)
	_rect(20, 3, 2, 2, dark)                  # simpul
	_rect(21, 5, 1, 3, Palette.CLOTH_INDIGO)  # ujung ikat
	_px(21, 8, Palette.GOLD)
	_head()
	# baju merah, dada krem terbuka V
	_rect(11, 12, 10, 10, main)
	_rect(19, 12, 2, 10, dark)
	_rect(11, 12, 1, 10, light)
	for i in 5:
		_rect(14 + (1 if i > 2 else 0), 12 + i, 4 - (2 if i > 2 else 0), 1, Palette.CLOTH_CREAM)
	# selempang batik indigo diagonal + motif titik emas
	for i in 8:
		var x := 11 + i
		var y := 13 + i
		_rect(x, y, 2, 1, Palette.CLOTH_INDIGO)
		if i % 2 == 0:
			_px(x, y, Palette.GOLD)
	_arms(main, dark)
	# sabuk emas + keris di pinggang kanan (gagang ukir + bilah luk)
	_rect(11, 22, 10, 2, Palette.GOLD_DEEP)
	_rect(11, 22, 10, 1, Palette.GOLD)
	_px(15, 22, Palette.GOLD_BRIGHT)
	_px(16, 22, Palette.GOLD_BRIGHT)
	_rect(22, 20, 2, 2, Palette.BRICK_DARK)   # gagang keris
	_px(23, 19, Palette.GOLD_BRIGHT)
	_px(22, 22, Palette.GOLD)                 # mendak
	for i in 5:                               # bilah bergelombang
		_px(22 - (i % 2), 23 + i, Palette.MOON)
		_px(23 - (i % 2), 23 + i, Palette.FOG)
	# kain jarik indigo motif kawung titik + celana
	_rect(11, 24, 10, 7, Palette.CLOTH_INDIGO)
	_rect(19, 24, 2, 7, Palette.CLOTH_INDIGO.darkened(0.35))
	for y in range(25, 31, 2):
		for x in range(12, 20, 3):
			_px(x, y, Palette.GOLD_BRONZE)
	_rect(11, 30, 10, 1, Palette.GOLD_BRONZE)
	_rect(12, 31, 3, 5, Palette.CLOTH_MAROON)
	_rect(17, 31, 3, 5, Palette.CLOTH_MAROON.darkened(0.3))
	_feet()

func _dukun(main: Color, dark: Color, light: Color) -> void:
	# rambut panjang abu perak menjuntai dua sisi + sanggul
	_rect(14, 1, 4, 2, Palette.FOG)
	_px(15, 1, Palette.MIST)
	_rect(11, 3, 10, 2, Palette.FOG)
	_rect(11, 3, 10, 1, Palette.MIST)
	_rect(11, 5, 2, 12, Palette.FOG)
	_rect(19, 5, 2, 12, Palette.FOG.darkened(0.25))
	_px(12, 10, Palette.MIST)
	_px(12, 14, Palette.MIST)
	_head()
	_px(15, 6, Palette.XP)                    # tanda dahi
	# jubah ungu panjang, kerah krem, kalung emas berbandul kristal
	_rect(11, 12, 10, 20, main)
	_rect(19, 12, 2, 20, dark)
	_rect(11, 12, 1, 20, light)
	_rect(13, 12, 6, 1, Palette.CLOTH_CREAM)
	_px(13, 13, Palette.GOLD)
	_px(18, 13, Palette.GOLD)
	_px(14, 14, Palette.GOLD)
	_px(17, 14, Palette.GOLD)
	_rect(15, 15, 2, 2, Palette.XP)
	_px(15, 15, Palette.MOON)
	# motif sulur emas di jubah bawah
	for i in 6:
		_px(12 + i, 27 + (i % 2), Palette.GOLD_BRONZE)
		_px(12 + i, 30 - (i % 2), Palette.GOLD_BRONZE)
	_rect(11, 31, 10, 1, Palette.GOLD_DEEP)
	_arms(main, dark)
	# tongkat kayu + kristal ungu menyala di tangan kanan
	_rect(24, 11, 1, 25, Palette.BRICK_DARK)
	_px(24, 18, Palette.BRICK_LIGHT)
	_px(24, 26, Palette.BRICK_LIGHT)
	_rect(23, 7, 3, 3, Palette.XP_DARK)
	_rect(23, 7, 3, 1, Palette.XP)
	_px(24, 8, Palette.MOON)
	_px(24, 6, Palette.XP)
	_px(22, 8, Palette.XP.darkened(0.2))
	_px(26, 8, Palette.XP.darkened(0.2))
	_px(23, 10, Palette.GOLD)
	_px(25, 10, Palette.GOLD)
	_feet()

func _pemburu(main: Color, dark: Color, light: Color) -> void:
	# tabung panah di punggung (di belakang bahu kiri) + bulu panah
	_rect(6, 8, 3, 9, Palette.BRICK_DARK)
	_rect(6, 8, 3, 1, Palette.GOLD_BRONZE)
	_px(6, 6, Palette.CLOTH_CREAM)
	_px(7, 5, Palette.HP)
	_px(8, 6, Palette.CLOTH_CREAM)
	_px(7, 7, Palette.STONE_LIGHT)
	# ikat kepala hijau + daun + rambut
	_rect(12, 3, 8, 2, main)
	_rect(12, 3, 8, 1, light)
	_px(19, 2, Palette.MOSS_LIGHT)            # daun
	_px(20, 1, Palette.LEAF_HIGHLIGHT)
	_px(18, 2, Palette.MOSS)
	_rect(12, 5, 1, 3, Palette.STONE_SHADOW)
	_rect(19, 5, 1, 3, Palette.STONE_SHADOW)
	_head()
	# baju hijau hutan, rompi kulit coklat, tali selempang
	_rect(11, 12, 10, 10, main)
	_rect(19, 12, 2, 10, dark)
	_rect(13, 12, 6, 6, Palette.BRICK_DARK)
	_rect(13, 12, 6, 1, Palette.BRICK)
	for i in 7:
		_px(11 + i, 20 - i, Palette.GOLD_BRONZE)
	_arms(main, dark)
	# busur di sisi kiri + tali
	for i in 13:
		var bow_x := 6 - int(round(sin(float(i) / 12.0 * PI) * 2.0))
		_px(bow_x, 12 + i, Palette.BRICK_LIGHT if i % 3 == 0 else Palette.BRICK)
		_px(bow_x + 1, 12 + i, Palette.BRICK_DARK)
	_rect(6, 12, 1, 13, Palette.FOG)          # tali busur
	_px(4, 18, Palette.BRICK_LIGHT)
	# sabuk kulit + kantong + kain hijau gelap + celana
	_rect(11, 22, 10, 2, Palette.BRICK_DARK)
	_px(15, 22, Palette.GOLD)
	_rect(18, 24, 3, 3, Palette.BRICK)
	_px(19, 24, Palette.GOLD_BRONZE)
	_rect(11, 24, 7, 6, dark)
	for y in range(25, 30, 2):
		_px(12, y, Palette.MOSS_LIGHT)
		_px(15, y, Palette.MOSS_LIGHT)
	_rect(12, 30, 3, 6, Palette.FOREST_DEEP)
	_rect(17, 30, 3, 6, Palette.FOREST_DEEP.darkened(0.3))
	_feet()
