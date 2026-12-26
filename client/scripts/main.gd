extends Control
## Alur layar: Login/Register -> Pilih/Buat Karakter -> World + Chat + HUD.
## UI dibangun dari kode agar scene tetap sederhana dan mudah diubah.

const ApiScript := preload("res://scripts/api.gd")
const NetScript := preload("res://scripts/net.gd")
const WorldScript := preload("res://scripts/world.gd")
const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")
const LoginBackgroundScript := preload("res://scripts/login_background.gd")
const ClassPortraitScript := preload("res://scripts/class_portrait.gd")
const HudScript := preload("res://scripts/hud.gd")
const ActionIconsScript := preload("res://scripts/action_icons.gd")
const MinimapScript := preload("res://scripts/minimap.gd")
const QuestTrackerScript := preload("res://scripts/quest_tracker.gd")
const ChatPanelScript := preload("res://scripts/chat_panel.gd")
const DialogPanelScript := preload("res://scripts/dialog_panel.gd")
const TooltipButtonScript := preload("res://scripts/tooltip_button.gd")
const ItemTooltipScript := preload("res://scripts/item_tooltip.gd")
const LoadingScreenScript := preload("res://scripts/loading_screen.gd")
const ScreenOverlayScript := preload("res://scripts/screen_overlay.gd")
const CLASSES := ["pendekar", "dukun", "pemburu"]
# Stat awal = server CLASSES (server/src/index.js); kartu hanya menampilkan.
const CLASS_INFO := {
	"pendekar": {"peran": "Petarung keris jarak dekat", "hp": 140, "atk": 16, "jarak": "Dekat", "cd": "0,65 dtk"},
	"dukun": {"peran": "Perapal mantra jarak jauh", "hp": 90, "atk": 20, "jarak": "Jauh", "cd": "0,90 dtk"},
	"pemburu": {"peran": "Pemanah hutan lincah", "hp": 110, "atk": 18, "jarak": "Terjauh", "cd": "0,75 dtk"},
}
# Skill kelas untuk tooltip (D01-H15); sistem skill + konsumsi MP
# menyusul, tooltip jujur menulis statusnya, tanpa angka karangan.
const SKILL_INFO := {
	"pendekar": {"nama": "Jurus Api Membara",
		"desc": "Keris menyala bara; sabetan berikutnya membakar musuh di hadapanmu."},
	"dukun": {"nama": "Mantra Kristal Roh",
		"desc": "Kristal ungu berdenyut; roh leluhur menghantam musuh dari kejauhan."},
	"pemburu": {"nama": "Panah Melesat",
		"desc": "Anak panah melesat menembus kabut, mengenai musuh yang terjauh."},
}

var api: Node
var net: Node
var token := ""
var username := ""
var characters: Array = []
var selected_character: Dictionary = {}

var login_background: Control
var auth_panel: PanelContainer
var char_panel: PanelContainer
var char_scroll: ScrollContainer
var game_ui: Control
var status_label: Label
var char_status: Label
var char_list: HBoxContainer
var selected_class := "pendekar"
var class_cards: Dictionary = {}
var username_input: LineEdit
var email_input: LineEdit
var password_input: LineEdit
var char_name_input: LineEdit
var hud: PanelContainer
var minimap: PanelContainer
var quest_tracker: PanelContainer
var target_label: Label
var attack_button: TooltipButtonScript
var skill_button: TooltipButtonScript
var potion_button: TooltipButtonScript
var potion_count_label: Label
var potion_icon: Control
var skill_icon: Control
var dialog_panel: PanelContainer
var loading_screen: Control
var atmosphere_overlay: Control
var fade_overlay: Control
var dialog_npc_id := ""
var banner_label: Label
var chat_panel: PanelContainer
var world: Node2D
var ui_layer: CanvasLayer
var stats: Dictionary = {}
var shot_mode := false
var quest: Dictionary = {}

func _ready() -> void:
	_apply_small_screen_scale()
	get_tree().root.size_changed.connect(_apply_small_screen_scale)
	api = ApiScript.new()
	add_child(api)
	net = NetScript.new()
	add_child(net)
	net.welcome.connect(_on_welcome)
	net.chat_received.connect(_on_chat)
	net.player_stats.connect(_on_player_stats)
	net.quest_update.connect(_on_quest_update)
	net.dialog.connect(_on_dialog)
	net.dialog_closed.connect(_on_dialog_closed)
	net.enemy_died.connect(func(d: Dictionary) -> void:
		_add_system("%s kalah! +%d XP, +%d gold." % [
			str(d.get("kind", "musuh")).capitalize(), int(d.get("xp", 0)), int(d.get("gold", 0))]))
	net.player_died.connect(func(d: Dictionary) -> void:
		if int(d.get("characterId", 0)) == int(selected_character.get("id", -1)):
			_show_banner("Kamu tumbang... bangun di alun-alun (-%d gold)" % int(d.get("goldLost", 0)))
			# Denyut gelap merah-navy: tumbang -> bangun di alun-alun.
			fade_overlay.pulse(Palette.HP_DARK.lerp(Palette.NAVY_ABYSS, 0.4)))
	net.attack_rejected.connect(func(reason: String) -> void:
		if reason == "di luar jangkauan":
			_add_system("Target di luar jangkauan — dekati dulu."))
	net.system_message.connect(func(text: String) -> void: _add_system(text))
	net.disconnected.connect(func() -> void:
		if loading_screen and loading_screen.visible:
			# Gagal masuk dunia: jangan tinggalkan pemain di layar kosong.
			loading_screen.hide_loading()
			_show_only(char_panel)
			_fade_reveal(0.4)
			char_status.text = "Koneksi terputus sebelum masuk dunia. Coba lagi."
		else:
			_add_system("Koneksi terputus."))
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	# Latar candi berkabut + lentera (D01-H09) di belakang panel auth/karakter.
	login_background = LoginBackgroundScript.new()
	# Anchors WAJIB sebelum add_child ke CanvasLayer, kalau tidak size=0.
	login_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(login_background)
	# Vignette + kabut tepi (D01-H17): di atas dunia, di bawah game_ui.
	atmosphere_overlay = ScreenOverlayScript.new("atmosphere")
	atmosphere_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(atmosphere_overlay)
	_build_auth_ui()
	_build_char_ui()
	_build_game_ui()
	# Overlay loading art candi + tips berganti (D01-H16), paling atas.
	loading_screen = LoadingScreenScript.new()
	loading_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(loading_screen)
	# Transisi fade antar scene (D01-H17), paling atas.
	fade_overlay = ScreenOverlayScript.new("fade")
	fade_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(fade_overlay)
	_show_only(auth_panel)
	shot_mode = false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			shot_mode = true
	if shot_mode:
		fade_overlay.fade_alpha = 0.0
	else:
		fade_overlay.fade_in(0.6)
	# Mode screenshot untuk README: render tampilan game sebenarnya dengan
	# data contoh (tanpa server). Contoh:
	#   godot --path client -- --shot=world --out=/tmp/world.png
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_run_screenshot(arg.trim_prefix("--shot="))
			break

## Scaling layar kecil/mobile (D01-H21): stretch canvas_items+expand
## membuat skala fisik = min(win/1152, win/648); di jendela 800x450
## teks 11px tinggal ~7,6px fisik, di browser HP landscape 800x360
## hanya ~6px. Naikkan content_scale_factor agar skala efektif
## mendekati 0,8, dibatasi agar viewport logis tidak menyempit di
## bawah 880x560 (panel karakter 780px + margin, dialog 720px,
## chat+kolom kanan) supaya tidak ada panel terpotong/tumpang tindih.
## Layar >=960x540 tidak berubah (faktor 1).
func _apply_small_screen_scale() -> void:
	var win := Vector2(get_window().size)
	if win.x <= 0.0 or win.y <= 0.0:
		return
	var base := minf(win.x / 1152.0, win.y / 648.0)
	if base <= 0.0:
		return
	var logical_at_1 := win / base
	var cap := minf(logical_at_1.x / 880.0, logical_at_1.y / 560.0)
	var factor := clampf(0.8 / base, 1.0, maxf(cap, 1.0))
	if absf(get_window().content_scale_factor - factor) > 0.001:
		get_window().content_scale_factor = factor
	# Panel karakter (~612px) lebih tinggi dari viewport logis layar
	# kecil: batasi tinggi scroll-nya agar tidak terpotong (D01-H21).
	if char_scroll:
		var logical_h := win.y / (base * factor)
		var content_h := (char_panel.get_meta("vbox") as Control).get_combined_minimum_size().y
		char_scroll.custom_minimum_size.y = clampf(minf(content_h, logical_h - 32.0), 280.0, 10000.0)

func _run_screenshot(shot: String) -> void:
	var out := "/tmp/mystic-shot.png"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.trim_prefix("--out=")
	if shot == "loading":
		_show_only(null)
		loading_screen.show_loading("Menyambung ke dunia", 1)
	elif shot == "login":
		username_input.text = "arka_pendekar"
		password_input.text = "rahasia123"
		status_label.text = "Masuk untuk melanjutkan petualanganmu di Nusantara."
	elif shot == "char":
		characters = [
			{"id": 1, "name": "Arka", "class": "pendekar", "level": 3, "hp": 118, "max_hp": 140},
			{"id": 2, "name": "Sinta", "class": "dukun", "level": 2, "hp": 90, "max_hp": 90},
		]
		_render_characters()
		char_name_input.text = "Bayu"
		_select_class("dukun")
		_show_only(char_panel)
	else:
		selected_character = {"id": 1, "name": "Arka", "class": "pendekar"}
		_show_only(null)
		var self_pos := Vector2(800, 600)
		if shot == "world" or shot == "combat" or shot == "tooltip":
			self_pos = Vector2(1080, 330)
		var welcome := {
			"self": {"characterId": 1, "name": "Arka", "class": "pendekar", "level": 3,
				"xp": 84, "xp_next": 180, "hp": 118, "max_hp": 164, "mp": 34, "max_mp": 62, "gold": 237,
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
		if shot == "fade":
			# Verifikasi transisi: dunia di tengah fade (bukan README).
			fade_overlay.fade_alpha = 0.55
		chat_panel.clear_log()
		chat_panel.add_system("Macan Kumbang terlihat di hutan timur.")
		chat_panel.add_player("Sinta", "hati-hati, macan di sebelah timur!", false)
		chat_panel.add_player("Arka", "siap, tuyulnya tinggal dua lagi.", true)
		if shot == "combat":
			var macan: Node2D = world.enemies.get("e9")
			if macan:
				world._select(macan)
				world.self_entity.position = Vector2(1180, 372)
				world.camera.position = world.self_entity.position
				world.self_entity.flash_attack()
				macan.on_hit(57)
				macan.on_attack()
				world._float_text(macan.position + Vector2(0, -44), "24!", Palette.CRIT, 26)
				world._float_text(world.self_entity.position + Vector2(0, -44), "-11", Palette.DANGER, 18)
		if shot == "dialog":
			_on_dialog({"npcId": "tetua_wirya", "name": "Tetua Wirya",
				"role": "Tetua Desa",
				"text": "Kerja bagus! Ini 50 gold dan 1 potion. Tapi Macan Kumbang masih mengancam — kalahkan 3 ekor, Nak.",
				"choices": [
					{"id": "thanks", "label": "Terima kasih, Tetua."},
					{"id": "lore_macan", "label": "Seberapa bahaya Macan Kumbang itu?"}],
				"quest": welcome["quest"]})
			dialog_panel.complete_text()
		if shot == "tooltip":
			# Tampilkan panel tooltip asli (skill + potion) seperti saat
			# hover: panel rarity di dalam bingkai TooltipPanel theme.
			for pair in [[skill_button, -832], [potion_button, -524]]:
				var wrap := PanelContainer.new()
				wrap.add_theme_stylebox_override("panel",
					UiThemeScript.build().get_stylebox("panel", "TooltipPanel"))
				wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
				wrap.add_child(ItemTooltipScript.build(
					(pair[0] as TooltipButtonScript).tooltip_data))
				wrap.anchor_left = 1.0
				wrap.anchor_top = 1.0
				wrap.anchor_right = 1.0
				wrap.anchor_bottom = 1.0
				game_ui.add_child(wrap)
				var min_size := wrap.get_combined_minimum_size()
				wrap.offset_right = pair[1]
				wrap.offset_left = pair[1] - min_size.x
				wrap.offset_bottom = -220
				wrap.offset_top = -220 - min_size.y
	for i in 40:
		await get_tree().process_frame
		if shot == "combat" and i == 30 and world:
			var macan2: Node2D = world.enemies.get("e9")
			if macan2:
				world.self_entity.flash_attack()
				macan2.on_hit(57)
				world._float_text(macan2.position + Vector2(0, -44), "24!", Palette.CRIT, 26)
				world._float_text(world.self_entity.position + Vector2(0, -44), "-11", Palette.DANGER, 18)
	var image := get_viewport().get_texture().get_image()
	var err := image.save_png(out)
	print("[screenshot] ", shot, " -> ", out, " err=", err, " size=", image.get_size())
	get_tree().quit()

# ---------- pembangunan UI ----------
func _center_panel() -> PanelContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.theme = UiThemeScript.build()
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
	label.add_theme_font_override("font", UiThemeScript.title_font(700))
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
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
	vbox.custom_minimum_size.x = 780
	vbox.add_theme_constant_override("separation", 8)
	var margin: MarginContainer = vbox.get_parent()
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	_title(vbox, "Pilih Karakter")
	char_list = HBoxContainer.new()
	char_list.add_theme_constant_override("separation", 12)
	char_list.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(char_list)
	var sep := HSeparator.new()
	vbox.add_child(sep)
	var buat_label := Label.new()
	buat_label.text = "Buat karakter baru — pilih kelasmu"
	buat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buat_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	buat_label.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	vbox.add_child(buat_label)
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 12)
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(cards)
	for cls in CLASSES:
		cards.add_child(_make_class_card(cls))
	var buat_row := HBoxContainer.new()
	buat_row.add_theme_constant_override("separation", 12)
	vbox.add_child(buat_row)
	char_name_input = LineEdit.new()
	char_name_input.placeholder_text = "Nama karakter baru (3-20 karakter)"
	char_name_input.custom_minimum_size.y = 44
	char_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buat_row.add_child(char_name_input)
	var buat_button := Button.new()
	buat_button.text = "Buat Karakter"
	buat_button.custom_minimum_size = Vector2(236, 44)
	buat_button.pressed.connect(_on_create_character)
	buat_row.add_child(buat_button)
	char_status = Label.new()
	char_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(char_status)
	# Scroll vertikal: di layar kecil panel ini di-scroll, bukan
	# terpotong (batas tinggi diatur _apply_small_screen_scale).
	var margin2: MarginContainer = vbox.get_parent()
	margin2.remove_child(vbox)
	char_scroll = ScrollContainer.new()
	char_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	char_scroll.custom_minimum_size.x = 780
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin2.add_child(char_scroll)
	char_scroll.add_child(vbox)
	_select_class(selected_class)
	_apply_small_screen_scale()

func _card_style(selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Palette.NAVY_PANEL_3 if selected else Palette.NAVY_PANEL_2
	style.border_color = Palette.GOLD_BRIGHT if selected else Palette.GOLD_BRONZE
	style.set_border_width_all(3 if selected else 2)
	style.set_corner_radius_all(0)
	style.set_content_margin_all(10)
	return style

func _make_class_card(cls: String) -> PanelContainer:
	var info: Dictionary = CLASS_INFO[cls]
	var card := PanelContainer.new()
	card.custom_minimum_size.x = 236
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)
	var portrait: Control = ClassPortraitScript.new(cls, 3)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(portrait)
	var nama := Label.new()
	nama.text = cls.capitalize()
	nama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nama.add_theme_font_override("font", UiThemeScript.title_font(700))
	nama.add_theme_font_size_override("font_size", 24)
	nama.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	vbox.add_child(nama)
	var peran := Label.new()
	peran.text = str(info["peran"])
	peran.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	peran.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	vbox.add_child(peran)
	var stat := Label.new()
	stat.text = "HP %d   ATK %d   Jarak %s" % [int(info["hp"]), int(info["atk"]), str(info["jarak"])]
	stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stat.add_theme_font_override("font", UiThemeScript.body_bold_font())
	vbox.add_child(stat)
	card.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_select_class(cls))
	card.mouse_entered.connect(func() -> void:
		if selected_class != cls:
			card.modulate = Color(1.12, 1.12, 1.12))
	card.mouse_exited.connect(func() -> void: card.modulate = Color.WHITE)
	class_cards[cls] = card
	return card

func _select_class(cls: String) -> void:
	selected_class = cls
	for key in class_cards:
		var card: PanelContainer = class_cards[key]
		card.add_theme_stylebox_override("panel", _card_style(key == cls))
		card.modulate = Color.WHITE

## Tombol aksi berikon pixel (D01-H12): ikon di atas, label di bawah,
## keduanya MOUSE_FILTER_IGNORE agar klik jatuh ke Button (theme navy-emas).
## rect = offset dari pojok kanan bawah layar. Ikon/label di meta tombol.
func _action_button(icon_kind: String, label_text: String, icon_scale: int,
		font_size: int, rect: Rect2) -> TooltipButtonScript:
	var button := TooltipButtonScript.new()
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = rect.position.x
	button.offset_top = rect.position.y
	button.offset_right = rect.position.x + rect.size.x
	button.offset_bottom = rect.position.y + rect.size.y
	button.focus_mode = Control.FOCUS_NONE
	var icon: Control = ActionIconsScript.new(icon_kind, icon_scale)
	var icon_px := 24 * icon_scale
	icon.anchor_left = 0.5
	icon.anchor_right = 0.5
	icon.offset_left = -icon_px / 2.0
	icon.offset_right = icon_px / 2.0
	icon.offset_top = 4
	icon.offset_bottom = 4 + icon_px
	button.add_child(icon)
	var label := Label.new()
	label.text = label_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.anchor_left = 0.0
	label.anchor_right = 1.0
	label.anchor_top = 1.0
	label.anchor_bottom = 1.0
	# Ruang label lebih lega dari font_size: line-height Pixelify lebih
	# tinggi, rect sempit memotong kaki glyph "SERANG" (cek visual D01-H20).
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.offset_top = -font_size - 16
	label.offset_bottom = -6
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",
		UiThemeScript.title_font(700) if font_size >= 20 else UiThemeScript.body_bold_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Palette.TEXT_PARCHMENT)
	label.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	button.add_child(label)
	button.set_meta("icon", icon)
	button.set_meta("label", label)
	return button

func _build_game_ui() -> void:
	game_ui = Control.new()
	game_ui.theme = UiThemeScript.build()
	game_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	game_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(game_ui)
	# kartu HUD: portrait + HP/MP/XP + gold, frame emas (hud.gd, D01-H11)
	hud = HudScript.new()
	game_ui.add_child(hud)
	# kolom kanan: minimap berbingkai + quest tracker di bawahnya (D01-H13)
	var right_column := VBoxContainer.new()
	right_column.anchor_left = 1.0
	right_column.anchor_right = 1.0
	right_column.offset_left = -224
	right_column.offset_right = -12
	right_column.offset_top = 12
	right_column.offset_bottom = 432
	right_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_column.add_theme_constant_override("separation", 10)
	game_ui.add_child(right_column)
	minimap = MinimapScript.new()
	right_column.add_child(minimap)
	quest_tracker = QuestTrackerScript.new()
	right_column.add_child(quest_tracker)
	target_label = Label.new()
	target_label.anchor_left = 0.5
	target_label.anchor_right = 0.5
	target_label.offset_left = -160
	target_label.offset_right = 160
	target_label.offset_top = 12
	target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	target_label.add_theme_font_size_override("font_size", 18)
	target_label.add_theme_color_override("font_color", Palette.DANGER)
	target_label.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	target_label.add_theme_constant_override("shadow_offset_x", 2)
	target_label.add_theme_constant_override("shadow_offset_y", 2)
	game_ui.add_child(target_label)
	# klaster tombol aksi kanan bawah (sentuh/mobile + klik), ikon pixel
	# D01-H12: SERANG besar + kolom Skill/Potion di kirinya
	attack_button = _action_button("serang", "SERANG", 3, 20,
		Rect2(-128, -128, 112, 112))
	attack_button.pressed.connect(func() -> void:
		if world:
			world.attack_pressed())
	game_ui.add_child(attack_button)
	# Skill: ikon per kelas (diatur _refresh_hud), redup sampai sistem
	# skill + konsumsi MP tiba; klik memberi info, bukan tombol mati.
	skill_button = _action_button("skill_pendekar", "Skill", 2, 15,
		Rect2(-216, -184, 80, 80))
	skill_icon = skill_button.get_meta("icon")
	skill_icon.modulate = Color(1, 1, 1, 0.7)
	(skill_button.get_meta("label") as Label).add_theme_color_override(
		"font_color", Palette.TEXT_MUTED)
	skill_button.pressed.connect(func() -> void:
		_add_system("Skill kelas segera hadir — sistem skill menyusul."))
	game_ui.add_child(skill_button)
	potion_button = _action_button("potion", "Potion", 2, 15,
		Rect2(-216, -96, 80, 80))
	potion_icon = potion_button.get_meta("icon")
	potion_button.pressed.connect(func() -> void: net.send_use_potion())
	# badge jumlah potion di pojok kanan atas tombol
	potion_count_label = Label.new()
	potion_count_label.text = "1"
	potion_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	potion_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	potion_count_label.anchor_left = 1.0
	potion_count_label.anchor_right = 1.0
	potion_count_label.offset_left = -30
	potion_count_label.offset_right = -4
	potion_count_label.offset_top = 4
	potion_count_label.offset_bottom = 28
	potion_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	potion_count_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	potion_count_label.add_theme_font_size_override("font_size", 16)
	potion_count_label.add_theme_color_override("font_color", Palette.NAVY_LINE)
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = Palette.GOLD
	badge_style.border_color = Palette.GOLD_DEEP
	badge_style.set_border_width_all(2)
	badge_style.set_corner_radius_all(6)
	potion_count_label.add_theme_stylebox_override("normal", badge_style)
	potion_button.add_child(potion_count_label)
	game_ui.add_child(potion_button)
	# panel dialog NPC bawah tengah: portrait + nama + pilihan (D01-H14)
	dialog_panel = DialogPanelScript.new()
	dialog_panel.anchor_left = 0.5
	dialog_panel.anchor_top = 1.0
	dialog_panel.anchor_right = 0.5
	dialog_panel.anchor_bottom = 1.0
	dialog_panel.offset_left = -360
	dialog_panel.offset_right = 360
	dialog_panel.offset_top = -252
	dialog_panel.offset_bottom = -12
	dialog_panel.choice_selected.connect(func(choice_id: String) -> void:
		net.send_dialog_choice(dialog_npc_id, choice_id))
	dialog_panel.closed.connect(_on_dialog_closed)
	game_ui.add_child(dialog_panel)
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
	banner_label.add_theme_font_override("font", UiThemeScript.title_font(700))
	banner_label.add_theme_font_size_override("font_size", 40)
	banner_label.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	banner_label.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	banner_label.add_theme_constant_override("shadow_offset_x", 3)
	banner_label.add_theme_constant_override("shadow_offset_y", 3)
	banner_label.modulate.a = 0.0
	game_ui.add_child(banner_label)
	# panel chat satu bingkai navy-emas: header + log + input (D01-H13)
	chat_panel = ChatPanelScript.new()
	chat_panel.anchor_top = 1.0
	chat_panel.anchor_bottom = 1.0
	chat_panel.offset_left = 12
	chat_panel.offset_top = -218
	chat_panel.offset_right = 456
	chat_panel.offset_bottom = -12
	chat_panel.submitted.connect(func(text: String) -> void: net.send_chat(text))
	game_ui.add_child(chat_panel)
	_refresh_tooltips()

## Tooltip kaya tombol aksi (D01-H15): frame rarity item/skill,
## angka mengikuti server (CLASSES + use_potion 40% HP maks, cd 1 dtk).
## Dipanggil saat UI dibangun dan tiap _refresh_hud agar jumlah
## potion + kelas selalu mutakhir.
func _refresh_tooltips() -> void:
	var cls := str(selected_character.get("class", "pendekar"))
	var info: Dictionary = CLASS_INFO.get(cls, CLASS_INFO["pendekar"])
	var skill: Dictionary = SKILL_INFO.get(cls, SKILL_INFO["pendekar"])
	var potions := int(stats.get("potions", 0))
	attack_button.set_tooltip_data({
		"title": "Serang", "rarity": "", "icon": "serang",
		"subtitle": "Serangan dasar • " + cls.capitalize(),
		"rows": [["ATK dasar", str(info["atk"])],
			["Jangkauan", str(info["jarak"])],
			["Cooldown", str(info["cd"])]],
		"desc": "Klik musuh untuk memilih target; serangan berlanjut otomatis selama target dalam jangkauan.",
		"footer": "Hotkey: Space / F"})
	skill_button.set_tooltip_data({
		"title": skill["nama"], "rarity": "epic", "icon": "skill_" + cls,
		"subtitle": "Skill " + cls.capitalize(),
		"rows": [["Status", "Segera hadir"], ["Biaya", "MP"]],
		"desc": skill["desc"],
		"footer": "Sistem skill menyusul — bar MP sudah siap di HUD."})
	potion_button.set_tooltip_data({
		"title": "Potion Pemulih", "rarity": "uncommon", "icon": "potion",
		"subtitle": "Konsumsi",
		"rows": [["Pulihkan HP", "40% HP maks"],
			["Cooldown", "1 detik"],
			["Dimiliki", str(potions)]],
		"desc": "Ramuan merah racikan Tetua Wirya. Sekali teguk, luka menutup seketika.",
		"footer": "Klik untuk minum" if potions > 0
			else "Habis — selesaikan quest Tetua untuk dapat lagi"})
## Buka layar baru dari gelap sesudah loading sembunyi (satu frame
## yang sama, jadi tidak ada kilatan layar baru sebelum fade).
func _fade_reveal(duration: float) -> void:
	if shot_mode:
		return # screenshot harus menangkap layar akhir, bukan tengah fade
	fade_overlay.fade_color = Palette.NAVY_ABYSS
	fade_overlay.fade_alpha = 1.0
	fade_overlay.fade_in(duration)


func _show_only(panel: PanelContainer) -> void:
	for p in [auth_panel, char_panel]:
		(p.get_meta("center") as Control).visible = p == panel
	game_ui.visible = panel == null
	if login_background:
		login_background.visible = panel != null
		login_background.set_process(panel != null)
	if atmosphere_overlay:
		atmosphere_overlay.set_atmosphere_active(panel == null)

# ---------- auth ----------
func _on_register() -> void:
	status_label.text = "Mendaftar..."
	loading_screen.show_loading("Mendaftarkan akun")
	var res: Dictionary = await api.register(username_input.text.strip_edges(),
		email_input.text.strip_edges(), password_input.text)
	_handle_auth_result(res)

func _on_login() -> void:
	status_label.text = "Login..."
	loading_screen.show_loading("Memeriksa akun")
	var res: Dictionary = await api.login(username_input.text.strip_edges(), password_input.text)
	_handle_auth_result(res)

func _handle_auth_result(res: Dictionary) -> void:
	if int(res.status) >= 200 and int(res.status) < 300:
		token = str(res.json.get("token", ""))
		username = str(res.json.get("user", {}).get("username", ""))
		loading_screen.set_status("Memuat daftar karakter")
		await _refresh_characters()
		loading_screen.hide_loading()
		_show_only(char_panel)
		_fade_reveal(0.4)
	else:
		loading_screen.hide_loading()
		status_label.text = str(res.json.get("error", "Gagal (status %d). Server jalan?" % int(res.status)))

# ---------- karakter ----------
func _refresh_characters() -> void:
	var res: Dictionary = await api.list_characters(token)
	characters = res.json.get("characters", []) if int(res.status) == 200 else []
	_render_characters()

func _render_characters() -> void:
	for child in char_list.get_children():
		child.queue_free()
	if characters.is_empty():
		var label := Label.new()
		label.text = "Belum ada karakter. Buat di bawah ini."
		char_list.add_child(label)
	for c in characters:
		var card := PanelContainer.new()
		card.custom_minimum_size.x = 236
		card.add_theme_stylebox_override("panel", _card_style(false))
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		card.add_child(vbox)
		var portrait: Control = ClassPortraitScript.new(str(c["class"]), 2)
		portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vbox.add_child(portrait)
		var nama := Label.new()
		nama.text = str(c["name"])
		nama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nama.add_theme_font_override("font", UiThemeScript.title_font(700))
		nama.add_theme_font_size_override("font_size", 22)
		nama.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
		vbox.add_child(nama)
		var info_label := Label.new()
		info_label.text = "%s Lv.%d   HP %d/%d" % [str(c["class"]).capitalize(),
			int(c["level"]), int(c["hp"]), int(c["max_hp"])]
		info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		info_label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
		vbox.add_child(info_label)
		var captured: Dictionary = c
		_button(vbox, "Masuk Dunia", func() -> void: _enter_world(captured))
		char_list.add_child(card)
	# Tinggi konten berubah setelah daftar karakter terisi: hitung
	# ulang batas scroll panel (D01-H21), tunggu queue_free selesai.
	await get_tree().process_frame
	_apply_small_screen_scale()

func _on_create_character() -> void:
	char_status.text = "Membuat karakter..."
	loading_screen.show_loading("Membuat karakter")
	var res: Dictionary = await api.create_character(token,
		char_name_input.text.strip_edges(), selected_class)
	if int(res.status) == 201:
		char_status.text = "Karakter dibuat. Klik namanya untuk masuk dunia."
		char_name_input.text = ""
		await _refresh_characters()
	else:
		char_status.text = str(res.json.get("error", "Gagal membuat karakter."))
	loading_screen.hide_loading()

# ---------- world & chat ----------
func _enter_world(character: Dictionary) -> void:
	selected_character = character
	_show_only(null)
	stats = character.duplicate()
	_refresh_hud()
	loading_screen.show_loading("Menyambung ke dunia")
	_add_system("Menyambung ke dunia...")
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
	minimap.set_world(world)
	world.npc_clicked.connect(func(npc_id: String) -> void: net.send_talk_npc(npc_id))
	world.target_changed.connect(func(enemy_name: String) -> void:
		target_label.text = ("Target: " + enemy_name) if enemy_name != "" else "")
	stats = data.get("self", {})
	_refresh_hud()
	loading_screen.hide_loading()
	_fade_reveal(0.5)
	_on_quest_update(data.get("quest", {}))
	_add_system("Selamat datang di Mystic Nusa, %s! Klik Tetua Wirya (!) untuk quest, klik musuh untuk menyerang." % selected_character.get("name", ""))

func _refresh_hud() -> void:
	if stats.is_empty():
		return
	hud.set_stats(stats, str(selected_character.get("name", "?")),
		str(selected_character.get("class", "pendekar")))
	var potions := int(stats.get("potions", 0))
	potion_count_label.text = str(potions)
	potion_button.disabled = potions <= 0
	potion_icon.modulate = Color(1, 1, 1, 1) if potions > 0 else Color(1, 1, 1, 0.4)
	skill_icon.kind = "skill_" + str(selected_character.get("class", "pendekar"))
	_refresh_tooltips()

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
		_add_system("Naik level %d! HP pulih penuh." % int(stats.get("level", 1)))
	if bool(data.get("healed", false)):
		_add_system("Potion diminum, HP %d/%d." % [int(stats.get("hp", 0)), int(stats.get("max_hp", 1))])

func _on_quest_update(q: Dictionary) -> void:
	if q.is_empty():
		return
	quest = q
	quest_tracker.set_quest(q)
func _on_dialog(data: Dictionary) -> void:
	dialog_npc_id = str(data.get("npcId", ""))
	dialog_panel.show_dialog(data)
	if chat_panel:
		chat_panel.visible = false
	_on_quest_update(data.get("quest", {}))

func _on_dialog_closed() -> void:
	dialog_panel.hide_dialog()
	if chat_panel:
		chat_panel.visible = true

func _show_banner(text: String) -> void:
	banner_label.text = text
	banner_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(banner_label, "modulate:a", 0.0, 0.8)

func _on_chat(char_name: String, text: String) -> void:
	chat_panel.add_player(char_name, text,
		char_name == str(selected_character.get("name", "")))


func _add_system(text: String) -> void:
	if chat_panel:
		chat_panel.add_system(text)
