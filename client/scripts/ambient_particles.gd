extends Node2D
## Partikel ambient dunia (D01-H19): debu emas melayang di seluruh
## peta + kunang-kunang berdenyut di kolam/hutan/reruntuhan/alun-alun.
## Murni visual client (tidak authoritative, tidak dikirim ke server),
## posisi deterministik seed tetap agar semua client melihat sebaran
## yang sama. Gerak = hanyut angin + jumlah sinus (bukan acak per
## frame yang bergetar), denyut kunang-kunang lambat (periode
## 3,5–7 detik, jauh di bawah batas fotosensitivitas). Blend aditif
## agar partikel menyala melawan senja biru CanvasModulate (D01-H18)
## tanpa mencuci warna tanah. Semua warna dari palette.gd.

const Palette := preload("res://scripts/palette.gd")

const DUST_COUNT := 110
const FIREFLY_COUNT := 44
## Gugus kunang-kunang: [pusat, radius sebar, bobot jumlah].
const FIREFLY_CLUSTERS: Array = [
	[Vector2(300, 300), 150.0, 10], # tepi kolam
	[Vector2(500, 180), 260.0, 10], # hutan utara
	[Vector2(1150, 220), 240.0, 10], # hutan timur
	[Vector2(1280, 950), 220.0, 8], # reruntuhan tenggara
	[Vector2(800, 600), 270.0, 6], # taman alun-alun
]

var _world_size := Vector2(1600, 1200)
var _dust: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _t := 0.0


func setup(world_size: Vector2) -> void:
	_world_size = world_size


func _ready() -> void:
	z_index = 6 # di atas tanah/lentera/karakter, di bawah teks melayang (50)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261226 + 19
	for i in DUST_COUNT:
		_dust.append({
			"base": Vector2(rng.randf_range(0, _world_size.x),
				rng.randf_range(0, _world_size.y)),
			"wind": Vector2(rng.randf_range(5.0, 13.0),
				rng.randf_range(-2.5, 1.0)),
			"bob_amp": rng.randf_range(4.0, 11.0),
			"bob_speed": rng.randf_range(0.35, 0.8),
			"phase": rng.randf_range(0.0, TAU),
			"radius": rng.randf_range(1.6, 3.2),
			"twinkle_speed": rng.randf_range(0.5, 1.4),
		})
	# Kunang-kunang dibagi ke gugus sesuai bobot, jangkar di dalam
	# radius gugus (akar kuadrat agar sebaran merata, bukan menumpuk
	# di pusat), lalu mengembara Lissajous mengelilingi jangkarnya.
	var cluster_of: Array[int] = []
	for c in FIREFLY_CLUSTERS.size():
		for n in int(FIREFLY_CLUSTERS[c][2]):
			cluster_of.append(c)
	for i in FIREFLY_COUNT:
		var cluster: Array = FIREFLY_CLUSTERS[cluster_of[i % cluster_of.size()]]
		var angle := rng.randf_range(0.0, TAU)
		var dist := sqrt(rng.randf()) * float(cluster[1])
		var anchor: Vector2 = (cluster[0] as Vector2) \
			+ Vector2(cos(angle), sin(angle)) * dist
		anchor = anchor.clamp(Vector2(24, 24), _world_size - Vector2(24, 24))
		_fireflies.append({
			"anchor": anchor,
			"wander": Vector2(rng.randf_range(16.0, 42.0),
				rng.randf_range(10.0, 28.0)),
			"wander_speed": Vector2(rng.randf_range(0.16, 0.34),
				rng.randf_range(0.21, 0.41)),
			"phase": rng.randf_range(0.0, TAU),
			"pulse_period": rng.randf_range(3.5, 7.0),
			"pulse_phase": rng.randf_range(0.0, TAU),
		})


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## Posisi debu ke-i pada waktu t: hanyut angin membungkus tepi dunia
## (wrap) + goyangan sinus vertikal. Dipakai _draw dan uji headless.
func dust_position_at(i: int, t: float) -> Vector2:
	var d := _dust[i]
	var p: Vector2 = d["base"] + (d["wind"] as Vector2) * t
	p.x = fposmod(p.x, _world_size.x)
	p.y = fposmod(p.y, _world_size.y)
	p.y += sin(t * float(d["bob_speed"]) + float(d["phase"])) \
		* float(d["bob_amp"])
	return p


## Alpha kedip debu ke-i pada waktu t, selalu dalam 0,18..0,85.
func dust_alpha_at(i: int, t: float) -> float:
	var d := _dust[i]
	var tw := 0.5 + 0.5 * sin(t * float(d["twinkle_speed"]) * TAU * 0.5
		+ float(d["phase"]) * 2.0)
	return lerpf(0.30, 1.0, tw * tw)


## Posisi kunang-kunang ke-i pada waktu t (Lissajous dari jangkar).
func firefly_position_at(i: int, t: float) -> Vector2:
	var f := _fireflies[i]
	var speed: Vector2 = f["wander_speed"]
	var wander: Vector2 = f["wander"]
	return (f["anchor"] as Vector2) + Vector2(
		sin(t * speed.x * TAU * 0.5 + float(f["phase"])) * wander.x,
		sin(t * speed.y * TAU * 0.5 + float(f["phase"]) * 1.7) * wander.y)


## Denyut cahaya kunang-kunang ke-i pada waktu t, 0..1 (kuadrat
## sinus: terang singkat, redup lama — seperti kunang-kunang asli).
func firefly_pulse_at(i: int, t: float) -> float:
	var f := _fireflies[i]
	var s := 0.5 + 0.5 * sin(t * TAU / float(f["pulse_period"])
		+ float(f["pulse_phase"]))
	return s * s


func _draw() -> void:
	# Debu emas: halo tipis + inti; yang sedang paling terang
	# mendapat kilau salib kecil (sparkle) 4 arah.
	for i in _dust.size():
		var p := dust_position_at(i, _t)
		var alpha := dust_alpha_at(i, _t)
		var r := float(_dust[i]["radius"])
		draw_circle(p, r * 3.0, Color(Palette.GOLD, alpha * 0.22))
		draw_circle(p, r, Color(Palette.GOLD_PALE, alpha))
		if alpha > 0.82:
			var arm := r * 3.2 * (alpha - 0.82) / 0.18
			var spark := Color(Palette.GOLD_BRIGHT, (alpha - 0.82) * 2.6)
			draw_line(p + Vector2(-arm, 0), p + Vector2(arm, 0), spark, 1.0)
			draw_line(p + Vector2(0, -arm), p + Vector2(0, arm), spark, 1.0)
	# Kunang-kunang: halo hijau-emas berlapis mengikuti denyut,
	# inti memutih (LANTERN_CORE) saat denyut puncak.
	for i in _fireflies.size():
		var pulse := firefly_pulse_at(i, _t)
		if pulse < 0.02:
			continue
		var p := firefly_position_at(i, _t)
		draw_circle(p, 5.0 + 6.0 * pulse,
			Color(Palette.LEAF_HIGHLIGHT, pulse * 0.16))
		draw_circle(p, 3.0 + 2.0 * pulse,
			Color(Palette.LEAF_HIGHLIGHT, pulse * 0.45))
		draw_circle(p, 2.2,
			Color(Palette.LEAF_HIGHLIGHT.lerp(Palette.LANTERN_CORE, pulse),
				0.25 + 0.75 * pulse))
