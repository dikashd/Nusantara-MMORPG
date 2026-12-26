extends RefCounted
## Tooltip item/skill berbingkai rarity (D01-H15, 26 Des 2026).
## Frame = StyleBoxTexture 9-slice theme navy-emas (ui_theme.gd) dengan
## border diganti warna rarity dari palette.gd; judul ikut warna rarity
## dan label rarity ditulis sebagai teks (bukan warna saja, agar tetap
## terbaca untuk pemain buta warna). Dipakai lewat tooltip_button.gd
## (_make_custom_tooltip); tooltip teks polos tetap memakai frame
## TooltipPanel perunggu dari theme.
##
## Data (Dictionary):
##   title    String  nama item/skill (wajib)
##   rarity   String  common|uncommon|rare|epic|legendary; "" = tanpa
##                    rarity (border emas, tanpa chip) untuk aksi dasar
##   subtitle String  jenis, mis. "Konsumsi" / "Skill Pendekar"
##   icon     String  kind ikon action_icons.gd ("" = tanpa ikon)
##   rows     Array   baris stat [label, nilai]
##   desc     String  deskripsi/flavor (wrap, maks ~3 baris)
##   footer   String  petunjuk aksi, mis. "Klik untuk minum"

const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")
const ActionIconsScript := preload("res://scripts/action_icons.gd")

const RARITY := {
	"common": {"label": "Umum", "color": Palette.RARITY_COMMON},
	"uncommon": {"label": "Jarang", "color": Palette.RARITY_UNCOMMON},
	"rare": {"label": "Langka", "color": Palette.RARITY_RARE},
	"epic": {"label": "Epik", "color": Palette.RARITY_EPIC},
	"legendary": {"label": "Legendaris", "color": Palette.RARITY_LEGENDARY},
}

const WIDTH := 272


## Warna rarity; id tak dikenal jatuh ke common, "" = emas aksi dasar.
static func rarity_color(rarity: String) -> Color:
	if rarity == "":
		return Palette.GOLD
	return RARITY.get(rarity, RARITY["common"])["color"]


## Label rarity Bahasa Indonesia; "" bila tanpa rarity.
static func rarity_label(rarity: String) -> String:
	if rarity == "":
		return ""
	return RARITY.get(rarity, RARITY["common"])["label"]


static func build(data: Dictionary) -> PanelContainer:
	var rarity := str(data.get("rarity", ""))
	var color := rarity_color(rarity)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = WIDTH
	panel.add_theme_stylebox_override("panel",
		UiThemeScript.tooltip_style(color))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	# Kepala: ikon + judul warna rarity + chip label rarity di kanan.
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(head)
	var icon_kind := str(data.get("icon", ""))
	if icon_kind != "":
		var icon: Control = ActionIconsScript.new(icon_kind, 1)
		icon.custom_minimum_size = Vector2(24, 24)
		head.add_child(icon)
	var title := Label.new()
	title.text = str(data.get("title", ""))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UiThemeScript.body_bold_font())
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", color)
	title.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	title.add_theme_constant_override("shadow_offset_x", 1)
	title.add_theme_constant_override("shadow_offset_y", 1)
	head.add_child(title)
	if rarity != "":
		var chip := Label.new()
		chip.text = rarity_label(rarity).to_upper()
		chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		chip.add_theme_font_override("font", UiThemeScript.body_bold_font())
		chip.add_theme_font_size_override("font_size", 12)
		chip.add_theme_color_override("font_color", Palette.NAVY_LINE)
		var chip_style := StyleBoxFlat.new()
		chip_style.bg_color = color
		chip_style.border_color = Palette.NAVY_LINE
		chip_style.set_border_width_all(1)
		chip_style.set_corner_radius_all(4)
		chip_style.corner_detail = 1
		chip_style.anti_aliasing = false
		chip_style.content_margin_left = 6
		chip_style.content_margin_right = 6
		chip_style.content_margin_top = 2
		chip_style.content_margin_bottom = 2
		chip.add_theme_stylebox_override("normal", chip_style)
		head.add_child(chip)

	var subtitle := str(data.get("subtitle", ""))
	if subtitle != "":
		box.add_child(_label(subtitle, 13, Palette.TEXT_MUTED, false))

	var sep := HSeparator.new()
	sep.add_theme_stylebox_override("separator", _sep_style(color))
	box.add_child(sep)

	# Baris stat: label muted kiri, nilai parchment tebal kanan.
	for row in data.get("rows", []):
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var key := _label(str(row[0]), 14, Palette.TEXT_MUTED, false)
		key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(key)
		line.add_child(_label(str(row[1]), 14, Palette.TEXT_PARCHMENT, true))
		box.add_child(line)

	var desc := str(data.get("desc", ""))
	if desc != "":
		var desc_label := _label(desc, 14, Palette.TEXT_PARCHMENT, false)
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Lebar minimum eksplisit: tanpa ini tinggi minimum label
		# autowrap dihitung pada lebar kata terpanjang -> panel raksasa.
		desc_label.custom_minimum_size.x = WIDTH - 28
		box.add_child(desc_label)

	var footer := str(data.get("footer", ""))
	if footer != "":
		var footer_label := _label(footer, 13, Palette.GOLD_PALE, true)
		footer_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		footer_label.custom_minimum_size.x = WIDTH - 28
		box.add_child(footer_label)
	return panel


static func _label(text: String, size: int, color: Color,
		bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",
		UiThemeScript.body_bold_font() if bold else UiThemeScript.body_font())
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Palette.NAVY_LINE)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label


static func _sep_style(color: Color) -> StyleBoxLine:
	var line := StyleBoxLine.new()
	line.color = color
	line.thickness = 2
	return line
