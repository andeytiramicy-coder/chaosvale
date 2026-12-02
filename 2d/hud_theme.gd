extends RefCounted

static func panel_style() -> StyleBoxFlat:
	var st = StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.08, 0.11, 0.96)
	st.border_color = Color(0.80, 0.63, 0.24)
	st.set_border_width_all(3)
	st.set_corner_radius_all(8)
	st.shadow_color = Color(0, 0, 0, 0.65)
	st.shadow_size = 8
	return st

static func inner_box_style() -> StyleBoxFlat:
	var st = StyleBoxFlat.new()
	st.bg_color = Color(0.04, 0.05, 0.07, 0.85)
	st.border_color = Color(0.32, 0.28, 0.18)
	st.set_border_width_all(1)
	st.set_corner_radius_all(5)
	return st

static func btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var st = StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(2)
	st.set_corner_radius_all(5)
	return st

static func make_lbl(parent: Control, pos: Vector2, f_size: int, col: Color) -> Label:
	var l = Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", f_size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color.BLACK)
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	parent.add_child(l)
	return l

static func make_cmd_btn(parent: Control, pos: Vector2, sz: Vector2, cb: Callable) -> Button:
	var b = Button.new()
	b.position = pos
	b.size = sz
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_stylebox_override("normal", btn_style(Color(0.14, 0.16, 0.22), Color(0.55, 0.45, 0.22)))
	b.add_theme_stylebox_override("hover", btn_style(Color(0.22, 0.25, 0.34), Color(0.90, 0.75, 0.32)))
	b.add_theme_stylebox_override("pressed", btn_style(Color(0.10, 0.11, 0.15), Color(0.95, 0.80, 0.35)))
	b.pressed.connect(cb)
	parent.add_child(b)
	return b
