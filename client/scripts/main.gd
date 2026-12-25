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
var xp_bar: ProgressBar
var quest_label: Label
var target_label: Label
var potion_button: Button
var dialog_panel: PanelContainer
var dialog_title: Label
var dialog_text: Label
var banner_label: Label
var chat_box: VBoxContainer
var chat_log: RichTextLabel
var chat_input: LineEdit
var world: Node2D
var ui_layer: CanvasLayer
var stats: Dictionary = {}
var quest: Dictionary = {}

func _ready() -> void:
	api = ApiScript.new()
	add_child(api)
	net = NetScript.new()
	add_child(net)
	net.welcome.connect(_on_welcome)
	net.chat_received.connect(_on_chat)
	net.player_stats.connect(_on_player_stats)
	net.quest_update.connect(_on_quest_update)
	net.dialog.connect(_on_dialog)
	net.enemy_died.connect(func(d: Dictionary) -> void:
		_add_chat("[Sistem] %s kalah! +%d XP, +%d gold." % [
			str(d.get("kind", "musuh")).capitalize(), int(d.get("xp", 0)), int(d.get("gold", 0))]))
	net.player_died.connect(func(d: Dictionary) -> void:
		if int(d.get("characterId", 0)) == int(selected_character.get("id", -1)):
			_show_banner("Kamu tumbang... bangun di alun-alun (-%d gold)" % int(d.get("goldLost", 0))))
	net.attack_rejected.connect(func(reason: String) -> void:
		if reason == "di luar jangkauan":
			_add_chat("[Sistem] Target di luar jangkauan — dekati dulu."))
	net.system_message.connect(func(text: String) -> void: _add_chat("[Sistem] " + text))
	net.disconnected.connect(func() -> void: _add_chat("[Sistem] Koneksi terputus."))
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	_build_auth_ui()
	_build_char_ui()
	_build_game_ui()
	_show_only(auth_panel)
	# Mode screenshot untuk README: render tampilan game sebenarnya dengan
	# data contoh (tanpa server). Contoh:
	#   godot --path client -- --shot=world --out=/tmp/world.png
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_run_screenshot(arg.trim_prefix("--shot="))
			break

func _run_screenshot(shot: String) -> void:
	var out := "/tmp/mystic-shot.png"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	if shot == "login":
		username_input.text = "arka_pendekar"
		password_input.text = "rahasia123"
		status_label.text = "Masuk untuk melanjutkan petualanganmu di Nusantara."
	else:
		selected_character = {"id": 1, "name": "Arka", "class": "pendekar"}
		_show_only(null)
		var self_pos := Vector2(800, 600)
		if shot == "world" or shot == "combat":
			self_pos = Vector2(1080, 330)
		var welcome := {
			"self": {"characterId": 1, "name": "Arka", "class": "pendekar", "level": 3,
				"xp": 84, "xp_next": 180, "hp": 118, "max_hp": 164, "gold": 237,
				"potions": 2, "x": self_pos.x, "y": self_pos.y, "dir": "right"},
			"players": [{"characterId": 2, "name": "Sinta", "class": "dukun", "level": 2,
				"hp": 90, "max_hp": 102, "x": self_pos.x - 120, "y": self_pos.y + 46, "dir": "right"}],
			"enemies": [
				{"id": "e2", "kind": "tuyul", "name": "Tuyul", "x": 1150, "y": 250, "hp": 21, "max_hp": 36, "state": "chase"},
				{"id": "e9", "kind": "macan", "name": "Macan Kumbang", "x": 1240, "y": 380, "hp": 57, "max_hp": 85, "state": "chase"},
				{"id": "e5", "kind": "hantu", "name": "Hantu", "x": 980, "y": 210, "hp": 55, "max_hp": 55, "state": "wander"},
				{"id": "e3", "kind": "tuyul", "name": "Tuyul", "x": 900, "y": 420, "hp": 36, "max_hp": 36, "state": "idle"},
			],
			"npcs": [{"id": "tetua_wirya", "name": "Tetua Wirya", "x": 884, "y": 532}],
			"quest": {"id": "tetua_pusaka", "title": "Gangguan di Hutan Desa", "stage": 1,
				"progress": 3, "need": 5, "status": "active",
				"label": "Kalahkan 5 Tuyul di hutan"},
		}
		if shot == "dialog":
			welcome["self"]["x"] = 820
			welcome["self"]["y"] = 560
			welcome["enemies"] = []
			welcome["quest"] = {"id": "tetua_pusaka", "title": "Gangguan di Hutan Desa",
				"stage": 1, "progress": 5, "need": 5, "status": "ready",
				"label": "Lapor ke Tetua Wirya"}
		_on_welcome(welcome)
		chat_log.clear()
		_add_chat("Sinta: hati-hati, macan di sebelah timur!")
		_add_chat("Arka: siap, tuyulnya tinggal dua lagi.")
		if shot == "combat":
			var macan: Node2D = world.enemies.get("e9")
			if macan:
				world._select(macan)
				world.self_entity.position = Vector2(1180, 372)
				world.camera.position = world.self_entity.position
				world.self_entity.flash_attack()
				macan.on_hit(57)
				macan.on_attack()
				world._float_text(macan.position + Vector2(0, -44), "24!", Color(1, 0.55, 0.2), 26)
				world._float_text(world.self_entity.position + Vector2(0, -44), "-11", Color(1, 0.35, 0.3), 18)
		if shot == "dialog":
			_on_dialog({"name": "Tetua Wirya",
				"text": "Kerja bagus! Ini 50 gold dan 1 potion. Tapi Macan Kumbang masih mengancam — kalahkan 3 ekor, Nak.",
				"quest": welcome["quest"]})
	for i in 40:
		await get_tree().process_frame
		if shot == "combat" and i == 30 and world:
			var macan2: Node2D = world.enemies.get("e9")
			if macan2:
				world.self_entity.flash_attack()
				macan2.on_hit(57)
				world._float_text(macan2.position + Vector2(0, -44), "24!", Color(1, 0.55, 0.2), 26)
				world._float_text(world.self_entity.position + Vector2(0, -44), "-11", Color(1, 0.35, 0.3), 18)
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(out)
	print("[screenshot] ", shot, " -> ", out, " err=", err, " size=", image.get_size())
	get_tree().quit()

# ---------- pembangunan UI ----------
func _center_panel() -> PanelContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(center)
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
	ui_layer.add_child(game_ui)
	hud_label = Label.new()
	hud_label.position = Vector2(14, 10)
	hud_label.add_theme_font_size_override("font_size", 18)
	hud_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud_label.add_theme_constant_override("shadow_offset_x", 2)
	hud_label.add_theme_constant_override("shadow_offset_y", 2)
	game_ui.add_child(hud_label)
	xp_bar = ProgressBar.new()
	xp_bar.position = Vector2(14, 42)
	xp_bar.custom_minimum_size = Vector2(300, 16)
	xp_bar.size = Vector2(300, 16)
	xp_bar.min_value = 0
	xp_bar.max_value = 60
	xp_bar.value = 0
	xp_bar.show_percentage = false
	var xp_bg := StyleBoxFlat.new()
	xp_bg.bg_color = Color(0, 0, 0, 0.55)
	xp_bg.corner_radius_top_left = 4
	xp_bg.corner_radius_bottom_left = 4
	xp_bg.corner_radius_top_right = 4
	xp_bg.corner_radius_bottom_right = 4
	var xp_fill := StyleBoxFlat.new()
	xp_fill.bg_color = Color(0.55, 0.4, 0.95)
	xp_fill.corner_radius_top_left = 4
	xp_fill.corner_radius_bottom_left = 4
	xp_fill.corner_radius_top_right = 4
	xp_fill.corner_radius_bottom_right = 4
	xp_bar.add_theme_stylebox_override("background", xp_bg)
	xp_bar.add_theme_stylebox_override("fill", xp_fill)
	game_ui.add_child(xp_bar)
	# quest tracker kanan atas
	var quest_panel := PanelContainer.new()
	quest_panel.anchor_left = 1.0
	quest_panel.anchor_right = 1.0
	quest_panel.offset_left = -330
	quest_panel.offset_right = -14
	quest_panel.offset_top = 12
	game_ui.add_child(quest_panel)
	quest_label = Label.new()
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_label.add_theme_font_size_override("font_size", 16)
	quest_panel.add_child(quest_label)
	target_label = Label.new()
	target_label.anchor_left = 0.5
	target_label.anchor_right = 0.5
	target_label.offset_left = -160
	target_label.offset_right = 160
	target_label.offset_top = 12
	target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_label.add_theme_font_size_override("font_size", 18)
	target_label.add_theme_color_override("font_color", Color(1, 0.6, 0.5))
	target_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	target_label.add_theme_constant_override("shadow_offset_x", 2)
	target_label.add_theme_constant_override("shadow_offset_y", 2)
	game_ui.add_child(target_label)
	# tombol aksi kanan bawah (sentuh/mobile + klik)
	var attack_button := Button.new()
	attack_button.text = "SERANG"
	attack_button.anchor_left = 1.0
	attack_button.anchor_top = 1.0
	attack_button.anchor_right = 1.0
	attack_button.anchor_bottom = 1.0
	attack_button.offset_left = -128
	attack_button.offset_top = -128
	attack_button.offset_right = -16
	attack_button.offset_bottom = -16
	attack_button.add_theme_font_size_override("font_size", 20)
	attack_button.pressed.connect(func() -> void:
		if world:
			world.attack_pressed())
	game_ui.add_child(attack_button)
	potion_button = Button.new()
	potion_button.text = "Potion (1)"
	potion_button.anchor_left = 1.0
	potion_button.anchor_top = 1.0
	potion_button.anchor_right = 1.0
	potion_button.anchor_bottom = 1.0
	potion_button.offset_left = -262
	potion_button.offset_top = -84
	potion_button.offset_right = -140
	potion_button.offset_bottom = -20
	potion_button.add_theme_font_size_override("font_size", 17)
	potion_button.pressed.connect(func() -> void: net.send_use_potion())
	game_ui.add_child(potion_button)
	# panel dialog NPC bawah tengah
	dialog_panel = PanelContainer.new()
	dialog_panel.anchor_left = 0.5
	dialog_panel.anchor_top = 1.0
	dialog_panel.anchor_right = 0.5
	dialog_panel.anchor_bottom = 1.0
	dialog_panel.offset_left = -320
	dialog_panel.offset_right = 320
	dialog_panel.offset_top = -210
	dialog_panel.offset_bottom = -14
	dialog_panel.visible = false
	game_ui.add_child(dialog_panel)
	var dialog_margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		dialog_margin.add_theme_constant_override("margin_" + side, 16)
	dialog_panel.add_child(dialog_margin)
	var dialog_vbox := VBoxContainer.new()
	dialog_vbox.add_theme_constant_override("separation", 8)
	dialog_margin.add_child(dialog_vbox)
	dialog_title = Label.new()
	dialog_title.add_theme_font_size_override("font_size", 20)
	dialog_title.add_theme_color_override("font_color", Color(1, 0.88, 0.5))
	dialog_vbox.add_child(dialog_title)
	dialog_text = Label.new()
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.add_theme_font_size_override("font_size", 17)
	dialog_vbox.add_child(dialog_text)
	var dialog_close := Button.new()
	dialog_close.text = "Tutup"
	dialog_close.custom_minimum_size.y = 40
	dialog_close.pressed.connect(func() -> void:
		dialog_panel.visible = false
		if chat_box:
			chat_box.visible = true)
	dialog_vbox.add_child(dialog_close)
	# banner tengah (level up / tumbang)
	banner_label = Label.new()
	banner_label.anchor_left = 0.5
	banner_label.anchor_top = 0.5
	banner_label.anchor_right = 0.5
	banner_label.anchor_bottom = 0.5
	banner_label.offset_left = -400
	banner_label.offset_right = 400
	banner_label.offset_top = -170
	banner_label.offset_bottom = -120
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.add_theme_font_size_override("font_size", 34)
	banner_label.add_theme_color_override("font_color", Color(1, 0.88, 0.35))
	banner_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	banner_label.add_theme_constant_override("shadow_offset_x", 3)
	banner_label.add_theme_constant_override("shadow_offset_y", 3)
	banner_label.modulate.a = 0.0
	game_ui.add_child(banner_label)
	chat_box = VBoxContainer.new()
	chat_box.anchor_top = 1.0
	chat_box.anchor_bottom = 1.0
	chat_box.offset_left = 14
	chat_box.offset_top = -210
	chat_box.offset_right = 444
	chat_box.offset_bottom = -14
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
	stats = character.duplicate()
	_refresh_hud()
	_add_chat("[Sistem] Menyambung ke dunia...")
	net.connect_to_server(token, int(character["id"]))

const CLASS_RANGE := {"pendekar": 78.0, "dukun": 160.0, "pemburu": 190.0}

func _on_welcome(data: Dictionary) -> void:
	if world:
		world.queue_free()
	world = WorldScript.new()
	add_child(world)
	move_child(world, 0)
	world.attack_range = CLASS_RANGE.get(str(selected_character.get("class", "pendekar")), 78.0)
	world.setup(net, data)
	world.npc_clicked.connect(func(npc_id: String) -> void: net.send_talk_npc(npc_id))
	world.target_changed.connect(func(enemy_name: String) -> void:
		target_label.text = ("Target: " + enemy_name) if enemy_name != "" else "")
	stats = data.get("self", {})
	_refresh_hud()
	_on_quest_update(data.get("quest", {}))
	_add_chat("[Sistem] Selamat datang di Mystic Nusa, %s! Klik Tetua Wirya (!) untuk quest, klik musuh untuk menyerang." % selected_character.get("name", ""))

func _refresh_hud() -> void:
	if stats.is_empty():
		return
	hud_label.text = "%s — %s Lv.%d   HP %d/%d   Gold %d" % [
		str(stats.get("name", selected_character.get("name", "?"))),
		str(stats.get("class", selected_character.get("class", ""))).capitalize(),
		int(stats.get("level", 1)), int(stats.get("hp", 0)), int(stats.get("max_hp", 1)),
		int(stats.get("gold", 0))]
	xp_bar.max_value = maxi(int(stats.get("xp_next", 60)), 1)
	xp_bar.value = int(stats.get("xp", 0))
	potion_button.text = "Potion (%d)" % int(stats.get("potions", 0))

func _on_player_stats(data: Dictionary) -> void:
	for key in data:
		stats[key] = data[key]
	_refresh_hud()
	if world and world.self_entity:
		world.self_entity.hp = int(stats.get("hp", world.self_entity.hp))
		world.self_entity.max_hp = int(stats.get("max_hp", world.self_entity.max_hp))
		world.self_entity.level = int(stats.get("level", world.self_entity.level))
		world.self_entity.queue_redraw()
	if bool(data.get("levelUp", false)):
		_show_banner("NAIK LEVEL %d!" % int(stats.get("level", 1)))
		_add_chat("[Sistem] Naik level %d! HP pulih penuh." % int(stats.get("level", 1)))
	if bool(data.get("healed", false)):
		_add_chat("[Sistem] Potion diminum, HP %d/%d." % [int(stats.get("hp", 0)), int(stats.get("max_hp", 1))])

func _on_quest_update(q: Dictionary) -> void:
	if q.is_empty():
		return
	quest = q
	var line := "Quest: %s\n%s" % [str(q.get("title", "Quest")), str(q.get("label", ""))]
	if str(q.get("status", "")) == "active":
		line += "  (%d/%d)" % [int(q.get("progress", 0)), int(q.get("need", 0))]
	quest_label.text = line

func _on_dialog(data: Dictionary) -> void:
	dialog_title.text = str(data.get("name", "NPC"))
	dialog_text.text = str(data.get("text", ""))
	dialog_panel.visible = true
	if chat_box:
		chat_box.visible = false
	_on_quest_update(data.get("quest", {}))

func _show_banner(text: String) -> void:
	banner_label.text = text
	banner_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(banner_label, "modulate:a", 0.0, 0.8)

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
