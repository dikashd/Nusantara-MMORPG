extends Node2D
## Lentera batu di titik kunci dunia (D01-H18): prop prosedural
## (alas + tiang batu, kotak api berbingkai, atap bata) dengan
## PointLight2D hangat yang berkedip halus (flicker).
## Cahaya bekerja melawan CanvasModulate senja biru di world.gd;
## tanpa modulate itu point light hanya mencuci warna siang.
## Semua warna dari palette.gd. Pivot = dasar tiang (kaki prop),
## api di y=-38. Flicker = jumlah sinus tak selaras (bukan acak
## per frame yang bergetar kasar), amplitudo kecil, laju tertinggi
## ~2,2 Hz — jauh di bawah batas fotosensitivitas 3 kedip/detik.

const Palette := preload("res://scripts/palette.gd")

const BASE_ENERGY := 1.35
const BASE_SCALE := 1.45 # tekstur 256 -> radius cahaya ~185px
const FLAME_Y := -38.0

static var _light_texture: GradientTexture2D

var _light: PointLight2D
var _phase := 0.0
var _energy_scale := 1.0 # <1 untuk gugus lentera berdekatan (alun-alun)
var _t := 0.0
var _flicker := 0.0 # -1..1, dipakai energi cahaya + tinggi api


static func _shared_texture() -> GradientTexture2D:
	if _light_texture:
		return _light_texture
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	gradient.colors = PackedColorArray([
		Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.62),
		Color(1, 1, 1, 0.24), Color(1, 1, 1, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	_light_texture = tex
	return tex


## phase membedakan ritme kedip antar lentera (dari posisi, tetap).
func setup(phase: float, energy_scale := 1.0) -> void:
	_phase = phase
	_energy_scale = energy_scale


func _ready() -> void:
	z_index = 4 # di atas tanah/jalan, di bawah teks melayang (50)
	_light = PointLight2D.new()
	_light.texture = _shared_texture()
	_light.color = Palette.LANTERN_FLAME
	_light.energy = BASE_ENERGY * _energy_scale
	_light.texture_scale = BASE_SCALE
	_light.position = Vector2(0, FLAME_Y)
	add_child(_light)


func _process(delta: float) -> void:
	_t += delta
	_flicker = sin(_t * 7.3 + _phase) * 0.5 \
		+ sin(_t * 13.7 + _phase * 1.7) * 0.3 \
		+ sin(_t * 2.9 + _phase * 0.6) * 0.2
	_light.energy = BASE_ENERGY * _energy_scale * (1.0 + 0.10 * _flicker)
	_light.texture_scale = BASE_SCALE * (1.0 + 0.035 * _flicker)
	queue_redraw() # tinggi api mengikuti flicker yang sama


func _draw() -> void:
	# Genangan cahaya hangat di tanah (elips pipih, alpha rendah).
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.42))
	draw_circle(Vector2.ZERO, 46.0 + 3.0 * _flicker,
		Color(Palette.LANTERN_EMBER, 0.13))
	draw_circle(Vector2.ZERO, 28.0 + 2.0 * _flicker,
		Color(Palette.LANTERN_FLAME, 0.12))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Bayangan + alas batu berundak.
	draw_set_transform(Vector2(3, 3), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 16.0, Color(Palette.NAVY_LINE, 0.30))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(-13, -6, 26, 6), Palette.STONE_SHADOW)
	draw_rect(Rect2(-13, -6, 26, 2), Palette.STONE_LIGHT)
	draw_rect(Rect2(-9, -12, 18, 6), Palette.STONE)
	draw_rect(Rect2(-9, -12, 18, 2), Palette.STONE_HIGHLIGHT)
	# Tiang batu: sisi kiri kena cahaya, kanan bayangan.
	draw_rect(Rect2(-4, -30, 8, 18), Palette.STONE)
	draw_rect(Rect2(-4, -30, 3, 18), Palette.STONE_HIGHLIGHT)
	draw_rect(Rect2(2, -30, 2, 18), Palette.STONE_SHADOW)
	# Kotak api: bingkai batu gelap, jendela api berlapis.
	draw_rect(Rect2(-10, -48, 20, 18), Palette.STONE_SHADOW)
	draw_rect(Rect2(-10, -48, 20, 2), Palette.STONE)
	var sway := _flicker * 1.2
	var flame_h := 11.0 + 1.6 * _flicker
	draw_rect(Rect2(-7, -45, 14, 12), Palette.LANTERN_EMBER.darkened(0.15))
	_flame(Vector2(sway * 0.4, -33), 6.2, flame_h, Palette.LANTERN_EMBER)
	_flame(Vector2(sway * 0.7, -33), 3.8, flame_h * 0.78, Palette.LANTERN_FLAME)
	_flame(Vector2(sway, -33), 2.0, flame_h * 0.5, Palette.LANTERN_CORE)
	# Jeruji vertikal tipis di depan api.
	draw_rect(Rect2(-1, -45, 2, 12), Palette.STONE_CARVED)
	# Atap bata + puncak emas.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, -48), Vector2(13, -48), Vector2(7, -56), Vector2(-7, -56)]),
		Palette.BRICK_DARK)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, -48), Vector2(0, -48), Vector2(-3.5, -56), Vector2(-7, -56)]),
		Palette.BRICK)
	draw_circle(Vector2(0, -58), 2.5, Palette.GOLD_BRIGHT)


## Api tetesan: alas lebar di `base`, ujung meruncing ke atas.
func _flame(base: Vector2, half_w: float, height: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-half_w, 0), base + Vector2(half_w, 0),
		base + Vector2(half_w * 0.45, -height * 0.55),
		base + Vector2(0, -height),
		base + Vector2(-half_w * 0.45, -height * 0.55)]), color)
