extends Node
## Shared pixel-art UI construction helpers.

const W := 480
const H := 270

const BG := Color("#12101a")
const PANEL := Color("#241a2e")
const PANEL_LIGHT := Color("#342442")
const BORDER := Color("#6a5568")
const TEXT := Color("#f4ead8")
const MUTED := Color("#b8a8c0")
const GOLD := Color("#ffd76a")
const TEAL := Color("#7fe6e6")
const RED := Color("#ff8a6a")
const GREEN := Color("#c9d86a")
const BLUE := Color("#9fd8ff")
const PINK := Color("#ffb8d0")

var font: Font
var frame_panel: Texture2D
var frame_button: Texture2D
var frame_slot: Texture2D


func _ready() -> void:
	font = load("res://assets/fonts/PixelifySans.ttf")
	frame_panel = load("res://assets/ui/frame_panel.png")
	frame_button = load("res://assets/ui/frame_button.png")
	frame_slot = load("res://assets/ui/frame_slot.png")


func theme() -> Theme:
	var t := Theme.new()
	t.default_font = font
	t.default_font_size = 9
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_shadow_color", "Label", Color(0.02, 0.01, 0.04, 0.8))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_stylebox("panel", "PanelContainer", panel_style(PANEL))
	t.set_stylebox("panel", "Panel", panel_style(PANEL))
	return t


func panel_style(color: Color = PANEL, border: Color = BORDER) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	s.set_border_width_all(1)
	s.set_content_margin_all(4)
	s.corner_radius_top_left = 0
	s.corner_radius_top_right = 0
	s.corner_radius_bottom_left = 0
	s.corner_radius_bottom_right = 0
	return s


func button_style(color: Color, border: Color = BORDER) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	s.set_border_width_all(1)
	s.content_margin_left = 5
	s.content_margin_right = 5
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	return s


func make_button(text: String, size: int = 9, min_size: Vector2 = Vector2(0, 20)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color("#ffffff"))
	b.add_theme_color_override("font_focus_color", GOLD)
	b.add_theme_color_override("font_pressed_color", GOLD)
	b.add_theme_color_override("font_disabled_color", Color("#6a5a72"))
	b.add_theme_stylebox_override("normal", button_style(Color("#2e2340")))
	b.add_theme_stylebox_override("hover", button_style(Color("#45305a"), GOLD))
	b.add_theme_stylebox_override("pressed", button_style(Color("#5a3a70"), GOLD))
	b.add_theme_stylebox_override("focus", button_style(Color("#3a2a4a"), GOLD))
	b.add_theme_stylebox_override("disabled", button_style(Color("#1a1424"), Color("#3a2e44")))
	b.pressed.connect(func(): Audio.sfx("click"))
	b.focus_entered.connect(func(): Audio.sfx("select", 1.05, 0.4))
	return b


func make_label(text: String, size: int = 9, color: Color = TEXT, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.04, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func make_title(text: String, size: int = 24, color: Color = GOLD) -> Label:
	var l := make_label(text, size, color, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Color("#2a1626"))
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func make_panel(rect: Rect2, color: Color = PANEL) -> NinePatchRect:
	var p := NinePatchRect.new()
	p.texture = frame_panel
	p.patch_margin_left = 5
	p.patch_margin_right = 5
	p.patch_margin_top = 5
	p.patch_margin_bottom = 5
	p.position = rect.position
	p.size = rect.size
	p.modulate = color
	return p


func make_icon(path: String, icon_size: Vector2 = Vector2(14, 14)) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load(path) if ResourceLoader.exists(path) else null
	tr.custom_minimum_size = icon_size
	tr.size = icon_size
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return tr


func make_bar(value: float, maximum: float, color: Color, bar_size: Vector2 = Vector2(70, 6)) -> ProgressBar:
	var p := ProgressBar.new()
	p.min_value = 0
	p.max_value = maximum
	p.value = value
	p.show_percentage = false
	p.custom_minimum_size = bar_size
	p.size = bar_size
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#1a1424")
	bg.border_color = Color("#4a3a54")
	bg.set_border_width_all(1)
	var fg := StyleBoxFlat.new()
	fg.bg_color = color
	p.add_theme_stylebox_override("background", bg)
	p.add_theme_stylebox_override("fill", fg)
	return p


func overlay(color: Color = Color(0.04, 0.03, 0.07, 0.72)) -> ColorRect:
	var c := ColorRect.new()
	c.color = color
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	return c


func full_rect(node: Control) -> Control:
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0
	return node


func place(node: Control, x: float, y: float, w: float, h: float) -> Control:
	node.position = Vector2(x, y)
	node.size = Vector2(w, h)
	return node


func hsep(height: float = 1.0, color: Color = BORDER) -> ColorRect:
	var c := ColorRect.new()
	c.color = color
	c.custom_minimum_size = Vector2(0, height)
	return c


func portrait(name: String, size: float = 48.0) -> TextureRect:
	var path := "res://assets/portraits/%s.png" % name
	if not ResourceLoader.exists(path):
		path = "res://assets/portraits/elara_neutral.png"
	var tr := make_icon(path, Vector2(size, size))
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return tr


func sprite_thumb(path: String, frame_w: int, frame_h: int, index: int, scale: float = 2.0) -> TextureRect:
	var tr := TextureRect.new()
	if not ResourceLoader.exists(path):
		return tr
	var atlas := AtlasTexture.new()
	atlas.atlas = load(path)
	var cols := maxi(1, int(atlas.atlas.get_width() / frame_w))
	var col := index % cols
	var row := index / cols
	atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
	tr.texture = atlas
	tr.custom_minimum_size = Vector2(frame_w * scale, frame_h * scale)
	tr.size = tr.custom_minimum_size
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return tr


func make_slider(value: float, minv: float = 0.0, maxv: float = 1.0, step: float = 0.05) -> HSlider:
	var s := HSlider.new()
	s.min_value = minv
	s.max_value = maxv
	s.step = step
	s.value = value
	s.custom_minimum_size = Vector2(120, 14)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#1a1424")
	bg.border_color = BORDER
	bg.set_border_width_all(1)
	var fg := StyleBoxFlat.new()
	fg.bg_color = TEAL
	s.add_theme_stylebox_override("slider", bg)
	s.add_theme_stylebox_override("grabber_area", fg)
	s.add_theme_stylebox_override("grabber_area_highlight", fg)
	return s


func clear(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func title_with_rule(text: String, width: float = 440.0) -> Control:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(width, 28)
	box.add_theme_constant_override("separation", 2)
	var t := make_title(text, 14, GOLD)
	box.add_child(t)
	box.add_child(hsep(1, BORDER))
	return box


func item_description(item: Dictionary) -> String:
	var cat := str(item.get("cat", ""))
	var labels := {
		"outfit": "Veshje", "hat": "Kapele", "staff": "Shkop",
		"hair_color": "Ngjyrë flokësh", "hair_style": "Stil flokësh",
		"consumable": "Ilaç", "upgrade": "Përmirësim",
	}
	return "%s • %s" % [str(labels.get(cat, "Objekt")), str(item.get("desc", ""))]
