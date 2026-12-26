class_name Web extends Control
# The upgrade screen: your real body in the middle, with every mutation hanging off it by a sinew.
signal bought(k); signal hunt
var over := false; var t2 := 0.0; var got := []; var g; var sel := "arms"; var t := 0.0; var pop := {}; var seen: Array = []; var anton: Font; var body: Font; var bold: Font; var note := ""; var sheet := ""; var hot := 0.0; var pv := 0; var hold := -1.0; var gap := 0.4; var shown := 0.0; var tk := 0
const CY := 262.0
func _init(game, f1, f2, f3): g = game; anton = f1; body = f2; bold = f3; set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP
func lv(k) -> int: return g.save.lv.get(k, 0)
func open(k) -> bool: var a = DB.U[k].at; return a.is_empty() or lv(a[0]) >= a[1]
func cost(k) -> float: return DB.price(k, lv(k))
func ky() -> float: return clampf((size.y - 296.0 - 44.0 - 146.0) / 404.0, 0.7, 1.15)
func at(k) -> Vector2: var p = DB.U[k].p; return Vector2(size.x * 0.5 - 195.0 + p[0], 146.0 + (p[1] - 48.0) * ky())
func look_y() -> float: return 1.0 - (0.5 - center().y / maxf(1.0, size.y)) * 11.0
func center() -> Vector2: return Vector2(size.x * 0.5, 146.0 + (CY - 48.0) * ky())
func show_up(n: String):
	note = n; visible = true; t = 0.0; shown = maxf(0.0, g.save.kg - g.kg); tk = 0; pv = int(g.save.get("out", 0)) if g.opened else g.pi # you outgrew the last one: the next is on the big button
	for k in DB.U: if open(k) and not seen.has(k): seen.append(k); pop[k] = 1.6
	var bc = 1e30; for k in DB.U: if open(k) and lv(k) < DB.U[k].max and cost(k) < bc: bc = cost(k); sel = k # start on the next thing within reach
	if not open(sel): sel = "arms"
func buy(k) -> bool:
	if not open(k) or lv(k) >= DB.U[k].max or g.save.kg < cost(k): return false
	g.save.kg -= cost(k); g.save.lv[k] = lv(k) + 1; pop[k] = 1.0; hot = 1.0; bought.emit(k)
	if lv(k) >= DB.U[k].max: note = DB.U[k].n + " is perfect"; g.flash = 0.8; g.onlens(7); g.sfx.play("frenzy", 4, 0.8); g.buzz(200)
	for j in DB.U: if open(j) and not seen.has(j): seen.append(j); pop[j] = 1.7
	shown = g.save.kg; return true
func rb() -> Rect2: return Rect2(18, size.y - 150, size.x - 36, 54)
func rh() -> Rect2: return Rect2(18, size.y - 86, size.x - 36, 62)
func _gui_input(e):
	if over: # one tap, once there has been time to see it
		if e is InputEventMouseButton and e.pressed and e.button_index == 1 and t2 > 0.6: over = false; t = 0.0; g.sfx.play("squelch", 0, 0.7); g.buzz(20)
		return
	if e is InputEventMouseButton and not e.pressed: hold = -1.0
	if e is InputEventMouseButton and e.pressed and e.button_index == 1:
		for k in DB.U:
			if open(k) and e.position.distance_to(at(k)) < 31.0:
				sel = k # a tap on an icon only shows what it does. the button below is the one way to buy
				pop[k] = maxf(pop.get(k, 0.0), 0.5); g.sfx.play("squelch", -10, 1.4); return
		if rb().has_point(e.position):
			hold = 0.0; gap = 0.45
			if not buy(sel): g.sfx.play("thud", -8)
		elif rh().has_point(e.position):
			var out = int(g.save.get("out", 0)); var fx = (e.position.x - 18) / (size.x - 36)
			if fx < 0.17 and pv > 0: pv -= 1; g.sfx.play("squelch", -10); return
			if fx > 0.83 and pv < mini(Place.D.size() - 1, out + 1): pv += 1; g.sfx.play("squelch", -10); return
			if pv > out: g.sfx.play("thud", -8); pv = out; return
			g.pi = pv; g.save.at = pv; g.store(); hunt.emit()
func _process(dt):
	if not visible: return
	if over: t2 += dt; self_modulate.a = 1.0; queue_redraw(); return
	t += dt
	if hold >= 0: hold += dt; if hold > gap: hold = 0.0; gap = maxf(0.12, gap * 0.82); if not buy(sel): hold = -1.0
	if g.kg > 0 and t > 0.35 and shown < g.save.kg and t < 2.0: # what you ate lands on the pile, thump by thump
		shown = minf(g.save.kg, shown + g.kg * dt / 1.1); var n = int(t * 11.0); if n > tk: tk = n; g.sfx.play("tick", -2, 0.8 + 0.35 * (t - 0.35)); g.buzz(8)
		if shown >= g.save.kg: hot = 1.0; g.sfx.play("mash", 2, 0.7); g.buzz(40); g.wob = 1.8; for k in DB.U: if open(k) and lv(k) < DB.U[k].max and g.save.kg >= cost(k): pop[k] = maxf(pop.get(k, 0.0), 0.9)
	elif t >= 2.0 or g.kg <= 0: shown = g.save.kg
	self_modulate.a = lerpf(self_modulate.a, 0.16 if g.labor > 0.0 or g.birth > 0.22 else 1.0, 1.0 - exp(-14.0 * dt)) # the menu gets out of the way of the birth
	hot = maxf(0.0, hot - dt * 2.0)
	for k in pop: pop[k] = maxf(0.0, pop[k] - dt * 1.9)
	queue_redraw()
func stat(y: float, a: String, b: String, k: int): # one line of what you did, slapped down in turn
	var u = clampf((t2 - 0.35 - k * 0.16) * 7.0, 0, 1); if u <= 0.0: return
	draw_string(bold, Vector2(40, y), a, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.86, 0.68, 0.58, u)); draw_string(anton, Vector2(size.x - 340, y + 2), b, HORIZONTAL_ALIGNMENT_RIGHT, 300, int(28 + 10 * (1.0 - u)), Color(1.0, 0.94, 0.86, u)); draw_rect(Rect2(40, y + 12, (size.x - 80) * u, 2), Color(0.46, 0.05, 0.04, 0.8))
func over_draw():
	var W = size.x; draw_rect(Rect2(0, 0, W, size.y), Color(0.030, 0.004, 0.006, 0.86)); var op: String = got[4]; var y = size.y * 0.17
	for i in 23: var x = W * (i + 0.5) / 23.0; var l = (46.0 + 74.0 * absf(sin(i * 2.7)) * absf(cos(i * 1.3))) * clampf(t2 * 2.2 - 0.02 * i, 0, 1); var w = 5.0 + 6.0 * absf(sin(i * 5.1)); draw_rect(Rect2(x - w, 0, w * 2.0, l), Color(0.40, 0.012, 0.016)); draw_circle(Vector2(x, l), w, Color(0.40, 0.012, 0.016)); draw_circle(Vector2(x - w * 0.3, l), w * 0.3, Color(1, 0.5, 0.45, 0.35)) # it runs down from the top
	txt(anton, "%s is open" % op if op != "" else "You bled out", Vector2(W / 2, y + 30), 46, Color(1.0, 0.80, 0.40) if op != "" else Color(0.98, 0.90, 0.82)); txt(bold, "You outgrew %s" % got[5].to_lower() if op != "" else "%s needs you at %s" % [got[5], got[7]], Vector2(W / 2, y + 60), 19, Color(0.93, 0.50, 0.38))
	var u = clampf((t2 - 0.15) * 5.0, 0, 1); txt(anton, got[2], Vector2(W / 2, y + 150), int(84 + 40 * (1.0 - u)), Color(1, 0.95, 0.88, u)); txt(bold, "tall, your biggest here" if got[3] else "tall", Vector2(W / 2, y + 178), 20, Color(1.0, 0.78, 0.36, u) if got[3] else Color(0.86, 0.68, 0.58, u))
	var p = got[6]; stat(y + 236, "People eaten", str(got[0]), 0); stat(y + 284, "Meat gained", DB.fmt(got[1]), 1); stat(y + 332, "Heads", str(p[0]), 2); stat(y + 380, "Arms and legs", str(p[1] + p[2]), 3); stat(y + 428, "Torsos", str(p[3]), 4)
	if t2 > 1.2 and sheet.begins_with("Body"): wraptx(bold, sheet, Vector2(30, y + 470), W - 60, 17, Color(1.0, 0.78, 0.36, clampf((t2 - 1.2) * 4.0, 0, 1)) if sheet.begins_with("Body") else Color(0.90, 0.62, 0.52, clampf((t2 - 1.2) * 4.0, 0, 1)))
	var q = rh(); draw_rect(q, Color(0.66, 0.07, 0.06).lightened(0.06 + 0.06 * sin(t2 * 5.0))); txt(anton, "Feed the mound", q.get_center() + Vector2(0, 10), 27, Color(1, 0.95, 0.9))
func _draw():
	if over: over_draw(); return
	var c = center(); var col_bone = Color(0.94, 0.86, 0.72)
	for k in DB.U:
		if not open(k): continue
		var p = at(k); var par = DB.U[k].at; var a = c if par.is_empty() or (par[0] == "arms" and k == "gut") else at(par[0]); if a == c: a = c + (p - c).normalized() * 62.0
		var grow = clampf(1.7 - pop.get(k, 0.0), 0.0, 1.0) if lv(k) == 0 else 1.0; var w = 3.0 + minf(9.0, lv(k) * 1.5); var pts = PackedVector2Array(); var m = (a + p) * 0.5 + Vector2(sin(t * 1.3 + p.x) * 7.0, 12.0 + cos(t * 1.1 + p.y) * 5.0)
		for i in 15: var u = i / 14.0 * grow; pts.append(a.lerp(m, u).lerp(m.lerp(p, u), u))
		draw_polyline(pts, Color(0.05, 0.008, 0.01), w + 5.0, true); draw_polyline(pts, Color(0.50, 0.09, 0.08) if lv(k) > 0 else Color(0.20, 0.05, 0.05), w, true); if lv(k) > 0: draw_polyline(pts, Color(0.86, 0.42, 0.34, 0.6), w * 0.28, true)
	for k in DB.U: # what is still growing under the skin
		var pr = DB.U[k].at; if open(k) or pr.is_empty() or not open(pr[0]) or lv(pr[0]) == 0: continue
		var p = at(k); var a = at(pr[0]); draw_line(a, p, Color(0.16, 0.035, 0.035, 0.9), 3.0, true); var er = 15.0 + 1.2 * sin(t * 3.0 + p.x); draw_circle(p, er + 3, Color(0.03, 0.005, 0.007)); draw_circle(p, er, Color(0.22, 0.05, 0.05)); draw_circle(p - Vector2(4, 5), er * 0.35, Color(1, 0.6, 0.5, 0.12)); txt(anton, "?", p + Vector2(0, 7), 18, Color(0.75, 0.45, 0.36))
	for k in DB.U:
		if not open(k): continue
		var p = at(k); var n = lv(k); var mx = n >= DB.U[k].max; var can = not mx and g.save.kg >= cost(k); var pp: float = pop.get(k, 0.0); if pp > 1.0 and n == 0: continue
		var r = 27.0 * (1.0 + 0.4 * sin(clampf(pp, 0.0, 1.0) * PI) + (0.035 * sin(t * 6.0) if can else 0.0))
		draw_circle(p, r + 4.0, Color(0.03, 0.005, 0.007)); draw_circle(p, r, Color(0.36, 0.055, 0.05) if n > 0 else Color(0.20, 0.050, 0.048)); draw_circle(p - Vector2(r * 0.25, r * 0.35), r * 0.5, Color(1, 0.6, 0.5, 0.07)); draw_arc(p, r, 0, TAU, 40, Color.WHITE if sel == k else (Color(1.0, 0.72, 0.25) if can else Color(0.42, 0.13, 0.12)), 3.5 if sel == k else 2.4, true)
		if n > 0: draw_arc(p, r + 4.5, -PI / 2, -PI / 2 + TAU * n / DB.U[k].max, 40, Color(0.92, 0.80, 0.58), 2.6, true)
		if not mx and not can: draw_arc(p, r - 1.0, -PI / 2, -PI / 2 + TAU * clampf(shown / cost(k), 0.0, 1.0), 40, Color(1.0, 0.62, 0.20, 0.95), 4.0, true)
		if pp > 0.0: draw_arc(p, r + (1.0 - clampf(pp, 0, 1)) * 34.0, 0, TAU, 40, Color(1, 0.75, 0.5, clampf(pp, 0, 1)), 4.0, true)
		draw_set_transform(p, 0, Vector2.ONE * r / 27.0); icon(k, Color(0.96, 0.88, 0.74) if n > 0 or can else Color(0.82, 0.64, 0.56)); draw_set_transform(Vector2.ZERO)
	var W = size.x
	for i in 13: draw_rect(Rect2(0, i * 10, W, 10), Color(0.02, 0.006, 0.008, 0.86 * (1.0 - pow(i / 13.0, 2.0))))
	txt(bold, "to spend", Vector2(W / 2, 80), 17, Color(0.94, 0.80, 0.68)); txt(anton, DB.fmt(shown), Vector2(W / 2, 60), int(42 + 12 * hot), Color(0.98, 0.92, 0.84).lerp(Color(1, 0.55, 0.3), hot)); var st = g.stage(); var nx = "" if st >= g.ST.size() - 1 else "  %d more to %s" % [g.ST[st + 1] - g.total(), ["", "skin people alive", "rip out spines", "pluck people apart", "wring people dry", "turn people inside out", "lose your name"][st + 1]]
	txt(bold, g.SN[st] + "." + nx, Vector2(W / 2, 104), 18, Color(1.0, 0.50, 0.36))
	var y = size.y - 268.0; var u = DB.U[sel]; var l = lv(sel); var full = l >= u.max
	draw_rect(Rect2(0, y - 28, W, 300), Color(0.02, 0.006, 0.008, 0.82)); txt(anton, u.n + ("" if l == 0 else "  %d/%d" % [l, u.max]), Vector2(W / 2, y + 8), 27, col_bone)
	wraptx(body, ("Now: " + DB.text(sel, l)) if l > 0 else "", Vector2(24, y + 34), W - 48, 18, Color(0.94, 0.84, 0.74)); wraptx(bold, "Fully grown" if full else ("Next: " if l > 0 else "") + DB.text(sel, l + 1), Vector2(24, y + (74 if l > 0 else 50)), W - 48, 19, Color(1.0, 0.90, 0.80))
	var ok = not full and g.save.kg >= cost(sel); var q = rb(); draw_rect(q, Color(0.66, 0.07, 0.06).lerp(Color(1, 0.5, 0.3), hot) if ok else Color(0.13, 0.04, 0.04)); txt(anton, "Fully grown" if full else (("Grow for " if l > 0 else "Mutate for ") + DB.fmt(cost(sel)) if ok else "Need %s more" % DB.fmt(cost(sel) - g.save.kg)), q.get_center() + Vector2(0, 9), 23, Color.WHITE if ok else Color(0.58, 0.45, 0.42))
	q = rh(); var out = int(g.save.get("out", 0)); var lock = pv > out; var pay = false; var ink = Color(0.22, 0.02, 0.02)
	draw_rect(q, (Color(0.90, 0.36, 0.10) if pay else Color(0.17, 0.05, 0.045)) if lock else col_bone); if lock and not pay: ink = Color(0.72, 0.50, 0.42)
	if lock: txt(anton, Place.D[pv].n, q.get_center() + Vector2(0, -1), 23, ink); txt(bold, "Get to %s in %s to open" % [g.mt(g.GOAL[pv - 1]), Place.D[pv - 1].n.to_lower() if pv != 5 else Place.D[pv - 1].n.to_lower()], q.get_center() + Vector2(0, 21), 15, ink)
	else:
		var bst = float(g.save.get("big", {}).get(str(pv), 0.0)); txt(anton, Place.D[pv].go, q.get_center() + Vector2(0, -1), 25, ink)
		txt(bold, "Goal %s" % g.mt(g.GOAL[pv]) + ("" if bst <= 0.0 else "   Best %s" % g.mt(bst)), q.get_center() + Vector2(0, 21), 16, Color(0.55, 0.06, 0.04) if bst < g.GOAL[pv] else Color(0.40, 0.24, 0.02))
	if pv > 0: var a = Vector2(q.position.x + 26, q.get_center().y); tri(a + Vector2(-9, 0), a + Vector2(8, -11), a + Vector2(8, 11), ink)
	if pv < mini(Place.D.size() - 1, out + 1): var a = Vector2(q.end.x - 26, q.get_center().y); tri(a + Vector2(9, 0), a + Vector2(-8, -11), a + Vector2(-8, 11), Color(0.80, 0.16, 0.05) if not lock and pv < out and float(g.save.get("big", {}).get(str(pv + 1), 0.0)) == 0.0 else ink)
func txt(f: Font, s: String, p: Vector2, sz: int, c: Color): draw_string(f, Vector2(p.x - 400, p.y), s, HORIZONTAL_ALIGNMENT_CENTER, 800, sz, c)
func wraptx(f: Font, s: String, p: Vector2, w: float, sz: int, c: Color): draw_multiline_string(f, p, s, HORIZONTAL_ALIGNMENT_CENTER, w, sz, 3, c)
func L(pts: Array, w: float, c: Color): draw_polyline(PackedVector2Array(pts), c, w, true)
func tri(a: Vector2, b: Vector2, c2: Vector2, c: Color): draw_colored_polygon(PackedVector2Array([a, b, c2]), c)
func icon(k: String, c: Color):
	var red = Color(0.80, 0.24, 0.19) * (1.0 if c.r > 0.9 else 0.6); red.a = 1.0; var V = func(x, y): return Vector2(x, y)
	match k:
		"arms":
			for s in [-1, 1]: L([V.call(0, 10), V.call(s * 11, 2), V.call(s * 9, -10)], 5, red); for j in 3: L([V.call(s * 9, -10), V.call(s * 9 + (j - 1) * 4, -17)], 2, c)
		"frenzy": for j in 7: var a = j / 7.0 * TAU - PI / 2; L([Vector2.from_angle(a) * 5, Vector2.from_angle(a + 0.25) * 16], 4, red if j % 2 else c)
		"hooks": draw_arc(V.call(-1, 4), 9, -0.4, PI * 1.05, 20, c, 4, true); L([V.call(8, 1), V.call(8, -15)], 4, c); tri(V.call(-13, 5), V.call(-6, 5), V.call(-11, -4), c)
		"fling": draw_circle(V.call(9, -6), 6, red); for j in 3: L([V.call(-15, -10 + j * 8), V.call(-1 - j * 2, -9 + j * 7)], 2.4, c)
		"crawl": draw_circle(V.call(10, -3), 5, c); L([V.call(5, 1), V.call(-7, 5)], 8, red); L([V.call(5, 0), V.call(12, 11)], 3, c); for j in 3: L([V.call(-10, 5), V.call(-17, 2 + j * 4)], 2, red)
		"musk": for j in 3: L([V.call(-9 + j * 9, 13), V.call(-13 + j * 9, 5), V.call(-6 + j * 9, -3), V.call(-10 + j * 9, -13)], 3, c if j == 1 else red)
		"gut": draw_circle(V.call(2, 3), 12, red); L([V.call(-5, -6), V.call(-8, -15)], 5, red); L([V.call(-3, 4), V.call(3, 0), V.call(8, 5)], 2.4, c)
		"maw": draw_circle(Vector2.ZERO, 14, Color(0.1, 0, 0)); for j in 10: var a = j / 10.0 * TAU; tri(Vector2.from_angle(a - 0.25) * 14, Vector2.from_angle(a + 0.25) * 14, Vector2.from_angle(a) * 5, c)
		"tongue": L([V.call(-12, -9), V.call(-4, -2), V.call(1, 6), V.call(10, 9), V.call(14, 3)], 7, red); L([V.call(-10, -8), V.call(-3, -1), V.call(2, 6), V.call(9, 8)], 1.6, c)
		"ribs": L([V.call(0, -14), V.call(0, 14)], 3.4, c); for j in 3: for s in [-1, 1]: draw_arc(V.call(0, -7 + j * 8), 11, (0.1 if s > 0 else PI * 0.55), (PI * 0.45 if s > 0 else PI * 0.9), 10, c, 3, true)
		"slime": draw_circle(V.call(5, 2), 9, red); L([V.call(-16, 9), V.call(8, 10)], 4, c); L([V.call(-13, 3), V.call(-5, 3)], 2.4, c); L([V.call(-11, -4), V.call(-4, -4)], 2.4, c)
		"heart": draw_circle(V.call(-5, -3), 7.5, red); draw_circle(V.call(5, -3), 7.5, red); tri(V.call(-12, 0), V.call(12, 0), V.call(0, 14), red); L([V.call(-13, 1), V.call(-5, 1), V.call(-2, -7), V.call(2, 7), V.call(5, 1), V.call(13, 1)], 2.2, c)
		"again": draw_circle(V.call(-5, 2), 9, red); draw_circle(V.call(8, 5), 6, red); L([V.call(6, -13), V.call(6, -5)], 3, c); L([V.call(2, -9), V.call(10, -9)], 3, c)
		"burst": for j in 9: var a = j / 9.0 * TAU; tri(Vector2.from_angle(a - 0.3) * 6, Vector2.from_angle(a + 0.3) * 6, Vector2.from_angle(a) * (17 if j % 2 else 12), c if j % 2 else red)
		"bile": tri(V.call(-8, 2), V.call(8, 2), V.call(0, -15), Color(0.62, 0.68, 0.14)); draw_circle(V.call(0, 4), 9, Color(0.62, 0.68, 0.14)); draw_circle(V.call(-3, 5), 3, c)
		"splash": for j in 3: var a = j / 3.0 * TAU - PI / 2; draw_circle(Vector2.from_angle(a) * 9, 6, Color(0.62, 0.68, 0.14)); L([Vector2.ZERO, Vector2.from_angle(a) * 9], 3, c)
		"shard": for j in 6: var a = j / 6.0 * TAU + 0.3; tri(Vector2.from_angle(a - 0.9) * 4, Vector2.from_angle(a + 0.9) * 4, Vector2.from_angle(a) * 17, c)
		"pool": draw_circle(V.call(0, 5), 11, Color(0.62, 0.68, 0.14)); draw_circle(V.call(0, 1), 6, c); draw_circle(V.call(-2.4, 0), 1.7, Color(0.1, 0, 0)); draw_circle(V.call(2.4, 0), 1.7, Color(0.1, 0, 0))
		"scream": draw_circle(V.call(-6, 0), 6, red); for j in 3: draw_arc(V.call(-5, 0), 9 + j * 5, -0.8, 0.8, 14, c, 2.6, true)
