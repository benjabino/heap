extends SceneTree
# dev tool: adds the new acting from tools/act.py to every body's pose textures, after the 104 captured poses. Then run bake_bodies.gd and bake_faces.gd
# usage: godot --headless --path . -s tools/bake_acts.gd -- <folder written by act.py>
func _init():
	var o = OS.get_cmdline_user_args()[0]
	for f in DirAccess.get_files_at("res://people"):
		if not f.ends_with("_pos.res"): continue
		var k = f.trim_suffix("_pos.res")
		for q in [["pos", ".ap", Image.FORMAT_RGBAH], ["nor", ".an", Image.FORMAT_RGBAH]]:
			var path = "res://people/%s_%s.res" % [k, q[0]]; var im: Image = load(path).get_image(); im.convert(Image.FORMAT_RGBAF); var n = im.get_width(); var by = im.get_data().slice(0, n * 104 * 16)
			var v = FileAccess.get_file_as_bytes(o + "/" + k + q[1]).to_float32_array(); var r = v.size() / 3 / n; var x = PackedFloat32Array(); x.resize(n * r * 4)
			for i in n * r: x[i * 4] = v[i * 3]; x[i * 4 + 1] = v[i * 3 + 1]; x[i * 4 + 2] = v[i * 3 + 2]
			by.append_array(x.to_byte_array()); var a = Image.create_from_data(n, 104 + r, false, Image.FORMAT_RGBAF, by); a.convert(q[2]); ResourceSaver.save(ImageTexture.create_from_image(a), path, ResourceSaver.FLAG_COMPRESS)
		print(k)
	quit()
