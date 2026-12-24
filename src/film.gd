extends SceneTree
# dev tool: consecutive frames, to judge motion
var g
func _init(): g = load("res://main.tscn").instantiate(); root.add_child(g); call_deferred("go")
func go():
	await process_frame
	var a = OS.get_cmdline_user_args(); g.set_process(false); g.save = {"kg": 0.0, "tot": 0.0, "lv": {"arms": 1, "gut": 2, "musk": 2}, "runs": 1, "best": 0.0, "ate": 0, "out": 4, "at": 0}; g.pi = int(a[0]); g.start(); g.title = 0.0; g.hintt = 0; seed(5); var f = 0; var n = 0; var worst = 0.0; var sum = 0.0; var c = 0
	while n < 12:
		var b = null; var bd = 1e9
		for p in g.ps: if p.st < 4: var d = Vector2(p.x - g.pos.x, p.z - g.pos.z).length(); if d < bd: bd = d; b = p
		g.drag = Vector2(b.x - g.pos.x, b.z - g.pos.z).limit_length(1) if b else Vector2()
		var was = {}; for p in g.ps: if p.st < 2 and p.clip == 0 and p.bt >= 1: was[p] = [p.ph, p.a]
		g.sim(1 / 60.0); g.blood.flush(1 / 60.0); g.look = g.pos; g.cdist = 6.2; g.title = 0.0; g.hud.queue_redraw(); g.draw_world(1 / 60.0); f += 1
		for p in was: if p.st == 1: var d = fposmod(p.ph - was[p][0], 1.0); worst = maxf(worst, d); sum += d; c += 1
		if f % 10 == 0: await process_frame
		if f > int(a[1]) and f % 4 == 0: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/f%02d.png" % n); n += 1
	print("run phase per frame: avg %.4f worst %.4f of a cycle" % [sum / maxi(c, 1), worst]); quit()
