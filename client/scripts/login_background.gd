extends Control
## Latar layar login/pilih karakter (D01-H09): candi batu berukir di malam
## hari — gerbang belah (candi bentar) mengapit panel, menara candi
## berundak di belakang, lentera batu menyala berdenyut, kabut berlapis
## melayang, kunang-kunang. Semua warna dari palette.gd, digambar
## prosedural per frame (animasi api/kabut/kunang dari waktu).
## Arah visual: lentera hangat melawan biru malam (docs/MOODBOARD-PALET.md).

const Palette := preload("res://scripts/palette.gd")

var _time := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## Hash deterministik 0..1 dari dua bilangan bulat (tekstur stabil antar frame).
func _hash(a: int, b: int) -> float:
	var n := (a * 374761393 + b * 668265263) & 0x7fffffff
	n = (n ^ (n >> 13)) * 1274126177 & 0x7fffffff
	return float(n & 0xffff) / 65535.0


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return
	var cx := w * 0.5
	var horizon := h * 0.72
	_draw_sky(w, horizon)
	_draw_stars(w, horizon)
	_draw_moon(Vector2(w * 0.755, h * 0.135))
	_draw_ridge(w, horizon, h * 0.52, Palette.FOREST_DEEP, 7)
	_draw_ridge(w, horizon, h * 0.60, Color(Palette.FOREST_DEEP, 0.85), 13)
	_draw_temple(cx, horizon)
	_draw_ground(w, h, horizon, cx)
	# Kabut jauh di kaki candi, sebelum gerbang/lentera dekat.
	_draw_fog(w, horizon - 26.0, 34.0, 0.15, 9.0, Palette.FOG)
	_draw_split_gate(cx - w * 0.385, horizon + 58.0, 1.0)
	_draw_split_gate(cx + w * 0.385, horizon + 58.0, -1.0)
	# Lentera jauh (kecil) lalu lentera dekat pengapit jalan.
	_draw_lantern(Vector2(cx - 376.0, horizon + 40.0), 0.58, 1.7)
	_draw_lantern(Vector2(cx + 376.0, horizon + 40.0), 0.58, 4.1)
	_draw_lantern(Vector2(cx - 292.0, h - 36.0), 1.0, 0.0)
	_draw_lantern(Vector2(cx + 292.0, h - 36.0), 1.0, 2.6)
	_draw_fog(w, h * 0.80, 46.0, 0.18, 14.0, Palette.MIST)
	_draw_fog(w, h * 0.94, 54.0, 0.22, 20.0, Palette.FOG)
	_draw_fireflies(w, h)
	_draw_vignette(w, h)


func _draw_sky(w: float, horizon: float) -> void:
	# Pita gradasi 8px: biru malam di atas, sedikit terang dekat horizon.
	var band := 8.0
	var y := 0.0
	while y < horizon:
		var t := y / horizon
		var c := Palette.NAVY_ABYSS.lerp(Palette.NIGHT_SKY, t)
		if t > 0.78:
			c = c.lerp(Palette.NAVY_PANEL_2, (t - 0.78) / 0.22 * 0.55)
		draw_rect(Rect2(0.0, y, w, band + 1.0), c)
		y += band


func _draw_stars(w: float, horizon: float) -> void:
	for i in 130:
		var x := _hash(i, 101) * w
		var y := _hash(i, 202) * horizon * 0.82
		var tw := 0.45 + 0.55 * (0.5 + 0.5 * sin(_time * (0.6 + _hash(i, 303)) + float(i)))
		var a := (0.25 + 0.65 * _hash(i, 404)) * tw
		var s := 2.0 if _hash(i, 505) > 0.85 else 1.0
		draw_rect(Rect2(x, y, s, s), Color(Palette.MOON, a))


func _draw_moon(p: Vector2) -> void:
	for i in 4:
		var r := 74.0 - float(i) * 13.0
		draw_circle(p, r, Color(Palette.FOG, 0.035))
	draw_circle(p, 30.0, Palette.MOON)
	draw_circle(p + Vector2(-9, -6), 5.0, Color(Palette.FOG, 0.55))
	draw_circle(p + Vector2(8, 9), 4.0, Color(Palette.FOG, 0.45))
	draw_circle(p + Vector2(13, -11), 3.0, Color(Palette.FOG, 0.4))
	# Awan tipis melintasi bulan, bergerak pelan.
	var drift := fmod(_time * 6.0, 260.0) - 130.0
	_ellipse(p + Vector2(drift, 12.0), Vector2(72, 11), Color(Palette.NIGHT_SKY, 0.55))
	_ellipse(p + Vector2(drift - 30.0, 20.0), Vector2(52, 8), Color(Palette.NIGHT_SKY, 0.45))


func _ellipse(c: Vector2, radii: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * float(i) / 28.0
		pts.append(c + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, color)


## Elips lembut: 4 lapisan membesar dengan alpha menurun (tepi tak keras).
func _soft_ellipse(c: Vector2, radii: Vector2, color: Color, alpha: float) -> void:
	for i in 4:
		var f := 1.0 - float(i) * 0.22
		_ellipse(c, radii * f, Color(color, alpha * (0.35 + 0.22 * float(i))))


## Punggungan hutan bergerigi (siluet pohon bertangga) di horizon.
func _draw_ridge(w: float, horizon: float, top: float, color: Color, seed_: int) -> void:
	var pts := PackedVector2Array()
	pts.append(Vector2(0, horizon + 2))
	var x := 0.0
	var i := 0
	while x < w:
		var seg := 26.0 + _hash(i, seed_) * 40.0
		var peak := top + _hash(i, seed_ + 1) * 30.0
		pts.append(Vector2(x, peak + 18.0))
		pts.append(Vector2(x + seg * 0.5, peak))
		pts.append(Vector2(x + seg, peak + 18.0))
		x += seg
		i += 1
	pts.append(Vector2(w, horizon + 2))
	draw_colored_polygon(pts, color)


## Menara candi berundak di tengah belakang panel: undakan menyempit ke
## atas, garis blok batu, ukiran belah ketupat, lumut, dan pintu cahaya
## hangat di kaki (halonya mengintip dari sisi panel login).
func _draw_temple(cx: float, horizon: float) -> void:
	# Halo pintu cahaya di belakang panel.
	var door := Vector2(cx, horizon - 52.0)
	for i in 5:
		var r := 210.0 - float(i) * 34.0
		draw_circle(door, r, Color(Palette.LANTERN_EMBER, 0.030))
	var tiers := 7
	var tier_h := 52.0
	for t in tiers:
		var f := float(t) / float(tiers - 1)
		var half_w := lerpf(332.0, 70.0, f)
		var y_top := horizon - float(t + 1) * tier_h
		var base := Palette.STONE_CARVED.lerp(Palette.STONE_SHADOW, 0.55 + 0.45 * f)
		_stone_block(Rect2(cx - half_w, y_top, half_w * 2.0, tier_h), base, t * 31)
		# Lis undakan terang kena cahaya bulan/lentera.
		draw_rect(Rect2(cx - half_w - 7.0, y_top - 5.0, half_w * 2.0 + 14.0, 6.0),
			Palette.STONE_SHADOW.lerp(Palette.STONE_LIGHT, 0.45))
		draw_rect(Rect2(cx - half_w - 7.0, y_top + 1.0, half_w * 2.0 + 14.0, 3.0),
			Palette.STONE_CARVED)
		# Ukiran belah ketupat berderet di tiap undakan (di luar area panel).
		var n := int(half_w / 46.0)
		for k in range(-n, n + 1):
			if k == 0:
				continue
			var mx := cx + float(k) * 46.0
			_carve_diamond(Vector2(mx, y_top + tier_h * 0.55), 11.0)
	# Puncak: stupa kecil + mustaka runcing.
	var top_y := horizon - float(tiers) * tier_h
	draw_rect(Rect2(cx - 34.0, top_y - 26.0, 68.0, 26.0), Palette.STONE_SHADOW)
	draw_rect(Rect2(cx - 40.0, top_y - 32.0, 80.0, 7.0), Palette.STONE_LIGHT)
	var spire := PackedVector2Array([
		Vector2(cx - 22.0, top_y - 32.0), Vector2(cx + 22.0, top_y - 32.0),
		Vector2(cx + 7.0, top_y - 58.0), Vector2(cx, top_y - 76.0),
		Vector2(cx - 7.0, top_y - 58.0)])
	draw_colored_polygon(spire, Palette.STONE_SHADOW)
	draw_line(Vector2(cx, top_y - 76.0), Vector2(cx, top_y - 32.0),
		Color(Palette.STONE_HIGHLIGHT, 0.8), 2.0)
	# Pintu cahaya: lengkung gelap + inti hangat berdenyut.
	var flick := 0.9 + 0.1 * sin(_time * 7.3) * sin(_time * 3.1)
	draw_rect(Rect2(cx - 30.0, horizon - 96.0, 60.0, 96.0), Palette.STONE_CARVED)
	draw_rect(Rect2(cx - 21.0, horizon - 86.0, 42.0, 86.0),
		Color(Palette.LANTERN_EMBER, 0.85 * flick))
	draw_rect(Rect2(cx - 12.0, horizon - 74.0, 24.0, 74.0),
		Color(Palette.LANTERN_FLAME, 0.9 * flick))


## Blok batu: isian + baris blok berselang-seling + variasi nada + lumut.
func _stone_block(r: Rect2, base: Color, seed_: int) -> void:
	draw_rect(r, base)
	var row_h := 15.0
	var rows := int(r.size.y / row_h)
	for row in rows:
		var y := r.position.y + float(row) * row_h
		draw_rect(Rect2(r.position.x, y + row_h - 2.0, r.size.x, 2.0),
			Color(Palette.STONE_CARVED, 0.55))
		var offset := 24.0 if row % 2 == 0 else 0.0
		var bx := r.position.x + offset
		var col := 0
		while bx < r.position.x + r.size.x - 8.0:
			draw_rect(Rect2(bx, y, 2.0, row_h - 2.0), Color(Palette.STONE_CARVED, 0.45))
			var v := _hash(seed_ + row * 17, col * 29)
			if v > 0.72:
				draw_rect(Rect2(bx + 3.0, y + 2.0, 20.0, row_h - 6.0),
					Color(Palette.STONE_LIGHT, 0.16))
			elif v < 0.16:
				draw_rect(Rect2(bx + 4.0, y + row_h - 8.0, 14.0, 5.0),
					Color(Palette.MOSS, 0.5))
			bx += 48.0
			col += 1
	# Tepi kiri terang (cahaya bulan), tepi kanan bayangan.
	draw_rect(Rect2(r.position.x, r.position.y, 3.0, r.size.y),
		Color(Palette.STONE_HIGHLIGHT, 0.35))
	draw_rect(Rect2(r.position.x + r.size.x - 3.0, r.position.y, 3.0, r.size.y),
		Color(Palette.STONE_CARVED, 0.6))


## Ukiran belah ketupat kawung: garis gelap + highlight 1px di bawahnya.
func _carve_diamond(c: Vector2, r: float) -> void:
	var pts := PackedVector2Array([
		c + Vector2(0, -r), c + Vector2(r * 0.72, 0),
		c + Vector2(0, r), c + Vector2(-r * 0.72, 0), c + Vector2(0, -r)])
	draw_polyline(pts, Color(Palette.STONE_CARVED, 0.85), 2.0)
	var hi := PackedVector2Array()
	for p in pts:
		hi.append(p + Vector2(0, 2.0))
	draw_polyline(hi, Color(Palette.STONE_HIGHLIGHT, 0.28), 1.0)
	draw_circle(c, 2.5, Color(Palette.STONE_CARVED, 0.85))


## Menara gerbang belah: undakan menyempit, sisi dalam (menghadap jalan)
## kena cahaya lentera, ukiran + lumut. dir=1 menara kiri, -1 kanan.
func _draw_split_gate(base_x: float, base_y: float, dir: float) -> void:
	var steps := 6
	var step_h := 62.0
	for s in steps:
		var f := float(s) / float(steps - 1)
		var half_w := lerpf(86.0, 30.0, f)
		# Sisi dalam rata (belahan), sisi luar berundak mundur.
		var inner := base_x + dir * 58.0
		var outer := inner - dir * half_w * 2.0
		var x0 := minf(inner, outer)
		var y_top := base_y - float(s + 1) * step_h
		var base := Palette.STONE_CARVED.lerp(Palette.STONE, 0.30 + 0.38 * f)
		_stone_block(Rect2(x0, y_top, half_w * 2.0, step_h), base, 500 + s * 37)
		draw_rect(Rect2(x0 - 5.0, y_top - 5.0, half_w * 2.0 + 10.0, 6.0),
			Palette.STONE_SHADOW.lerp(Palette.STONE_LIGHT, 0.5))
		# Panel relief terukir di muka undakan.
		var relief := Rect2(x0 + 12.0, y_top + 9.0, half_w * 2.0 - 24.0, step_h - 18.0)
		draw_rect(relief, Color(Palette.STONE_CARVED, 0.35), false, 2.0)
		draw_rect(relief.grow(-4.0), Color(Palette.STONE_HIGHLIGHT, 0.14), false, 1.0)
		# Rim cahaya hangat di tepi belahan.
		draw_rect(Rect2(inner - (3.0 if dir > 0.0 else 0.0), y_top, 3.0, step_h),
			Color(Palette.LANTERN_FLAME, 0.38))
		if s < steps - 1:
			_carve_diamond(Vector2(x0 + half_w, y_top + step_h * 0.52), 13.0)
	# Mustaka runcing di puncak menara.
	var top_y := base_y - float(steps) * step_h
	var inner_top := base_x + dir * 58.0
	var peak := PackedVector2Array([
		Vector2(inner_top - dir * 60.0, top_y), Vector2(inner_top, top_y),
		Vector2(inner_top - dir * 14.0, top_y - 52.0),
		Vector2(inner_top - dir * 30.0, top_y - 66.0)])
	draw_colored_polygon(peak, Palette.STONE_SHADOW)
	draw_line(Vector2(inner_top, top_y), Vector2(inner_top - dir * 14.0, top_y - 52.0),
		Color(Palette.LANTERN_FLAME, 0.4), 2.0)
	# Kaki menara + semak lumut gelap.
	draw_rect(Rect2(base_x - 96.0, base_y - 4.0, 192.0, 10.0), Palette.STONE_SHADOW)
	for i in 7:
		var bx := base_x - 88.0 + _hash(i, 777) * 176.0
		_ellipse(Vector2(bx, base_y + 2.0), Vector2(20.0 + _hash(i, 778) * 16.0, 9.0),
			Color(Palette.FOREST_DEEP, 0.9))


## Pelataran batu + jalan slab menuju pintu candi, pantulan cahaya lentera.
func _draw_ground(w: float, h: float, horizon: float, cx: float) -> void:
	draw_rect(Rect2(0, horizon, w, h - horizon), Palette.STONE_CARVED)
	# Baris pelataran makin rapat ke horizon (perspektif sederhana).
	var y := horizon
	var row := 0
	while y < h:
		var rh := 10.0 + float(row) * 5.0
		var shade := Palette.STONE_CARVED.lerp(Palette.STONE_SHADOW, 0.35 + 0.09 * float(row))
		draw_rect(Rect2(0, y, w, rh), Color(shade, 0.55))
		draw_rect(Rect2(0, y + rh - 2.0, w, 2.0), Color(Palette.NAVY_LINE, 0.7))
		var joints := 6 + row * 2
		for j in joints:
			var jx := w * (float(j) + (0.5 if row % 2 == 0 else 0.0)) / float(joints)
			draw_rect(Rect2(jx, y, 2.0, rh - 2.0), Color(Palette.NAVY_LINE, 0.45))
		y += rh
		row += 1
	# Jalan slab tengah: trapesium menyempit ke pintu, tepi emas redup.
	var path := PackedVector2Array([
		Vector2(cx - 150.0, h), Vector2(cx + 150.0, h),
		Vector2(cx + 44.0, horizon), Vector2(cx - 44.0, horizon)])
	draw_colored_polygon(path, Color(Palette.STONE_SHADOW.lerp(Palette.STONE, 0.55), 0.75))
	draw_line(Vector2(cx - 150.0, h), Vector2(cx - 44.0, horizon),
		Color(Palette.GOLD_BRONZE, 0.55), 3.0)
	draw_line(Vector2(cx + 150.0, h), Vector2(cx + 44.0, horizon),
		Color(Palette.GOLD_BRONZE, 0.55), 3.0)
	# Anak tangga di kaki candi.
	for s in 3:
		var sw := 150.0 - float(s) * 34.0
		var sy := horizon + 26.0 - float(s) * 13.0
		draw_rect(Rect2(cx - sw, sy, sw * 2.0, 12.0), Palette.STONE_SHADOW)
		draw_rect(Rect2(cx - sw, sy, sw * 2.0, 3.0), Palette.STONE_LIGHT)
	# Genangan cahaya lentera di pelataran.
	for gx in [cx - 292.0, cx + 292.0]:
		_soft_ellipse(Vector2(gx, h - 30.0), Vector2(128, 22),
			Palette.LANTERN_EMBER, 0.13)
		_soft_ellipse(Vector2(gx, h - 30.0), Vector2(70, 13),
			Palette.LANTERN_FLAME, 0.13)


## Lentera batu: kaki, tiang, kotak api berjeruji, atap berundak, glow.
func _draw_lantern(foot: Vector2, scale_: float, phase: float) -> void:
	var s := scale_
	var flick := 0.88 + 0.12 * sin(_time * 9.0 + phase) * sin(_time * 4.3 + phase * 2.0)
	var fire := foot + Vector2(0, -118.0 * s)
	# Glow berlapis (alpha rendah, satu tumpukan lembut).
	for i in 10:
		var r := (150.0 - float(i) * 13.5) * s
		draw_circle(fire, r, Color(Palette.LANTERN_EMBER, 0.034 * flick))
	draw_circle(fire, 30.0 * s, Color(Palette.LANTERN_FLAME, 0.10 * flick))
	# Kaki + tiang batu.
	_stone_block(Rect2(foot.x - 26.0 * s, foot.y - 16.0 * s, 52.0 * s, 16.0 * s),
		Palette.STONE, 900 + int(phase * 10.0))
	draw_rect(Rect2(foot.x - 9.0 * s, foot.y - 78.0 * s, 18.0 * s, 64.0 * s),
		Palette.STONE_SHADOW)
	draw_rect(Rect2(foot.x - 9.0 * s, foot.y - 78.0 * s, 4.0 * s, 64.0 * s),
		Color(Palette.STONE_HIGHLIGHT, 0.5))
	draw_rect(Rect2(foot.x - 16.0 * s, foot.y - 84.0 * s, 32.0 * s, 8.0 * s),
		Palette.STONE)
	# Kotak api: rangka batu, jendela api, jeruji silang.
	var box := Rect2(foot.x - 24.0 * s, foot.y - 140.0 * s, 48.0 * s, 56.0 * s)
	draw_rect(box, Palette.STONE_SHADOW)
	var win := Rect2(foot.x - 15.0 * s, foot.y - 132.0 * s, 30.0 * s, 40.0 * s)
	draw_rect(win, Color(Palette.LANTERN_EMBER, flick))
	draw_rect(Rect2(win.position.x + 5.0 * s, win.position.y + 6.0 * s,
		win.size.x - 10.0 * s, win.size.y - 12.0 * s),
		Color(Palette.LANTERN_FLAME, flick))
	# Api menari: lidah api segitiga + inti terang.
	var sway := sin(_time * 6.0 + phase) * 3.0 * s
	var flame := PackedVector2Array([
		fire + Vector2(-8.0 * s, 16.0 * s), fire + Vector2(8.0 * s, 16.0 * s),
		fire + Vector2(sway, -16.0 * s * flick)])
	draw_colored_polygon(flame, Color(Palette.LANTERN_CORE, 0.95))
	draw_circle(fire + Vector2(sway * 0.4, 8.0 * s), 5.0 * s,
		Color(Palette.GOLD_PALE, flick))
	draw_rect(Rect2(foot.x - 2.0 * s, win.position.y, 4.0 * s, win.size.y),
		Palette.STONE_CARVED)
	draw_rect(Rect2(win.position.x, fire.y - 2.0 * s, win.size.x, 4.0 * s),
		Palette.STONE_CARVED)
	# Atap berundak + mustaka.
	draw_rect(Rect2(foot.x - 34.0 * s, foot.y - 150.0 * s, 68.0 * s, 11.0 * s),
		Palette.STONE)
	draw_rect(Rect2(foot.x - 34.0 * s, foot.y - 150.0 * s, 68.0 * s, 3.0 * s),
		Palette.STONE_HIGHLIGHT)
	var roof := PackedVector2Array([
		Vector2(foot.x - 26.0 * s, foot.y - 150.0 * s),
		Vector2(foot.x + 26.0 * s, foot.y - 150.0 * s),
		Vector2(foot.x + 9.0 * s, foot.y - 176.0 * s),
		Vector2(foot.x, foot.y - 192.0 * s),
		Vector2(foot.x - 9.0 * s, foot.y - 176.0 * s)])
	draw_colored_polygon(roof, Palette.STONE_SHADOW)
	draw_circle(foot + Vector2(0, -196.0 * s), 4.0 * s, Palette.GOLD)


## Lapisan kabut: gumpalan elips alpha rendah melayang horizontal.
func _draw_fog(w: float, y: float, height: float, alpha: float, speed: float,
		color: Color) -> void:
	for i in 9:
		var span := w + 420.0
		var x := fmod(_hash(i, int(y)) * span + _time * speed * (0.7 + _hash(i, 55)),
			span) - 210.0
		var ry := height * (0.32 + 0.3 * _hash(i, 66))
		var yy := y + (_hash(i, 77) - 0.5) * height * 0.7
		_soft_ellipse(Vector2(x, yy), Vector2(150.0 + _hash(i, 88) * 130.0, ry),
			color, alpha * (0.6 + 0.4 * _hash(i, 99)))


func _draw_fireflies(w: float, h: float) -> void:
	for i in 26:
		var bx := _hash(i, 111) * w
		var by := h * 0.45 + _hash(i, 222) * h * 0.5
		var x := bx + sin(_time * (0.4 + _hash(i, 333)) + float(i) * 1.7) * 26.0
		var y := by + cos(_time * (0.5 + _hash(i, 444)) + float(i) * 2.3) * 14.0
		var a := 0.25 + 0.75 * pow(0.5 + 0.5 * sin(_time * 1.6 + float(i) * 2.9), 2.0)
		draw_circle(Vector2(x, y), 3.5, Color(Palette.LEAF_HIGHLIGHT, 0.16 * a))
		draw_rect(Rect2(x - 1.0, y - 1.0, 2.0, 2.0),
			Color(Palette.LANTERN_CORE, 0.85 * a))


func _draw_vignette(w: float, h: float) -> void:
	var steps := 14
	for i in steps:
		var f := float(i) / float(steps)
		var a := 0.34 * (1.0 - f) * (1.0 - f)
		var m := f * 90.0
		draw_rect(Rect2(0, m, w, 7.0), Color(Palette.NAVY_ABYSS, a * 0.5))
		draw_rect(Rect2(0, h - m - 7.0, w, 7.0), Color(Palette.NAVY_ABYSS, a))
		draw_rect(Rect2(m, 0, 7.0, h), Color(Palette.NAVY_ABYSS, a))
		draw_rect(Rect2(w - m - 7.0, 0, 7.0, h), Color(Palette.NAVY_ABYSS, a))
