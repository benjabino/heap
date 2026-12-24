extends SceneTree
# dev tool: consecutive frames, to judge motion
var g
func _init(): g = load("res://main.tscn").instantiate(); root.add_child(g); call_deferred("go")
func go():
	await process_frame
	var a = OS.get_cmdline_user_args(); g.set_process(false); g.save = {"kg": 0.0, "tot": 0.0, "lv": JSON.parse_string(a[3]) if a.size() > 3 else {"arms": 1}, "runs": 9, "best": 0.0, "ate": 0, "out": 4, "at": 0}; g.pi = int(a[0]); g.start(); g.title = 0.0; g.hintt = 0; seed(5); var f = 0; var n = 0; var worst = 0.0; var sum = 0.0; var c = 0; var seen = false
	while n < 12:
		var b = null; var bd = 1e9
		for p in g.ps: if p.st < 4: var d = Vector2(p.x - g.pos.x, p.z - g.pos.z).length(); if d < bd: bd = d; b = p
		g.drag = Vector2(b.x - g.pos.x, b.z - g.pos.z).limit_length(1) if b else Vector2()
		if g.pi == 5: # hunt buildings it can break
			var bq = null; var bz = 1e9; for q in g.pl.props: if g.R >= q.need: var d = Vector2(q.x - g.pos.x, q.z - g.pos.z).length() - q.r; if d < bz: bz = d; bq = q
			if bq: g.drag = Vector2(bq.x - g.pos.x, bq.z - g.pos.z).normalized()
		var was = {}; for p in g.ps: if p.st < 2 and p.clip == 0 and p.bt >= 1: was[p] = [p.ph, p.a]
		if f == int(a[1]) + 90: g.bile = 1.0; g.vomit()
		g.sim(1 / 60.0); g.blood.flush(1 / 60.0); g.look = g.pos; g.cdist = 8.0 + g.R * 5.0; g.title = 0.0; g.flash = 0.0; g.hud.queue_redraw(); g.draw_world(1 / 60.0); f += 1
		for p in was: if p.st == 1: var d = fposmod(p.ph - was[p][0], 1.0); worst = maxf(worst, d); sum += d; c += 1
		if g.mad > 0 and not seen: seen = true; print("frenzy at ", f / 60.0, "s, kills ", g.kills)
		if a.size() > 4: for p in g.ps: if p.st == 5 and p.t < 0.02: p.fin = (n / 2) % 5 + 1
		if f % 30 == 0: await process_frame
		if f > int(a[1]) and (a.size() < 5 or g.ps.any(func(p): return p.st == 5 and p.t > 0.3)) and f % int(a[2]) == 0: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/f%02d.png" % n); n += 1
	print("S ", g.S, " tall ", g.size_m()); print("limbs ", g.lgot, " kills ", g.kills, " frenzies ", g.frn); print("run phase per frame: avg %.4f worst %.4f of a cycle" % [sum / maxi(c, 1), worst]); quit()
