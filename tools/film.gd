extends "res://src/shots.gd"
# dev tool: follows people up close, frame by frame, through everything that can happen to them
# usage: godot --path . -s tools/film.gd -- <run|maim|grab|swell|melt> <out.png>
var W := 300; var H := 380; var sheet: Image
func go(a):
	await process_frame
	var k: String = a[0]; g.set_process(false); g.fast = false; g.hud.visible = false; g.menu.visible = false; g.pi = int(a[2]) if a.size() > 2 else 1
	g.save = {"kg": 0.0, "tot": 0.0, "lv": {"arms": 4, "hooks": 3, "bile": 2, "splash": 2, "musk": 2, "gut": 3}, "runs": 9, "best": 0.0, "ate": 0, "out": 5, "at": g.pi}; seed(5); g.start(); g.title = 0.0
	root.scaling_3d_scale = 0.1
	for m in 60:
		if m % 6 == 0: drive()
		await step(m)
	g.drag = Vector2(); g.vel = Vector3(); g.panic = true
	if k != "grab": g.arms.clear()
	var c = g.ps.filter(func(q): return q.st < 4 and not q.boss and q.gun == 0); c.sort_custom(func(x, y): return x.k * 100 + x.sc < y.k * 100 + y.sc); var cast = []; var seen = {}
	for p in c: if not seen.has(p.k) and cast.size() < 4: seen[p.k] = 1; cast.append(p)
	g.ps.assign(cast); g.gibs.clear(); g.offal.clear(); g.dn = 0; g.spawn = 99.0; var cx = 0.0; var cz = 0.0; g.pos = Vector3(0, 0, 0); g.look = g.pos; var at0 = Vector3(0, 0, g.R + 2.6)
	for i in cast.size(): var p = cast[i]; p.x = at0.x + (i - 1.5) * 0.95; p.z = at0.z + (i % 2) * 0.5; p.vx = 0; p.vz = 0; p.st = 1; p.t = 9.0; p.tx = p.x + (i - 1.5) * 0.4; p.tz = p.z + 9.0; p.a = 0.0; p.hud = 0
	var times: Array = {"run": [14, 19, 24, 29, 34, 39, 44, 49], "maim": [2, 8, 16, 26, 40, 60, 80, 100], "grab": [4, 10, 16, 22, 28, 36, 46, 60], "swell": [10, 26, 42, 54, 66, 76, 84, 88, 93, 98, 116, 150] if a.size() < 4 else (([14, 38, 58, 76]) if a[3] == "a" else [90, 102, 112, 145]), "crush": [5, 14, 24, 34, 46, 56, 66, 100], "melt": [6, 20, 34, 48, 62, 76, 90, 104]}[k]
	if k == "maim": for p in cast: g.maim(p)
	if k == "swell": for i in cast.size(): g.infect(cast[i], 0, 0.02 * i)
	if k == "melt": for p in cast: p.st = 10; p.t = 0.0; p.step = 0; p.me = 0.3
	if k == "crush": g.pos = Vector3(0, 0, -0.5); g.look = g.pos; for i in cast.size(): var p = cast[i]; p.x = (i - 1.5) * 0.75; p.z = 0.5; p.tz = 9.0
	if k == "grab": for i in cast.size(): var p = cast[i]; p.x = g.pos.x + (i - 1.5) * 0.9; p.z = g.pos.z + g.R + 0.9; p.tz = p.z + 6.0
	sheet = Image.create(W * (times.size() / 2), H * 2, false, Image.FORMAT_RGB8); var n_ = 0; var f = 0; var focus = at0
	while n_ < times.size():
		if k == "crush": g.arms.clear(); g.vel = Vector3(0, 0, 1.6 if f < 72 else -3.0); focus = Vector3(0, 0, 0.9)
		if k == "crush" and f == 2: for i in 3: cast[i].x = (i - 1) * 0.55; cast[i].z = 0.4; g.grind(cast[i], Vector3((i - 1) * 0.75, 0, 1.0).normalized())
		g.stop = 0.0; g.spawn = 99.0; g.life = g.lmax; g.pops.clear(); g.sim(1 / 60.0); g.draw_world(1 / 60.0); g.blood.flush(1 / 60.0); f += 1; if f % 30 == 0: await process_frame
		var alive = g.ps.filter(func(q): return q in cast); if alive.size() and k != "crush": focus = Vector3(); for q in alive: focus += Vector3(q.x, 0, q.z) / alive.size()
		if k == "grab": focus = g.pos + Vector3(0, 0, 0.5)
		if f == times[n_]:
			g.look = focus; g.lens.clear(); g.flash = 0.0; g.shake = 0.0; for q in 2: g.look = focus; g.draw_world(0.001)
			var D = 5.2 if a.size() < 4 else 3.6; g.cam.position = focus + Vector3(0, D * 0.70, D * 0.72); g.cam.look_at(focus + Vector3(0, 0.85, 0)); g.cam.fov = 34.0; root.scaling_3d_scale = 1.0
			await process_frame; await RenderingServer.frame_post_draw; var im = root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(W, H, Image.INTERPOLATE_LANCZOS); sheet.blit_rect(im, Rect2i(0, 0, W, H), Vector2i((n_ % (times.size() / 2)) * W, (n_ / (times.size() / 2)) * H)); print(k, " f", f, " ", cast.map(func(q): return [q.st, q.clip, q.mask, snappedf(q.sw, 0.01)])); n_ += 1; root.scaling_3d_scale = 0.1
	sheet.save_png(a[1]); print("film ", k); quit()
func step(m: int): g.stop = 0.0; g.sim(1 / 60.0); g.blood.flush(1 / 60.0); if m % 30 == 0: await process_frame
