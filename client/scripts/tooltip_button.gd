extends Button
## Tombol dengan tooltip kaya item/skill (D01-H15): isi tooltip_data
## (format di item_tooltip.gd), hover menampilkan panel berbingkai
## rarity. tooltip_text tetap diisi judul sebagai pemicu hover +
## fallback teks. Tanpa tooltip_data, perilaku = Button biasa.

const ItemTooltipScript := preload("res://scripts/item_tooltip.gd")

var tooltip_data: Dictionary = {}


func set_tooltip_data(data: Dictionary) -> void:
	tooltip_data = data
	tooltip_text = str(data.get("title", ""))


func _make_custom_tooltip(_for_text: String) -> Control:
	if tooltip_data.is_empty():
		return null
	return ItemTooltipScript.build(tooltip_data)
