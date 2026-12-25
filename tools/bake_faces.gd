extends SceneTree
# dev tool: finds every face by where it sits on the skin texture and adds it to people/gore.res. Run after tools/bake_bodies.gd
const LAY := {"cop": Vector2(0.375, 0.75), "soldier": Vector2(0.3, 0.6), "worker": Vector2(0.3, 0.6), "chef": Vector2(0.75, 1.5), "denim": Vector2(0.75, 1.5), "hoodie": Vector2(0.75, 1.5)} # middle and width of the face on the texture
func _init():
	var r: Resource = load("res://people/gore.res"); var d: Dictionary = r.get_meta("bodies")
	for k in d:
		var a = load("res://people/%s.res" % k).surface_get_arrays(0); var im: Image = load("res://people/%s_pos.res" % k).get_image(); var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var u2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]; var lay: Vector2 = LAY.get(k, Vector2(0.5, 1.0)); var got = []; var mid = Vector3(); var n = 0
		for m in [Vector2(-0.046, 0.282), Vector2(0.046, 0.282), Vector2(0.0, 0.408), Vector2(0.0, 0.345)]: # left eye, right eye, mouth, nose
			var best = []
			for i in uv.size(): if int(u2[i].x + 0.5) == 1: best.append([Vector2((uv[i].x - lay.x) / lay.y * 2.0, uv[i].y).distance_to(m), i])
			best.sort_custom(func(x, y): return x[0] < y[0]); var p = Vector3(); for z in best.slice(0, 3): var c = im.get_pixel(int(u2[z[1]].y + 0.5), 24); p += Vector3(c.r, c.g, c.b) / 3.0
			got.append([p, best[0][0]])
		for i in uv.size(): if int(u2[i].x + 0.5) == 1: var c = im.get_pixel(int(u2[i].y + 0.5), 24); mid += Vector3(c.r, c.g, c.b); n += 1
		mid /= n; var up = ((got[0][0] + got[1][0]) * 0.5 - got[2][0]).normalized(); var rt: Vector3 = got[1][0] - got[0][0]; rt = (rt - up * rt.dot(up)).normalized(); var fw = rt.cross(up); if fw.dot(got[3][0] - mid) < 0: fw = -fw; rt = up.cross(fw)
		d[k]["face"] = Basis(up.cross(fw), up, fw); d[k]["nose"] = got[3][0]; d[k]["lay"] = lay; print(k, " nose ", got[3][0].snappedf(0.01), " fw ", fw.snappedf(0.01), " eyes apart ", snappedf(got[0][0].distance_to(got[1][0]), 0.001), " miss ", got.map(func(z): return snappedf(z[1], 0.003)))
	r.set_meta("bodies", d); print("saved ", ResourceSaver.save(r, "res://people/gore.res", ResourceSaver.FLAG_COMPRESS)); quit()
