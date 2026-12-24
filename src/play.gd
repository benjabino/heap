extends SceneTree
# dev tool: plays through the real input path, the way a thumb does
var g
func _init(): g = load("res://main.tscn").instantiate(); root.add_child(g); call_deferred("go")
func ev(p: Vector2, down: bool): var e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down; e.position = p; e.global_position = p; root.push_input(e, true); var t = InputEventScreenTouch.new(); t.pressed = down; t.position = p; root.push_input(t, true)
func mv(p: Vector2): var t = InputEventScreenDrag.new(); t.position = p; root.push_input(t, true)
func shot(n): await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/p%s.png" % n)
var hit := false
func go():
	for i in 4: await process_frame
	g.save = {"kg": 0.0, "tot": 0.0, "lv": {}, "runs": 0, "best": 0.0, "ate": 0, "out": 0, "at": 0}; g.pi = 0; g.start(); var a = g.pos; ev(Vector2(200, 500), true)
	for i in 30: mv(Vector2(200, 500 - i * 3)); await process_frame
	ev(Vector2(200, 410), false); print("dragged, moved ", (g.pos - a).length()); g.bile = 1.0; ev(Vector2(200, 600), true); await process_frame; ev(Vector2(200, 600), false); await process_frame; print("tap vomits: ", g.bile < 0.9); await shot("run")
	g.save.kg = 90000.0; g.kg = 900.0; g.kills = 14; g.finish(); for i in 25: await process_frame
	await shot("den"); var w = g.web; ev(w.rb().get_center(), true); ev(w.rb().get_center(), false); await process_frame; print("bought arms: ", g.lv("arms"), " left ", g.save.kg)
	for i in 60:
		await process_frame
		if g.birth > 0.55 and not hit: hit = true; print("birth, pieces ", g.gibs.size()); await shot("birth")
	await shot("after"); var q = w.rh(); ev(Vector2(q.end.x - 20, q.get_center().y), true); ev(Vector2(q.end.x - 20, q.get_center().y), false); await process_frame; await process_frame; await shot("out"); ev(q.get_center(), true); ev(q.get_center(), false); for i in 6: await process_frame
	print("broke out to place ", g.pi, " mode ", g.mode, " left ", g.save.kg); await shot("city"); quit()
