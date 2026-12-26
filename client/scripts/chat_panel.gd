extends PanelContainer
## Panel chat navy-emas (D01-H13): satu bingkai theme untuk header
## "CHAT", log, dan baris input (sebelumnya log + input terpisah tanpa
## header). Warna per jenis pesan: [Sistem] emas, nama pemain lain biru,
## nama sendiri hijau; teks pemain di-escape agar tidak bisa menyuntik
## BBCode. Log dibatasi 200 baris. Kirim lewat sinyal `submitted`.

signal submitted(text: String)

const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")
const MAX_LINES := 200

var _log: RichTextLabel
var _input: LineEdit


func _init() -> void:
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)
	var title := Label.new()
	title.text = "CHAT"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", UiThemeScript.title_font(700))
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	header.add_child(title)
	var hint := Label.new()
	hint.text = "Enter untuk kirim"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	header.add_child(hint)
	_log = RichTextLabel.new()
	_log.custom_minimum_size.y = 100
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.scroll_following = true
	_log.bbcode_enabled = true
	_log.selection_enabled = true
	# Cekungan lebih gelap di dalam panel; bingkai luar dari theme panel.
	var log_bg := StyleBoxFlat.new()
	log_bg.bg_color = Color(Palette.NAVY_ABYSS, 0.55)
	log_bg.border_color = Palette.GOLD_BRONZE
	log_bg.set_border_width_all(1)
	log_bg.set_corner_radius_all(0)
	log_bg.content_margin_left = 8
	log_bg.content_margin_right = 8
	log_bg.content_margin_top = 6
	log_bg.content_margin_bottom = 6
	_log.add_theme_stylebox_override("normal", log_bg)
	_log.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	vbox.add_child(_log)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vbox.add_child(row)
	_input = LineEdit.new()
	_input.placeholder_text = "Ketik chat..."
	_input.custom_minimum_size.y = 40
	_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_input.text_submitted.connect(func(_t: String) -> void: _emit_submit())
	row.add_child(_input)
	var send := Button.new()
	send.text = "Kirim"
	send.custom_minimum_size = Vector2(76, 40)
	send.pressed.connect(_emit_submit)
	row.add_child(send)


func _emit_submit() -> void:
	var text := _input.text.strip_edges()
	if text == "":
		return
	_input.text = ""
	_input.grab_focus()
	submitted.emit(text)


func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


func _append(bbcode: String) -> void:
	_log.append_text(bbcode + "\n")
	while _log.get_paragraph_count() > MAX_LINES:
		_log.remove_paragraph(0)


func add_system(text: String) -> void:
	_append("[b][color=#%s][lb]Sistem][/color][/b] [color=#%s]%s[/color]" % [
		Palette.GOLD_BRIGHT.to_html(false), Palette.GOLD_PALE.to_html(false),
		_escape(text)])


func add_player(char_name: String, text: String, is_self: bool) -> void:
	var name_color := Palette.HEAL if is_self else Palette.MP
	_append("[b][color=#%s]%s[/color][/b]: %s" % [
		name_color.to_html(false), _escape(char_name), _escape(text)])


func clear_log() -> void:
	_log.clear()
