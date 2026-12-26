extends "res://src/shots.gd"
# dev tool: real play in a full crowd, HUD on, the camera you actually get. films the next kills that matter, four pictures each
# usage: godot --path . -s tools/chaos.gd -- <place> <crush|burst|torn> <out.png>
func go(a):
	await process_frame; var pl_ = int(a[0]); g.set_process(false); g.fast = true; g.menu.visible = false; root.scaling_3d_scale = 0.1
	g.save = {"kg": 0.0, "tot": 0.0, "lv": {"arms": 4, "hooks": 2, "musk": 5, "gut": 4, "maw": 2, "bile": 3, "splash": 2, "heart": 4}, "runs": 9, "best": 0.0, "ate": 0, "out": pl_, "at": pl_}
	g.pi = pl_; seed(7); g.start(); g.title = 0.0; for m in 60 * 14:
		if m % 6 == 0: drive()
		g.life = g.lmax; g.stop = 0.0; g.sim(1 / 60.0)
	g.fast = false; var out = Image.create(1500, 650, false, Image.FORMAT_RGB8); var n = 0; var T0 = Time.get_ticks_msec()
	for m in 30: g.scd = 1.0; step(m, true) # the warm-up above never moves the camera. let it catch up before anything is photographed
	for k in [0 if a[1] == "crush" else 1 if a[1] == "burst" else 2]:
		var m = 0
		while m < 60 * 9 and Time.get_ticks_msec() - T0 < 45000:
			if a[1] == "burst": g.starc = true; g.scd = minf(g.scd, 0.5)
			if a[1] == "burst" and m > 90 and m % 45 == 0: # the same infection your vomit gives, so the film need not wait for luck
				for p in g.ps: if p.st < 4 and not p.boss and p.gun == 0 and p.mask & 63 == 63 and p.me < 0.1 and Vector2(p.x - g.pos.x, p.z - g.pos.z).length() < g.R + 4.0: g.infect(p, 0, 0.0); break
			if a[1] == "crush": g.starc = false; g.scd = maxf(g.scd, -2.9) # wait for its turn
			if a[1] == "crush" and m > 40 and m % 20 == 0 and g.staro == null: # the same crush your edge gives, started by hand so the film need not wait for luck
				g.scd = -0.1; for p in g.ps: if p.st < 4 and not p.boss and p.gun == 0 and p.mask & 63 == 63 and p.me < 0.1 and p.z > g.pos.z + g.R * 0.5 and absf(p.x - g.pos.x) < g.R * 1.2 and Vector2(p.x - g.pos.x, p.z - g.pos.z).length() < g.R + 2.5: g.grind(p, Vector3(p.x - g.pos.x, 0, p.z - g.pos.z).normalized()); break
			step(m, true); m += 1; if m % 20 == 0: await process_frame
			if g.staro != null and g.stark > 0.5 and ("crush" if "mush" in g.staro else "burst" if g.staro.st == 9 else "torn") == a[1]: break
		print("CHAOS kill ", k, " star ", g.staro, " people ", g.ps.size(), " R ", g.R, " after ", m)
		for q in 5:
			root.scaling_3d_scale = 0.9; pass
			var sp = g.cam.unproject_position(g.starp + Vector3(0, 0.8, 0)); print("CHAOS at ", (sp / Vector2(300, 650)).snapped(Vector2(0.01, 0.01)), " light ", snappedf(g.stark, 0.01), " state ", (g.staro.mush if "mush" in g.staro else [g.staro.st, snappedf(g.staro.t, 0.01)]) if g.staro != null else "over", " off ", (g.starp - g.pos).snapped(Vector3(0.1, 0.1, 0.1)), " R ", snappedf(g.R, 0.1)); g.hud.queue_redraw(); await process_frame; await RenderingServer.frame_post_draw; var im = root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(300, 650, Image.INTERPOLATE_LANCZOS); out.blit_rect(im, Rect2i(0, 0, 300, 650), Vector2i(q * 300, 0)); root.scaling_3d_scale = 0.1
			var goal_: float = [[0.18, 0.36, 0.56, 0.84, 9.0], [0.70, 1.20, 1.60, 9.0, 9.0], [9.0, 9.0, 9.0, 9.0, 9.0]][k][q]; var who_ = g.staro # the next photo is taken at the next stage of this same death
			for z in [70, 110, 13][k]:
				step(z, z % 6 == 0); if z % 25 == 24: await process_frame
				if k < 2 and (g.staro != who_ or who_ == null): for y in 8: step(y, y == 5)
				if k < 2 and (g.staro != who_ or who_ == null): break
				if k < 2 and ((who_.mush if "mush" in who_ else 99.0) if k == 0 else (who_.t if who_.st == 9 else 99.0)) >= goal_: break
				if k == 1 and who_.st != 9: for y in 8: step(y, y == 5)
				if k == 1 and who_.st != 9: break
			print("CHAOS shot ", q, " ms ", Time.get_ticks_msec() - T0)
	out.save_png(a[2]); print("film chaos"); quit()
func step(m: int, dr: bool): # exactly what the phone runs, freeze frames and camera included
	if dr and m % 6 == 0: drive()
	g.life = g.lmax; g._process(1 / 60.0); for q in g.pops: q[1] -= 1 / 60.0
	for q in g.calls: q[1] -= 1 / 60.0
	g.pops = g.pops.filter(func(q): return q[1] > 0); g.calls = g.calls.filter(func(q): return q[1] > 0)
