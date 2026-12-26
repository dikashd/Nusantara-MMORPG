extends Control
## Portrait pixel 32x40 per NPC (D01-H14) untuk panel dialog: busana
## Nusantara digambar prosedural di grid pixel lalu diskala bilangan
## bulat (nearest, tegas), pola sama dengan class_portrait.gd.
## Semua warna dari palette.gd; turunan gelap/terang via darkened/lightened.

const Palette := preload("res://scripts/palette.gd")
const GW := 32
const GH := 40

var npc_id := "tetua_wirya":
	set(value):
		npc_id = value
		queue_redraw()

func _init(p_npc_id: String = "tetua_wirya", px_scale: int = 3) -> void:
	npc_id = p_npc_id
	custom_minimum_size = Vector2(GW * px_scale, GH * px_scale)
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	var s := floorf(minf(size.x / GW, size.y / GH))
	if s < 1.0:
		return
	var ox := (size.x - GW * s) * 0.5
	var oy := (size.y - GH * s) * 0.5
	var grid := _build_grid()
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
	_backdrop()
	if npc_id == "tetua_wirya":
		_tetua()
	else:
		_warga()
	return _g

func _backdrop() -> void:
	# relung candi + halo lentera hangat di belakang kepala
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
	for y in range(2, 17):
		for x in range(5, 27):
			var d := Vector2(x - 15.5, (y - 9.0) * 1.25).length()
			if d < 7.5:
				_px(x, y, Palette.NAVY_PANEL_3)
			elif d < 9.5:
				_px(x, y, Palette.GOLD_BRONZE.darkened(0.62))
	for p in [Vector2i(4, 6), Vector2i(27, 12), Vector2i(25, 4), Vector2i(3, 18)]:
		_px(p.x, p.y, Palette.MOON)
	_rect(2, 37, GW - 4, 1, Palette.STONE_SHADOW)
	_rect(9, 38, 14, 1, Palette.NAVY_ABYSS)

func _tetua() -> void:
	var robe := Palette.CLOTH_MAROON.darkened(0.18)
	var robe_dark := robe.darkened(0.4)
	var robe_light := robe.lightened(0.22)
	var hair := Palette.MOON
	var hair_shadow := Palette.FOG
	# tongkat kayu di sisi kanan + bola emas bercahaya
	_rect(25, 8, 2, 29, Palette.STONE_SHADOW)
	_rect(25, 8, 1, 29, Palette.STONE)
	_rect(24, 4, 4, 4, Palette.GOLD)
	_px(25, 5, Palette.GOLD_BRIGHT)
	_px(26, 5, Palette.GOLD_PALE)
	_px(24, 3, Palette.LANTERN_FLAME)
	_px(27, 3, Palette.LANTERN_FLAME)
	# blangkon coklat gelap berlis emas
	_rect(12, 2, 8, 3, Palette.STONE_CARVED)
	_rect(12, 2, 8, 1, Palette.STONE_SHADOW)
	_rect(12, 4, 8, 1, Palette.GOLD_DEEP)
	_px(15, 3, Palette.GOLD_BRIGHT)
	_px(16, 3, Palette.GOLD_BRIGHT)
	_rect(20, 3, 2, 3, Palette.STONE_CARVED) # simpul belakang
	# wajah tua: keriput dahi + alis putih tebal
	_rect(13, 5, 6, 5, Palette.SKIN)
	_rect(18, 5, 1, 5, Palette.SKIN_SHADOW)
	_px(12, 7, Palette.SKIN)
	_px(19, 7, Palette.SKIN_SHADOW)
	_rect(13, 5, 6, 1, Palette.SKIN_SHADOW) # garis keriput
	_rect(13, 7, 2, 1, hair)                # alis putih
	_rect(17, 7, 2, 1, hair_shadow)
	_px(14, 8, Palette.NAVY_LINE)           # mata teduh
	_px(17, 8, Palette.NAVY_LINE)
	# mulut terlihat di atas jenggot; rambut sisi tipis abu-putih
	_px(15, 10, Palette.CLOTH_MAROON)
	_px(16, 10, Palette.CLOTH_MAROON)
	_rect(11, 5, 1, 7, hair_shadow)
	_rect(20, 5, 1, 7, hair_shadow)
	# jubah marun gelap, dada krem, selempang emas diagonal
	_rect(10, 13, 12, 14, robe)
	_rect(20, 13, 2, 14, robe_dark)
	_rect(10, 13, 1, 14, robe_light)
	for i in range(20, 27, 2):
		_px(15, i, Palette.GOLD)
		_px(16, i, Palette.GOLD_DEEP)
	for i in 9:
		var x := 10 + i
		var y := 15 + i
		_rect(x, y, 2, 1, Palette.GOLD_DEEP)
		if i % 2 == 0:
			_px(x, y, Palette.GOLD)
	# jenggot panjang meruncing dari dagu, tepi bayangan
	for i in 8:
		var w: int = [6, 6, 4, 4, 4, 2, 2, 2][i]
		_rect(16 - w / 2, 11 + i, w, 1, hair if i % 3 != 2 else hair_shadow)
		_px(16 - w / 2, 11 + i, hair_shadow)
		_px(15 + w / 2, 11 + i, hair_shadow)
	_px(15, 19, hair)
	_px(16, 19, hair_shadow)
	# lengan + tangan memegang tongkat
	_rect(8, 14, 2, 6, robe)
	_rect(8, 20, 2, 3, Palette.SKIN)
	_rect(22, 14, 2, 5, robe_dark)
	_rect(23, 19, 3, 2, Palette.SKIN_SHADOW)
	# sabuk + kain jarik coklat motif kawung + sandal
	_rect(10, 27, 12, 2, Palette.GOLD_DEEP)
	_rect(10, 27, 12, 1, Palette.GOLD)
	_rect(10, 29, 12, 7, Palette.STONE_SHADOW)
	_rect(20, 29, 2, 7, Palette.STONE_CARVED)
	for y in range(30, 36, 2):
		for x in range(11, 20, 3):
			_px(x, y, Palette.GOLD_BRONZE)
	_rect(11, 36, 4, 1, Palette.BRICK_DARK)
	_rect(17, 36, 4, 1, Palette.BRICK_DARK)

func _warga() -> void:
	# NPC generik masa depan: ikat krem + baju indigo
	_rect(12, 2, 8, 3, Palette.CLOTH_CREAM)
	_rect(12, 4, 8, 1, Palette.CLOTH_CREAM.darkened(0.3))
	_rect(13, 5, 6, 6, Palette.SKIN)
	_rect(18, 5, 1, 6, Palette.SKIN_SHADOW)
	_px(14, 8, Palette.NAVY_LINE)
	_px(17, 8, Palette.NAVY_LINE)
	_px(15, 10, Palette.CLOTH_MAROON)
	_px(16, 10, Palette.CLOTH_MAROON)
	_rect(11, 12, 10, 10, Palette.CLOTH_INDIGO)
	_rect(19, 12, 2, 10, Palette.CLOTH_INDIGO.darkened(0.35))
	_rect(9, 13, 2, 7, Palette.CLOTH_INDIGO)
	_rect(21, 13, 2, 7, Palette.CLOTH_INDIGO.darkened(0.35))
	_rect(9, 20, 2, 2, Palette.SKIN)
	_rect(21, 20, 2, 2, Palette.SKIN_SHADOW)
	_rect(11, 22, 10, 2, Palette.GOLD_DEEP)
	_rect(11, 24, 10, 12, Palette.STONE_SHADOW)
	_rect(12, 36, 3, 1, Palette.BRICK_DARK)
	_rect(17, 36, 3, 1, Palette.BRICK_DARK)
