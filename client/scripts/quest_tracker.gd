extends PanelContainer
## Quest tracker navy-emas (D01-H13) di bawah minimap: header "QUEST" +
## chip status (BARU/AKTIF/LAPOR!/SELESAI), judul emas, objektif, tahap,
## dan bar progres emas berangka. Data dari server (quest_update/welcome):
## status available/active/ready/done, stage, progress, need, label.

const Palette := preload("res://scripts/palette.gd")
const UiThemeScript := preload("res://scripts/ui_theme.gd")

# status -> [teks chip, latar chip, teks chip, border chip]
const STATUS_CHIP := {
	"available": ["BARU !", Palette.GOLD, Palette.NAVY_LINE, Palette.GOLD_BRONZE],
	"active": ["AKTIF", Palette.NAVY_PANEL_3, Palette.GOLD_BRIGHT, Palette.GOLD],
	"ready": ["LAPOR !", Palette.STAMINA, Palette.NAVY_LINE, Palette.MOSS],
	"done": ["SELESAI", Palette.NAVY_PANEL_2, Palette.TEXT_MUTED, Palette.GOLD_DEEP],
}

var _chip: PanelContainer
var _chip_label: Label
var _title_label: Label
var _objective_label: Label
var _stage_label: Label
var _progress_bar: ProgressBar
var _progress_label: Label


func _init() -> void:
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)
	var title := Label.new()
	title.text = "QUEST"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", UiThemeScript.title_font(700))
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Palette.GOLD_BRIGHT)
	header.add_child(title)
	_chip = PanelContainer.new()
	header.add_child(_chip)
	_chip_label = Label.new()
	_chip_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_chip_label.add_theme_font_size_override("font_size", 12)
	_chip.add_child(_chip_label)
	_title_label = Label.new()
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.add_theme_color_override("font_color", Palette.GOLD_PALE)
	vbox.add_child(_title_label)
	_objective_label = Label.new()
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_objective_label)
	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size.y = 14
	_progress_bar.min_value = 0
	_progress_bar.max_value = 1
	_progress_bar.show_percentage = false
	_progress_bar.add_theme_stylebox_override("background",
		_flat(Palette.NAVY_ABYSS, Palette.GOLD_BRONZE))
	_progress_bar.add_theme_stylebox_override("fill",
		_flat(Palette.GOLD, Palette.GOLD_DEEP))
	vbox.add_child(_progress_bar)
	_progress_label = Label.new()
	_progress_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_progress_label.add_theme_font_override("font", UiThemeScript.body_bold_font())
	_progress_label.add_theme_font_size_override("font_size", 11)
	_progress_label.add_theme_color_override("font_color", Palette.TEXT_PARCHMENT)
	_progress_label.add_theme_color_override("font_outline_color", Palette.NAVY_LINE)
	_progress_label.add_theme_constant_override("outline_size", 5)
	_progress_bar.add_child(_progress_label)
	_stage_label = Label.new()
	_stage_label.add_theme_font_size_override("font_size", 12)
	_stage_label.add_theme_color_override("font_color", Palette.TEXT_MUTED)
	vbox.add_child(_stage_label)
	set_quest({})


func _flat(bg: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(0)
	style.set_content_margin_all(3)
	return style


func set_quest(q: Dictionary) -> void:
	var status := str(q.get("status", "available"))
	var chip: Array = STATUS_CHIP.get(status, STATUS_CHIP["available"])
	_chip.add_theme_stylebox_override("panel", _flat(chip[1], chip[3]))
	_chip_label.text = chip[0]
	_chip_label.add_theme_color_override("font_color", chip[2])
	_title_label.text = str(q.get("title", "Belum ada quest"))
	_objective_label.text = str(q.get("label", "Bicara dengan Tetua Wirya di alun-alun"))
	var progress := int(q.get("progress", 0))
	var need := maxi(int(q.get("need", 0)), 0)
	var show_bar := (status == "active" or status == "ready") and need > 0
	_progress_bar.visible = show_bar
	if show_bar:
		_progress_bar.max_value = need
		_progress_bar.value = need if status == "ready" else progress
		_progress_label.text = "%d / %d" % [need if status == "ready" else progress, need]
	var stage := int(q.get("stage", 0))
	_stage_label.visible = stage > 0 and status != "done"
	if _stage_label.visible:
		_stage_label.text = "Tahap %d" % stage
