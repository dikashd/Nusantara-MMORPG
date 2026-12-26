extends Control
## Ikon pixel 24x24 tombol aksi (D01-H12): serang (keris luk), skill per
## kelas (jurus api / mantra kristal / panah melesat), potion (botol HP).
## Digambar prosedural di grid pixel lalu diskala bilangan bulat (nearest,
## tegas), pola sama dengan class_portrait.gd. Warna token palette.gd.

const Palette := preload("res://scripts/palette.gd")
const GW := 24
const GH := 24

var kind := "serang":
	set(value):
		kind = value
		queue_redraw()

func _init(p_kind: String = "serang", px_scale: int = 3) -> void:
	kind = p_kind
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
	match kind:
		"skill_pendekar":
			_skill_api()
		"skill_dukun":
			_skill_kristal()
		"skill_pemburu":
			_skill_panah()
		"potion":
			_potion()
		_:
			_serang()
	_outline()
	return _g

## Garis tepi NAVY_LINE 1px mengelilingi bentuk agar ikon tegas di atas
## panel navy tombol (pola outline sprite dunia).
func _outline() -> void:
	var add: Array[Vector2i] = []
	for p: Vector2i in _g.keys():
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if q.x >= 0 and q.x < GW and q.y >= 0 and q.y < GH and not _g.has(q):
				add.append(q)
	for q in add:
		_g[q] = Palette.NAVY_LINE

func _sparkle(x: int, y: int, c: Color) -> void:
	_px(x, y, c)
	_px(x - 1, y, c.darkened(0.3))
	_px(x + 1, y, c.darkened(0.3))
	_px(x, y - 1, c.darkened(0.3))
	_px(x, y + 1, c.darkened(0.3))

# ---------- serang: keris luk diagonal + sabetan ----------
func _serang() -> void:
	# busur sabetan di belakang bilah (kiri atas)
	for p in [Vector2i(2, 9), Vector2i(3, 6), Vector2i(5, 4), Vector2i(8, 2),
			Vector2i(11, 1), Vector2i(14, 1)]:
		_px(p.x, p.y, Palette.LANTERN_FLAME)
		_px(p.x + 1, p.y + 1, Palette.GOLD_BRIGHT)
	for p in [Vector2i(4, 7), Vector2i(6, 5), Vector2i(9, 3)]:
		_px(p.x, p.y, Palette.GOLD_PALE)
	# bilah bergelombang (luk): pusat diagonal NE->SW, goyang tegak lurus
	for t in 13:
		var wob := int(round(sin(float(t) * 1.15) * 1.0))
		var cx := 19 - t + wob
		var cy := 2 + t
		if t == 0:
			_px(cx, cy, Palette.MOON)  # ujung runcing
			continue
		_px(cx - 1, cy - 1, Palette.MOON)              # mata bilah terang
		_px(cx, cy, Palette.FOG)                       # badan bilah
		_px(cx + 1, cy + 1, Palette.FOG.darkened(0.35))  # sisi bayangan
		if t % 3 == 0:
			_px(cx, cy, Palette.STONE)  # pamor
	# mendak: cincin emas di pangkal bilah
	for p in [Vector2i(6, 14), Vector2i(7, 15), Vector2i(5, 15),
			Vector2i(6, 16), Vector2i(8, 14)]:
		_px(p.x, p.y, Palette.GOLD)
	_px(6, 15, Palette.GOLD_BRIGHT)
	# gagang ukir kayu gelap + pita emas + ujung emas
	for t in 6:
		var hx := 5 - t / 2
		var hy := 16 + t
		_px(hx, hy, Palette.BRICK_DARK)
		_px(hx + 1, hy, Palette.BRICK_DARK.darkened(0.3))
		if t % 2 == 1:
			_px(hx, hy, Palette.GOLD_DEEP)
	_rect(2, 21, 3, 2, Palette.GOLD)
	_px(3, 21, Palette.GOLD_BRIGHT)
	_sparkle(20, 8, Palette.GOLD_PALE)
	_sparkle(15, 19, Palette.LANTERN_FLAME)

# ---------- skill pendekar: jurus api ----------
func _skill_api() -> void:
	# lidah api berlapis: bara luar, api, inti terang; ujung menjilat kiri
	var rows := [
		[10, 2, 2], [9, 3, 3], [10, 4, 3], [8, 5, 5], [8, 6, 6],
		[7, 7, 7], [7, 8, 8], [6, 9, 9], [6, 10, 10], [5, 11, 11],
		[5, 12, 11], [5, 13, 11], [6, 14, 10], [6, 15, 9], [7, 16, 8],
		[8, 17, 6],
	]
	for r in rows:
		_rect(r[0], r[1], r[2], 1, Palette.LANTERN_EMBER)
	for r in rows:
		if r[1] >= 6:
			_rect(r[0] + 2, r[1], r[2] - 4, 1, Palette.LANTERN_FLAME)
	for r in rows:
		if r[1] >= 10:
			_rect(r[0] + 4, r[1], r[2] - 8, 1, Palette.LANTERN_CORE)
	_px(11, 13, Palette.MOON)
	_px(10, 15, Palette.MOON)
	# bara + alas arang
	for p in [Vector2i(6, 19), Vector2i(9, 20), Vector2i(12, 19),
			Vector2i(15, 20), Vector2i(8, 18), Vector2i(14, 18)]:
		_px(p.x, p.y, Palette.CRIT)
	_rect(5, 20, 13, 2, Palette.STONE_CARVED)
	_px(7, 20, Palette.LANTERN_EMBER)
	_px(12, 21, Palette.LANTERN_FLAME)
	_px(16, 20, Palette.LANTERN_EMBER)
	_sparkle(4, 6, Palette.LANTERN_FLAME)
	_sparkle(19, 9, Palette.GOLD_BRIGHT)
	_px(18, 4, Palette.LANTERN_FLAME)
	_px(5, 12, Palette.GOLD_BRIGHT)

# ---------- skill dukun: mantra kristal ----------
func _skill_kristal() -> void:
	# kristal belah ketupat ungu berfaset
	for y in range(3, 20):
		var half := 0
		if y < 11:
			half = (y - 2) * 7 / 9
		else:
			half = (20 - y) * 7 / 10
		_rect(11 - half, y, half * 2 + 1, 1, Palette.XP_DARK)
		_rect(11 - half, y, half + 1, 1, Palette.XP)
		_px(11, y, Palette.XP.lightened(0.25))  # rusuk tengah
	# faset terang kiri atas + kilau
	for p in [Vector2i(8, 7), Vector2i(9, 8), Vector2i(8, 9), Vector2i(10, 6)]:
		_px(p.x, p.y, Palette.XP.lightened(0.45))
	_px(9, 7, Palette.MOON)
	_px(13, 12, Palette.XP.lightened(0.3))
	_px(14, 13, Palette.XP.lightened(0.3))
	# cincin mantra emas di bawah + titik orbit
	for p in [Vector2i(5, 20), Vector2i(8, 21), Vector2i(11, 21),
			Vector2i(14, 21), Vector2i(17, 20)]:
		_px(p.x, p.y, Palette.GOLD)
	_sparkle(4, 8, Palette.XP.lightened(0.4))
	_sparkle(19, 6, Palette.MOON)
	_sparkle(19, 15, Palette.XP.lightened(0.4))
	_px(4, 16, Palette.GOLD_BRIGHT)
	_px(11, 1, Palette.XP.lightened(0.4))

# ---------- skill pemburu: panah melesat ----------
func _skill_panah() -> void:
	# garis gerak trailing di kiri bawah
	for p in [Vector2i(2, 15), Vector2i(4, 15), Vector2i(3, 18),
			Vector2i(5, 18), Vector2i(2, 21), Vector2i(6, 21)]:
		_px(p.x, p.y, Palette.MOSS_LIGHT)
	for p in [Vector2i(7, 13), Vector2i(6, 16), Vector2i(9, 19)]:
		_px(p.x, p.y, Palette.FOG)
	# batang panah diagonal NE
	for t in 13:
		var cx := 7 + t
		var cy := 17 - t
		_px(cx, cy, Palette.BRICK_LIGHT)
		_px(cx + 1, cy, Palette.BRICK)
		_px(cx, cy + 1, Palette.BRICK_DARK)
	# mata panah baja segitiga di ujung NE
	for p in [Vector2i(20, 3), Vector2i(21, 3), Vector2i(20, 4),
			Vector2i(21, 4), Vector2i(22, 4), Vector2i(21, 5),
			Vector2i(22, 5), Vector2i(22, 6), Vector2i(19, 5)]:
		_px(p.x, p.y, Palette.MOON)
	_px(20, 5, Palette.FOG)
	_px(21, 6, Palette.FOG.darkened(0.3))
	# bulu panah: merah + krem di pangkal SW
	for p in [Vector2i(5, 18), Vector2i(6, 18), Vector2i(5, 19),
			Vector2i(4, 19), Vector2i(6, 17)]:
		_px(p.x, p.y, Palette.HP)
	for p in [Vector2i(7, 19), Vector2i(8, 19), Vector2i(7, 20),
			Vector2i(8, 18)]:
		_px(p.x, p.y, Palette.CLOTH_CREAM)
	_px(6, 20, Palette.HP_DARK)
	_sparkle(15, 4, Palette.LEAF_HIGHLIGHT)
	_px(11, 3, Palette.MOSS_LIGHT)

# ---------- potion: botol HP berlabel ----------
func _potion() -> void:
	# gabus + leher kaca
	_rect(10, 2, 4, 3, Palette.BRICK_LIGHT)
	_rect(10, 2, 4, 1, Palette.BRICK)
	_px(11, 3, Palette.BRICK_DARK)
	_rect(9, 5, 6, 2, Palette.FOG)          # bibir botol
	_rect(10, 7, 4, 3, Palette.MIST)        # leher
	_px(10, 8, Palette.MOON)
	# badan bulat: kaca di atas, cairan merah di bawah
	for y in range(10, 22):
		var dy := float(y) - 15.5
		var half := int(floor(sqrt(maxf(0.0, 42.25 - dy * dy))))
		_rect(11 - half, y, half * 2 + 1, 1, Palette.MIST.darkened(0.15))
		if y >= 13:
			_rect(11 - half, y, half * 2 + 1, 1, Palette.HP)
		if y >= 19:
			_rect(11 - half, y, half * 2 + 1, 1, Palette.HP_DARK)
	# permukaan cairan + gelembung
	_rect(6, 13, 12, 1, Palette.HP.lightened(0.3))
	for p in [Vector2i(8, 16), Vector2i(14, 15), Vector2i(15, 18),
			Vector2i(9, 19)]:
		_px(p.x, p.y, Palette.HP.lightened(0.45))
	# kilau kaca kiri
	for p in [Vector2i(6, 12), Vector2i(6, 13), Vector2i(6, 14),
			Vector2i(7, 11)]:
		_px(p.x, p.y, Palette.MOON)
	# label krem + belah ketupat kawung emas
	_rect(8, 15, 7, 5, Palette.CLOTH_CREAM)
	_rect(8, 15, 7, 1, Palette.CLOTH_CREAM.darkened(0.2))
	for p in [Vector2i(11, 16), Vector2i(10, 17), Vector2i(11, 17),
			Vector2i(12, 17), Vector2i(11, 18)]:
		_px(p.x, p.y, Palette.CLASS_PENDEKAR)
	_px(11, 17, Palette.GOLD_BRIGHT)
	_sparkle(19, 8, Palette.HEAL)
	_px(4, 9, Palette.HEAL.darkened(0.2))
