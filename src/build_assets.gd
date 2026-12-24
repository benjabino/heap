extends SceneTree
# Turns the raw baked people into Godot meshes and pose textures. Run once: godot --headless -s src/build_assets.gd
func _init():
	var meta = JSON.parse_string(FileAccess.get_file_as_string("res://raw/people.json"))
	for c in meta.c:
		var n = int(meta.c[c].v); var ni = int(meta.c[c].i); var fr = int(meta.nr + meta.nd + meta.nf + meta.nw)
		var p = FileAccess.get_file_as_bytes("res://raw/%s.pos" % c); var q = FileAccess.get_file_as_bytes("res://raw/%s.nor" % c); var g = FileAccess.get_file_as_bytes("res://raw/%s.geo" % c)
		var pf = PackedFloat32Array(); pf.resize(n * fr * 4); var nf = PackedFloat32Array(); nf.resize(n * fr * 4)
		for i in n * fr:
			for k in 3:
				pf[i * 4 + k] = p.decode_s16((i * 3 + k) * 2) / 32767.0 * 2.4
				nf[i * 4 + k] = q.decode_s8(i * 3 + k) / 127.0
		var ip = Image.create_from_data(n, fr, false, Image.FORMAT_RGBAF, pf.to_byte_array()); ip.convert(Image.FORMAT_RGBAH)
		var im = Image.create_from_data(n, fr, false, Image.FORMAT_RGBAF, nf.to_byte_array()); im.convert(Image.FORMAT_RGBAH)
		ResourceSaver.save(ImageTexture.create_from_image(ip), "res://people/%s_pos.res" % c, ResourceSaver.FLAG_COMPRESS); ResourceSaver.save(ImageTexture.create_from_image(im), "res://people/%s_nor.res" % c, ResourceSaver.FLAG_COMPRESS)
		var V = PackedVector3Array(); var N = PackedVector3Array(); var U = PackedVector2Array(); var U2 = PackedVector2Array(); var I = PackedInt32Array(); var rest = int(meta.nr)
		for i in n:
			var o = (rest * n + i) * 4
			V.append(Vector3(pf[o], pf[o + 1], pf[o + 2])); N.append(Vector3(nf[o], nf[o + 1], nf[o + 2]))
			U.append(Vector2(g.decode_u16(ni * 2 + i * 4) / 65535.0, 1.0 - g.decode_u16(ni * 2 + i * 4 + 2) / 65535.0)); U2.append(Vector2(g[ni * 2 + n * 4 + i], i))
		for t in ni / 3: # Godot wants clockwise fronts
			I.append(g.decode_u16(t * 6)); I.append(g.decode_u16(t * 6 + 4)); I.append(g.decode_u16(t * 6 + 2))
		var a = []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_TEX_UV2] = U2; a[Mesh.ARRAY_INDEX] = I
		var m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 30, 80))
		ResourceSaver.save(m, "res://people/%s.res" % c, ResourceSaver.FLAG_COMPRESS)
	var s = FileAccess.get_file_as_bytes("res://raw/sky.f32"); var si = Image.create_from_data(512, 256, false, Image.FORMAT_RGBF, s); si.convert(Image.FORMAT_RGBE9995)
	ResourceSaver.save(ImageTexture.create_from_image(si), "res://tex/sky.res"); print("assets built"); quit()
