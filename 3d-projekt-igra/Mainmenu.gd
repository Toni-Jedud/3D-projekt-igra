extends Control

@export var game_scene_path := "res://Main.tscn"   
const SAVE_PATH := "user://rekord.save"            


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _build_ui() -> void:
	# tamna pozadina
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.05)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(vbox)

	var title := Label.new()
	title.text = "U SJENI"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.9, 0.92, 1.0))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Pronađi izlaz. Ne daj da te vide."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color(0.55, 0.6, 0.7))
	vbox.add_child(subtitle)

	
	var best := _load_record()
	if best >= 0.0:
		var record := Label.new()
		record.text = "BEST TIME: %s" % _format_time(best)
		record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		record.add_theme_font_size_override("font_size", 20)
		record.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
		vbox.add_child(record)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 30)
	vbox.add_child(spacer)

	var play := _make_button("IGRAJ")
	play.pressed.connect(_on_play)
	vbox.add_child(play)

	var quit := _make_button("IZLAZ")
	quit.pressed.connect(_on_quit)
	vbox.add_child(quit)

	
	var hint := Label.new()
	hint.text = "WASD move    ·    Shift sprint    ·    C crouch    ·    F flashlight"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.4, 0.45, 0.55))
	hint.anchor_left = 0.0
	hint.anchor_right = 1.0
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_top = -40
	hint.offset_bottom = -16
	add_child(hint)


func _make_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 54)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_stylebox_override("normal", _btn_style(Color(0.10, 0.11, 0.15)))
	b.add_theme_stylebox_override("hover", _btn_style(Color(0.18, 0.20, 0.28)))
	b.add_theme_stylebox_override("pressed", _btn_style(Color(0.06, 0.07, 0.10)))
	b.add_theme_stylebox_override("focus", _btn_style(Color(0.10, 0.11, 0.15)))
	return b


func _btn_style(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(6)
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.border_color = Color(0.3, 0.35, 0.45)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _on_play() -> void:
	get_tree().change_scene_to_file(game_scene_path)


func _on_quit() -> void:
	get_tree().quit()


func _load_record() -> float:
	if not FileAccess.file_exists(SAVE_PATH):
		return -1.0
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return -1.0
	var v := f.get_double()
	f.close()
	return v


func _format_time(t: float) -> String:
	var total_ms := int(t * 1000.0)
	var minutes := total_ms / 60000
	var seconds := (total_ms / 1000) % 60
	var millis := total_ms % 1000
	return "%02d:%02d.%03d" % [minutes, seconds, millis]
