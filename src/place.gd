class_name Place extends Node3D
# Where you hunt. Each place is a floor, some lights, a crowd, and furniture that is only in your way until you are big enough.
# hx, hz: half size. crowd: people at once. w: what a body is worth here. c: price to break out into it. need: kinds of prop.
const D = [
	{"n": "The lab", "go": "Hunt the lab", "hx": 8.5, "hz": 11.0, "crowd": 13, "w": 1.0, "c": 0.0, "fl": "lab", "sc": 0.30, "dim": 0.84, "cast": ["medf", "medm", "doc", "medm", "medf"], "boss": "soldier", "key": [Color(0.86, 0.97, 1.0), 33.0], "amb": 0.95, "fog": Color(0.02, 0.035, 0.035), "sp": [Color(0.42, 0.20, 0.16), Color(0.30, 0.72, 0.50), Color(0.42, 0.20, 0.16)], "se": 17.0},
	{"n": "The city", "go": "Hunt the city", "hx": 13.0, "hz": 21.0, "crowd": 44, "w": 2.0, "c": 240000.0, "fl": "city", "sc": 0.20, "dim": 0.70, "cast": ["denim", "worker", "vest", "shopper", "jacket", "hoodie", "worker", "cop"], "boss": "cop", "key": [Color(1.0, 0.84, 0.66), 27.0], "amb": 0.65, "fog": Color(0.02, 0.025, 0.045), "sp": [Color(0.45, 0.16, 0.13), Color(0.34, 0.42, 0.62), Color(0.72, 0.70, 0.66)], "se": 25.0},
	{"n": "The rave", "go": "Hunt the rave", "hx": 17.0, "hz": 17.0, "crowd": 70, "w": 4.0, "c": 2.0e8, "fl": "floor", "sc": 0.17, "dim": 0.44, "cast": ["blonde", "hoodie", "party", "denim", "jacket", "tee", "suit"], "boss": "suit", "key": [Color(1.0, 0.93, 0.88), 25.0], "amb": 0.75, "fog": Color(0.045, 0.02, 0.035), "sp": [Color(1, 0.10, 0.22), Color(0.12, 0.28, 1), Color(1, 0.45, 0.08)], "se": 34.0},
	{"n": "The casino", "go": "Hunt the casino", "hx": 19.0, "hz": 19.0, "crowd": 105, "w": 8.0, "c": 2.5e10, "fl": "casino", "sc": 0.16, "dim": 0.60, "cast": ["suit", "party", "blonde", "suit", "chef", "party", "jacket"], "boss": "guard", "key": [Color(1.0, 0.86, 0.66), 26.0], "amb": 0.8, "fog": Color(0.05, 0.025, 0.015), "sp": [Color(1, 0.55, 0.12), Color(1, 0.12, 0.5), Color(0.3, 0.2, 1)], "se": 26.0},
	{"n": "The mega mall", "go": "Hunt the mega mall", "hx": 26.0, "hz": 26.0, "crowd": 170, "w": 16.0, "c": 6.0e11, "fl": "mall", "sc": 0.13, "dim": 0.45, "cast": ["shopper", "vest", "tee", "jacket", "denim", "hoodie", "blonde", "chef", "worker", "suit", "party"], "boss": "guard", "key": [Color(1.0, 0.97, 0.93), 25.0], "amb": 0.85, "fog": Color(0.04, 0.035, 0.035), "sp": [Color(0.4, 0.75, 1), Color(1, 0.3, 0.6), Color(1, 0.8, 0.3)], "se": 20.0},
	{"n": "New York", "go": "Hunt New York", "hx": 34.0, "hz": 34.0, "crowd": 200, "w": 40.0, "c": 7.0e12, "fl": "city", "sc": 0.20, "dim": 0.70, "cast": ["denim", "worker", "suit", "shopper", "jacket", "hoodie", "vest", "tee"], "boss": "cop", "key": [Color(1.0, 0.90, 0.78), 30.0], "amb": 0.95, "fog": Color(0.05, 0.05, 0.075), "sp": [Color(1, 0.07, 0.07), Color(0.1, 0.25, 1), Color(1, 0.55, 0.2)], "se": 30.0}]
var shell := Node3D.new(); var i := 0; var props: Array = []; var solid: ShaderMaterial; var lit: StandardMaterial3D; var ghost: StandardMaterial3D; var kits := {}
class Prop:
	var n: Node3D; var x := 0.0; var z := 0.0; var r := 0.6; var need := 0.9; var cols: Array = []; var kind := ""; var h := 1.0; var ghost := false; var ppl := 0; var fall := -1.0; var cell := ""
# kind: [radius, body size needed to smash it, height, weight]
const K = {"tank": [0.72, 0.62, 2.1], "bench": [0.95, 0.72, 1.0], "gurney": [0.8, 0.55, 0.9], "rack": [0.6, 0.8, 1.9], "car": [1.55, 1.55, 1.4], "taxi": [1.55, 1.55, 1.4], "police": [1.55, 1.55, 1.5], "cart": [0.75, 0.9, 1.9], "bin": [0.4, 0.6, 1.0], "hydrant": [0.3, 0.6, 0.8], "bar": [1.0, 1.0, 1.1], "amp": [0.7, 1.0, 1.3], "slot": [0.55, 1.15, 1.8], "table": [1.25, 1.3, 0.95], "roulette": [1.25, 1.3, 0.95], "kiosk": [1.2, 1.4, 2.0], "planter": [0.95, 1.2, 1.5], "seat": [0.8, 0.9, 0.6], "mannequin": [0.4, 0.8, 1.9], "stall": [1.1, 1.3, 1.2], "fountain": [3.0, 3.4, 1.8], "tower": [10.0, 5.0, 20.0]}
func rbox(st: SurfaceTool, s: Vector3, r: float, x: Transform3D, c: Color): # a box with rounded edges, so light catches every corner
	var h = s * 0.5; r = minf(r, minf(h.x, minf(h.y, h.z)) * 0.98); st.set_color(c)
	for ax in 3: for sg in [-1.0, 1.0]:
		var u = (ax + 1) % 3; var v = (ax + 2) % 3; var gu = [-h[u], -h[u] + r * 0.45, h[u] - r * 0.45, h[u]]; var gv = [-h[v], -h[v] + r * 0.45, h[v] - r * 0.45, h[v]]; var P = []; var N = []
		for a in 4: for b in 4:
			var p = Vector3(); p[ax] = h[ax] * sg; p[u] = gu[a]; p[v] = gv[b]; var q = p.clamp(-(h - Vector3.ONE * r), h - Vector3.ONE * r); var n = (p - q).normalized(); P.append(x * (q + n * r)); N.append((x.basis * n).normalized())
		for a in 3: for b in 3:
			var k = a * 4 + b; var o = [k, k + 1, k + 5, k, k + 5, k + 4] if sg > 0 else [k, k + 5, k + 1, k, k + 4, k + 5]
			for j in o: st.set_normal(N[j]); st.add_vertex(P[j])
func cyl(st: SurfaceTool, r0: float, r1: float, h: float, x: Transform3D, c: Color, seg := 20):
	st.set_color(c); var hh = h * 0.5
	for j in seg:
		var a = j * TAU / seg; var b = (j + 1) * TAU / seg; var A = Vector3(cos(a), 0, sin(a)); var B = Vector3(cos(b), 0, sin(b)); var p = [A * r0 - Vector3(0, hh, 0), B * r0 - Vector3(0, hh, 0), B * r1 + Vector3(0, hh, 0), A * r1 + Vector3(0, hh, 0)]; var n = [A, B, B, A]
		for q in [0, 1, 2, 0, 2, 3]: st.set_normal((x.basis * n[q]).normalized()); st.add_vertex(x * p[q])
		for q in [Vector3(0, hh, 0), A * r1 + Vector3(0, hh, 0), B * r1 + Vector3(0, hh, 0)]: st.set_normal((x.basis * Vector3.UP).normalized()); st.add_vertex(x * q)
func ball(st: SurfaceTool, r: Vector3, p: Vector3, c: Color, seg := 12, rows := 7):
	st.set_color(c)
	for a in rows: for b in seg:
		var q = []; for o in [[a, b], [a, b + 1], [a + 1, b + 1], [a, b], [a + 1, b + 1], [a + 1, b]]: var t = o[0] * PI / rows; var f = o[1] * TAU / seg; q.append(Vector3(sin(t) * cos(f), cos(t), sin(t) * sin(f)))
		for n in q: st.set_normal(n); st.add_vertex(p + n * r)
const NEED = [["tank0", "tank1", "tank2", "tank3", "bench0", "bench1", "bench2", "gurney0", "rack0", "rack2"], ["car0", "taxi1", "car2", "police3", "car1", "taxi4", "police4", "car3", "hydrant2", "bin1", "seat2", "bin2", "hydrant1", "hydrant0", "cart1", "seat0"], ["bar0", "bar1", "bar2", "bar3", "bar4", "bar5", "amp0"], ["slot0", "slot1", "slot2", "slot3", "slot5", "slot6", "slot7", "slot8", "slot4", "slot9", "table0", "roulette1", "roulette0", "table1"], ["fountain0", "seat0", "planter1", "seat2", "planter3", "seat4", "planter5", "seat6", "planter7", "seat8", "planter9", "kiosk1", "kiosk11", "kiosk2", "kiosk8", "kiosk9", "kiosk4", "kiosk3", "mannequin6", "mannequin8", "mannequin11", "stall6", "bin4", "planter8", "planter4", "bin8", "seat9", "stall3", "planter6", "seat1", "mannequin7", "stall0", "stall1", "stall2"], ["taxi0", "car1", "cart2", "taxi3", "bin4", "police5", "car6", "hydrant7", "taxi8", "car9", "cart10", "taxi11", "bin12", "police13", "car14", "hydrant15", "taxi16", "car17", "cart18", "taxi19", "bin20", "police21", "car22", "hydrant23", "taxi24", "car25"]] # the furniture each place starts with, so it can be made ahead of time
func kit(k: String, v: int) -> ArrayMesh:
	var key = k + str(v); if kits.has(key): return kits[key]
	var a = SurfaceTool.new(); a.begin(Mesh.PRIMITIVE_TRIANGLES); var g = SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES); var o = Vector3.ZERO; var T = func(x, y, z, ry := 0.0, rx := 0.0): return Transform3D(Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, rx), Vector3(x, y, z))
	var steel = Color(0.36, 0.39, 0.41); var white = Color(0.62, 0.66, 0.66); var black = Color(0.022, 0.022, 0.026); var wood = Color(0.20, 0.085, 0.035); var gold = Color(0.62, 0.40, 0.10); var glows = [Color(1, 0.25, 0.1), Color(0.2, 0.6, 1), Color(1, 0.75, 0.15), Color(0.8, 0.15, 1)]
	match k:
		"tank": # something is floating in there
			cyl(a, 0.68, 0.64, 0.28, T.call(0, 0.14, 0), steel, 28); cyl(g, 0.52, 0.52, 1.45, T.call(0, 1.0, 0), Color(0.05, 0.42, 0.20) if v % 2 == 0 else Color(0.32, 0.36, 0.04), 28); cyl(a, 0.62, 0.55, 0.26, T.call(0, 1.85, 0), steel, 28); cyl(a, 0.12, 0.12, 0.5, T.call(0.35, 1.9, 0, 0, 1.2), black, 10); ball(a, Vector3(0.30, 0.42, 0.26), Vector3(0.12, 1.1, 0.36), Color(0.45, 0.12, 0.10))
			for j in 4: rbox(a, Vector3(0.09, 1.5, 0.09), 0.03, T.call(cos(j * PI / 2 + 0.78) * 0.56, 1.0, sin(j * PI / 2 + 0.78) * 0.56), steel * 0.6)
		"bench":
			rbox(a, Vector3(1.9, 0.07, 0.85), 0.03, T.call(0, 0.92, 0), white); rbox(a, Vector3(1.75, 0.8, 0.7), 0.03, T.call(0, 0.45, 0), Color(0.30, 0.36, 0.38)); rbox(a, Vector3(0.55, 0.40, 0.07), 0.03, T.call(-0.45, 1.25, -0.12, 0.2), black); rbox(g, Vector3(0.48, 0.32, 0.02), 0.005, T.call(-0.442, 1.25, -0.078, 0.2), Color(0.12, 0.6, 0.75)); rbox(a, Vector3(0.45, 0.03, 0.16), 0.01, T.call(-0.4, 0.97, 0.22), black)
			for j in 5: cyl(g, 0.055, 0.025, 0.2, T.call(0.2 + j * 0.15, 1.05, 0.12 * sin(j * 2.1)), [Color(0.7, 0.03, 0.04), Color(0.2, 0.55, 0.08), Color(0.55, 0.4, 0.05)][(j + v) % 3] * 0.8, 10)
		"gurney":
			rbox(a, Vector3(0.75, 0.13, 1.9), 0.05, T.call(0, 0.80, 0), Color(0.44, 0.53, 0.52)); rbox(a, Vector3(0.5, 0.11, 0.35), 0.05, T.call(0, 0.90, -0.7), white); rbox(a, Vector3(0.7, 0.05, 1.8), 0.02, T.call(0, 0.35, 0), steel); rbox(a, Vector3(0.6, 0.02, 0.8), 0.01, T.call(0.02, 0.87, 0.25), Color(0.28, 0.01, 0.012))
			for j in 4: cyl(a, 0.02, 0.02, 0.8, T.call(-0.33 + 0.66 * (j % 2), 0.4, -0.85 + 1.7 * (j / 2)), steel, 8); cyl(a, 0.07, 0.07, 0.05, T.call(-0.33 + 0.66 * (j % 2), 0.07, -0.85 + 1.7 * (j / 2)), black, 10)
		"rack":
			rbox(a, Vector3(1.0, 1.9, 0.75), 0.04, T.call(0, 0.95, 0), black * 1.6); for j in 7: rbox(g, Vector3(0.85, 0.03, 0.01), 0.003, T.call(0, 0.35 + j * 0.22, 0.38), glows[(j + v) % 2 + 1] * 0.9); rbox(a, Vector3(0.9, 0.05, 0.6), 0.02, T.call(0, 1.91, 0), steel * 0.6)
		"car", "taxi", "police":
			var c = [Color(0.16, 0.012, 0.014), Color(0.025, 0.045, 0.10), Color(0.21, 0.215, 0.22), Color(0.085, 0.088, 0.092), Color(0.045, 0.085, 0.07)][v % 5]; if k == "taxi": c = Color(0.36, 0.215, 0.015)
			if k == "police": c = Color(0.27, 0.28, 0.29)
			rbox(a, Vector3(1.84, 0.62, 4.4), 0.24, T.call(0, 0.62, 0), c); rbox(a, Vector3(1.78, 0.2, 1.35), 0.09, T.call(0, 0.94, 1.42, 0, 0.07), c); rbox(a, Vector3(1.56, 0.58, 2.2), 0.26, T.call(0, 1.17, -0.32), Color(0.012, 0.016, 0.02)); rbox(a, Vector3(1.34, 0.10, 1.35), 0.05, T.call(0, 1.45, -0.36), c if k != "police" else black); rbox(a, Vector3(1.9, 0.22, 0.24), 0.08, T.call(0, 0.42, 2.14), black); rbox(a, Vector3(1.9, 0.22, 0.24), 0.08, T.call(0, 0.42, -2.14), black)
			if k == "police": rbox(a, Vector3(1.86, 0.4, 1.7), 0.1, T.call(0, 0.66, -0.3), black)
			for s in [-1, 1]:
				rbox(g, Vector3(0.4, 0.14, 0.08), 0.03, T.call(s * 0.64, 0.74, 2.17), Color(1.0, 0.92, 0.72) * 1.5); rbox(g, Vector3(0.38, 0.12, 0.08), 0.03, T.call(s * 0.66, 0.74, -2.18), Color(0.9, 0.02, 0.02)); rbox(a, Vector3(0.18, 0.12, 0.2), 0.04, T.call(s * 1.0, 0.98, 0.62), c)
				for q in [-1.36, 1.36]: cyl(a, 0.35, 0.35, 0.24, Transform3D(Basis(Vector3.FORWARD, PI / 2 * s), Vector3(s * 0.84, 0.35, q)), black, 18); cyl(a, 0.2, 0.18, 0.03, Transform3D(Basis(Vector3.FORWARD, -PI / 2 * s), Vector3(s * 0.97, 0.35, q)), steel, 12)
			if k == "taxi": rbox(g, Vector3(0.6, 0.18, 0.2), 0.05, T.call(0, 1.58, -0.3), Color(1, 0.8, 0.35) * 1.2)
			if k == "police": rbox(g, Vector3(0.5, 0.13, 0.24), 0.05, T.call(-0.3, 1.56, -0.3), Color(1.6, 0.05, 0.05)); rbox(g, Vector3(0.5, 0.13, 0.24), 0.05, T.call(0.3, 1.56, -0.3), Color(0.05, 0.2, 1.9))
		"cart":
			rbox(a, Vector3(1.0, 0.7, 0.65), 0.06, T.call(0, 0.65, 0), Color(0.50, 0.04, 0.03)); rbox(a, Vector3(1.05, 0.05, 0.7), 0.02, T.call(0, 1.02, 0), steel); for j in 2: cyl(a, 0.02, 0.02, 1.2, T.call(-0.42 + 0.84 * j, 1.4, -0.2), steel, 8); cyl(a, 0.22, 0.22, 0.05, Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(-0.54 + 1.08 * j, 0.24, 0)), black, 14)
			for j in 8: rbox(a, Vector3(0.18, 0.05, 1.1), 0.02, T.call(-0.63 + j * 0.18, 2.0, -0.1), Color(0.6, 0.05, 0.03) if j % 2 else Color(0.75, 0.70, 0.6))
		"bin": cyl(a, 0.27, 0.33, 0.85, T.call(0, 0.43, 0), Color(0.06, 0.11, 0.08), 16); cyl(a, 0.35, 0.30, 0.1, T.call(0, 0.9, 0), steel * 0.7, 16); ball(a, Vector3(0.2, 0.15, 0.2), Vector3(0.05, 0.95, 0), black * 2)
		"hydrant": cyl(a, 0.16, 0.13, 0.6, T.call(0, 0.3, 0), Color(0.55, 0.03, 0.02), 14); ball(a, Vector3(0.15, 0.13, 0.15), Vector3(0, 0.62, 0), Color(0.55, 0.03, 0.02)); cyl(a, 0.07, 0.07, 0.42, Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(0, 0.42, 0)), Color(0.55, 0.4, 0.05), 10)
		"bar":
			rbox(a, Vector3(2.0, 1.0, 0.65), 0.05, T.call(0, 0.5, 0), black * 1.5); rbox(a, Vector3(2.1, 0.06, 0.8), 0.03, T.call(0, 1.05, 0), wood); rbox(g, Vector3(1.9, 0.05, 0.02), 0.01, T.call(0, 0.2, 0.34), Color(1, 0.1, 0.4) if v % 2 else Color(0.1, 0.4, 1)); for j in 7: cyl(g if j % 3 == 0 else a, 0.045, 0.03, 0.26, T.call(-0.8 + j * 0.26, 1.2, 0.1 * sin(j * 3.0)), [Color(0.1, 0.35, 0.12), Color(0.4, 0.2, 0.03), Color(0.5, 0.5, 0.52)][j % 3], 9)
		"amp":
			rbox(a, Vector3(1.0, 1.3, 0.8), 0.05, T.call(0, 0.65, 0), black * 1.3); for q in [0.36, 0.92]: cyl(a, 0.24, 0.17, 0.05, T.call(0, q, 0.41, 0, PI / 2), steel * 0.5, 18)
		"slot":
			rbox(a, Vector3(0.78, 1.75, 0.65), 0.08, T.call(0, 0.88, 0), Color(0.24, 0.012, 0.03) if v % 2 else Color(0.03, 0.025, 0.12)); rbox(g, Vector3(0.62, 0.42, 0.03), 0.02, T.call(0, 1.18, 0.33), glows[v % 4]); rbox(g, Vector3(0.7, 0.26, 0.4), 0.06, T.call(0, 1.86, 0.02), glows[(v + 2) % 4] * 1.3); rbox(a, Vector3(0.74, 0.08, 0.34), 0.03, T.call(0, 0.86, 0.4, 0, 0.2), gold); for j in 3: rbox(a, Vector3(0.15, 0.30, 0.02), 0.01, T.call(-0.18 + j * 0.18, 1.18, 0.35), Color(0.72, 0.68, 0.6))
			cyl(a, 0.02, 0.02, 0.45, T.call(0.45, 1.1, 0.1), steel, 8); ball(a, Vector3.ONE * 0.06, Vector3(0.45, 1.35, 0.1), Color(0.7, 0.02, 0.02)); cyl(a, 0.22, 0.22, 0.09, T.call(0, 0.62, 0.85), Color(0.35, 0.02, 0.03), 14); cyl(a, 0.04, 0.05, 0.6, T.call(0, 0.3, 0.85), gold, 8)
		"table", "roulette":
			cyl(a, 1.22, 1.22, 0.11, T.call(0, 0.88, 0), wood, 36); cyl(a, 1.06, 1.06, 0.03, T.call(0, 0.945, 0), Color(0.015, 0.16, 0.065) if v % 2 == 0 else Color(0.02, 0.05, 0.20), 36); cyl(a, 0.32, 0.45, 0.85, T.call(0, 0.42, 0), wood * 0.6, 20)
			if k == "roulette": cyl(a, 0.5, 0.42, 0.14, T.call(0.35, 1.0, 0), wood * 1.4, 28); cyl(a, 0.36, 0.36, 0.03, T.call(0.35, 1.08, 0), gold, 24); for j in 18: rbox(a, Vector3(0.05, 0.02, 0.09), 0.005, Transform3D(Basis(Vector3.UP, -j * TAU / 18), Vector3(0.35 + cos(j * TAU / 18) * 0.3, 1.10, sin(j * TAU / 18) * 0.3)), Color(0.5, 0.01, 0.01) if j % 2 else black)
			for j in 14: var r = 0.3 + 0.62 * fmod(j * 0.618, 1.0); var q = 1 + j % 4; cyl(a, 0.05, 0.05, 0.035 * q, T.call(-absf(cos(j * 2.4)) * r, 0.96 + 0.0175 * q, sin(j * 2.4) * r), [Color(0.6, 0.02, 0.03), Color(0.7, 0.68, 0.6), Color(0.05, 0.08, 0.4), gold][j % 4], 10)
			for j in 4: rbox(a, Vector3(0.11, 0.008, 0.16), 0.003, T.call(-0.3 + j * 0.05, 0.965, 0.7 - j * 0.02, 0.4 * j), Color(0.75, 0.73, 0.68))
		"kiosk":
			rbox(a, Vector3(2.0, 0.95, 1.5), 0.07, T.call(0, 0.48, 0), [Color(0.50, 0.20, 0.24), Color(0.10, 0.28, 0.32), Color(0.45, 0.30, 0.10)][v % 3]); rbox(a, Vector3(2.1, 0.06, 1.6), 0.03, T.call(0, 0.98, 0), white); for s in [-1, 1]: cyl(a, 0.04, 0.04, 1.2, T.call(s * 0.9, 1.5, -0.6), steel, 8)
			rbox(g, Vector3(2.0, 0.34, 0.14), 0.05, T.call(0, 2.0, -0.6), glows[v % 4] * 0.9); for j in 12: rbox(a, Vector3(0.16, 0.2, 0.05), 0.02, T.call(-0.82 + (j % 6) * 0.32, 1.12, -0.1 + 0.5 * (j / 6), 0.15, -0.35), glows[(j * 7 + v) % 4] * Color(0.45, 0.4, 0.4))
		"planter":
			cyl(a, 0.85, 0.95, 0.55, T.call(0, 0.28, 0), Color(0.40, 0.37, 0.33), 30); cyl(a, 0.8, 0.8, 0.03, T.call(0, 0.55, 0), Color(0.05, 0.03, 0.02), 24)
			for j in 26: var q = fmod(j * 0.618, 1.0); var f = j * 2.4; var r = 0.68 * sqrt(q); rbox(a, Vector3(0.13, 0.02, 0.9 - 0.3 * q), 0.01, Transform3D(Basis(Vector3.UP, f) * Basis(Vector3.RIGHT, -0.95 + 0.5 * q), Vector3(sin(f) * r, 0.95 - 0.2 * q, cos(f) * r)), Color(0.03, 0.13 + 0.10 * q, 0.03))
		"seat":
			for j in 4: rbox(a, Vector3(1.6, 0.05, 0.1), 0.02, T.call(0, 0.46, -0.2 + j * 0.13), wood * 1.6); rbox(a, Vector3(0.08, 0.44, 0.5), 0.02, T.call(-0.65 + (j % 2) * 1.3, 0.22, 0), black * 1.4)
		"mannequin":
			cyl(a, 0.28, 0.28, 0.05, T.call(0, 0.03, 0), steel, 18); for s in [-1, 1]: cyl(a, 0.05, 0.09, 0.85, T.call(s * 0.09, 0.47, 0), Color(0.72, 0.68, 0.64), 10); cyl(a, 0.045, 0.05, 0.6, T.call(s * 0.25, 1.18, 0, 0, 0.12), Color(0.72, 0.68, 0.64), 9)
			rbox(a, Vector3(0.42, 0.66, 0.26), 0.12, T.call(0, 1.18, 0), glows[v % 4] * Color(0.35, 0.3, 0.3)); ball(a, Vector3(0.10, 0.14, 0.12), Vector3(0, 1.72, 0), Color(0.72, 0.68, 0.64))
		"stall":
			rbox(a, Vector3(1.8, 0.08, 1.3), 0.03, T.call(0, 0.72, 0), wood * 1.7); for j in 4: rbox(a, Vector3(0.08, 0.7, 0.08), 0.02, T.call(-0.8 + 1.6 * (j % 2), 0.36, -0.55 + 1.1 * (j / 2)), steel)
			for j in 15: rbox(a, Vector3(0.28, 0.09 + 0.04 * (j % 3), 0.32), 0.04, T.call(-0.68 + (j % 5) * 0.34, 0.82, -0.42 + (j / 5) * 0.42), [Color(0.45, 0.06, 0.08), Color(0.08, 0.18, 0.34), Color(0.55, 0.50, 0.44), Color(0.40, 0.26, 0.05)][(j * 3 + v) % 4])
		"fountain":
			cyl(a, 3.0, 2.95, 0.6, T.call(0, 0.3, 0), Color(0.45, 0.41, 0.36), 56); cyl(g, 2.65, 2.65, 0.05, T.call(0, 0.6, 0), Color(0.05, 0.17, 0.20), 48); cyl(a, 0.4, 0.3, 1.2, T.call(0, 0.9, 0), Color(0.45, 0.41, 0.36), 24); cyl(a, 0.35, 1.2, 0.25, T.call(0, 1.5, 0), Color(0.45, 0.41, 0.36), 36); cyl(g, 1.05, 1.05, 0.03, T.call(0, 1.64, 0), Color(0.08, 0.24, 0.28), 32)
	var m = a.commit(); m.surface_set_material(0, solid); var ga = g.commit_to_arrays(); if ga.size() and ga[0] != null and ga[0].size(): m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ga); m.surface_set_material(1, lit)
	kits[key] = m; return m
func add_prop(k: String, x: float, z: float, ry := 0.0, v := 0):
	var p = Prop.new(); p.kind = k; p.x = x; p.z = z; p.r = K[k][0]; p.need = K[k][1]; p.h = K[k][2]; var o = MeshInstance3D.new(); o.mesh = kit(k, v); o.position = Vector3(x, 0, z); o.rotation.y = ry; add_child(o); p.n = o; props.append(p)
	p.cols = {"tank": [Color(0.36, 0.39, 0.41), Color(0.08, 0.4, 0.2)], "bench": [Color(0.62, 0.66, 0.66), Color(0.3, 0.36, 0.38)], "gurney": [Color(0.44, 0.53, 0.52), Color(0.36, 0.39, 0.41)], "rack": [Color(0.04, 0.04, 0.05)], "car": [Color(0.2, 0.2, 0.22), Color(0.02, 0.02, 0.025)], "taxi": [Color(0.68, 0.4, 0.01), Color(0.02, 0.02, 0.025)], "police": [Color(0.55, 0.56, 0.58), Color(0.02, 0.02, 0.025)], "slot": [Color(0.24, 0.012, 0.03), Color(0.62, 0.4, 0.1)], "table": [Color(0.2, 0.085, 0.035), Color(0.015, 0.16, 0.065)], "roulette": [Color(0.2, 0.085, 0.035), Color(0.62, 0.4, 0.1)], "fountain": [Color(0.45, 0.41, 0.36)], "planter": [Color(0.4, 0.37, 0.33), Color(0.03, 0.18, 0.03)], "mannequin": [Color(0.72, 0.68, 0.64)]}.get(k, [Color(0.35, 0.2, 0.12), Color(0.36, 0.39, 0.41)])
var glass: ShaderMaterial; var cells := {}
func tower(cx: float, cz: float, pitch: float, S: float, key: String): # one building, sized by how far out it stands
	var H = func(k: float): return fposmod(sin(cx * 12.9898 + cz * 78.233 + k * 37.719) * 43758.5453, 1.0)
	if not glass: glass = ShaderMaterial.new(); glass.shader = load("res://src/tower.gdshader")
	var v = int(H.call(1.0) * 3.0); var side = pitch * (0.50 + 0.12 * H.call(2.0)); var tall = pitch * [0.55, 0.85, 1.2, 1.5, 1.6, 1.6][clampi(int(round(log(pitch / 40.0) / log(2.0))), 0, 5)] * (0.6 + 0.9 * H.call(3.0)); var mk = "tower%d" % v
	if not kits.has(mk):
		var a = SurfaceTool.new(); a.begin(Mesh.PRIMITIVE_TRIANGLES); var T = func(x, y, z): return Transform3D(Basis(), Vector3(x, y, z))
		var c = Color(1, 1, 1)
		if v == 0: rbox(a, Vector3(1, 0.93, 1), 0.006, T.call(0, 0.465, 0), c); rbox(a, Vector3(0.45, 0.07, 0.4), 0.006, T.call(0.1, 0.95, -0.1), c * 0.6)
		elif v == 1: rbox(a, Vector3(1, 0.42, 1), 0.006, T.call(0, 0.21, 0), c); rbox(a, Vector3(0.76, 0.32, 0.76), 0.006, T.call(0, 0.55, 0), c); rbox(a, Vector3(0.5, 0.18, 0.5), 0.006, T.call(0, 0.78, 0), c); cyl(a, 0.07, 0.012, 0.2, T.call(0, 0.96, 0), c * 0.7, 10)
		else: rbox(a, Vector3(0.46, 0.96, 0.95), 0.006, T.call(-0.25, 0.48, 0), c); rbox(a, Vector3(0.44, 0.76, 0.9), 0.006, T.call(0.26, 0.38, 0.02), c); rbox(a, Vector3(0.95, 0.14, 1.0), 0.006, T.call(0, 0.07, 0), c)
		var m = a.commit(); m.surface_set_material(0, glass); kits[mk] = m
	var p = Prop.new(); p.kind = "tower"; p.cell = key; p.x = cx / S; p.z = cz / S; p.r = side * 0.53 / S; p.h = tall / S; p.need = minf(tall, side * 1.6) * 0.20 / S; p.ppl = int(clampf(side * side * tall / 5200.0, 3, 4000)); var o = MeshInstance3D.new(); o.mesh = kits[mk]; o.position = Vector3(p.x, 0, p.z); o.scale = Vector3(side, tall, side) / S; o.set_instance_shader_parameter("dims", Vector3(side, tall, H.call(5.0))); add_child(o); p.n = o; p.cols = [Color(0.30, 0.27, 0.25), Color(0.18, 0.20, 0.23), Color(0.42, 0.36, 0.30)]; props.append(p)
var hose: ArrayMesh
func jets(o: Node3D, tall: float) -> MeshInstance3D: # every window of it, about to let go
	if not hose:
		var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var k = 0; var rnd = RandomNumberGenerator.new(); rnd.seed = 4
		for fc in 4: for c in 5: for w in 12:
			var sd = rnd.randf(); for i in 14: for j in 5: var a = j * TAU / 5.0; st.set_uv(Vector2((c + 0.5) / 5.0 - 0.5, (w + 0.6) / 12.4)); st.set_uv2(Vector2(fc, sd)); st.add_vertex(Vector3(i / 13.0, cos(a), sin(a)))
			for i in 13: for j in 5: var a = k + i * 5 + j; var b = k + i * 5 + (j + 1) % 5; for q in [a, b, a + 5, b, b + 5, a + 5]: st.add_index(q)
			k += 70
		var m = ShaderMaterial.new(); m.shader = load("res://src/jets.gdshader"); hose = st.commit(); hose.surface_set_material(0, m); hose.custom_aabb = AABB(Vector3(-40, -1, -40), Vector3(80, 80, 80))
	var h = MeshInstance3D.new(); h.mesh = hose; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; h.position = o.position; h.set_instance_shader_parameter("box", Vector4(o.scale.x, tall, 0.0, 0.0)); h.set_meta("v", float(String(kits.find_key(o.mesh)).right(1))); add_child(h); return h
func grow_city(S: float, px: float, pz: float, view: float) -> bool: # the city keeps coming over the horizon. blocks double in size each ring out
	var made = 0; var wx = px * S; var wz = pz * S; var reach = view * S
	for o in 7:
		var pitch = 40.0 * pow(2.0, o); var inner = 0.0 if o == 0 else 80.0 * pow(2.0, o); if inner - maxf(absf(wx), absf(wz)) > reach: break
		for a in range(-4, 4): for b in range(-4, 4):
			var cx = (a + 0.5) * pitch; var cz = (b + 0.5) * pitch; var ch = maxf(absf(cx), absf(cz)); if ch < maxf(inner, 41.0) or absf(cx - wx) > reach or absf(cz - wz) > reach: continue
			var key = "%d,%d,%d" % [o, a, b]; if cells.has(key): continue
			cells[key] = true; tower(cx, cz, pitch, S, key); made += 1
			if made > 5: return true
	return made > 0
func clear(n: Node): for c in n.get_children(): c.queue_free()
func build(j: int):
	i = j; cells.clear(); for c in get_children(): if c != shell: c.queue_free()
	clear(shell); if not shell.is_inside_tree(): add_child(shell)
	props.clear(); var d = D[i]; var hx: float = d.hx; var hz: float = d.hz; var R = RandomNumberGenerator.new(); R.seed = 77 + i
	if not solid:
		ghost = StandardMaterial3D.new(); ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ghost.albedo_color = Color(0.10, 0.09, 0.10, 0.10); ghost.vertex_color_use_as_albedo = true; ghost.roughness = 0.4
		solid = ShaderMaterial.new(); solid.shader = load("res://src/wall.gdshader"); solid.set_shader_parameter("fleshh", load("res://tex/flesh_h.png")); lit = StandardMaterial3D.new(); lit.vertex_color_use_as_albedo = true; lit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lit.albedo_color = Color(0.45, 0.42, 0.40)
	var W = SurfaceTool.new(); W.begin(Mesh.PRIMITIVE_TRIANGLES); var G = SurfaceTool.new(); G.begin(Mesh.PRIMITIVE_TRIANGLES); var T = func(x, y, z): return Transform3D(Basis(), Vector3(x, y, z))
	var wc = [Color(0.17, 0.19, 0.145), Color(0.10, 0.08, 0.075), Color(0.05, 0.042, 0.046), Color(0.13, 0.015, 0.025), Color(0.42, 0.38, 0.33), Color(0.1, 0.1, 0.1)][i]
	if i == 5: rbox(W, Vector3(0.1, 0.1, 0.1), 0.01, T.call(0, -5, 0), wc); rbox(G, Vector3(0.1, 0.1, 0.1), 0.01, T.call(0, -5, 0), wc)
	else: rbox(W, Vector3(hx * 2 + 1, 6, 0.5), 0.05, T.call(0, 3, -hz - 0.25), wc); for s in [-1, 1]: rbox(W, Vector3(0.5, 6, hz * 2), 0.05, T.call(s * (hx + 0.25), 3, 0), wc)
	match i:
		0:
			for k in 5: rbox(G, Vector3(2.4, 0.9, 0.05), 0.02, T.call(-6.6 + k * 3.3, 2.2, -hz + 0.02), Color(0.10, 0.30, 0.30)); rbox(W, Vector3(hx * 2, 0.5, 0.1), 0.02, T.call(0, 0.9, -hz + 0.03), Color(0.65, 0.45, 0.02))
			for k in 4: add_prop("tank", -6.0 + k * 4.0, -8.8, 0, k)
			for q in [[-5.4, -4.2], [5.2, -4.6], [-5.6, 2.2], [5.6, 1.4], [-0.2, -5.4], [5.2, 7.6], [-5.0, 8.0]]: add_prop("bench", q[0], q[1], R.randf_range(-0.12, 0.12) + (PI if R.randf() < 0.5 else 0.0), R.randi() % 3)
			for q in [[-2.0, -1.2], [2.6, 5.4], [-2.8, 5.2]]: add_prop("gurney", q[0], q[1], R.randf_range(-0.7, 0.7))
			for q in [[-7.7, -1.0], [-7.7, 0.2], [7.7, -1.5], [7.7, 4.8]]: add_prop("rack", q[0], q[1], PI / 2 if q[0] < 0 else -PI / 2, R.randi() % 3)
		1:
			for k in 9: var h = R.randf_range(1.2, 2.2); rbox(G, Vector3(2.0, h, 0.05), 0.02, T.call(-11.5 + k * 2.9, 1.6, -hz + 0.02), [Color(0.9, 0.55, 0.2), Color(0.15, 0.3, 0.5), Color(0.6, 0.1, 0.2), Color(0.1, 0.1, 0.12)][R.randi() % 4] * 0.8)
			for s in [-1, 1]: for k in 9: rbox(G, Vector3(0.05, R.randf_range(1.2, 2.0), 2.6), 0.02, T.call(s * (hx - 0.02), 1.7, -18.5 + k * 4.6), [Color(0.9, 0.55, 0.2), Color(0.15, 0.35, 0.5), Color(0.8, 0.1, 0.25), Color(0.08, 0.08, 0.1)][R.randi() % 4] * 0.8)
			for k in 11: add_prop(["car", "car", "taxi", "car", "police"][k % 5], [-5.4, 5.4, -2.0, 2.2][k % 4] + R.randf_range(-0.5, 0.5), -18.0 + k * 3.5 + R.randf_range(-0.6, 0.6), R.randf_range(-0.35, 0.35) + (PI if k % 2 else 0.0), R.randi() % 5)
			for k in 12: var s = -1 if k % 2 else 1; add_prop(["bin", "cart", "hydrant", "seat"][R.randi() % 4], s * R.randf_range(9.6, 11.6), -19.0 + k * 3.4, PI / 2 * s, R.randi() % 3)
		2:
			for s in [-1, 1]:
				var nc = Color(1, 0.12, 0.25) if s < 0 else Color(0.14, 0.32, 1)
				for h in [2.5, 2.9]: rbox(G, Vector3(0.06, 0.07, 31), 0.02, T.call(s * 16.95, h, 0), nc * 5.0)
				for k in 3: rbox(W, Vector3(1.8, 1.3, 1.4), 0.05, T.call(s * 8.6, 0.66 + k * 1.33, -15.3), Color(0.018, 0.017, 0.02)); for e in [-0.42, 0.42]: cyl(W, 0.36, 0.28, 0.07, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(s * 8.6 + e, 0.66 + k * 1.33, -14.58)), Color(0.3, 0.3, 0.32))
			rbox(W, Vector3(9, 1, 3.2), 0.05, T.call(0, 0.5, -15.2), Color(0.018, 0.017, 0.02)); rbox(W, Vector3(3.6, 0.95, 0.9), 0.05, T.call(0, 1.45, -14.4), Color(0.4, 0.4, 0.43)); rbox(G, Vector3(10, 3.6, 0.05), 0.02, T.call(0, 4.7, -16.9), Color(1.1, 0.07, 0.3))
			for k in 5: add_prop("bar", -15.6, -6.0 + k * 2.3, PI / 2, k); add_prop("bar", 15.6, -4.0 + k * 2.3, -PI / 2, k + 1)
			for q in [[-9, 10], [9, 10], [-10, -9], [10, -9]]: add_prop("amp", q[0], q[1], atan2(-q[0], -q[1]))
		3:
			for k in 12: rbox(G, Vector3(1.6, 0.1, 0.05), 0.02, T.call(-17.5 + k * 3.2, 2.6, -hz + 0.02), Color(1.6, 0.9, 0.25)); rbox(G, Vector3(0.05, 0.1, 1.6), 0.02, T.call(-hx + 0.02, 2.6, -17.0 + k * 3.1), Color(1.6, 0.3, 0.7)); rbox(G, Vector3(0.05, 0.1, 1.6), 0.02, T.call(hx - 0.02, 2.6, -17.0 + k * 3.1), Color(1.6, 0.3, 0.7))
			for row in 4: for k in 6: if (row + k) % 5 != 4: add_prop("slot", -13.8 + k * 0.98 + (17.0 if row % 2 else 0.0) + 2.0, [-12.5, -12.5, 9.8, 9.8][row], 0, k + row)
			for k in 9: add_prop("slot", -hx + 0.8, -8.0 + k * 1.3, PI / 2, k); add_prop("slot", hx - 0.8, -6.0 + k * 1.3, -PI / 2, k + 1)
			for q in [[-8, -5], [0, -6.5], [8, -5], [-9.5, 2.5], [9.5, 2.0], [-3.6, 3.6], [4.2, 4.0], [0, 13.6], [-11.5, 15], [11.5, 15]]: add_prop("roulette" if R.randf() < 0.45 else "table", q[0], q[1], R.randf() * TAU, R.randi() % 2)
		4:
			for k in 11: # shopfronts
				rbox(G, Vector3(3.8, 2.4, 0.05), 0.02, T.call(-23.5 + k * 4.7, 1.3, -hz + 0.02), [Color(0.55, 0.5, 0.42), Color(0.25, 0.45, 0.55), Color(0.6, 0.28, 0.35)][k % 3] * 0.8); rbox(G, Vector3(2.8, 0.5, 0.12), 0.05, T.call(-23.5 + k * 4.7, 3.0, -hz + 0.06), [Color(1.5, 0.2, 0.3), Color(0.2, 0.8, 1.6), Color(1.5, 1.0, 0.2), Color(0.9, 0.3, 1.5)][k % 4])
				for s in [-1, 1]: rbox(G, Vector3(0.05, 2.4, 3.8), 0.02, T.call(s * (hx - 0.02), 1.3, -23.5 + k * 4.7), [Color(0.25, 0.45, 0.55), Color(0.55, 0.5, 0.42), Color(0.6, 0.28, 0.35)][(k + s) % 3] * 0.7); rbox(G, Vector3(0.12, 0.5, 2.8), 0.05, T.call(s * (hx - 0.06), 3.0, -23.5 + k * 4.7), [Color(0.2, 0.8, 1.6), Color(1.5, 0.2, 0.3), Color(0.9, 0.3, 1.5), Color(1.5, 1.0, 0.2)][(k + s + 4) % 4])
			add_prop("fountain", 0, -6)
			for k in 10: var a = k * TAU / 10 + 0.3; add_prop("planter" if k % 2 else "seat", cos(a) * 6.4, -6 + sin(a) * 6.4, -a + PI / 2, k)
			for q in [[-13, -14], [13, -14], [-13, 2], [13, 2], [-13, 16], [13, 16], [0, 10], [-5, 20], [5, 20], [0, -20]]: add_prop("kiosk", q[0], q[1], R.randf_range(-0.2, 0.2), R.randi() % 12)
			for k in 20: var s = -1 if k % 2 else 1; add_prop(["mannequin", "stall", "mannequin", "bin", "seat", "planter"][R.randi() % 6], s * R.randf_range(18.5, 23.8), -23.5 + k * 2.45, PI / 2 * s, R.randi() % 12)
			for q in [[-7, 14], [7, 14], [-8, 7], [8, 7], [-18, -20], [18, -20]]: add_prop("stall", q[0], q[1], R.randf_range(-0.5, 0.5), R.randi() % 4)
	if i == 5:
		for k in 26: var a = k * 2.4; var rr = 7.0 + 26.0 * fmod(k * 0.618, 1.0); add_prop(["taxi", "car", "cart", "taxi", "bin", "police", "car", "hydrant"][k % 8], cos(a) * rr, sin(a) * rr, R.randf() * TAU, k)
	var m = W.commit(); m.surface_set_material(0, solid); var g2 = G.commit_to_arrays(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, g2); m.surface_set_material(1, lit); var o = MeshInstance3D.new(); o.mesh = m; shell.add_child(o); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
