extends SceneTree
# dev tool: writes people/gore.res: a light index list per body, one per loose limb, and where every joint is in every pose
# usage: godot --headless --path . -s tools/bake_bodies.gd
func _init():
	var out = {}
	for f in DirAccess.get_files_at("res://people"):
		if not f.ends_with("_pos.res"): continue
		var k = f.trim_suffix("_pos.res"); var m: ArrayMesh = load("res://people/%s.res" % k); var a = m.surface_get_arrays(0); var im: Image = load("res://people/%s_pos.res" % k).get_image(); var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var nv = u.size()
		var rest = PackedVector3Array(); for v in nv: var c = im.get_pixel(int(u[v].y + 0.5), 24); rest.append(Vector3(c.r, c.g, c.b))
		var by = [[], [], [], [], [], []]; for v in nv: by[int(u[v].x + 0.5)].append(v)
		var imp = ImporterMesh.new(); var b = a.duplicate(); b[Mesh.ARRAY_VERTEX] = rest; b[Mesh.ARRAY_CUSTOM0] = null; imp.add_surface(Mesh.PRIMITIVE_TRIANGLES, b); imp.generate_lods(60.0, 25.0, []); var lo = ix; var best = 1 << 30
		for i in imp.get_surface_lod_count(0): var l = imp.get_surface_lod_indices(0, i); if absi(l.size() / 3 - 900) < best: best = absi(l.size() / 3 - 900); lo = l
		var parts = []
		for q in [1, 2, 3, 4, 5]:
			var l = PackedInt32Array(); for t in range(0, ix.size(), 3): if int(u[ix[t]].x + 0.5) == q or int(u[ix[t + 1]].x + 0.5) == q or int(u[ix[t + 2]].x + 0.5) == q: l.append_array([ix[t], ix[t + 1], ix[t + 2]])
			parts.append(l)
		var J = [] # head, two arms, two legs, waist: [centre, direction, radius] for each of the poses
		for q in 6:
			var rim = []; var near = []
			if q < 5:
				var d = []; for v in by[q + 1]: var e = 9.0; for w in by[0]: e = minf(e, rest[v].distance_squared_to(rest[w])); d.append([e, v])
				d.sort_custom(func(x, y): return x[0] < y[0]); for z in d.slice(0, 14): rim.append(z[1])
			else: for v in by[0]: if absf(rest[v].y - 1.06) < 0.045: rim.append(v)
			var c = Vector3(); for v in rim: c += rest[v] / rim.size()
			var r = 0.0; for v in rim: r += rest[v].distance_to(c) / rim.size()
			for v in (by[q + 1] if q < 5 else by[0]): var e = rest[v].distance_to(c); if e > r and e < 0.24 and (q < 5 or rest[v].y > 1.1): near.append(v)
			var tab = PackedFloat32Array()
			for fr in im.get_height():
				var p = Vector3(); var n = Vector3(); for v in rim: var z = im.get_pixel(int(u[v].y + 0.5), fr); p += Vector3(z.r, z.g, z.b) / rim.size()
				for v in near: var z = im.get_pixel(int(u[v].y + 0.5), fr); n += Vector3(z.r, z.g, z.b) / near.size()
				n = (n - p).normalized(); tab.append_array([p.x, p.y, p.z, n.x, n.y, n.z])
			J.append([tab, clampf(r, 0.04, 0.17)])
		var neck = Vector3(J[0][0][24 * 6], J[0][0][24 * 6 + 1], J[0][0][24 * 6 + 2]); var nose = Vector3(0, 0, -9); var top = -9.0
		for v in by[1]: top = maxf(top, rest[v].y); if rest[v].y > neck.y + 0.07 and rest[v].y < neck.y + 0.17 and rest[v].z > nose.z: nose = rest[v]
		out[k] = {"lo": lo, "parts": parts, "j": J, "nose": nose}; print(k, " lo ", lo.size() / 3, " parts ", parts.map(func(z): return z.size() / 3), " r ", J.map(func(z): return snappedf(z[1], 0.01)), " neck ", neck.snappedf(0.01), " nose ", nose.snappedf(0.01), " top ", snappedf(top, 0.01), " waist ", Vector3(J[5][0][24 * 6], J[5][0][24 * 6 + 1], J[5][0][24 * 6 + 2]).snappedf(0.01))
	var r = Resource.new(); r.set_meta("bodies", out); print("saved ", ResourceSaver.save(r, "res://people/gore.res", ResourceSaver.FLAG_COMPRESS)); quit()
