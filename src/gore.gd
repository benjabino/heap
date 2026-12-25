class_name Gore
# What is inside people: torn ends, ribcages, bowels and organs, built once when the game starts.
const SKIN := Color(0.42, 0.20, 0.14); const FAT := Color(0.74, 0.50, 0.14); const MEAT := Color(0.36, 0.018, 0.016); const DARK := Color(0.10, 0.004, 0.006); const BONE := Color(0.80, 0.68, 0.46)
class B:
	var v := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	func strip(rows: int, seg: int, base: int, loop := true):
		for i in rows - 1: for j in (seg if loop else seg - 1): var a = base + i * seg + j; var b = base + i * seg + (j + 1) % seg; ix.append_array([a, b, a + seg, b, b + seg, a + seg])
	func tube(p: Array, r: Callable, col: Callable, seg := 6):
		var base = v.size(); var x = Vector3.RIGHT
		for i in p.size():
			var d: Vector3 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized(); x = (x - d * x.dot(d)); x = x.normalized() if x.length() > 0.05 else d.cross(Vector3(0.3, 0.9, 0.1)).normalized(); var z = d.cross(x); var u = i / float(p.size() - 1)
			for j in seg: var a = j * TAU / seg; v.append(p[i] + (x * cos(a) + z * sin(a)) * r.call(u)); c.append(col.call(u))
		strip(p.size(), seg, base)
	func blob(o: Vector3, s: Vector3, col: Color, col2: Color, sd := 0.0):
		var base = v.size()
		for i in 8: for j in 11: var a = j * TAU / 11.0; var h = i / 7.0 * PI; var d = Vector3(cos(a) * sin(h), cos(h), sin(a) * sin(h)); var n = 0.5 + 0.5 * sin(d.x * 5.0 + sd) * sin(d.y * 6.0 + sd * 2.0) * cos(d.z * 5.0 - sd); v.append(o + d * s * (0.78 + 0.36 * n)); c.append(col.lerp(col2, n))
		strip(8, 11, base)
	func done() -> ArrayMesh:
		var a = []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = ix; var st = SurfaceTool.new(); st.create_from_arrays(a); st.generate_normals(); return st.commit()
static func stump() -> ArrayMesh: # radius 1, torn side up: skin, a rim of fat, muscle, then the bone
	var b = B.new(); var seg = 15; var R = [[1.02, -0.55, SKIN.lerp(MEAT, 0.5), 0.0], [1.20, 0.10, SKIN.lerp(MEAT, 0.35), 0.55], [1.04, 0.06, MEAT, 0.25], [1.00, 0.16, FAT, 0.12], [0.80, 0.24, FAT.lerp(MEAT, 0.15), 0.10], [0.76, 0.16, MEAT, 0.0], [0.56, 0.42, MEAT.lightened(0.10), 0.22], [0.36, 0.22, DARK, 0.0], [0.30, 0.24, BONE.lerp(MEAT, 0.6), 0.0], [0.27, 1.25, BONE, 0.65], [0.17, 1.10, BONE, 0.45], [0.12, 0.75, DARK, 0.0]]
	for q in R: for j in seg: var a = j * TAU / seg; var n = sin(j * 2.6) * 0.5 + sin(j * 4.7 + 1.0) * 0.5; b.v.append(Vector3(cos(a) * q[0] * (1.0 + 0.10 * n * float(q[0] > 0.4)), q[1] + q[3] * maxf(-0.3, n), sin(a) * q[0] * (1.0 + 0.10 * n * float(q[0] > 0.4)))); b.c.append(q[2])
	b.strip(R.size(), seg, 0)
	for i in 5: # tendons and veins that did not let go
		var a = i * 1.31 + 0.4; var o = Vector3(cos(a), 0, sin(a)); var l = 1.5 + 1.3 * fmod(i * 0.618, 1.0); var col = [Color(0.62, 0.42, 0.34), MEAT, Color(0.20, 0.03, 0.10)][i % 3]
		b.tube([o * 0.55 + Vector3(0, 0.1, 0), o * 0.85 + Vector3(0, 0.6, 0), o * 1.15 + Vector3(0.1, 0.75 * l * 0.6, 0), o * 1.45 + Vector3(-0.12, 0.6 * l * 0.7, 0.1), o * (1.1 + l * 0.4) + Vector3(0.1, 0.15, -0.1)], func(u): return 0.13 * (1.0 - u * 0.65), func(u): return col.lerp(DARK, u * 0.4), 5)
	return b.done()
static func cage() -> ArrayMesh: # half a chest, spine and all, with what is left of the lungs
	var b = B.new(); var sp = []; for i in 13: sp.append(Vector3(sin(i * 0.5) * 0.02, i * 0.052 - 0.10, -0.12 - 0.03 * sin(i * 0.26)))
	b.tube(sp, func(u): return 0.030 + 0.012 * sin(u * 75.0), func(u): return BONE.lerp(MEAT, 0.25 + 0.25 * sin(u * 40.0)), 6)
	for i in 7: for s in [-1.0, 1.0]:
		if i == 5 and s > 0: continue
		var y = 0.02 + i * 0.058; var w = 0.165 - 0.006 * absf(i - 2.5) * absf(i - 2.5); var m = 0.30 + 0.66 * fmod((i * 2 + int(s > 0)) * 0.618, 1.0); var p = []; for z in 9: var a = z / 8.0 * PI * m; p.append(Vector3(sin(a) * w * s, y - 0.05 * sin(a * 0.8) + (0.05 if m < 0.6 else 0.0) * z / 8.0, -cos(a) * 0.125))
		b.tube(p, func(u): return 0.0135 * (1.0 - 0.35 * u), func(u): return BONE.lerp(MEAT.lerp(DARK, 0.4), clampf(0.92 - u * 0.9 + 0.35 * sin(u * 23.0 + i * 2.0 + s), 0.12, 0.95)), 5)
	var base = b.v.size(); for i in 8: for j in 9: var a = (j / 8.0 - 0.5) * PI * (1.05 + 0.35 * sin(i * 2.1 + j)); var y = i * 0.055 - 0.02; b.v.append(Vector3(sin(a) * 0.150, y + 0.02 * sin(j * 2.3 + i), -cos(a) * 0.112)); b.c.append(MEAT.lerp(FAT if (i + j) % 5 == 0 else DARK, 0.5))
	b.strip(8, 9, base, false); b.blob(Vector3(-0.065, 0.20, 0.0), Vector3(0.060, 0.14, 0.065), Color(0.34, 0.07, 0.08), Color(0.52, 0.20, 0.19), 1.0); b.blob(Vector3(0.07, 0.17, 0.01), Vector3(0.050, 0.11, 0.055), Color(0.26, 0.03, 0.04), Color(0.45, 0.13, 0.13), 4.0)
	return b.done()
static func coil() -> ArrayMesh: # a lapful of bowel with one end dragged out
	var b = B.new(); var p = []
	for i in 96: var a = i * 0.47; var r = 0.075 + 0.085 * absf(sin(i * 0.113)); p.append(Vector3(0.17 * sin(i * 0.131 + 0.6) + 0.055 * cos(a * 1.1), 0.035 + 0.040 * (1.0 + sin(i * 0.37)) * (1.0 + 0.4 * sin(i * 0.071)), 0.13 * sin(i * 0.207) + 0.055 * sin(a * 1.1 + 0.8))) # folded back and forth on itself
	for i in 16: p.append(p[95] + Vector3(0.030 * i, 0.030 - p[95].y * minf(1.0, i / 4.0), 0.055 * sin(i * 0.55)))
	b.tube(p, func(u): return 0.031 * (1.0 + 0.20 * sin(u * 260.0)) * (1.0 - 0.4 * smoothstep(0.9, 1.0, u)), func(u): return Color(0.50, 0.18, 0.16).lerp(Color(0.30, 0.09, 0.13), 0.5 + 0.5 * sin(u * 31.0)).lerp(FAT, 0.35 * maxf(0.0, sin(u * 57.0))), 6)
	return b.done()
static func organ() -> ArrayMesh: # liver, or a heart, or something that was next to one
	var b = B.new(); b.blob(Vector3(0, 0.05, 0), Vector3(0.12, 0.058, 0.085), Color(0.17, 0.012, 0.016), Color(0.34, 0.035, 0.03), 2.0); b.blob(Vector3(0.08, 0.06, 0.04), Vector3(0.055, 0.045, 0.05), Color(0.40, 0.06, 0.05), FAT, 5.0)
	for i in 3: var o = Vector3(cos(i * 2.2), 0.3, sin(i * 2.2)); b.tube([o * 0.05 + Vector3(0, 0.05, 0), o * 0.12 + Vector3(0, 0.07, 0), o * 0.18 + Vector3(0, 0.05, 0.02)], func(u): return 0.016 - 0.004 * u, func(_u): return Color(0.48, 0.16, 0.14), 6)
	return b.done()
static func tooth() -> ArrayMesh: # somebody's: gum, a brown neck, a worn yellow crown
	var b = B.new(); var R = [[0.30, -0.25, Color(0.34, 0.03, 0.04)], [0.56, 0.02, Color(0.46, 0.07, 0.08)], [0.54, 0.16, Color(0.40, 0.05, 0.06)], [0.40, 0.24, Color(0.36, 0.20, 0.09)], [0.46, 0.42, Color(0.78, 0.66, 0.44)], [0.50, 0.80, Color(0.95, 0.88, 0.70)], [0.42, 0.96, Color(0.86, 0.76, 0.54)], [0.16, 0.92, Color(0.50, 0.34, 0.18)], [0.0, 0.90, Color(0.34, 0.20, 0.10)]]
	for q in R: for j in 10: var a = j * TAU / 10.0; var cx = signf(cos(a)) * pow(absf(cos(a)), 0.55); var cz = signf(sin(a)) * pow(absf(sin(a)), 0.55); b.v.append(Vector3(cx * q[0], q[1] + 0.05 * sin(j * 2.6) * float(q[1] > 0.7), cz * q[0] * 0.68)); b.c.append(q[2])
	b.strip(R.size(), 10, 0); return b.done()
static func rib() -> ArrayMesh: # snapped off, with gristle on it and the marrow showing
	var b = B.new()
	for i in 9: for j in 8:
		var y = i / 8.0; var a = j * TAU / 8.0; var r = 0.34 * (1.0 - 0.30 * y) * (1.0 + 0.10 * sin(y * 19.0)); var yy = y + (0.13 * sin(j * 2.3) + 0.06 * sin(j * 5.1) if i >= 7 else 0.0); if i == 8: r *= 0.35; yy -= 0.16
		var g = pow(1.0 - y, 1.6) + 0.35 * maxf(0.0, sin(y * 13.0 + j)); b.v.append(Vector3(cos(a) * r * 0.75, yy, sin(a) * r * 1.25 + 1.5 * y * y)); b.c.append(Color(0.16, 0.02, 0.02) if i == 8 else Color(0.80, 0.72, 0.58).lerp(Color(0.40, 0.05, 0.05), clampf(g, 0.0, 0.9)))
	b.strip(9, 8, 0); return b.done()
static func finger() -> ArrayMesh: # bloodless, bent, with the nail going black
	var b = B.new(); var p = []
	for i in 12: var y = i / 11.0; p.append(Vector3(0.0, y, 0.42 * y * y))
	b.tube(p, func(u): return 0.30 * (1.0 - 0.28 * u) * (1.0 + 0.16 * exp(-pow((u - 0.36) / 0.07, 2.0)) + 0.13 * exp(-pow((u - 0.68) / 0.06, 2.0))) * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, u - 0.86) / 0.145, 2.0))), func(u): return Color(0.55, 0.10, 0.09).lerp(Color(0.92, 0.70, 0.62), smoothstep(0.0, 0.35, u)).lerp(Color(0.16, 0.08, 0.10), smoothstep(0.84, 0.92, u) * 0.85), 7)
	return b.done()
