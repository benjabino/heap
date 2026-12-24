class_name BloodLayer extends SubViewport
# The floor remembers: every splat is painted once into this texture and slowly dries.
var pad: Node2D; var q: Array = []; var sheet: Texture2D; var dry := 0.0; var wipe := true; var H := 17.0
func _init():
	size = Vector2i(2048, 2048); disable_3d = true; transparent_bg = false; render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER; render_target_update_mode = SubViewport.UPDATE_ALWAYS
	pad = Node2D.new(); add_child(pad); sheet = load("res://tex/stamps.png"); pad.draw.connect(_paint)
func add(k: int, x: float, z: float, s: float, a: float = -99.0, al: float = 1.0, bile: bool = false):
	if q.size() < 90 and absf(x) < H and absf(z) < H: q.append([k, x, z, s, randf() * TAU if a < -90.0 else a, al, bile])
func flush(dt: float):
	dry += dt; pad.queue_redraw()
func _paint():
	if wipe: wipe = false; pad.draw_rect(Rect2(0, 0, size.x, size.y), Color.BLACK)
	if dry > 0.8: dry = 0.0; pad.draw_rect(Rect2(0, 0, size.x, size.y), Color(0, 0, 0, 0.022))
	for s in q:
		var k: int = s[0]; var w: float = s[3] / (2.0 * H) * size.x; var fan = k > 7 and k < 12
		pad.draw_set_transform(Vector2(s[1] / (2.0 * H) + 0.5, s[2] / (2.0 * H) + 0.5) * size.x, s[4], Vector2(1, 0.7 if k > 11 and k < 15 else 1.0))
		pad.draw_texture_rect_region(sheet, Rect2(0.0 if fan else -w * 0.5, -w * 0.5, w, w), Rect2((k % 4) * 256 + 4, (k / 4) * 256 + 4, 246, 246), Color(0, 1, 0, s[5]) if s[6] else Color(1, 0, 0, s[5]))
	q.clear()
