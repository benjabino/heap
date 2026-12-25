class_name Gore
# What is inside people: torn ends, ribcages, bowels and organs, built once when the game starts.
const SKIN := Color(0.42, 0.20, 0.14); const FAT := Color(0.74, 0.50, 0.14); const MEAT := Color(0.36, 0.018, 0.016); const DARK := Color(0.10, 0.004, 0.006); const BONE := Color(0.60, 0.50, 0.37)
class B:
	var v := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	func strip(rows: int, seg: int, base: int, loop := true):
		for i in rows - 1: for j in (seg if loop else seg - 1): var a = base + i * seg + j; var b = base + i * seg + (j + 1) % seg; ix.append_array([a, b, a + seg, b, b + seg, a + seg])
	func tube(p: Array, r: Callable, col: Callable, seg := 6):
		var base = v.size(); var x = Vector3.RIGHT
		for i in p.size():
			var d: Vector3 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized(); x = (x - d * x.dot(d)); x = x.normalized() if x.length() > 0.05 else d.cross(Vector3(0.3, 0.9, 0.1)).normalized(); var z = d.cross(x); var u = i / float(p.size() - 1)
			for j in seg: var a = j * TAU / seg; v.append(p[i] + (x * cos(a) - z * sin(a)) * r.call(u)); c.append(col.call(u))
		strip(p.size(), seg, base)
	func blob(o: Vector3, s: Vector3, col: Color, col2: Color, sd := 0.0):
		var base = v.size()
		for i in 8: for j in 11: var a = j * TAU / 11.0; var h = i / 7.0 * PI; var d = Vector3(cos(a) * sin(h), cos(h), sin(a) * sin(h)); var n = 0.5 + 0.5 * sin(d.x * 5.0 + sd) * sin(d.y * 6.0 + sd * 2.0) * cos(d.z * 5.0 - sd); v.append(o + d * s * (0.78 + 0.36 * n)); c.append(col.lerp(col2, n))
		strip(8, 11, base)
	func done() -> ArrayMesh:
		var a = []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = ix; var st = SurfaceTool.new(); st.create_from_arrays(a); st.generate_normals(); return st.commit()
static func stump() -> ArrayMesh: # radius 1, torn side up. you can count the layers: skin, lumps of fat, strands of muscle, broken bone
	var b = B.new(); var seg = 20; var skin = Color(0.50, 0.27, 0.20); var fat = Color(0.66, 0.51, 0.28); var m1 = Color(0.40, 0.035, 0.03); var m2 = Color(0.20, 0.008, 0.014); var bn = Color(0.86, 0.78, 0.60)
	var R = [[1.02, -0.60, skin.lerp(m1, 0.45), 0.0, 0.0], [1.16, -0.05, skin, 0.22, 0.0], [1.34, 0.16, skin.lerp(Color(0.30, 0.06, 0.10), 0.4), 0.42, 0.0], [1.14, 0.10, m2, 0.22, 0.0], [1.13, 0.22, fat, 0.05, 0.16], [0.98, 0.36, fat.lightened(0.12), 0.05, 0.20], [0.82, 0.22, fat.lerp(m1, 0.45), 0.0, 0.08], [0.78, 0.18, m2, 0.0, 0.0], [0.70, 0.46, m1, 0.10, 0.30], [0.50, 0.52, m1.lightened(0.08), 0.10, 0.34], [0.36, 0.22, m2, 0.0, 0.0], [0.30, 0.24, bn.lerp(m1, 0.6), 0.0, 0.0], [0.27, 1.35, bn, 0.75, 0.0], [0.17, 1.15, bn.darkened(0.15), 0.5, 0.0], [0.12, 0.70, Color(0.24, 0.02, 0.02), 0.0, 0.0]]
	for q in R: for j in seg:
		var a = j * TAU / seg; var n = sin(j * 2.6) * 0.5 + sin(j * 4.7 + 1.0) * 0.5; var lp = 0.5 + 0.5 * sin(j * 3.14159 + q[0] * 9.0) * cos(j * 1.3); var k = 1.0 + 0.10 * n * float(q[0] > 0.4)
		var c: Color = q[2]; if q[4] > 0.25 and j % 2: c = m2.lerp(m1, 0.25) # muscle is strands, not paste
		b.v.append(Vector3(cos(a) * q[0] * k, q[1] + q[3] * maxf(-0.3, n) + q[4] * (lp - 0.4), sin(a) * q[0] * k)); b.c.append(c)
	b.strip(R.size(), seg, 0)
	for f in 4: # skin that came away in flaps, raw on the inside
		var a0 = f * 1.71 + 0.5; var w = 0.34 + 0.12 * (f % 2); var L = 0.8 + 0.55 * fmod(f * 0.618, 1.0); var base = b.v.size()
		for r in 6: for z in 4:
			var u = r / 5.0; var a = a0 + (z / 3.0 - 0.5) * 2.0 * w * (1.0 - 0.75 * u * u); var o = Vector3(cos(a), 0, sin(a)); b.v.append(o * (1.16 + 0.55 * sin(u * 2.2) * L) + Vector3(0, 0.12 + 0.30 * sin(u * 2.4) - 0.95 * u * u * L, 0)); b.c.append(skin.lerp(m1, 0.15 + 0.85 * u * u) if z in [1, 2] else fat.lerp(m1, 0.5))
		b.strip(6, 4, base, false)
	for i in 5: # tendons and veins that did not let go
		var a = i * 1.31 + 0.4; var o = Vector3(cos(a), 0, sin(a)); var l = 1.5 + 1.3 * fmod(i * 0.618, 1.0); var col = [Color(0.74, 0.60, 0.50), m1, Color(0.17, 0.04, 0.16)][i % 3]
		b.tube([o * 0.55 + Vector3(0, 0.1, 0), o * 0.85 + Vector3(0, 0.6, 0), o * 1.15 + Vector3(0.1, 0.75 * l * 0.6, 0), o * 1.45 + Vector3(-0.12, 0.6 * l * 0.7, 0.1), o * (1.1 + l * 0.4) + Vector3(0.1, 0.15, -0.1)], func(u): return 0.12 * (1.0 - u * 0.65), func(u): return col.lerp(DARK, u * 0.4), 5)
	return b.done()
static func collar() -> ArrayMesh: # where a person goes into you: their skin drawn out and grown into yours. inner radius 1
	var b = B.new(); var seg = 40; var skin = Color(0.36, 0.17, 0.13); var bru = Color(0.16, 0.035, 0.085); var raw = Color(0.20, 0.010, 0.014)
	var R = [[1.90, -1.00, raw, 0.0], [1.74, -0.46, raw.lerp(skin, 0.3), 0.10], [1.56, -0.12, skin.lerp(bru, 0.45), 0.13], [1.40, 0.08, skin, 0.13], [1.27, 0.20, skin, 0.11], [1.17, 0.30, skin.lerp(raw, 0.35), 0.09], [1.10, 0.40, Color(0.46, 0.33, 0.17), 0.10], [1.05, 0.36, raw, 0.10], [0.99, 0.46, Color(0.30, 0.03, 0.03), 0.18], [0.90, 0.08, Color(0.06, 0.002, 0.005), 0.0]]
	for i in R.size(): for j in seg:
		var q = R[i]; var a = j * TAU / seg; var fold = 0.5 + 0.5 * sin(j * 1.9 + sin(j * 0.63) * 2.4); var n = sin(j * 4.7 + i) * 0.5 + 0.5; var r = q[0] * (1.0 + 0.15 * float(i < 5) * (fold - 0.5) * 2.0); b.v.append(Vector3(cos(a) * r, q[1] + q[3] * (fold * 1.4 - 0.4) * (1.0 + 0.8 * sin(j * 0.31)) + (0.13 * n if i in [6, 8] else 0.0), sin(a) * r)); b.c.append((q[2] as Color).lerp(bru, 0.75 * (1.0 - fold) * float(i < 6)))
	b.strip(R.size(), seg, 0); return b.done()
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
static func organ() -> ArrayMesh: # a liver slumped over itself, its gall bladder, and a kidney still on its stalk
	var b = B.new(); var base = b.v.size(); var n1 = 9; var n2 = 14
	for i in n1: for j in n2:
		var u = i / float(n1 - 1); var a = -j * TAU / n2; var x = (u - 0.45) * 0.36; var w = 0.092 * pow(sin(clampf(u * 0.93 + 0.05, 0.0, 1.0) * PI), 0.55) * (1.15 - 0.55 * u); var lobe = 1.0 - 0.45 * exp(-pow((u - 0.52) * 11.0, 2.0)) * maxf(0.0, sin(a) * 0.4 + 0.6)
		var y = maxf(0.0, 0.030 + 0.036 * cos(a) * (1.0 - 0.45 * u)) + 0.006 * sin(j * 2.7 + i * 1.9); b.v.append(Vector3(x, y, sin(a) * w * lobe + 0.05 * u * u)); b.c.append(Color(0.105, 0.020, 0.020).lerp(Color(0.21, 0.075, 0.055), 0.5 + 0.5 * sin(i * 1.7 + j * 0.9)).lerp(Color(0.60, 0.40, 0.16), 0.55 * float(i == 0 or (j in [5, 6] and i % 3 == 0))))
	b.strip(n1, n2, base)
	b.blob(Vector3(0.015, 0.045, 0.085), Vector3(0.022, 0.020, 0.044), Color(0.16, 0.20, 0.035), Color(0.30, 0.30, 0.07), 1.0)
	b.blob(Vector3(-0.155, 0.030, 0.085), Vector3(0.034, 0.026, 0.052), Color(0.26, 0.045, 0.045), Color(0.42, 0.12, 0.10), 4.0); b.blob(Vector3(-0.185, 0.030, 0.070), Vector3(0.024, 0.020, 0.030), Color(0.70, 0.50, 0.20), Color(0.56, 0.34, 0.14), 2.0)
	b.tube([Vector3(-0.10, 0.03, 0.02), Vector3(-0.13, 0.012, 0.045), Vector3(-0.145, 0.018, 0.075)], func(_u): return 0.008, func(u): return Color(0.50, 0.24, 0.20).lerp(DARK, u * 0.5), 5)
	b.tube([Vector3(0.13, 0.02, 0.03), Vector3(0.18, 0.010, 0.065), Vector3(0.20, 0.008, 0.12), Vector3(0.17, 0.008, 0.17)], func(u): return 0.011 * (1.0 - 0.5 * u), func(u): return Color(0.36, 0.06, 0.08).lerp(DARK, u), 5)
	return b.done()
static func orb() -> ArrayMesh: # an eye, pulled out by the root: gone soft on one side, with the nerve and the little muscles still on it. radius 1, looking along +y
	var b = B.new(); var n1 = 22; var n2 = 22; var tip = Basis(Vector3.RIGHT, 0.80); var ir = Color(0.16, 0.18, 0.17)
	for i in n1: for j in n2:
		var th = i / float(n1 - 1) * PI; var a = -j * TAU / n2; var v = Vector3(cos(a) * sin(th), cos(th), sin(a) * sin(th)); var sag = 1.0 - 0.42 * maxf(0.0, v.x * 0.8 + v.z * 0.3) - 0.10 * maxf(0.0, sin(v.x * 4.0 + 1.0) * sin(v.z * 5.0)) + (0.07 if th < 0.42 else 0.0) + 0.03 * sin(j * 2.1 + i * 1.3) * float(th > 0.6)
		var c = Color(0.50, 0.40, 0.24); var vein = maxf(0.0, sin(j * 2.9 + sin(i * 0.9) * 1.6)); c = c.lerp(Color(0.46, 0.03, 0.03), clampf((th - 0.35) * 0.50 + 0.85 * vein * vein, 0.0, 0.95))
		if th < 0.16: c = Color(0.055, 0.060, 0.060)
		elif th < 0.44: c = ir.lerp(Color(0.24, 0.27, 0.20), 0.5 + 0.5 * sin(j * 5.1))
		elif th < 0.58: c = Color(0.035, 0.030, 0.030)
		b.v.append(tip * (v * sag)); b.c.append(c)
	b.strip(n1, n2, 0)
	b.tube([Vector3(0, -0.45, -0.60), Vector3(0.12, -0.68, -1.25), Vector3(0.55, -0.80, -1.95), Vector3(0.35, -0.82, -2.75), Vector3(-0.45, -0.80, -3.35), Vector3(-1.05, -0.82, -3.20), Vector3(-1.35, -0.84, -2.55)], func(u): return 0.30 * (1.0 - 0.72 * u) + 0.03 * sin(u * 30.0), func(u): return Color(0.62, 0.46, 0.28).lerp(Color(0.24, 0.012, 0.016), clampf(u * 1.3, 0.0, 1.0)), 7)
	for k in 5: var a = k * TAU / 5.0 + 0.4; var o = Vector3(cos(a), 0, sin(a)); b.tube([tip * (o * 0.72 + Vector3(0, -0.45, 0)), tip * (o * 1.10 + Vector3(0, -0.80, 0)), (tip * (o * 1.3 + Vector3(0, -1.7, 0))) * Vector3(1, 0, 1) + Vector3(0, -0.80, 0)], func(u): return 0.21 * (1.0 - 0.8 * u), func(u): return Color(0.34, 0.03, 0.03).lerp(DARK, u), 5)
	return b.done()
static func tooth() -> ArrayMesh: # somebody's: gum, a brown neck, a worn yellow crown
	var b = B.new(); var R = [[0.30, -0.25, Color(0.34, 0.03, 0.04)], [0.56, 0.02, Color(0.46, 0.07, 0.08)], [0.54, 0.16, Color(0.40, 0.05, 0.06)], [0.40, 0.24, Color(0.36, 0.20, 0.09)], [0.46, 0.42, Color(0.56, 0.45, 0.27)], [0.50, 0.80, Color(0.72, 0.64, 0.47)], [0.42, 0.96, Color(0.60, 0.50, 0.33)], [0.16, 0.92, Color(0.50, 0.34, 0.18)], [0.0, 0.90, Color(0.34, 0.20, 0.10)]]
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
	for i in 12: var y = i / 11.0; p.append(Vector3(0.0, y * (1.0 - 0.22 * y), 0.30 * maxf(0.0, y - 0.34) + 0.75 * maxf(0.0, y - 0.66)))
	b.tube([Vector3(0.02, -0.30, 0.03), Vector3(0.0, -0.10, 0.0), Vector3(0, 0.12, 0)], func(u): return 0.085 + 0.05 * u, func(u): return BONE.lerp(MEAT, 0.8 * u), 6); for k in 5: var a = k * 1.256; b.tube([Vector3(cos(a) * 0.20, 0.10, sin(a) * 0.20), Vector3(cos(a) * 0.27, -0.06, sin(a) * 0.27), Vector3(cos(a) * 0.24, -0.20 - 0.10 * sin(k * 2.7), sin(a) * 0.24)], func(u): return 0.075 * (1.0 - 0.75 * u), func(u): return Color(0.42, 0.05, 0.05).lerp(DARK, u), 4)
	b.tube(p, func(u): return 0.30 * (1.0 - 0.28 * u) * (1.0 + 0.16 * exp(-pow((u - 0.36) / 0.07, 2.0)) + 0.13 * exp(-pow((u - 0.68) / 0.06, 2.0))) * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, u - 0.86) / 0.145, 2.0))), func(u): return Color(0.34, 0.02, 0.02).lerp(Color(0.62, 0.55, 0.62), smoothstep(0.05, 0.50, u)).lerp(Color(0.30, 0.20, 0.32), 0.45 * maxf(0.0, sin(u * 17.0))).lerp(Color(0.16, 0.08, 0.10), smoothstep(0.84, 0.92, u) * 0.85), 7)
	return b.done()
