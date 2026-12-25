extends Control
## Alur layar: Login/Register -> Pilih/Buat Karakter -> World + Chat + HUD.
## UI dibangun dari kode agar scene tetap sederhana dan mudah diubah.

const ApiScript := preload("res://scripts/api.gd")
const NetScript := preload("res://scripts/net.gd")
const WorldScript := preload("res://scripts/world.gd")
const CLASSES := ["pendekar", "dukun", "pemburu"]

var api: Node
var net: Node
var token := ""
var username := ""
var characters: Array = []
var selected_character: Dictionary = {}

var auth_panel: PanelContainer
var char_panel: PanelContainer
var game_ui: Control
var status_label: Label
var char_status: Label
var char_list: VBoxContainer
var username_input: LineEdit
var email_input: LineEdit
var password_input: LineEdit
var char_name_input: LineEdit
var class_option: OptionButton
var hud_label: Label
var chat_log: RichTextLabel
var chat_input: LineEdit
var world: Node2D

func _ready() -> void:
	api = ApiScript.new()
	add_child(api)
	net = NetScript.new()
	add_child(net)
	net.welcome.connect(_on_welcome)
	net.chat_received.connect(_on_chat)
	net.system_message.connect(func(text: String) -> void: _add_chat("[Sistem] " + text))
	net.disconnected.connect(func() -> void: _add_chat("[Sistem] Koneksi terputus."))
	_build_auth_ui()
	_build_char_ui()
	_build_game_ui()
	_show_only(auth_panel)

# ---------- pembangunan UI ----------
func _center_panel() -> PanelContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.custom_minimum_size.x = 340
	margin.add_child(vbox)
	panel.set_meta("vbox", vbox)
	panel.set_meta("center", center)
	return panel

func _title(vbox: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 28)
	vbox.add_child(label)

func _make_input(vbox: VBoxContainer, placeholder: String, secret: bool = false) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.secret = secret
	edit.custom_minimum_size.y = 40
	vbox.add_child(edit)
	return edit

func _button(vbox: VBoxContainer, text: String, callable: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 44
	button.pressed.connect(callable)
	vbox.add_child(button)
	return button

func _build_auth_ui() -> void:
	auth_panel = _center_panel()
	var vbox: VBoxContainer = auth_panel.get_meta("vbox")
	_title(vbox, "Mystic Nusa MMORPG")
	username_input = _make_input(vbox, "Username")
	email_input = _make_input(vbox, "Email (hanya untuk register)")
	password_input = _make_input(vbox, "Password", true)
	_button(vbox, "Login", _on_login)
	_button(vbox, "Register", _on_register)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(status_label)

func _build_char_ui() -> void:
	char_panel = _center_panel()
	var vbox: VBoxContainer = char_panel.get_meta("vbox")
	_title(vbox, "Pilih Karakter")
	char_list = VBoxContainer.new()
	char_list.add_theme_constant_override("separation", 8)
	vbox.add_child(char_list)
	var sep := HSeparator.new()
	vbox.add_child(sep)
	char_name_input = _make_input(vbox, "Nama karakter baru")
	class_option = OptionButton.new()
	for cls in CLASSES:
		class_option.add_item(cls.capitalize())
	class_option.custom_minimum_size.y = 40
	vbox.add_child(class_option)
	_button(vbox, "Buat Karakter", _on_create_character)
	char_status = Label.new()
	char_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(char_status)

func _build_game_ui() -> void:
	game_ui = Control.new()
	game_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	game_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(game_ui)
	hud_label = Label.new()
	hud_label.position = Vector2(14, 10)
	hud_label.add_theme_font_size_override("font_size", 18)
	hud_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud_label.add_theme_constant_override("shadow_offset_x", 2)
	hud_label.add_theme_constant_override("shadow_offset_y", 2)
	game_ui.add_child(hud_label)
	var chat_box := VBoxContainer.new()
	chat_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	chat_box.position = Vector2(14, -210)
	chat_box.custom_minimum_size = Vector2(430, 196)
	game_ui.add_child(chat_box)
	chat_log = RichTextLabel.new()
	chat_log.custom_minimum_size.y = 150
	chat_log.scroll_following = true
	chat_log.bbcode_enabled = false
	chat_box.add_child(chat_log)
	var row := HBoxContainer.new()
	chat_box.add_child(row)
	chat_input = LineEdit.new()
	chat_input.placeholder_text = "Ketik chat, Enter untuk kirim..."
	chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_input.text_submitted.connect(func(_t: String) -> void: _on_send_chat())
	row.add_child(chat_input)
	var send := Button.new()
	send.text = "Kirim"
	send.pressed.connect(_on_send_chat)
	row.add_child(send)

func _show_only(panel: PanelContainer) -> void:
	for p in [auth_panel, char_panel]:
		(p.get_meta("center") as Control).visible = p == panel
	game_ui.visible = panel == null

# ---------- auth ----------
func _on_register() -> void:
	status_label.text = "Mendaftar..."
	var res: Dictionary = await api.register(username_input.text.strip_edges(),
		email_input.text.strip_edges(), password_input.text)
	_handle_auth_result(res)

func _on_login() -> void:
	status_label.text = "Login..."
	var res: Dictionary = await api.login(username_input.text.strip_edges(), password_input.text)
	_handle_auth_result(res)

func _handle_auth_result(res: Dictionary) -> void:
	if int(res.status) >= 200 and int(res.status) < 300:
		token = str(res.json.get("token", ""))
		username = str(res.json.get("user", {}).get("username", ""))
		await _refresh_characters()
		_show_only(char_panel)
	else:
		status_label.text = str(res.json.get("error", "Gagal (status %d). Server jalan?" % int(res.status)))

# ---------- karakter ----------
func _refresh_characters() -> void:
	var res: Dictionary = await api.list_characters(token)
	characters = res.json.get("characters", []) if int(res.status) == 200 else []
	for child in char_list.get_children():
		child.queue_free()
	if characters.is_empty():
		var label := Label.new()
		label.text = "Belum ada karakter. Buat di bawah ini."
		char_list.add_child(label)
	for c in characters:
		var button := Button.new()
		button.custom_minimum_size.y = 48
		button.text = "%s — %s Lv.%d (HP %d/%d)" % [c["name"], str(c["class"]).capitalize(),
			int(c["level"]), int(c["hp"]), int(c["max_hp"])]
		var captured: Dictionary = c
		button.pressed.connect(func() -> void: _enter_world(captured))
		char_list.add_child(button)

func _on_create_character() -> void:
	char_status.text = "Membuat karakter..."
	var res: Dictionary = await api.create_character(token,
		char_name_input.text.strip_edges(), CLASSES[class_option.selected])
	if int(res.status) == 201:
		char_status.text = "Karakter dibuat. Klik namanya untuk masuk dunia."
		char_name_input.text = ""
		await _refresh_characters()
	else:
		char_status.text = str(res.json.get("error", "Gagal membuat karakter."))

# ---------- world & chat ----------
func _enter_world(character: Dictionary) -> void:
	selected_character = character
	_show_only(null)
	hud_label.text = "%s — %s Lv.%d   HP %d/%d   (WASD/panah/ketuk untuk gerak)" % [
		character["name"], str(character["class"]).capitalize(), int(character["level"]),
		int(character["hp"]), int(character["max_hp"])]
	_add_chat("[Sistem] Menyambung ke dunia...")
	net.connect_to_server(token, int(character["id"]))

func _on_welcome(data: Dictionary) -> void:
	if world:
		world.queue_free()
	world = WorldScript.new()
	add_child(world)
	move_child(world, 0)
	world.setup(net, data)
	_add_chat("[Sistem] Selamat datang di Mystic Nusa, %s!" % selected_character.get("name", ""))

func _on_chat(char_name: String, text: String) -> void:
	_add_chat("%s: %s" % [char_name, text])

func _add_chat(line: String) -> void:
	if chat_log:
		chat_log.append_text(line + "\n")

func _on_send_chat() -> void:
	var text := chat_input.text.strip_edges()
	if text == "":
		return
	net.send_chat(text)
	chat_input.text = ""
	chat_input.grab_focus()
