extends SceneTree
# dev tool: plays the game by itself and saves pictures, or times the simulation
var g; var n := 0; var jobs := []; var t := 0.0; var out := "/tmp/"
func _init():
	var a = OS.get_cmdline_user_args(); g = load("res://main.tscn").instantiate(); g.save = {"kg": 0.0, "tot": 0.0, "lv": {}, "runs": 5, "best": 0.0, "ate": 0}; root.add_child(g); call_deferred("go", a)
func drive():
	var b = null; var bs = -1e9
	for p in g.ps:
		if p.st < 4:
			var c = 0; for q in g.ps: if q.st < 4 and absf(q.x - p.x) + absf(q.z - p.z) < 2.4: c += 1
			var s = c * 1.1 - Vector2(p.x - g.pos.x, p.z - g.pos.z).length() - (6 if p.boss and g.R < 2 else 0); if s > bs: bs = s; b = p
	if not g.eatp: # scraps first
		b = null; var bd = 1e9; for q in g.bits: var d = Vector2(q[0] - g.pos.x, q[1] - g.pos.z).length() - 3.0 * g.BITS[q[2]][1] / g.size_m(); if g.BITS[q[2]][1] < g.size_m() * 0.9 and d < bd: bd = d; b = {"x": q[0], "z": q[1]}
	if b: g.drag = Vector2(b.x - g.pos.x, b.z - g.pos.z).limit_length(1)
	if g.bile >= 1: var c = 0; for q in g.ps: if q.st < 4 and Vector2(q.x - g.pos.x, q.z - g.pos.z).length() < g.R + 2.6: c += 1
	if g.bile >= 1 and randf() < 0.2: g.vomit()
func go(a):
	await process_frame
	g.save = {"kg": 0.0, "tot": 0.0, "lv": {}, "runs": 9, "best": 0.0, "ate": 0, "out": 0, "at": 0}; g.pi = 0; g.set_process(false); g.fast = false; if a[0] == "time" and a.size() > 1: g.pi = int(a[1])
	if a[0] == "time":
		g.save.lv = {"arms": 8, "hooks": 3, "fling": 3, "crawl": 4, "musk": 8, "gut": 7, "maw": 4, "tongue": 4, "ribs": 4, "slime": 4, "heart": 4, "bile": 6, "splash": 4, "shard": 3, "pool": 3, "scream": 3}; g.start(); var worst = 0; var sum = 0; var m = 0; var dw = 0
		while not g.fin and m < 60 * 50:
			if m % 6 == 0: drive()
			var u = Time.get_ticks_usec(); g.sim(1 / 60.0); var v = Time.get_ticks_usec(); if g.mode == "run": g.draw_world(1 / 60.0)
			var w = Time.get_ticks_usec(); sum += v - u; dw += w - v; worst = maxi(worst, w - u); m += 1; if m % 600 == 0: print("t=%d kills=%d ps=%d gibs=%d drops=%d R=%.1f S=%.1f tall=%dm props=%d" % [m / 60, g.kills, g.ps.size(), g.gibs.size(), g.dn, g.R, g.S, g.size_m(), g.pl.props.size()]); g.blood.q.clear()
			g.blood.q.clear()
		print("sim avg %.2f ms, draw avg %.2f ms, worst %.2f ms" % [sum / 1000.0 / m, dw / 1000.0 / m, worst / 1000.0]); quit(); return
	if a[0] == "bot":
		g.save.runs = 0; g.fast = true; DB.E = float(a[2]); var tot = 0.0; var line = ""
		for r in int(a[1]):
			g.start(); var f = 0
			while not g.fin and f < 40 * 240:
				if f % 8 == 0: drive()
				g.stop = 0; g.sim(1 / 40.0); f += 1
			tot += f / 40.0 + 9; line += "%dk/%s/%s " % [g.kills, DB.fmt(g.kg), g.mt(g.tall)]; var bought = []
			if g.opened: g.pi = int(g.save.out); print("%.0f min OPENED %s, %d mutations" % [tot / 60, Place.D[g.pi].n, g.total()])
			for i in 30:
				var k = ""; var kc = 1e18; for q in DB.U: if g.web.open(q) and g.lv(q) < DB.U[q].max: var c = g.web.cost(q); if c < kc: kc = c; k = q
				if k == "" or g.save.kg < kc: break
				g.save.kg -= kc; g.save.lv[k] = g.lv(k) + 1; bought.append(k)
			line += "+%d(%d) " % [bought.size(), g.total()]; if r % 6 == 5: print("%.0f min  %s" % [tot / 60, line]); line = ""
			if g.total() >= 90: print("%.0f min  %s" % [tot / 60, line]); break
		print("levels ", g.total(), " ", g.save.lv, " at ", tot / 60); quit(); return
	var sets = JSON.parse_string(FileAccess.get_file_as_string(a[1])); var i = 0
	for s in sets:
		g.save.lv = {}; for k in s.lv: g.save.lv[k] = int(s.lv[k])
		g.pi = int(s.get("at", 0)); g.save.out = int(s.get("out", 4))
		if s.has("den"): g.save.kg = 90000.0; g.kills = 212; g.kg = 41000.0; g.finish(); g.web.pop.clear(); g.set_process(true); for q in 14: await process_frame
		else:
			g.start(); var f = 0; var need: float = s.t; g.hintt = 0
			while f < 60 * 60:
				if f % 6 == 0: drive()
				g.sim(1 / 60.0); f += 1; g.blood.flush(1 / 60.0); if f % 12 == 0: g.draw_world(1 / 60.0); await process_frame
				if f / 60.0 > need and want(s.get("w", "")): break
			for q in 25: g.look = g.look.lerp(g.pos, 0.3); g.cdist = 7.8 + g.R * 4.0; g.draw_world(0.02); g.hud.queue_redraw()
			for q in 3: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "g%d.png" % i); print(i, " kills=", g.kills, " R=", g.R, " ps=", g.ps.size(), " gibs=", g.gibs.size()); g.set_process(false); i += 1
	quit()
func want(w) -> bool:
	if w == "": return true
	for p in g.ps:
		if w == "tug" and p.st == 5 and p.t > 0.3: return true
		if w == "chew" and p.st == 7 and p.n == 1: return true
		if w == "swell" and p.st == 9 and p.t > 0.3 and g.chain > 1: return true
	return (w == "tongue" and g.tong.t > 0.2 and g.tong.got.size() > 1) or (w == "end" and g.ending > 0 and g.ending < 2.6)
