extends "res://src/shots.gd"
# dev tool: photographs every screen a player reads, side by side, for the critic
# usage: godot --path . -s tools/ui.gd -- <out.png> <0|1>   (window 390x844)
var o: Image; var c := 0
func snap(nm: String):
	for q in 4: await process_frame
	await RenderingServer.frame_post_draw; var im = root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); if o == null: o = Image.create(im.get_width() * 3, im.get_height(), false, Image.FORMAT_RGB8)
	o.blit_rect(im, Rect2i(Vector2i(), im.get_size()), Vector2i(c * im.get_width(), 0)); c += 1; print("UI ", nm)
func go(a): # a[1]: 0 the run, 1 what comes after it
	await process_frame; g.fast = false; g.set_process(false); seed(4)
	if a[1] == "0":
		g.save = {"kg": 0.0, "tot": 0.0, "lv": {}, "runs": 0, "best": 0.0, "ate": 0, "out": 0, "at": 0}; g.pi = 0; g.start(); await run(50); await snap("first run")
		g.save = {"kg": 0.0, "tot": 0.0, "lv": {"arms": 4, "hooks": 2, "bile": 2, "musk": 2, "gut": 2}, "runs": 9, "best": 0.0, "ate": 0, "out": 2, "at": 1}; g.pi = 1; g.start(); await run(260); await snap("crowd")
		g.menu.show_menu(true); await snap("pause")
	else:
		g.save = {"kg": 90000.0, "tot": 0.0, "lv": {"arms": 4, "hooks": 2, "bile": 2, "musk": 2, "gut": 2}, "runs": 9, "best": 0.0, "ate": 0, "out": 2, "at": 1}; g.pi = 1; g.start(); await run(30); g.kills = 212; g.kg = 41000.0; g.tall = 3.4; g.xp0 = {"head": -31, "arm": -64, "leg": -58, "torso": -12}; g.finish(); root.scaling_3d_scale = 0.4; g.set_process(true); for q in 6: await process_frame
		g.web.t2 = 3.0; await process_frame; await snap("run over"); g.web.over = false; g.web.t = 3.0; g.web.show(); g.web.pop.clear(); g.flash = 0.0; for q in 3: await process_frame
		await snap("upgrades"); g.web.sel = "bile"; for q in 2: await process_frame
		await snap("upgrade picked")
	o.save_png(a[0]); quit()
func run(n: int):
	root.scaling_3d_scale = 0.1
	for m in n:
		if m % 6 == 0: drive()
		g.life = g.lmax * 0.7; g.stop = 0.0; g.sim(1 / 60.0); g.blood.flush(1 / 60.0); if m % 40 == 0: await process_frame
	for q in 20: g.look = g.look.lerp(g.pos, 0.3); g.cdist = g.far_off(g.R); g.draw_world(0.02)
	g.hud.queue_redraw(); root.scaling_3d_scale = 0.5
