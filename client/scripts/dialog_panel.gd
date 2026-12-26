extends PanelContainer
## Panel dialog NPC navy-emas (D01-H14): portrait pixel berbingkai emas,
## nama + peran, teks mesin-ketik (klik panel untuk tampil penuh), dan
## tombol pilihan bernomor dari server (klik atau tombol 1-9, Esc tutup).
## Pilihan diteruskan ke main lewat sinyal; server yang memutuskan
## kelanjutannya (dialog baru / dialog_close) agar tetap authoritative.

signal choice_selected(choice_id: String)
signal closed

const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")
const NpcPortraitScript := preload("res://scripts/npc_portrait.gd")
const CHARS_PER_SEC := 70.0

var _portrait: Control
var _name_label: Label
var _role_label: Label
var _text_label: Label
var _choices_box: VBoxContainer
var _hint_label: Label
var _full_text := ""
var _revealed := 0.0
var _choice_ids: Array = []


func _init() -> void:
	visible = false
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	margin.add_child(row)
	# portrait berbingkai emas
	var frame := PanelContainer.new()
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Palette.NAVY_ABYSS
	frame_style.border_color = Palette.GOLD
	frame_style.set_border_width_all(2)
	frame_style.set_corner_radius_all(0)
	frame_style.set_content_margin_all(4)
	frame.add_theme_stylebox_override("panel", frame_style)
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(frame)
	_portrait = NpcPortraitScript.new("tetua_wirya", 3)
	frame.add_child(_portrait)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(vbox)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	vbox.add_child(name_row)
	_name_label = Label.new()
	_name_label.add_theme_font_override("font", UiThemeScript.title_font(700))
	_name_label.add_theme_font_size_override("font_size", 26)
	_name_label.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	_name_label.mouse_filter = MOUSE_FILTER_IGNORE
	name_row.add_child(_name_label)
	_role_label = Label.new()
	_role_label.size_flags_vertical = Control.SIZE_SHRINK_END
	_role_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_role_label.add_theme_font_size_override("font_size", 14)
	_role_label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	_role_label.mouse_filter = MOUSE_FILTER_IGNORE
	name_row.add_child(_role_label)
	var sep := HSeparator.new()
	vbox.add_child(sep)
	_text_label = Label.new()
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.custom_minimum_size.y = 64
	_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_label.add_theme_font_size_override("font_size", 17)
	_text_label.add_theme_color_override("font_color", Palette.TEXT_PARCHMENT)
	_text_label.mouse_filter = MOUSE_FILTER_IGNORE
	vbox.add_child(_text_label)
	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_choices_box)
	_hint_label = Label.new()
	_hint_label.text = "Klik teks untuk tampil penuh • 1–9 pilih • Esc tutup"
	_hint_label.add_theme_font_size_override("font_size", 12)
	_hint_label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	_hint_label.mouse_filter = MOUSE_FILTER_IGNORE
	vbox.add_child(_hint_label)


func show_dialog(data: Dictionary) -> void:
	_portrait.npc_id = str(data.get("npcId", "tetua_wirya"))
	_name_label.text = str(data.get("name", "NPC"))
	_role_label.text = str(data.get("role", ""))
	_full_text = str(data.get("text", ""))
	_text_label.text = _full_text
	_revealed = 0.0
	_text_label.visible_characters = 0
	# tombol pilihan dari server; tanpa pilihan -> satu tombol Tutup
	for child in _choices_box.get_children():
		_choices_box.remove_child(child)
		child.queue_free()
	_choice_ids.clear()
	var choices: Array = data.get("choices", [])
	if choices.is_empty():
		choices = [{"id": "close", "label": "Tutup"}]
	for i in choices.size():
		var choice: Dictionary = choices[i]
		var choice_id := str(choice.get("id", "close"))
		_choice_ids.append(choice_id)
		var button := Button.new()
		button.text = "%d.  %s" % [i + 1, str(choice.get("label", "..."))]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 38
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func() -> void: _pick(choice_id))
		_choices_box.add_child(button)
	_choices_box.visible = false
	visible = true
	set_process(true)


func hide_dialog() -> void:
	visible = false
	set_process(false)


func is_typing() -> bool:
	return _revealed < float(_full_text.length())


func complete_text() -> void:
	_revealed = float(_full_text.length())
	_text_label.visible_characters = -1
	_choices_box.visible = true


func _process(delta: float) -> void:
	if not visible or not is_typing():
		return
	_revealed = minf(_revealed + CHARS_PER_SEC * delta, float(_full_text.length()))
	_text_label.visible_characters = int(_revealed)
	if not is_typing():
		complete_text()


func _pick(choice_id: String) -> void:
	if is_typing():
		complete_text()
		return
	choice_selected.emit(choice_id)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT and is_typing():
		complete_text()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey) or not event.pressed \
			or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		hide_dialog()
		closed.emit()
		if get_viewport():
			get_viewport().set_input_as_handled()
	elif event.keycode >= KEY_1 and event.keycode <= KEY_9:
		var idx := int(event.keycode - KEY_1)
		if idx < _choice_ids.size():
			_pick(str(_choice_ids[idx]))
			if get_viewport():
				get_viewport().set_input_as_handled()
