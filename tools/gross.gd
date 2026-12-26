extends "res://src/shots.gd"
# dev tool: stages the same gore scenes in every build so the gross critic can compare like with like
# usage: godot --path . -s tools/gross.gd -- <scene> <out.png>
const SCENES = {"first_kills": [0, 6], "torn_limbs": [1, 6], "infection": [1, 6], "pop": [1, 6], "eruption": [1, 16], "huge": [5, 26]}
func go(a):
	await process_frame
	var k: String = a[0]; var sc = SCENES[k]; var late = sc[1] > 6
	g.set_process(false); g.fast = false; g.hud.visible = false; g.menu.visible = false; root.scaling_3d_scale = 0.1; g.pi = sc[0]
	g.save = {"kg": 0.0, "tot": 0.0, "lv": {"arms": 5, "hooks": 2, "musk": 3, "gut": 5, "maw": 2, "slime": 2, "bile": 3, "splash": 2, "heart": 4} if late else ({} if k == "first_kills" else {"arms": 2, "bile": 2, "splash": 2, "musk": 3}), "runs": 9, "best": 0.0, "ate": 0, "out": sc[0] if k == "huge" else 1, "at": sc[0]}
	seed(5); g.start(); g.title = 0.0
	if k == "huge": # skyscraper sized, in New York: run there fast, then watch a tower go
		g.fast = true
		for m in 60 * 120: 
			if g.tall > 60.0 or g.fin: break
			if m % 6 == 0: drive()
			g.life = g.lmax; g.stop = 0.0; g.sim(1 / 60.0)
		g.fast = false
	for m in (60 * int(sc[1]) if k != "huge" else 90):
		g.life = maxf(g.life, 6.5)
		if m % 6 == 0: drive(); g.bile = minf(g.bile, 0.6)
		await step(m)
	g.life = g.lmax
	match k:
		"torn_limbs":
			var c = near(8); for i in c.size(): var p = c[i]; ring(p, i, 1.5); g.maim(p); if i % 2: g.maim(p)
			for m in 34: await step(m)
		"infection", "pop":
			g.arms.clear(); g.drag = Vector2(); g.vel = Vector3(); var c = near(14); g.ps.assign(c)
			for i in c.size(): ring(c[i], i, 1.8); c[i].st = 3; c[i].t = 9.0; c[i].n = 0
			for i in 4: g.infect(c[i * 3], 3, 0.0); c[i * 3].x = g.pos.x + [-1.05, 1.0, -1.15, 1.05][i]; c[i * 3].z = g.pos.z + [-1.9, -2.2, 1.7, 2.0][i] # close enough to be in the picture
			if c.size() > 13: c[13].st = 10; c[13].t = 0.0; c[13].me = 0.5; c[13].step = 0
			for m in (66 if k == "infection" else 110): await step(m)
		"huge":
			g.drag = Vector2(); g.vel = Vector3(); var bq = null; for q in g.pl.props: if q.kind == "tower" and q.need < g.R * 1.6 and absf(q.x - g.pos.x) < 4.0 and absf(q.z - g.pos.z) < 11.0 and (bq == null or q.r * q.h > bq.r * bq.h): bq = q
			if bq: g.smash(bq); for m in 38: g.vel = Vector3(); await step(m)
		"eruption": g.drag = Vector2(); g.erupt(); for m in 62: await step(m)
	if k == "huge": g.burst_t = 0.0 # judged from the everyday camera, never the eruption close-up
	g.punch = 0.0; g.pcd = 9.0; g.cdist = g.far_off(g.R) * (0.80 if g.burst_t > 0.0 else 1.0) # the kill close-up is over before the picture
	g.lens.clear(); g.flash = 0.0; g.shake = 0.0; g.mad = 0.0; root.scaling_3d_scale = 0.9
	g.vel = Vector3(); g.lead = Vector3(); g.look = g.pos # every scene framed the same way: on the mound, camera settled
	for q in 10: g.draw_world(0.03 if k != "huge" else 0.15)
	await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[1]); print("shot ", k); quit()
func step(m: int): g.stop = 0.0; g.sim(1 / 60.0); g.blood.flush(1 / 60.0); if m % 30 == 0: await process_frame
func near(n: int) -> Array:
	var c = g.ps.filter(func(q): return q.st < 4 and not q.boss and q.gun == 0); c.sort_custom(func(a, b): return Vector2(a.x - g.pos.x, a.z - g.pos.z).length() < Vector2(b.x - g.pos.x, b.z - g.pos.z).length()); return c.slice(0, n)
func ring(p, i: int, r: float): var an = i * 0.75; p.x = g.pos.x + cos(an) * (g.R + r + i * 0.1); p.z = g.pos.z + 0.6 + sin(an) * (g.R + r + i * 0.1)
