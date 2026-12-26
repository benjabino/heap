class_name Menu extends Control
# The pause menu: carry on, go spend what you ate, or start over from nothing.
var g; var btn: Button; var panel: ColorRect; var go: Button; var up: Button; var wipe: Button; var sure := false; var info: Label
func _init(game): g = game; set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
func make(s: String, par: Control, c: Color, f: Callable) -> Button:
	var b = Button.new(); b.text = s; b.focus_mode = FOCUS_NONE; b.add_theme_font_override("font", g.anton); b.add_theme_font_size_override("font_size", 24)
	for k in ["normal", "hover", "pressed"]: var x = StyleBoxFlat.new(); x.bg_color = c.lightened(0.15) if k == "pressed" else c; b.add_theme_stylebox_override(k, x)
	b.pressed.connect(f); par.add_child(b); return b
func _ready():
	btn = make("II", self, Color(0.17, 0.05, 0.045, 0.9), func(): show_menu(true))
	panel = ColorRect.new(); panel.color = Color(0.02, 0.006, 0.008, 0.9); panel.set_anchors_preset(PRESET_FULL_RECT); panel.visible = false; add_child(panel)
	go = make("Keep going", panel, Color(0.66, 0.07, 0.06), func(): show_menu(false))
	up = make("End run and upgrade", panel, Color(0.36, 0.055, 0.05), func(): show_menu(false); g.panic = true; g.life = 0.0)
	info = Label.new(); info.add_theme_font_override("font", g.narrow); info.add_theme_font_size_override("font_size", 12); info.modulate = Color(1, 0.8, 0.75, 0.35); info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; panel.add_child(info)
	wipe = make("Erase my save", panel, Color(0.13, 0.035, 0.035), restart)
func show_menu(on: bool): sure = false; wipe.text = "Erase my save"; panel.visible = on; g.hud.visible = not on; info.text = "%d fps   sharpness %d%%%s   saver %d" % [roundi(g.fpsn), roundi(get_viewport().scaling_3d_scale * 100), "+" if g.upsc else "", g.thrift]; g.drag = Vector2(); g.pid = -1
func restart(): # one tap asks, the second one does it
	if not sure: sure = true; wipe.text = "Erase everything? Tap again"; return
	show_menu(false); g.wipe()
func _process(_dt):
	var run = g.mode == "run"; btn.visible = not panel.visible and not g.web.over and (not run or g.ending <= 0); btn.size = Vector2(44, 44); btn.position = Vector2(14, size.y - 82) if run else Vector2(14, 48)
	info.size = Vector2(size.x, 24); info.position = Vector2(0, size.y - 34); up.visible = run; for i in 3: var b = [go, up, wipe][i]; b.size = Vector2(size.x - 72, 66) if i < 2 else Vector2(210, 48); b.position = Vector2(36, size.y * 0.36 + i * 82) if i < 2 else Vector2(size.x * 0.5 - 105, size.y - 120)
