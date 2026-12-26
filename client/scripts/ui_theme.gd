class_name UiTheme
extends RefCounted
## UI theme Godot Nusantara MMORPG (D01-H06, 26 Des 2026).
## Panel navy + border emas 2px + garis dalam NAVY_LINE + ornamen sudut
## ukiran (cluster pixel emas, bukan vektor halus) sesuai kontrak
## docs/STYLE-GUIDE-PIXEL.md §7 dan palet docs/MOODBOARD-PALET.md.
## Semua warna dari palette.gd — jangan menulis Color(...) lepas di sini.
## Font (D01-H07, docs/FONT.md): judul Pixelify Sans (pixel, variabel
## wght 400-700), body Atkinson Hyperlegible Regular/Bold (terbaca di
## mobile, digit & Il1/O0 berbeda jelas). Keduanya SIL OFL 1.1, teks
## lisensi di client/assets/fonts/LICENSE-*.txt. Jangan memakai
## ThemeDB.fallback_font di kode game — ambil dari sini agar konsisten
## di semua platform (fallback sistem hanya untuk glyph yang hilang,
## mis. emoji di chat/nama pemain).
## Dokumentasi: docs/UI-THEME.md + docs/FONT.md.

const Palette := preload("res://scripts/palette.gd")
const TITLE_FONT_FILE := preload("res://assets/fonts/PixelifySans-Variable.ttf")
const BODY_FONT_FILE := preload("res://assets/fonts/AtkinsonHyperlegible-Regular.ttf")
const BODY_BOLD_FONT_FILE := preload("res://assets/fonts/AtkinsonHyperlegible-Bold.ttf")
# Tag OpenType 'wght' sebagai int (kunci String diabaikan diam-diam
# oleh Godot 4.3 — terverifikasi probe D01-H07).
const _WGHT_TAG := 2003265652

static var _title_fonts := {}


## Font judul pixel pada bobot variabel 400-700 (700 judul layar/banner,
## 600 judul dialog, 500 subjudul). Di-cache per bobot.
static func title_font(weight := 700) -> FontVariation:
	var w := clampi(weight, 400, 700)
	if not _title_fonts.has(w):
		var fv := FontVariation.new()
		fv.base_font = TITLE_FONT_FILE
		fv.variation_opentype = {_WGHT_TAG: w}
		_title_fonts[w] = fv
	return _title_fonts[w]


## Font body reguler: label, input, chat, quest, dialog.
static func body_font() -> FontFile:
	return BODY_FONT_FILE


## Font body tebal: HUD, target, nameplate, tombol aksi sekunder.
static func body_bold_font() -> FontFile:
	return BODY_BOLD_FONT_FILE

# Ukuran tekstur 9-slice prosedural. Ornamen sudut harus muat di dalam
# margin agar tidak ikut meregang saat panel membesar.
const PANEL_TEX := 64
const PANEL_MARGIN := 20
const SMALL_TEX := 48 # tombol & input (tinggi 40-44px)
const SMALL_MARGIN := 14

static var _cached: Theme
static var _tooltip_styles := {}


## Frame tooltip item/skill (D01-H15): panel navy berornamen sudut
## dengan border warna rarity (palette.gd RARITY_*), di-cache per
## warna. Tooltip teks polos tetap memakai TooltipPanel perunggu.
static func tooltip_style(border: Color) -> StyleBoxTexture:
	if not _tooltip_styles.has(border):
		_tooltip_styles[border] = _style(Palette.NAVY_PANEL, border,
			PANEL_TEX, PANEL_MARGIN, true, true, 14, 12)
	return _tooltip_styles[border]


## Theme bersama untuk seluruh UI. Pasang di root Control tiap lapisan
## (CanvasLayer memutus pewarisan theme, jadi main.gd memasangnya eksplisit
## di container auth/karakter dan game_ui).
static func build() -> Theme:
	if _cached:
		return _cached
	var t := Theme.new()
	t.default_font = BODY_FONT_FILE
	t.default_font_size = 16
	# Font eksplisit per tipe kontrol (default_font saja tidak menjangkau
	# semua jalur, mis. RichTextLabel bold/italics & PopupMenu).
	for control_type in ["Button", "LineEdit", "Label", "TooltipLabel",
			"PopupMenu", "ProgressBar"]:
		t.set_font("font", control_type, BODY_FONT_FILE)
	t.set_font("normal_font", "RichTextLabel", BODY_FONT_FILE)
	t.set_font("bold_font", "RichTextLabel", BODY_BOLD_FONT_FILE)
	# Tidak ada file italic (hemat ukuran): italics jatuh ke reguler/tebal.
	t.set_font("italics_font", "RichTextLabel", BODY_FONT_FILE)
	t.set_font("bold_italics_font", "RichTextLabel", BODY_BOLD_FONT_FILE)
	t.set_font("mono_font", "RichTextLabel", BODY_FONT_FILE)

	# --- Panel: navy, border emas, sudut ukiran ---
	var panel := _style(Palette.NAVY_PANEL, Palette.GOLD, PANEL_TEX,
		PANEL_MARGIN, true, true, 12, 10)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	t.set_stylebox("panel", "PopupMenu", panel)
	t.set_stylebox("panel", "TooltipPanel", _style(Palette.NAVY_PANEL_2,
		Palette.GOLD_BRONZE, SMALL_TEX, SMALL_MARGIN, false, true, 10, 6))
	t.set_color("font_color", "TooltipLabel", Palette.TEXT_PARCHMENT)

	# --- Tombol (termasuk OptionButton & tombol karakter) ---
	t.set_stylebox("normal", "Button", _style(Palette.NAVY_PANEL_2,
		Palette.GOLD_BRONZE, SMALL_TEX, SMALL_MARGIN, true, true, 14, 6))
	t.set_stylebox("hover", "Button", _style(Palette.NAVY_PANEL_3,
		Palette.GOLD_BRIGHT, SMALL_TEX, SMALL_MARGIN, true, true, 14, 6))
	# Pressed: lebih gelap, border terang, isi turun 1px (rasa tertekan).
	t.set_stylebox("pressed", "Button", _style(Palette.NAVY_PANEL,
		Palette.GOLD_BRIGHT, SMALL_TEX, SMALL_MARGIN, true, true, 14, 7, 5))
	t.set_stylebox("disabled", "Button", _style(Palette.NAVY_PANEL,
		Palette.GOLD_DEEP, SMALL_TEX, SMALL_MARGIN, false, true, 14, 6))
	# Focus digambar di atas normal: latar transparan, border emas terang.
	t.set_stylebox("focus", "Button", _style(Color.TRANSPARENT,
		Palette.GOLD_BRIGHT, SMALL_TEX, SMALL_MARGIN, false, false, 14, 6))
	t.set_color("font_color", "Button", Palette.TEXT_PARCHMENT)
	t.set_color("font_hover_color", "Button", Palette.GOLD_PALE)
	t.set_color("font_pressed_color", "Button", Palette.GOLD_BRIGHT)
	t.set_color("font_focus_color", "Button", Palette.GOLD_PALE)
	t.set_color("font_disabled_color", "Button", Palette.TEXT_DISABLED)
	t.set_color("font_shadow_color", "Button", Palette.NAVY_LINE)
	t.set_constant("shadow_offset_x", "Button", 1)
	t.set_constant("shadow_offset_y", "Button", 1)

	# --- Popup menu (dropdown kelas) ---
	var menu_hover := StyleBoxFlat.new()
	menu_hover.bg_color = Palette.NAVY_PANEL_3
	menu_hover.border_color = Palette.GOLD_BRONZE
	menu_hover.set_border_width_all(1)
	menu_hover.content_margin_left = 10
	menu_hover.content_margin_right = 10
	menu_hover.content_margin_top = 4
	menu_hover.content_margin_bottom = 4
	t.set_stylebox("hover", "PopupMenu", menu_hover)
	t.set_color("font_color", "PopupMenu", Palette.TEXT_PARCHMENT)
	t.set_color("font_hover_color", "PopupMenu", Palette.GOLD_PALE)
	t.set_color("font_disabled_color", "PopupMenu", Palette.TEXT_DISABLED)

	# --- Input teks: cekungan navy terdalam, border perunggu -> emas ---
	t.set_stylebox("normal", "LineEdit", _style(Palette.NAVY_ABYSS,
		Palette.GOLD_BRONZE, SMALL_TEX, SMALL_MARGIN, false, false, 12, 6))
	t.set_stylebox("focus", "LineEdit", _style(Palette.NAVY_ABYSS,
		Palette.GOLD_BRIGHT, SMALL_TEX, SMALL_MARGIN, false, false, 12, 6))
	t.set_stylebox("read_only", "LineEdit", _style(Palette.NAVY_PANEL,
		Palette.GOLD_DEEP, SMALL_TEX, SMALL_MARGIN, false, false, 12, 6))
	t.set_color("font_color", "LineEdit", Palette.TEXT_PARCHMENT)
	t.set_color("font_placeholder_color", "LineEdit", Palette.TEXT_MUTED)
	t.set_color("font_selected_color", "LineEdit", Palette.NAVY_PANEL)
	t.set_color("selection_color", "LineEdit", Palette.GOLD)
	t.set_color("caret_color", "LineEdit", Palette.GOLD_BRIGHT)
	t.set_color("clear_button_color", "LineEdit", Palette.TEXT_MUTED)
	t.set_color("clear_button_color_pressed", "LineEdit", Palette.GOLD_BRIGHT)

	# --- Label: parchment di atas navy, bayangan garis navy ---
	t.set_color("font_color", "Label", Palette.TEXT_PARCHMENT)
	t.set_color("font_shadow_color", "Label", Palette.NAVY_LINE)
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_constant("line_spacing", "Label", 2)

	# --- Log chat: panel navy tembus pandang di atas dunia ---
	var chat_bg := Palette.NAVY_PANEL
	chat_bg.a = 0.85
	t.set_stylebox("normal", "RichTextLabel", _style(chat_bg,
		Palette.GOLD_BRONZE, PANEL_TEX, PANEL_MARGIN, true, true, 10, 8))
	t.set_stylebox("focus", "RichTextLabel", _style(Color.TRANSPARENT,
		Palette.GOLD, PANEL_TEX, PANEL_MARGIN, false, false, 10, 8))
	t.set_color("default_color", "RichTextLabel", Palette.TEXT_PARCHMENT)
	t.set_color("font_shadow_color", "RichTextLabel", Palette.NAVY_LINE)
	t.set_constant("shadow_offset_x", "RichTextLabel", 1)
	t.set_constant("shadow_offset_y", "RichTextLabel", 1)
	t.set_color("selection_color", "RichTextLabel", Palette.GOLD)
	t.set_color("font_selected_color", "RichTextLabel", Palette.NAVY_PANEL)

	# --- Bar XP: siku potong 45 derajat, isian ungu palet ---
	t.set_stylebox("background", "ProgressBar",
		_flat(Palette.NAVY_ABYSS, Palette.GOLD_BRONZE, 1))
	t.set_stylebox("fill", "ProgressBar", _flat(Palette.XP, Palette.XP_DARK, 1))
	t.set_color("font_color", "ProgressBar", Palette.TEXT_PARCHMENT)
	t.set_color("font_shadow_color", "ProgressBar", Palette.NAVY_LINE)
	t.set_constant("shadow_offset_x", "ProgressBar", 1)
	t.set_constant("shadow_offset_y", "ProgressBar", 1)

	# --- Pemisah & scrollbar ---
	var hsep := StyleBoxLine.new()
	hsep.color = Palette.GOLD_BRONZE
	hsep.thickness = 2
	t.set_stylebox("separator", "HSeparator", hsep)
	var vsep := StyleBoxLine.new()
	vsep.color = Palette.GOLD_BRONZE
	vsep.thickness = 2
	vsep.vertical = true
	t.set_stylebox("separator", "VSeparator", vsep)
	t.set_constant("separation", "HSeparator", 8)
	t.set_constant("separation", "VSeparator", 8)
	for bar_type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", bar_type,
			_flat(Palette.NAVY_ABYSS, Palette.NAVY_LINE, 1))
		t.set_stylebox("grabber", bar_type,
			_flat(Palette.GOLD_BRONZE, Palette.GOLD_DEEP, 1))
		t.set_stylebox("grabber_highlight", bar_type,
			_flat(Palette.GOLD, Palette.GOLD_BRONZE, 1))
		t.set_stylebox("grabber_pressed", bar_type,
			_flat(Palette.GOLD_BRIGHT, Palette.GOLD, 1))

	_cached = t
	return t


## StyleBoxTexture 9-slice dari tekstur prosedural: sudut potong 45 derajat,
## border 2px, garis dalam 1px NAVY_LINE, ornamen ukiran di tiap sudut.
static func _style(bg: Color, border: Color, size: int, margin: int,
		ornament: bool, inner_line: bool, content_x: int,
		content_top: int, content_bottom := -1) -> StyleBoxTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			img.set_pixel(x, y, _pixel(x, y, size, margin, bg, border,
				ornament, inner_line))
	var sb := StyleBoxTexture.new()
	sb.texture = ImageTexture.create_from_image(img)
	sb.texture_margin_left = margin
	sb.texture_margin_right = margin
	sb.texture_margin_top = margin
	sb.texture_margin_bottom = margin
	sb.content_margin_left = content_x
	sb.content_margin_right = content_x
	sb.content_margin_top = content_top
	sb.content_margin_bottom = content_top if content_bottom < 0 else content_bottom
	return sb


static func _pixel(x: int, y: int, size: int, margin: int, bg: Color,
		border: Color, ornament: bool, inner_line: bool) -> Color:
	# d = jarak ke tepi terdekat; s = jarak diagonal ke sudut terdekat.
	var d := mini(mini(x, y), mini(size - 1 - x, size - 1 - y))
	var s := mini(mini(x + y, (size - 1 - x) + y),
		mini(x + (size - 1 - y), (size - 1 - x) + (size - 1 - y)))
	var chamfer := 4 if size >= PANEL_TEX else 3
	if s < chamfer:
		return Color.TRANSPARENT # sudut potong 45 derajat, tanpa radius blur
	if d < 2 or s < chamfer + 2:
		return border # border emas 2px, mengikuti potongan sudut
	if inner_line and (d == 2 or s == chamfer + 2):
		return Palette.NAVY_LINE # garis dalam 1px
	if ornament:
		var orn := _ornament_color(x, y, size, margin)
		if orn.a > 0.0:
			return orn
	return bg


## Ornamen sudut ukiran: cincin belah ketupat (kawung mini) + titik pusat
## terang + titik mata angin + ujung salib, di koordinat lokal
## sudut terdekat agar keempat sudut identik dan tidak ikut meregang.
static func _ornament_color(x: int, y: int, size: int, margin: int) -> Color:
	var cx := x if x < size / 2 else size - 1 - x
	var cy := y if y < size / 2 else size - 1 - y
	if cx >= margin or cy >= margin:
		return Color.TRANSPARENT
	var c := 12 if size >= PANEL_TEX else 8 # pusat belah ketupat
	var r := 5 if size >= PANEL_TEX else 3 # jari-jari belah ketupat
	var dist := absi(cx - c) + absi(cy - c)
	if dist == r:
		return Palette.GOLD
	if cx == c and cy == c:
		return Palette.GOLD_BRIGHT
	if dist == r - 2 and (cx == c or cy == c):
		return Palette.GOLD_BRONZE # titik mata angin di dalam cincin
	if dist == r + 2 and (cx == c or cy == c):
		return Palette.GOLD_BRONZE # ujung salib ukiran di luar cincin
	return Color.TRANSPARENT


## StyleBoxFlat siku potong 45 derajat (corner_detail 1 = satu potongan
## diagonal, bukan lengkung) untuk bar & scrollbar yang terlalu tipis
## untuk tekstur 9-slice.
static func _flat(bg: Color, border: Color, border_w: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(2)
	sb.corner_detail = 1
	sb.anti_aliasing = false
	return sb
