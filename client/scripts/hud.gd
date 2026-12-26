extends PanelContainer
## Kartu HUD pemain (D01-H11): portrait kelas berbingkai emas, nama + badge
## level, bar HP/MP/XP berangka, dan gold berikon koin. Menggantikan label
## teks + bar XP polos lama. Semua warna dari palette.gd; panel memakai
## theme navy-emas (ui_theme.gd) dari game_ui. MP authoritative dari server
## (basis per kelas +6/level, regen 5/detik; konsumsi skill menyusul).

const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")
const ClassPortraitScript := preload("res://scripts/class_portrait.gd")

var _portrait: Control
var _name_label: Label
var _level_label: Label
var _class_label: Label
var _gold_label: Label
var _bars: Dictionary = {} # "hp"/"mp"/"xp" -> {bar, label, fill, dark, tween}

class CoinIcon:
	extends Control
	func _init() -> void:
		custom_minimum_size = Vector2(18, 18)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var c := size * 0.5
		draw_circle(c, 8.0, Palette.GOLD_BRONZE)
		draw_circle(c, 7.0, Palette.GOLD)
		draw_circle(c, 5.0, Palette.GOLD_BRIGHT)
		# belah ketupat kawung mini di tengah koin
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(0, -3.5), c + Vector2(3.5, 0),
			c + Vector2(0, 3.5), c + Vector2(-3.5, 0)]), Palette.GOLD_DEEP)
		draw_circle(c + Vector2(-2.5, -2.5), 1.2, Palette.GOLD_PALE)

func _init() -> void:
	position = Vector2(12, 12)
	mouse_filter = MOUSE_FILTER_IGNORE
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	add_child(margin)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	margin.add_child(hbox)
	# kolom kiri: portrait berbingkai + gold
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	hbox.add_child(left)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _flat(Palette.NAVY_PANEL_2, Palette.GOLD, 2))
	left.add_child(frame)
	_portrait = ClassPortraitScript.new("pendekar", 2)
	frame.add_child(_portrait)
	var gold_row := HBoxContainer.new()
	gold_row.add_theme_constant_override("separation", 5)
	gold_row.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(gold_row)
	gold_row.add_child(CoinIcon.new())
	_gold_label = Label.new()
	_gold_label.text = "0"
	_gold_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_gold_label.add_theme_font_size_override("font_size", 16)
	_gold_label.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	gold_row.add_child(_gold_label)
	# kolom kanan: nama/badge, kelas, tiga bar
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 4)
	right.custom_minimum_size.x = 232
	hbox.add_child(right)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	right.add_child(name_row)
	_name_label = Label.new()
	_name_label.text = "?"
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_name_label.add_theme_font_size_override("font_size", 19)
	_name_label.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	name_row.add_child(_name_label)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", _flat(Palette.GOLD, Palette.GOLD_BRONZE, 1))
	name_row.add_child(badge)
	_level_label = Label.new()
	_level_label.text = "Lv.1"
	_level_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_level_label.add_theme_font_size_override("font_size", 14)
	_level_label.add_theme_color_override("font_color", Palette.NAVY_LINE)
	badge.add_child(_level_label)
	_class_label = Label.new()
	_class_label.add_theme_font_size_override("font_size", 13)
	_class_label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	right.add_child(_class_label)
	_make_bar(right, "hp", Palette.HP, Palette.HP_DARK, 19)
	_make_bar(right, "mp", Palette.MP, Palette.MP_DARK, 15)
	_make_bar(right, "xp", Palette.XP, Palette.XP_DARK, 13)
	_ignore_mouse(self)

func _flat(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(0)
	style.set_content_margin_all(3)
	return style

func _make_bar(parent: VBoxContainer, key: String, fill: Color, dark: Color, height: int) -> void:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(232, height)
	bar.min_value = 0
	bar.max_value = 1
	bar.value = 0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _flat(Palette.NAVY_ABYSS, Palette.GOLD_BRONZE, 1))
	bar.add_theme_stylebox_override("fill", _flat(fill, dark, 1))
	parent.add_child(bar)
	var label := Label.new()
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	label.add_theme_font_size_override("font_size", 12 if height >= 15 else 11)
	label.add_theme_color_override("font_color", Palette.TEXT_PARCHMENT)
	label.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	# Outline navy: angka bar di atas fill terang (HP/MP/XP) kontrasnya
	# hanya ~3,6:1 tanpa outline (audit D01-H21).
	label.add_theme_color_override("font_outline_color", Palette.NAVY_LINE)
	label.add_theme_constant_override("outline_size", 4)
	bar.add_child(label)
	_bars[key] = {"bar": bar, "label": label, "fill": fill, "dark": dark, "tween": null}

func _ignore_mouse(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)

func _set_bar(key: String, tag: String, value: int, maximum: int, danger: bool = false) -> void:
	var entry: Dictionary = _bars[key]
	var bar: ProgressBar = entry["bar"]
	bar.max_value = maxi(maximum, 1)
	var fill: Color = Palette.DANGER if danger else entry["fill"]
	bar.add_theme_stylebox_override("fill", _flat(fill, entry["dark"], 1))
	(entry["label"] as Label).text = "%s %d/%d" % [tag, value, maximum]
	if entry["tween"]:
		(entry["tween"] as Tween).kill()
	var tween := create_tween()
	tween.tween_property(bar, "value", float(value), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	entry["tween"] = tween

func set_stats(stats: Dictionary, fallback_name: String, fallback_class: String) -> void:
	var cls := str(stats.get("class", fallback_class))
	if cls != "" and _portrait.cls != cls:
		_portrait.cls = cls
	_name_label.text = str(stats.get("name", fallback_name))
	_level_label.text = "Lv.%d" % int(stats.get("level", 1))
	_class_label.text = cls.capitalize()
	var hp := int(stats.get("hp", 0))
	var max_hp := maxi(int(stats.get("max_hp", 1)), 1)
	_set_bar("hp", "HP", hp, max_hp, hp * 4 <= max_hp) # <=25%: merah bahaya
	_set_bar("mp", "MP", int(stats.get("mp", 0)), maxi(int(stats.get("max_mp", 1)), 1))
	_set_bar("xp", "XP", int(stats.get("xp", 0)), maxi(int(stats.get("xp_next", 60)), 1))
	_gold_label.text = str(int(stats.get("gold", 0)))
