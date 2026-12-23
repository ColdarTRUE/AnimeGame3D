extends CanvasLayer

const ITEM_BG_COLOR := Color(0.09, 0.11, 0.21, 0.90)
const ITEM_BORDER_COLOR := Color(0.45, 0.56, 0.85, 0.52)

@export var toggle_key: Key = KEY_TAB

@onready var panel: Panel = $Panel
@onready var count_label: Label = $Panel/Margin/VBox/CountLabel
@onready var empty_label: Label = $Panel/Margin/VBox/EmptyLabel
@onready var cards_scroll: ScrollContainer = $Panel/Margin/VBox/CardsScroll
@onready var cards_list: VBoxContainer = $Panel/Margin/VBox/CardsScroll/CardsList
@onready var close_btn: Button = $Panel/Margin/VBox/CloseBtn

var is_open: bool = false

var _player: Node
var _wardrobe_hud: Node
var _talk_area: Node
var _pause_menu: Node


func _ready() -> void:
	visible = false
	is_open = false
	_resolve_refs()
	if close_btn:
		close_btn.pressed.connect(close_menu)


func _input(event: InputEvent) -> void:
	if get_tree() and get_tree().paused:
		return
	if InputMap.has_action(&"inventory_toggle") and event.is_action_pressed(&"inventory_toggle") and not event.is_echo():
		if is_open:
			close_menu()
			get_viewport().set_input_as_handled()
		elif _can_open():
			open_menu()
			get_viewport().set_input_as_handled()
		return
	if is_open and (event.is_action_pressed("ui_cancel") or (InputMap.has_action(&"ui_cancel_menu") and event.is_action_pressed(&"ui_cancel_menu"))):
		close_menu()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == toggle_key:
			if is_open:
				close_menu()
				get_viewport().set_input_as_handled()
			elif _can_open():
				open_menu()
				get_viewport().set_input_as_handled()
			return


func open_menu() -> void:
	_resolve_refs()
	if is_open:
		return
	is_open = true
	visible = true
	if _player and _player.has_method("set_ui_locked"):
		_player.call("set_ui_locked", true)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	refresh()


func close_menu() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	if _player and is_instance_valid(_player) and _player.has_method("set_ui_locked"):
		_player.call("set_ui_locked", false)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func refresh() -> void:
	_resolve_refs()
	_clear_card_rows()

	var cards: Array = []
	if _player and is_instance_valid(_player) and _player.has_method("get_collected_cards"):
		var raw_cards: Variant = _player.call("get_collected_cards")
		if raw_cards is Array:
			cards = raw_cards

	if count_label:
		count_label.text = "Zebrane przedmioty: %d" % cards.size()

	var has_cards := not cards.is_empty()
	if empty_label:
		empty_label.visible = not has_cards
	if cards_scroll:
		cards_scroll.visible = has_cards

	if not has_cards or cards_list == null:
		return

	for entry in cards:
		if entry is Dictionary:
			cards_list.add_child(_build_card_row(entry as Dictionary))


func _can_open() -> bool:
	if get_tree() and get_tree().paused:
		return false
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner is LineEdit or focus_owner is TextEdit:
		return false

	_resolve_refs()
	if _player and is_instance_valid(_player):
		if bool(_player.get("is_dead")) or bool(_player.get("_is_respawning")) or bool(_player.get("_is_waking_intro")):
			return false
		if bool(_player.get("ui_locked")) or bool(_player.get("dialogue_locked")):
			return false
	if _wardrobe_hud and is_instance_valid(_wardrobe_hud) and bool(_wardrobe_hud.get("is_open")):
		return false
	if _talk_area and is_instance_valid(_talk_area) and bool(_talk_area.get("is_talking")):
		return false
	if _pause_menu and is_instance_valid(_pause_menu) and bool(_pause_menu.get("is_paused")):
		return false
	return true


func _resolve_refs() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_parent()
	var scene_root := get_tree().current_scene if get_tree() else null
	if scene_root == null:
		return
	if _wardrobe_hud == null or not is_instance_valid(_wardrobe_hud):
		_wardrobe_hud = scene_root.find_child("WardrobeHUD", true, false)
	if _talk_area == null or not is_instance_valid(_talk_area):
		_talk_area = scene_root.find_child("TalkArea", true, false)
	if _pause_menu == null or not is_instance_valid(_pause_menu):
		_pause_menu = scene_root.find_child("PauseMenu", true, false)


func _clear_card_rows() -> void:
	if cards_list == null:
		return
	for child in cards_list.get_children():
		cards_list.remove_child(child)
		child.queue_free()


func _build_card_row(entry: Dictionary) -> Control:
	var item_panel := PanelContainer.new()
	item_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var style := StyleBoxFlat.new()
	style.bg_color = ITEM_BG_COLOR
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = ITEM_BORDER_COLOR
	style.set_corner_radius_all(8)
	style.content_margin_left = 12.0
	style.content_margin_top = 10.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 10.0
	item_panel.add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 14)
	item_panel.add_child(hbox)

	var tex_rect := TextureRect.new()
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex_rect.custom_minimum_size = Vector2(46.0, 66.0)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var raw_tex: Variant = entry.get("texture", null)
	if raw_tex is Texture2D:
		tex_rect.texture = _crop_card_thumbnail(raw_tex as Texture2D)
	hbox.add_child(tex_rect)

	var text_col := VBoxContainer.new()
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_col.add_theme_constant_override("separation", 4)
	hbox.add_child(text_col)

	var title_lbl := Label.new()
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_lbl.text = str(entry.get("name", "Nieznana karta"))
	title_lbl.add_theme_color_override("font_color", Color(0.93, 0.96, 1.0, 1.0))
	title_lbl.add_theme_font_size_override("font_size", 18)
	text_col.add_child(title_lbl)

	var desc_lbl := Label.new()
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_lbl.text = str(entry.get("description", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_color_override("font_color", Color(0.75, 0.82, 0.95, 0.92))
	desc_lbl.add_theme_font_size_override("font_size", 14)
	text_col.add_child(desc_lbl)

	return item_panel


func _crop_card_thumbnail(tex: Texture2D) -> Texture2D:
	var img := tex.get_image()
	if img == null or img.is_empty() or img.is_compressed():
		return tex
	var used := img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0 or used.size == img.get_size():
		return tex
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(Vector2(used.position), Vector2(used.size))
	return atlas
