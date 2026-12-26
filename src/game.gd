extends Node3D
# HEAP. You are a mound of living meat. Eat the party.
var HX := 17.0; var HZ := 17.0; var ZB := -13.0; var pl: Place; var pi := 0; var stg := 0; var fmat: ShaderMaterial; var pg := PackedInt32Array(); var junk: Array = []; var title := 0.0
var CH: Array = []
const CAP := 120; const NR := 24; const ND := 32; const NF := 24; const NW := 24; const RUN := {"blonde": 1.89, "jacket": 1.93, "hoodie": 2.55, "suit": 2.04, "medm": 2.54, "cop": 2.01, "worker": 2.02, "guard": 2.01, "vest": 2.54, "party": 1.88, "denim": 2.56, "tee": 2.02, "medf": 1.96, "doc": 2.02, "soldier": 2.38, "chef": 1.57, "shopper": 1.96}; const WALK := {"blonde": 1.4, "jacket": 1.4, "hoodie": 1.25, "suit": 1.25, "medm": 1.25, "cop": 1.25, "worker": 1.25, "guard": 1.25, "vest": 1.25, "party": 1.4, "denim": 1.25, "tee": 1.25, "medf": 1.4, "doc": 1.25, "soldier": 1.25, "chef": 1.4, "shopper": 1.4}; const GW := 88
const CN := [24, 32, 24, 24, 16, 16, 16, 16, 16, 16, 16, 12, 12]; const CB := [0, 24, 56, 80, 104, 120, 136, 152, 168, 184, 200, 216, 228] # length and first row of every clip: run, dance, struggle, walk, then flail, look back, clutch, reach, wounded, crawl, dangle, doubled over, arched
enum {DANCE, FLEE, DOWN, FEAR, HELD, TUG, STUCK, CHEW, SPIKED, SWELL, ACID, LICKED, GRAPPLE, WAIST, LEGS, DEAD}
const LIVE := 4 # states below this are free to grab
const HEAD := 2; const AL := 4; const AR := 8; const LL := 16; const LR := 32; const TORSO := 1
class P:
	var gun := 0; var wait := 2.0; var take := 0.0; var gx := 0.0; var gz := 0.0
	var fin := 0; var step := 0
	var act := 4; var actt := 0.0; var vo := false; var hud := 0.0; var lure := 0.0
	var ph := 0.0; var rate := 0.0; var clip := -1; var last := 0.0; var bt := 0.0; var sx := 0.0; var sz := 0.0
	var k := 0; var st := 0; var x := 0.0; var y := 0.0; var z := 0.0; var vx := 0.0; var vz := 0.0; var a := 0.0; var f := 0.0; var sp := 1.0; var bl := 0.0; var me := 0.0; var sw := 0.0; var mask := 63; var cut := 0.0; var sc := 1.0; var t := 0.0; var tx := 0.0; var tz := 0.0; var d := Vector3.UP; var tw := 0.0; var dg := 1.0; var gen := 0; var boss := false; var grips := 0; var slot := 0; var n := 0; var b := Basis(); var o := Vector3(); var px := 1.0
class Gib:
	var k := 0; var mask := 63; var cut := 0.0; var p := Vector3(); var v := Vector3(); var b := Basis(); var ax := Vector3.UP; var w := 0.0; var f := 0.0; var me := 0.0; var sc := 1.0; var t := 0.0; var on := false; var cy := 1.0; var kill := 0; var dead := false; var crawl := 0.0; var tgt: P = null; var lump := 0.0; var flat := 1.0; var pull := 0.0; var xtra := false; var mush := -1.0; var gd := Vector3(); var step := 0
class Arm:
	var p: P = null; var m := 0; var t := 0.0; var cd := 0.0; var ph := 0.0; var tip := Vector3(); var from := Vector3(); var mate: Arm = null
class Rope:
	var a: Gib; var b: Gib; var t := 0.0; var len := 1.6; var w := 0.035; var s := 0.0
var mseen := 1.0; var mshow := 0.0; var xp0 := {}; var kseen := 0; var kbump := 0.0; var cshow := 0.0; var csel := 0; var fly: Array = []; var cpop := [0.0, 0.0, 0.0, 0.0]; var pkn := 0; var pkt := 0.0
var bodies: Dictionary = load("res://people/gore.res").get_meta("bodies"); static var subs := {}; var jt: Array = []; var hi_: Array = []; var lo_: Array = []; var lom := false; var lmm: Array = []; var lbuf: Array = []; var lcnt := PackedInt32Array(); const LCAP := 30; const ONE := [HEAD, AL, AR, LL, LR]; const GIRTH := [0.066, 0.072, 0.072, 0.100, 0.100, 0.155]; var nst := 0; var offal: Array = []; var thrift := 0
var given := 0; var teth: Array = []; var feed: Array = []; var calls: Array = []; var wreck := 0; var wreckt := 0.0; var wrecks := 0; var S := 1.0; var regrid := 0.0; var hgt := 0; var fallen: Array = []; var hero := 3.0; var punch := 0.0; var pcd := 0.0; var pat := Vector3(); var mash: Array = []; var mashn := 0; var masht := 0.0; var mrun := 0; var coat := 0.0; var huds: Array = []; var hudt := 3.0; var aim := Vector3(); var aimn := 0; var aimt := 0.0; var gush: Array = []; var labor := 0.0; var birth := 0.0; var born := ""; var ex := 0; var r0 := 0.5; var wscale := 1.0; var want: Array = []; var gi := 0; var gsum := 0.0; var rdy := 0.0; var taste := ""; var skn := 0; var rings: Array = []; var gain := 0.0; var gaint := 0.0; var rush := false; var limbs := 0; var lgot := 0; var lpop := 0.0; var frn := 0; var mad := 0.0; var surge := 0.0; var lastbz := 0; var lead := Vector3(); var pops_left := 0; var win: Array = []; var calm := 0; var nbar := 0.0; var limu := 0.0; var hz := 60.0; var top3d := 1.0; var capped := false; var stride_r: Array = []; var stride_w: Array = []; var lastst := 0.0; var lens: Array = []; var fmesh: PlaneMesh; var pin: Array = []; var pinm: Array = []; var laugh := 0.0; var lcd := 2.0; var stamps: Texture2D = load("res://tex/stamps.png")
var save := {"kg": 0.0, "tot": 0.0, "lv": {}, "runs": 0, "best": 0.0, "ate": 0}
var rs := RenderingServer; var cam: Camera3D; var key: SpotLight3D; var spots: Array = []; var cones: Array = []; var blood: BloodLayer; var sfx: Sfx; var web: Web; var hud: Control; var env: Environment
var pm: Array = []; var pbuf: Array = []; var pcnt := PackedInt32Array(); var heap: MeshInstance3D; var hm: ShaderMaterial; var mm := {}; var mbuf := {}; var tm_arm: ShaderMaterial; var tm_gut: ShaderMaterial; var tm_vine: ShaderMaterial
var anton: Font; var narrow: Font; var bold: Font
var ps: Array[P] = []; var gibs: Array[Gib] = []; var arms: Array[Arm] = []; var ropes: Array[Rope] = []; var pools: Array = []; var shards: Array = []; var bumps := PackedVector4Array(); var bi := 0; var trail: Array = []
var dn := 0; var dp := PackedVector3Array(); var dv := PackedVector3Array(); var dr := PackedFloat32Array(); var db := PackedByteArray(); const DM := 700
var mode := "run"; var tt := 0.0; var panic := false; var life := 30.0; var lmax := 30.0; var pos := Vector3(0, 0, 5); var vel := Vector3(); var mass := 1.0; var R := 0.5; var Rv := 0.5; var Q := Basis(); var wob := 0.0; var bile := 0.0; var kills := 0; var kg := 0.0; var combo := 0; var comt := 0.0; var chain := 0; var chaint := 0.0; var shake := 0.0; var kick := 0.0; var stop := 0.0; var ending := 0.0; var fin := false; var spawn := 0.0; var tier := 0; var bonus := 0; var trophies := 0; var tong := {"t": -1.0, "cd": 4.0, "dir": Vector3.FORWARD, "len": 6.0, "got": []}; var look := Vector3(0, 0, 5); var cdist := 8.0; var drag := Vector2(); var pid := -1; var ts := Vector2(); var tt0 := 0.0; var moved := 0.0; var pops: Array = []; var hint := ""; var hintt := 0.0; var flash := 0.0; var fast := false; var beat := 0.0; var odd := false; var slow := 0; var smooth := 0; var gx := PackedInt32Array(); var gn := PackedInt32Array(); var trl := 0.0; var demo := ""
func lv(k: String) -> int: return save.lv.get(k, 0) + (1 if mad > 0 and k == taste else 0) # a frenzy lends you the next mutation
func _ready():
	Engine.max_fps = 0; randomize(); anton = load("res://font/anton-latin-400-normal.woff2"); narrow = load("res://font/barlow-condensed-latin-500-normal.woff2"); bold = load("res://font/barlow-condensed-latin-700-normal.woff2")
	if FileAccess.file_exists("user://heap.json"):
		var j = JSON.parse_string(FileAccess.get_file_as_string("user://heap.json")); if j is Dictionary and j.has("lv"):
			for k in j: save[k] = j[k]
			for k in save.lv: save.lv[k] = int(save.lv[k])
	var rd = RenderingServer.get_rendering_device(); if OS.has_feature("ios") and rd and rd.has_feature(RenderingDevice.SUPPORTS_METALFX_SPATIAL): get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_METALFX_SPATIAL; upsc = true # rebuilds the edges instead of smearing them
	if OS.has_feature("mobile"): top3d = clampf(1000.0 / maxf(1.0, DisplayServer.window_get_size().x), 0.6, 1.0); get_viewport().scaling_3d_scale = top3d
	bumps.resize(14); dp.resize(DM); dv.resize(DM); dr.resize(DM); db.resize(DM); gx.resize(GW * GW); pg.resize(GW * GW); sfx = Sfx.new(); add_child(sfx); world(); body(); ui(); menu = Menu.new(self); web.get_parent().add_child(menu); pi = clampi(int(save.get("at", 0)), 0, int(save.get("out", 0))); start()
func store(): if not fast: var f = FileAccess.open("user://heap.json", FileAccess.WRITE); f.store_string(JSON.stringify(save))
# ---------------------------------------------------------------- the club
func world():
	env = Environment.new(); var sky = Sky.new(); var pan = PanoramaSkyMaterial.new(); pan.panorama = load("res://tex/sky.res"); sky.sky_material = pan; sky.radiance_size = Sky.RADIANCE_SIZE_256; sky.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = sky; env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.012, 0.006, 0.01); env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.ambient_light_energy = 0.75; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = 1.0; env.tonemap_white = 6.0; env.fog_enabled = true; env.fog_light_color = Color(0.045, 0.02, 0.035); env.fog_density = 0.016; env.fog_sky_affect = 0.0; env.glow_enabled = true; env.glow_intensity = 0.40; env.glow_strength = 0.9; env.glow_bloom = 0.0; env.glow_hdr_threshold = 1.25; env.adjustment_enabled = true; env.adjustment_contrast = 1.09; env.adjustment_saturation = 0.94
	var we = WorldEnvironment.new(); we.environment = env; add_child(we); cam = Camera3D.new(); cam.fov = 46; cam.near = 0.2; cam.far = 320; add_child(cam); cam.make_current()
	key = SpotLight3D.new(); key.light_color = Color(1.0, 0.93, 0.88); key.light_energy = 26.0; key.spot_range = 36; key.spot_angle = 38; key.spot_attenuation = 0.8; key.spot_angle_attenuation = 0.7; key.light_specular = 0.35; key.shadow_enabled = true; key.shadow_bias = 0.04; key.shadow_normal_bias = 1.2; key.shadow_blur = 0.8; key.light_size = 0.0; add_child(key)
	blood = BloodLayer.new(); add_child(blood); fmat = ShaderMaterial.new(); fmat.shader = load("res://src/floor.gdshader"); fmat.set_shader_parameter("fleshh", load("res://tex/flesh_h.png")); fmat.set_shader_parameter("flesh", load("res://tex/flesh.png")); fmat.set_shader_parameter("blood", blood.get_texture())
	fmesh = PlaneMesh.new(); mesh(fmesh, Vector3.ZERO, fmat, false); pl = Place.new(); add_child(pl)
	var cc = [Color(1, 0.10, 0.22), Color(0.12, 0.28, 1), Color(1, 0.72, 0.48)]
	for i in 3:
		var l = SpotLight3D.new(); l.light_color = cc[i]; l.light_energy = 34 if i < 2 else 20; l.spot_range = 26; l.spot_angle = 21; l.spot_attenuation = 0.7; l.spot_angle_attenuation = 0.9; l.light_specular = 0.22; l.position = Vector3([-11, 11, 0][i], 8.6, [-8, -4, -13][i]); add_child(l); spots.append(l)
		var cm = CylinderMesh.new(); cm.top_radius = 0.12; cm.bottom_radius = 3.4; cm.height = 9.5; cm.cap_top = false; cm.cap_bottom = false; cm.radial_segments = 32; var sm = ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = "shader_type spatial; render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled,shadows_disabled; uniform vec3 c:source_color; varying float h; void vertex(){h=UV.y;} void fragment(){float f=abs(dot(normalize(NORMAL),normalize(VIEW)));ALBEDO=c*pow(f,2.2)*(1.0-smoothstep(0.0,0.5,h))*0.42;}"; sm.set_shader_parameter("c", cc[i]); var o = mesh(cm, Vector3.ZERO, sm, false); cones.append(o)
func mat(c: Color, r := 0.6, m := 0.0): var s = StandardMaterial3D.new(); s.albedo_color = c; s.roughness = r; s.metallic = m; return s
func glow(c: Color, e: float): var s = mat(c); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = Color(c.r * e, c.g * e, c.b * e); return s
func mesh(m: Mesh, p: Vector3, mt: Material, sh := true): var o = MeshInstance3D.new(); o.mesh = m; o.position = p; o.material_override = mt; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); return o
func box(s: Vector3, p: Vector3, m: Material): var b = BoxMesh.new(); b.size = s; return mesh(b, p, m)
func inst(name: String, m: Mesh, mt: Material, n: int, sh := true, col := false):
	var u = MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_colors = col; u.mesh = m; u.instance_count = n; u.visible_instance_count = 0; u.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 30, 120)); var i = MultiMeshInstance3D.new(); i.multimesh = u; i.material_override = mt; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); mm[name] = u; var b = PackedFloat32Array(); b.resize(n * (16 if col else 12)); mbuf[name] = b
func people(): # only the crowd this place needs is ever in memory
	for o in pin: o.queue_free()
	for o in lmm: if o: o.get_meta("node").queue_free()
	jt.clear(); hi_.clear(); lo_.clear(); lmm.clear(); lbuf.clear(); lom = false
	pmats.clear(); pin.clear(); pinm.clear(); pm.clear(); pbuf.clear(); var d = Place.D[pi]; CH = d.cast.duplicate(); CH.append(d.boss); mugs = range(CH.size() - 1).filter(func(q): return not CH[q] in ["worker", "chef", "cop", "soldier", "vest"]); pcnt.resize(CH.size()); lcnt.resize(CH.size() * 5); stride_r.clear(); stride_w.clear()
	for c in CH:
		stride_r.append(RUN[c]); stride_w.append(WALK[c])
		var s = ShaderMaterial.new(); pmats.append(s); s.shader = load("res://src/people.gdshader"); s.set_shader_parameter("tp", load("res://people/%s_pos.res" % c)); s.set_shader_parameter("tn", load("res://people/%s_nor.res" % c)); s.set_shader_parameter("alb", load("res://people/%s.png" % c)); s.set_shader_parameter("nmap", load("res://people/%s_n.png" % c)); s.set_shader_parameter("flesh", load("res://tex/flesh.png"));  s.set_shader_parameter("fleshn", load("res://tex/flesh_n.png")); s.set_shader_parameter("fleshh", load("res://tex/flesh_h.png")); s.set_shader_parameter("rest_row", NR); var by = bodies[c]; jt.append(by.j); s.set_shader_parameter("lay", by.lay); if c == "hoodie": s.set_shader_parameter("eyc", Vector2(-0.103, 0.715))
		if not subs.has(c): # the far crowd is drawn light, and a loose arm is only ever an arm
			var ar = load("res://people/%s.res" % c).surface_get_arrays(0); var l = []
			for ix in [by.lo] + by.parts: ar[Mesh.ARRAY_INDEX] = ix; var am = ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); l.append(am)
			subs[c] = l
		hi_.append(load("res://people/%s.res" % c)); lo_.append(subs[c][0])
		for q in 5: var lm = MultiMesh.new(); lm.transform_format = MultiMesh.TRANSFORM_3D; lm.use_colors = true; lm.use_custom_data = true; lm.mesh = subs[c][q + 1]; lm.instance_count = LCAP; lm.visible_instance_count = 0; lm.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 30, 120)); var li = MultiMeshInstance3D.new(); li.multimesh = lm; li.material_override = s; li.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(li); lm.set_meta("node", li); lmm.append(lm); var lb = PackedFloat32Array(); lb.resize(LCAP * 20); lbuf.append(lb)
		var u = MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_colors = true; u.use_custom_data = true; u.mesh = load("res://people/%s.res" % c); u.instance_count = CAP; u.visible_instance_count = 0; u.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 30, 120)); var i = MultiMeshInstance3D.new(); i.multimesh = u; i.material_override = s; add_child(i); pm.append(u); pin.append(i); pinm.append(s); var b = PackedFloat32Array(); b.resize(CAP * 20); pbuf.append(b)
const ST = [0, 7, 17, 30, 46, 64, 82] # mutations needed for each step of how far gone you are
const SN = ["Newborn", "Festering", "Grasping", "Infested", "Kicking", "The floor is you", "Beyond help"]
func stage() -> int:
	var n = total(); var k = 0
	for i in ST.size(): if n >= ST[i]: k = i
	return k
var built := -1
func enter(): # set up the place you are about to hunt
	var d = Place.D[pi]; HX = d.hx; HZ = d.hz; ZB = -13.0 if pi == 2 else -HZ + 0.4; pl.build(pi); pg.fill(-1); junk.clear(); stg = stage()
	for i in pl.props.size():
		var q = pl.props[i]; for ix in range(int((q.x - q.r - 0.4 + 36.5) * 1.2), int((q.x + q.r + 0.4 + 36.5) * 1.2) + 1): for iz in range(int((q.z - q.r - 0.4 + 36.5) * 1.2), int((q.z + q.r + 0.4 + 36.5) * 1.2) + 1): if ix >= 0 and iz >= 0 and ix < GW and iz < GW: pg[ix + GW * iz] = i
	ex = 0; wscale = 1.0; pl.shell.scale = Vector3.ONE; fmesh.size = Vector2(HX, HZ) * (2.0 if pi != 5 else 5.0) + Vector2(70, 70); if pi == 5: blood.H = 48.0; fmat.set_shader_parameter("half_size", Vector2(48, 48)); fmat.set_shader_parameter("S", 1.0); for i in 4: pl.grow_city(1.0, 0, 0, 46.0)
	fmat.set_shader_parameter("rot", clampf((stg - 3) * 0.33, 0.0, 1.0))
	if built == pi: return
	built = pi; people(); var H = maxf(HX, HZ) * room(EXR.size()) if pi != 5 else 48.0; blood.H = H; blood.size = Vector2i(2048, 2048) if H < 26 else (Vector2i(2560, 2560) if H < 33 else Vector2i(3072, 3072)); fmat.set_shader_parameter("half_size", Vector2(H, H)); fmat.set_shader_parameter("sc", d.sc); fmat.set_shader_parameter("dim", d.dim); fmat.set_shader_parameter("marks", pi)
	for a in [["alb", ""], ["nm", "_n"], ["ro", "_r"]]: fmat.set_shader_parameter(a[0], load("res://tex/%s%s.png" % [d.fl, a[1]]))
	key.light_color = d.key[0].lerp(Color(1.0, 0.95, 0.90), 0.55); key.light_energy = d.key[1] * 0.62; env.ambient_light_energy = d.amb; env.fog_light_color = d.fog; sfx.place = pi
	for i in 3: spots[i].light_color = d.sp[i]; spots[i].light_energy = d.se; spots[i].position = Vector3([-0.65, 0.65, 0.0][i] * HX, 8.6, [-0.5, -0.24, -0.76][i] * HZ)
const GROW = [0.24, 0.17, 0.17, 0.17, 0.115, 0.0] # how much of the building you burst open each time
const EXR = [0.42, 0.95, 1.6, 2.3, 3.0, 3.8, 4.6] # how much you have to grow for each time the place gives way
func room(n: int) -> float: return minf(1.0 + GROW[pi] * n, 35.0 / maxf(Place.D[pi].hx, Place.D[pi].hz)) # as far as the ground goes
const FULL = [1.6, 2.6, 3.6, 4.7, 6.2, 9.0] # as big as you can get in each place. the next one has to be paid for
var gorge := 0.0 # the size at which you next go off
func raw() -> float: return 0.5 * pow(mass, 0.44)
const BODY = [1.20, 1.50, 1.70, 1.85, 2.00, 9.0] # as big as you are ever drawn. past this you only get heavier, taller and stronger: you must never hide what you are killing
func soft(r: float, c: float) -> float: var k = c * 0.6; return r if r < k else k + (c - k) * (1.0 - exp(-(r - k) / (c - k)))
func girth() -> float: return minf(9.0, raw()) if pi == 5 else soft(raw(), BODY[pi]) # what you see
func bulk() -> float: return R * 1.25 if pi == 5 else soft(raw(), FULL[pi]) # what you can do: smash, break out, count as big
func erupt(): # nowhere left to grow, so it comes out
	gorge = maxf(gorge * 1.08, raw() * 1.05); var rr = R * 2.2 + 4.0; var n = 0
	for p in ps: if p.st < LIVE and not p.boss: var d = Vector2(p.x - pos.x, p.z - pos.z).length(); if d < rr: n += 1; infect(p, links(), d * 0.07)
	if not fast: for i in mini(7, ps.size()): var q = ps[randi() % ps.size()]; if q.boss: continue; var a = i / 7.0 * TAU + randf(); var h = chunk(q, 15 if i % 2 else 49, 1.06 if i % 2 else -1.06, pos + Vector3(0, R * 1.3, 0), Vector3(cos(a), 0, sin(a)) * randf_range(2.5, 4.5 + R) + Vector3(0, randf_range(4, 7), 0)); h.xtra = true; h.sc *= 1.9
	if not fast: for i in 12: spill(pos + Vector3(0, R * 1.2, 0), rv(3.0 + R * 1.5, 6.0), i % 3, 1.9)
	rings.append([pos.x, pos.z, 0.0, rr]); life = minf(lmax, life + 1.5); wob = 4.0; kick = 2.0; shake = 0.8; flash = 0.5; stop = 0.10; lastst = 9.0; burst_t = 1.5; onlens(4); buzz(200); sfx.play("burst", 5, 0.6); sfx.play("vomit", 3, 0.7)
	note("Eruption  %d infected" % n if n > 0 else "Eruption", 1.6, pos, 42); for i in 8: bump(Vector3(randf_range(-1, 1), randf(), randf_range(-1, 1)).normalized(), 0.45)
	spray(pos + Vector3(0, R, 0), 46, 5.0 + R * 2.0, Vector3.ZERO, 7.0 + R, 1); spray(pos + Vector3(0, R, 0), 26, 5.0 + R * 2.0, Vector3.ZERO, 7.0 + R); for i in 12: splat(pos.x, pos.z, R * 2.0 + randf_range(3.0, 5.0), 8 + i % 4, i / 12.0 * TAU, 1.0, i % 2 == 0)
var upsc := false; var wlow := 1.0; var slo := 1.0; var holding := false; var slv := Vector3(); var slp := Vector3(); var NOB := PackedFloat32Array(); var bites := 5; var dies := 3; var nchew := 0; var nspk := 0; var nstk := 0; var nwst := 0; var calt := 8.0; var lus := 0; var fsum := 0.0; var fpsn := 60.0; var badn := 0
var home := 0; var burst_t := 0.0; var wcd := 0.0; var wph := 0.0; var clk := 0.0
var ahead: Array = []; var kept: Array = []; var aht := 0.0
func scout(): # start fetching the next place now, so breaking into it never stops the picture
	ahead.clear(); kept.clear(); if pi >= Place.D.size() - 1: return
	var d = Place.D[pi + 1]; for a in ["", "_n", "_r"]: ahead.append("res://tex/%s%s.png" % [d.fl, a])
	var seen_ = {}; for c in d.cast + [d.boss]: if not seen_.has(c): seen_[c] = true; for a in ["_pos.res", "_nor.res", ".png", "_n.png", ".res"]: ahead.append("res://people/%s%s" % [c, a])
	for k in Place.NEED[pi + 1]: if not pl.kits.has(k): ahead.append("kit:" + k)
	aht = 2.0
func fetch(dt: float): # one small thing at a time, off to the side
	aht -= dt; if ahead.is_empty() or aht > 0.0: return
	aht = 0.15; var p = ahead[0]
	if p is Array: # the light versions, a sixth of a person at a time
		ahead.pop_front(); if subs.has(p[0]): return
		pre[p[0]].append(part_of(p[0], p[1])); if pre[p[0]].size() == 1 + bodies[p[0]].parts.size(): subs[p[0]] = pre[p[0]]; pre.erase(p[0])
		return
	if p.begins_with("kit:"): var n = p.substr(4).rstrip("0123456789"); pl.kit(n, int(p.substr(4 + n.length()))); ahead.pop_front(); return
	match ResourceLoader.load_threaded_get_status(p):
		ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
		ResourceLoader.THREAD_LOAD_LOADED:
			kept.append(ResourceLoader.load_threaded_get(p)); ahead.pop_front(); var c = p.get_file().get_basename(); if p.begins_with("res://people/") and p.ends_with(".res") and bodies.has(c) and not subs.has(c): subs_todo(c)
		ResourceLoader.THREAD_LOAD_FAILED: ahead.pop_front()
		_: if ResourceLoader.load_threaded_request(p) != OK: ahead.pop_front()
func subs_todo(c: String): pre[c] = []; for ix in [bodies[c].lo] + bodies[c].parts: ahead.append([c, ix])
var pre := {}
func part_of(c: String, ix) -> ArrayMesh: var ar = load("res://people/%s.res" % c).surface_get_arrays(0); ar[Mesh.ARRAY_INDEX] = ix; var am = ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return am
func onward(): # too big for here: smash straight through into the next place, same body, same run
	pi += 1; ps.clear(); gibs.clear(); offal.clear(); ropes.clear(); teth.clear(); pools.clear(); shards.clear(); trail.clear(); mash.clear(); staro = null; stark = 0.0; scd = 0.8; ngr = 0; mashn = 0; gush.clear(); rings.clear(); aimn = 0; dn = 0; tong.t = -1.0; tong.got = []
	for a in arms: a.p = null; a.mate = null; a.m = 0; a.cd = 0.3
	enter(); scout(); blood.wipe = true; gorge = maxf(FULL[pi] * 1.25, raw() * 1.08); R = girth(); r0 = bulk(); ex = 0; rush = false; goaln = 0; while tall >= mark(goaln) and goaln < 12: goaln += 1
	bits.clear(); life = minf(lmax, life + 6.0); pos = Vector3(0, 0, 4); look = pos; vel = Vector3(); spawn = 0.0; for i in int(pack() * 0.9): person(false)
	cdist += 8.0 + R * 3.0; note("You burst into " + Place.D[pi].n.to_lower(), 2.4, pos, 36); flash = 1.0; shake = 0.9; kick = 2.4; wob = 3.5; onlens(6); sfx.play("burst", 4, 0.7); sfx.play("scream", 2); buzz(220)
func expand(): # the walls cannot hold you: the map gets bigger and a crowd pours in through the hole
	ex += 1; cdist += 3.0 + R * 1.6; var d = Place.D[pi]; var ox = HX; var oz = HZ; var f = room(ex); HX = d.hx * f; HZ = d.hz * f; ZB = -13.0 * f if pi == 2 else -HZ + 0.4; fmesh.size = Vector2(HX, HZ) * 2 + Vector2(70, 70); shake = 0.75; kick = 2.2; wob = 3.0; stop = 0.10; lastst = 9.0; buzz(160); sfx.play("burst", 3, 0.62); sfx.play("crunch", 4, 0.6); note(["The walls gave way", "They keep coming", "Nothing holds you"][mini(ex - 1, 2)] if ex != 5 else "More. More", 1.6, Vector3(pos.x, R * 2.2 + 1.2, pos.z), 34)
	if not fast: for i in 46: var s = randi() % 3; var a = Vector3(randf_range(-ox, ox), randf_range(0.5, 4.5), -oz) if s == 2 else Vector3(ox * (1 if s else -1), randf_range(0.5, 4.5), randf_range(-oz, oz)); var z = randf_range(0.3, 1.1); junk.append([a, Vector3(-a.x * randf_range(0.1, 0.5), randf_range(1, 6), randf_range(-3, 3) + (6.0 if s == 2 else 0.0)), Basis.from_euler(a), Vector3(z, z * randf_range(0.3, 0.8), 0.25), [Color(0.30, 0.36, 0.36), Color(0.14, 0.11, 0.10), Color(0.09, 0.08, 0.09), Color(0.2, 0.03, 0.04), Color(0.42, 0.38, 0.33)][pi], 0.0])
	while junk.size() > 150: junk.pop_front()
	for i in int(pack() * 0.4): if ps.size() < 380: person(true)
	sfx.play("scream", 0)
func goals(): # what you are hungry for, cheapest first
	want.clear(); gi = 0; gsum = 0.0; for k in DB.U: if web.open(k) and save.lv.get(k, 0) < DB.U[k].max: want.append([web.cost(k), k])
	want.sort_custom(func(a, b): return a[0] < b[0]); while gi < want.size() and save.kg >= gsum + want[gi][0]: gsum += want[gi][0]; gi += 1
func gname(k: String) -> String: return Place.D[int(save.get("out", 0)) + 1].n if k == "place" else DB.U[k].n
func hunger(): # you feel it the moment you have earned the next one
	if gi >= want.size() or save.kg + kg < gsum + want[gi][0]: return
	note(gname(want[gi][1]) + (" is within reach" if want[gi][1] == "place" else " ready"), 1.8, Vector3(pos.x, R * 2.2 + 1.5, pos.z), 36); gsum += want[gi][0]; gi += 1; sfx.play("tick", 3, 0.8); sfx.play("limb", 2, 1.1); buzz(60); wob = maxf(wob, 2.0); rdy = 1.0
const RK = ["", "Nasty", "Vile", "Depraved", "Demented", "Unholy"] # how sick this is getting. variety climbs, repetition does not
const FINN = ["torn in half", "skinned alive", "spine ripped out", "plucked apart", "wrung dry", "turned inside out"]
const TAME = {"swallowed": 0.22, "mashed flat": 0.35, "burst open": 0.30}
var dep := 0.0; var depq := 0.0; var depb := 0; var deeds := {}; var past: Array = []; var ldeed := ""; var ldt := 0.0
func deed(k: String, at: Vector3): # not just how many. how
	deeds[k] = int(deeds.get(k, 0)) + 1; ldeed = k; ldt = 1.0; if not save.has("deeds"): save.deeds = {}
	var was = float(save.deeds.get(k, 0)); save.deeds[k] = was + 1; var l = xl(was + 1); var pay = 62.0 * Place.D[pi].w * mult() * DB.worth(lv("gut")); kg += pay * 0.02 * l
	var fresh = 1.0 / (1.0 + 1.1 * past.count(k)); past.push_back(k); if past.size() > 10: past.pop_front()
	var pr = int(dep); dep = minf(5.99, dep + 0.26 * fresh * TAME.get(k, 1.0) / (1.0 + 0.28 * int(dep))); depq = 2.4
	if was == 0: kg += pay * 6.0; gain += pay * 6.0; note("New horror: " + k, 2.2, at, 34); sfx.play("frenzy", -1, 1.15); sfx.play("scream", 0, 0.8); flash = maxf(flash, 0.3); buzz(80)
	elif l > xl(was): note("%s  level %d" % [k.capitalize(), l], 1.5, at, 28); sfx.play("grow", -3, 1.2); buzz(30)
	if int(dep) > pr: vile(int(dep))
func vile(n: int): # it notices what it has become, and it likes it
	depb = maxi(depb, n); note(RK[n], 1.7, pos, 40 + 3 * n); sfx.play("burst", -2 + n, 1.05 - 0.09 * n); sfx.play("mash", 2, 0.9 - 0.06 * n); if n >= 3: sfx.play("giggle", 0, 1.0 - 0.09 * n); laugh = 0.9
	shake = minf(0.7, shake + 0.12 + 0.07 * n); wob = 1.6 + 0.4 * n; flash = maxf(flash, 0.08 * n); stop = maxf(stop, 0.03); buzz(40 + 25 * n); rings.append([pos.x, pos.z, 0.0, R + 1.5 + 0.5 * n]); if n >= 4: onlens(n - 1)
	if not fast: spray(pos + Vector3(0, R * 1.6, 0), 14 + 8 * n, 3.0 + R, Vector3.ZERO, 5.0 + R); for i in n - 1: spill(pos + Vector3(0, R * 1.6, 0), rv(2.0 + R, 5.0), i % 3)
	for i in n: bump(Vector3(randf_range(-1, 1), randf(), randf_range(-1, 1)).normalized(), 0.22)
func tried(p: P): # every new part gets tested on somebody
	var c = Vector3(p.x, R * 1.8 + 0.5, p.z); var ax = Vector3.RIGHT; p.b = Basis(ax.cross(Vector3.UP), ax, Vector3.UP).orthonormalized(); p.st = DEAD; sfx.play("scream", 0, randf_range(0.9, 1.15))
	match born:
		"bile", "splash", "pool", "shard", "scream": p.me = 0.8; shred(p, c, 4.0); spray(c, 90, 4.5, Vector3.ZERO, 6.0, 1)
		"arms", "hooks", "frenzy": p.fin = 4 if lv(born) > 2 else 0; finisher(p, c, ax)
		"ribs", "crawl", "fling": p.fin = 3; finisher(p, c, ax)
		"heart", "burst", "musk", "slime": p.fin = 1; finisher(p, c, ax)
		_: p.fin = 5; finisher(p, c, ax)
	if lv(born) < DB.U[born].max: web.note = "You tried it out on a %s" % WHO.get(CH[p.k], "stranger").to_lower()
const SK = [15, 40, 90, 180, 320, 520, 800]
const SN2 = ["Slaughter", "Massacre", "Carnage", "Butchery", "Extinction", "Apocalypse", "Beyond words"]
func streak(i: int): # a killing streak goes off like a bomb, and the bomb gets bigger as you do
	var r = R + 2.6 + 0.7 * i + 0.25 * stg; note(SN2[i], 1.5, Vector3(pos.x, R * 2.2 + 1.0, pos.z), 38 + 3 * i); bile = 1.0; shake = minf(0.8, 0.45 + 0.06 * i); kick = maxf(kick, 1.4); wob = 2.6; flash = maxf(flash, 0.25); stop = 0.05; sfx.play("burst", 0, 0.75 - 0.03 * i); buzz(90); rings.append([pos.x, pos.z, 0.0, r])
	var n = 3 + 3 * i + 2 * stg
	for p in ps:
		if p.st >= LIVE or p.boss: continue
		var d = Vector2(p.x - pos.x, p.z - pos.z).length(); if d > r: continue
		if n > 0 and i > 0: n -= 1; infect(p, lv("splash") / 2, d * 0.05)
		else: p.vx = (p.x - pos.x) / d * 6; p.vz = (p.z - pos.z) / d * 6; fall(p, 1.0)
func smash(q): # you are big enough now: furniture, cars and people fly together
	pl.props.erase(q); if q.kind != "tower": q.n.visible = false
	pg.fill(-1); for i in pl.props.size(): var w = pl.props[i]; for ix in range(int((w.x - w.r + 36.1) * 1.2), int((w.x + w.r + 36.9) * 1.2) + 1): for iz in range(int((w.z - w.r + 36.1) * 1.2), int((w.z + w.r + 36.9) * 1.2) + 1): if ix >= 0 and iz >= 0 and ix < GW and iz < GW: pg[ix + GW * iz] = i
	if q.kind == "tower": topple(q)
	var o = Vector3(q.x, q.h * 0.5, q.z); var car = q.kind in ["car", "taxi", "police"]; var n = 10 + int(q.r * 8); mass += 0.05 * q.need; loot(q, car); sfx.play("crunch", 3, 0.6); sfx.play("thud", 2, 0.8); shake = minf(0.6, shake + 0.12 * q.need); stop = maxf(stop, 0.02); buzz(25)
	if not fast: for i in n: var a = randf() * TAU; var s = randf_range(0.08, 0.42) * minf(1.6, q.r) * (0.38 if q.kind == "tower" else 1.0); junk.append([o + Vector3(cos(a) * q.r * 0.6, randf_range(-0.4, 0.5) * q.h, sin(a) * q.r * 0.6), Vector3(cos(a) * randf_range(1.5, 6), randf_range(2, 6.5), sin(a) * randf_range(1.5, 6)) + vel * 0.5, Basis.from_euler(Vector3(a, a * 2, a * 3)), Vector3(s, s * randf_range(0.12, 0.6), s * randf_range(0.5, 1.6)), q.cols.pick_random(), 0.0])
	while junk.size() > 150: junk.pop_front()
	if q.kind == "tank": # what was in the tank eats people too
		sfx.play("pop", 3, 0.6); spray(o, 60, 4.0, Vector3.ZERO, 3.5, 1); for i in 4: splat(q.x + randf_range(-0.8, 0.8), q.z + randf_range(-0.8, 0.8), randf_range(1.8, 3.2), randi() % 8, -99.0, 1.0, true)
	if car: sfx.play("burst", -3, 1.4); flash = 0.25; kick = maxf(kick, 1.0); spots[2].position = Vector3(q.x, 5, q.z)
	for p in ps:
		if p.st >= LIVE: continue
		var d = Vector2(p.x - q.x, p.z - q.z).length()
		if q.kind == "tank" and d < 2.2 and not p.boss: p.st = ACID; p.t = 0; p.step = 0; sfx.play("scream", -2)
		elif car and d < 3.4 and not p.boss: infect(p, links(), d * 0.04)
		elif d < q.r + 1.2: p.vx = (p.x - q.x) * 5; p.vz = (p.z - q.z) * 5; fall(p, 1.1)
func knock(d: Vector3): # too big for you, still. it takes a piece off you, and you can go back for it
	bumpt = 0.8; mass *= 0.988; shake = maxf(shake, 0.25); bump(-d, -0.35); spray(pos - d * R + Vector3(0, R * 0.7, 0), 24, 2.4, d * 2.5); splat(pos.x - d.x * R, pos.z - d.z * R, 1.4 + R * 0.4, 8 + randi() % 4, atan2(d.z, d.x)); sfx.play("crunch", 0, 0.8); buzz(25)
	if kills > 0 and not fast: var q = P.new(); q.k = randi() % maxi(1, CH.size() - 1); q.sc = 1.0 / S if S < 1.0 else 1.0; q.b = Basis(Vector3.UP, randf() * TAU); chunk(q, [AL, AR, LL, LR, HEAD].pick_random(), 0, pos + Vector3(0, R, 0), d * 3.5 + rv(1.5, 4.0), 0.3).xtra = true
	elif stk.size(): var q = stk.pop_back(); bits.append([pos.x + d.x * 1.6, pos.z + d.z * 1.6, q[0], q[3], 0.0, q[4]])
func furniture(dt: float):
	bumpt -= dt
	var j = pl.props.size() - 1
	while j >= 0:
		var q = pl.props[j]; j -= 1; var dx = pos.x - q.x; var dz = pos.z - q.z; var hide = dz < 0 and dz > -(q.r + R + 1.6) and absf(dx) < q.r + R * 0.6 and q.h > R * 1.4
		if hide != q.ghost: q.ghost = hide; q.n.material_override = pl.ghost if hide else null
		var rr = q.r + R * 0.82; var dd = dx * dx + dz * dz
		if dd > rr * rr: continue
		if bulk() >= q.need: smash(q); continue
		var l = sqrt(dd) + 0.001; pos.x = q.x + dx / l * rr; pos.z = q.z + dz / l * rr; var into = vel.x * dx / l + vel.z * dz / l; if into < 0: vel.x -= dx / l * into; vel.z -= dz / l * into; if into < -2.0: wob = maxf(wob, 0.8); sfx.play("thud", -8); if into < -2.8 and bumpt < 0.0 and ending <= 0: knock(Vector3(dx / l, 0, dz / l))
	for t in junk:
		t[5] += dt; if t[1] == Vector3.ZERO: continue
		t[1].y -= 13 * dt; t[0] += t[1] * dt; t[2] = Basis(Vector3(t[1].z, 0.5, -t[1].x).normalized(), dt * 7) * t[2]; t[0].x = clampf(t[0].x, -HX + 0.2, HX - 0.2)
		if t[0].y < 0.06: t[0].y = 0.06; t[1] = Vector3(t[1].x * 0.5, -t[1].y * 0.35, t[1].z * 0.5); if t[1].y < 0.8: t[1] = Vector3.ZERO; t[2] = Basis(Vector3.UP, t[5] * 9)
func body():
	hm = ShaderMaterial.new(); hm.shader = load("res://src/heap.gdshader"); for a in [["flesh", "flesh.png"], ["fleshn", "flesh_n.png"], ["fleshh", "flesh_h.png"]]: hm.set_shader_parameter(a[0], load("res://tex/" + a[1]))
	var s = SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 120; s.rings = 72; s.custom_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)); heap = mesh(s, Vector3.ZERO, hm)
	var e = SphereMesh.new(); e.radius = 1; e.height = 2; e.radial_segments = 28; e.rings = 18; var em = ShaderMaterial.new(); em.shader = load("res://src/eye.gdshader"); for a in [["tex", "eye.png"], ["flesh", "flesh.png"], ["fleshh", "flesh_h.png"]]: em.set_shader_parameter(a[0], load("res://tex/" + a[1]))
	inst("eye", e, em, 130)
	var bone = StandardMaterial3D.new(); bone.albedo_color = Color(0.70, 0.58, 0.42); bone.roughness = 0.26; bone.vertex_color_use_as_albedo = true; var fang = spike(9, 7); inst("tooth", Gore.tooth(), bone, 460, true, true); inst("rib", Gore.rib(), bone, 90, true, true); inst("claw", Gore.finger(), bone, 190, false, true); inst("shard", fang, bone, 60, false, true)
	var mw = StandardMaterial3D.new(); mw.albedo_color = Color(0.075, 0.004, 0.008); mw.roughness = 0.45; inst("maw", e, mw, 8, false); var bm = StandardMaterial3D.new(); bm.vertex_color_use_as_albedo = true; bm.roughness = 0.12; var bo = ShaderMaterial.new(); bo.shader = load("res://src/meat.gdshader"); bo.set_shader_parameter("fleshh", load("res://tex/flesh_h.png")); bo.set_shader_parameter("grain", 0.7); inst("boil", e, bo, 32, false, true); var jb = BoxMesh.new(); jb.size = Vector3.ONE; var jm = StandardMaterial3D.new(); jm.vertex_color_use_as_albedo = true; jm.roughness = 0.4; inst("junk", jb, jm, 152, true, true)
	var tube = CylinderMesh.new(); tube.top_radius = 1; tube.bottom_radius = 1; tube.height = 1; tube.radial_segments = 12; tube.rings = 26; tube.cap_top = false; tube.cap_bottom = false; tm_arm = ShaderMaterial.new(); tm_arm.shader = load("res://src/tube.gdshader"); tm_gut = tm_arm.duplicate(); for m in [tm_arm, tm_gut]: m.set_shader_parameter("flesh", load("res://tex/flesh.png")); m.set_shader_parameter("fleshh", load("res://tex/flesh_h.png"))
	tm_arm.set_shader_parameter("elbow", 2.6); tm_gut.set_shader_parameter("tint", Color(1.0, 0.62, 0.58)); tm_gut.set_shader_parameter("knob", 0.32); tm_gut.set_shader_parameter("slick", 0.08); inst("arm", tube, tm_arm, 14); inst("gut", tube, tm_gut, 150); tm_vine = tm_gut.duplicate(); tm_vine.set_shader_parameter("tint", Color(0.50, 0.47, 0.33)); tm_vine.set_shader_parameter("lit", 0.0); inst("vine", tube, tm_vine, 40)
	for q in [["stump", Gore.stump(), 0.6, 190], ["collar", Gore.collar(), 0.5, 40], ["cage", Gore.cage(), 4.0, 30], ["coil", Gore.coil(), 4.0, 44], ["organ", Gore.organ(), 4.0, 44], ["orb", Gore.orb(), 0.45, 90], ["hand", Gore.hand(), 3.4, 70], ["veil", Gore.veil(), 0.7, 12]]: var mm_ = ShaderMaterial.new(); mm_.shader = load("res://src/meat.gdshader"); mm_.set_shader_parameter("fleshh", load("res://tex/flesh_h.png")); mm_.set_shader_parameter("grain", q[2]); mm_.set_shader_parameter("dry", {"collar": 1.0, "organ": 0.7, "hand": 0.9, "veil": 1.0}.get(q[0], 0.0)); meats.append(mm_); inst(q[0], q[1], mm_, q[3], false)
	var d = SphereMesh.new(); d.radius = 1; d.height = 2; d.radial_segments = 8; d.rings = 5; var dm = StandardMaterial3D.new(); dm.roughness = 0.20; var ga = d.get_mesh_arrays(); var gv: PackedVector3Array = ga[Mesh.ARRAY_VERTEX]; for i in gv.size(): var q = gv[i]; gv[i] = q * (0.62 + 0.34 * sin(q.x * 4.1 + 1.0) * sin(q.y * 3.3 + 2.0) + 0.30 * sin(q.z * 5.2 + q.x * 2.0)) * Vector3(1.0, 1.25, 0.72)
	ga[Mesh.ARRAY_VERTEX] = gv; var gm = ArrayMesh.new(); gm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ga); var gt = SurfaceTool.new(); gt.create_from(gm, 0); gt.generate_normals(); gm = gt.commit()
	dm.vertex_color_use_as_albedo = true; inst("drop", gm, dm, DM, false, true)
func spike(seg: int, rows: int) -> ArrayMesh:
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows: for j in seg:
		var y = float(i) / (rows - 1); var a = float(j) / seg * TAU; var r = 0.5 * pow(1.0 - y, 0.72) + 0.004; st.set_smooth_group(0); st.set_color(Color(1, 1, 1).lerp(Color(0.42, 0.12, 0.07), pow(1.0 - y, 2.0) * 0.85)); st.add_vertex(Vector3(cos(a) * r, y, sin(a) * r + y * y * 0.34))
	for i in rows - 1: for j in seg: var a = i * seg + j; var b = i * seg + (j + 1) % seg; for q in [a, b, a + seg, b, b + seg, a + seg]: st.add_index(q)
	st.generate_normals(); return st.commit()
func ui():
	var cl = CanvasLayer.new(); add_child(cl); hud = Control.new(); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(hud); hud.draw.connect(draw_hud); web = Web.new(self, anton, narrow, bold); web.visible = false; cl.add_child(web); web.hunt.connect(start); web.bought.connect(grew)
	for k in DB.U: if web.open(k): web.seen.append(k)
# ---------------------------------------------------------------- a run
func blv() -> int: # your body level: every part level you have ever earned, kept for good
	var n = 0; for k in PART: n += xl(float(save.get("xp", {}).get(k, 0)))
	return n
func grown() -> float: return pow(1.0 + 0.04 * blv(), 0.44) # how much bigger you start, every hunt
var blv0 := 0
func wipe(): # a brand new body
	save = {"kg": 0.0, "tot": 0.0, "lv": {}, "runs": 0, "best": 0.0, "ate": 0}; store(); web.seen.clear(); web.pop.clear(); web.sel = "arms"; pi = 0; start()
var menu: Menu
func start():
	if labor > 0: deliver()
	calt = 8.0; birth = 0.0; labor = 0.0; home = pi; enter(); scout(); title = 2.6; mode = "run"; web.visible = false; web.over = false; blood.wipe = true; ps.clear(); gibs.clear(); offal.clear(); arms.clear(); ropes.clear(); pools.clear(); shards.clear(); trail.clear(); dn = 0; tt = 0; panic = false; lmax = 26.0 + 4 * lv("heart"); life = lmax; pos = Vector3(0, 0, [2.6, 6.0, 5.0, 7.5, 6.5, 0.0][pi]); look = pos; vel = Vector3(); mass = [0.45, 0.7, 1.0, 1.6, 2.4, 1.6][pi]; var rb0 = 0.5 * pow(mass, 0.44); mass *= 1.0 + 0.04 * blv(); blv0 = blv(); R = girth(); Rv = R; gorge = FULL[pi] * 1.25; trophies = 0; Q = Basis(); wob = 0; bile = 0; kills = 0; kg = 0; combo = 0; comt = 0; chain = 0; chaint = 0; ending = 0; fin = false; spawn = 0; tier = 0; given = 0; teth.clear(); feed.clear(); fly.clear(); pkn = 0; calls.clear(); wreck = 0; wrecks = 0; S = 1.0; hgt = 0; fallen.clear(); hero = 3.0; xp0 = save.get("xp", {}).duplicate(); kseen = 0; kbump = 0.0; cshow = 0.0; mash.clear(); staro = null; stark = 0.0; scd = 0.8; ngr = 0; mashn = 0; mrun = 0; coat = 0.0; huds.clear(); hudt = 3.0; aimn = 0; gush.clear(); r0 = (bulk() + rb0) * 0.5; taste = ""; skn = 0; dep = 0.0; depq = 0.0; depb = 0; deeds = {}; past.clear(); ldeed = ""; ldt = 0.0; burst_t = 0.0; wcd = 0.0; rings.clear(); gain = 0.0; rush = false; goals(); limbs = 0; lgot = 0; frn = 0; mad = 0.0; surge = 0.0; lead = Vector3(); bonus = 0; trophies = 0; tong.t = -1.0; tong.cd = 3.0; cdist = 8.0; drag = Vector2(); pops.clear(); lens.clear(); heap.visible = true; cam.v_offset = 0
	for m in meats: m.set_shader_parameter("lift", 0.0)
	eatp = true; going = false; bits.clear(); stk.clear(); goaln = 0; tall = 0.0; kickt = 0.0; bitc = 0; gpop = 0.0; opened = false; HX = Place.D[pi].hx; HZ = Place.D[pi].hz; ZB = -13.0 if pi == 2 else -HZ + 0.4; if pi != 5: blood.H = maxf(HX, HZ) * room(EXR.size()); fmat.set_shader_parameter("half_size", Vector2(blood.H, blood.H)); fmat.set_shader_parameter("sc", Place.D[pi].sc)
	if pi == 0: shrink(); replot()
	while hgt < TALL.size() and size_m() >= TALL[hgt][0]: hgt += 1
	mwas = mass; tall0 = size_m() * 0.9; tall = size_m(); gbar = 0.0
	if not fast: for i in 34: splat(randf_range(-HX, HX), randf_range(ZB, HZ), randf_range(1.2, 3.4), [0, 1, 2, 3, 4, 5, 9, 10, 12, 13][i % 10], -99.0, randf_range(0.35, 0.8)) # you are not the first thing to happen here
	for i in 14: bumps[i] = Vector4(0, 1, 0, 0)
	for i in 1 + lv("arms"): var a = Arm.new(); a.ph = randf() * 9; a.cd = randf() * 0.3; a.tip = pos + Vector3(0, 1, 0); arms.append(a)
	for i in int(pack() * 0.9): person(false)
	if save.runs == 0: say("Drag to roll over the scraps", 5.0)
	elif save.runs == 1: say("Fill your bile, then tap to vomit", 4.0)
	elif save.runs == 2: say("Collect limbs to go into a frenzy", 4.0)
func pack() -> int: return mini(380 - 60 * thrift, int(Place.D[pi].crowd * 1.15 * (1.0 + 0.11 * lv("musk")) * (1.0 + 0.4 * mini(ex, 6)) * (1.0 + 0.35 * clampf(tt / 25.0, 0, 1)) * (1.5 if rush else 1.0)))
func say(s: String, t := 3.0): hint = s; hintt = t
func person(edge: bool):
	var p = P.new(); for i in 18:
		p.x = randf_range(-HX + 1, HX - 1); p.z = randf_range(ZB + 1, HZ - 1)
		if edge:
			var s = randi() % 3
			if s < 2: p.x = (HX - 0.4) * (1 if s else -1)
			else: p.z = HZ - 0.4
		if Vector2(p.x - pos.x, p.z - pos.z).length() > (R + 6.5 if edge else 3.0): break
	p.k = randi() % (CH.size() - 1); p.st = FLEE if edge and panic else DANCE; p.a = randf() * TAU; p.f = randf() * 20; p.ph = randf(); p.sp = randf_range(0.86, 1.2); p.sc = randf_range(0.94, 1.06) * (maxf(0.3, 1.0 / S) if pi == 5 else 1.0); if not eatp: p.sc /= S
	p.sp *= sqrt(p.sc); p.t = randf_range(0.5, 4); p.bl = randf_range(0.06, 0.26); p.act = [4, 4, 5, 6, 7][randi() % 5]; p.actt = randf_range(0.8, 3.0); p.tx = p.x; p.tz = p.z
	var w = clampf((save.runs - 4) * 0.008, 0.0, 0.05) + 0.006 * stg; if randf() < w: p.boss = true; p.k = CH.size() - 1; p.sc = 1.42 * (maxf(0.3, 1.0 / S) if pi == 5 else 1.0); p.sp = 0.72
	if save.runs > 1 and not p.boss and randf() < 0.2: # someone with a gun
		var n = 0; for q in ps: if q.gun > 0: n += 1
		if n < [1, 2, 3, 4, 6, 6][pi]: p.gun = 2 if pi > 0 and randf() < 0.4 else 1; p.k = CH.size() - 1; p.sp = 1.0; p.wait = randf_range(1.5, 3.5)
	ps.append(p)
func fire(p: P): # they were pointing at you for a whole second. it also goes through whoever is in between
	var hit = false; var rr = 1.9 + R * 0.35
	if p.gun == 1:
		var d = Vector2(p.gx, p.gz); var to = Vector2(pos.x - p.x, pos.z - p.z); var f = to.dot(d); hit = f > 0 and f < 15.0 + R and absf(to.x * d.y - to.y * d.x) < R * 0.75 + 0.2; sfx.play("crunch", 5, 1.1); sfx.play("thud", 4, 1.2)
		for q in ps: if q != p and q.st < LIVE and not q.boss and q.gun == 0: var o = Vector2(q.x - p.x, q.z - p.z); var g = o.dot(d); if g > 0.4 and g < 15.0 and absf(o.x * d.y - o.y * d.x) < 0.35: infect(q, 0, g * 0.02)
	else:
		hit = Vector2(pos.x - p.gx, pos.z - p.gz).length() < rr + R * 0.5; sfx.play("burst", 0, 1.0); shake = maxf(shake, 0.4); rings.append([p.gx, p.gz, 0.0, rr]); spray(Vector3(p.gx, 0.3, p.gz), 24, 4.0, Vector3.ZERO, 5.0)
		for q in ps: if q.st < LIVE and not q.boss and Vector2(q.x - p.gx, q.z - p.gz).length() < rr: infect(q, 1, randf() * 0.1)
	if hit and mad <= 0 and ending <= 0: life = maxf(0.5, life - 2.0); note("-2 seconds", 1.2, pos, 34); flash = 0.7; shake = 0.7; wob = 3.0; buzz(90); vel *= 0.35; sfx.play("rip", 2, 0.7); spray(pos + Vector3(0, R, 0), 60, 4.0, Vector3.ZERO, 5.0); bump((Vector3(p.x, 0, p.z) - pos).normalized(), -0.45)
func grew(k): # a purchase is a birth: you swell, shudder, split, and it tears its way out
	store(); if labor > 0: deliver()
	born = k; labor = 0.6; if not fast: var p = P.new(); p.k = randi() % (CH.size() - 1); p.st = HELD; p.sc = 1.15; p.x = pos.x; p.z = pos.z + R * 0.75; p.a = randf_range(-0.4, 0.4); p.y = R * 2.0 + 2.2; p.bl = 0.3; ps.clear(); ps.append(p); sfx.play("scream", -3, 1.1)
	wob = 2.4; sfx.play("vomit", -1, 0.62); buzz(30)
func deliver():
	for p in ps.duplicate(): if not fast and mode == "den": tried(p)
	ps.clear(); labor = 0.0; birth = 1.0; var os = stg; stg = stage(); wob = 4.0; Rv = R * 1.42; shake = 0.7
	for i in 9: bump(Vector3(randf_range(-1, 1), randf_range(-0.2, 1), randf_range(-1, 1)).normalized(), randf_range(0.2, 0.42))
	sfx.play("rip", 4, 0.8); sfx.play("crunch", 2, 0.75); sfx.play("mash", 4, 0.7); sfx.play("burst", -5, 1.0); sfx.play("grow"); buzz(110); onlens(4 + stg)
	while arms.size() < 1 + lv("arms"): var a = Arm.new(); a.ph = randf() * 9; a.tip = pos + Vector3(0, R, 0); arms.append(a)
	var o = pos + Vector3(0, R * 1.1, 0); var bl = 1 if born in ["bile", "splash", "pool", "shard", "scream"] else 0; for i in 2: spray(o, 70, 5.5, Vector3(0, 0, 1.2), 6.0, bl if i else 0)
	for i in 10: var a = i / 10.0 * TAU + randf() * 0.4; splat(pos.x + cos(a) * R, pos.z + sin(a) * R, randf_range(2.2, 3.8), 8 + i % 4, a, 1.0, bl == 1 and i % 2 == 0)
	splat(pos.x, pos.z + R * 0.6, 4.2, randi() % 4); var last: Gib = null; var q = P.new(); q.k = randi() % (CH.size() - 1); q.me = 0.55
	for m in [HEAD, AL, LR, TORSO, AR].slice(0, 3 + mini(2, stg)): # leftovers of whoever is still inside
		var a = randf_range(-0.3, PI + 0.3); var g = chunk(q, m, 1.1 if m == TORSO else 0.0, o, Vector3(cos(a) * randf_range(2, 4.5), randf_range(3, 6), sin(a) * randf_range(1.5, 3.5)), 0.6); if last: rope(g, last, 0.04, 2.6)
		last = g
	if randf() < 0.6: sfx.play("scream", -4)
	if stg > os: worse()
	elif randf() < 0.5: sfx.play("giggle", -1, 0.9); laugh = 1.2
func bump(d: Vector3, a: float): var l = Q.inverse() * d; bi = (bi + 1) % 14; bumps[bi] = Vector4(l.x, l.y, l.z, a)
const WHO = {"medf": "Nurse", "medm": "Paramedic", "doc": "Doctor", "soldier": "Soldier", "cop": "Cop", "guard": "Guard", "worker": "Builder", "chef": "Chef", "suit": "Suit", "party": "Party girl", "blonde": "Blonde", "jacket": "Biker", "denim": "Denim guy", "hoodie": "Hoodie", "tee": "Tough guy", "vest": "Tourist", "shopper": "Shopper", "car": "Car", "taxi": "Taxi", "police": "Cop car", "tower": "Building", "slot": "Slot machine", "bin": "Trash can", "cart": "Food cart", "tank": "Lab tank", "roulette": "Roulette", "table": "Card table", "seat": "Bench", "bench": "Lab bench", "rack": "Server"}
func xl(n: float) -> int: return int(log(1.0 + n / 12.0) / log(1.7)) # level for a running count
func tally(k: String, n := 1) -> float: # everything you eat is counted for good, and each level makes that kind worth 5% more
	if not save.has("xp"): save.xp = {}
	var was = float(save.xp.get(k, 0)); var now = was + n; save.xp[k] = now; var l = xl(now)
	if l > xl(was): note("%s level %d" % [WHO.get(k, k.capitalize()), l], 1.5, pos, 28); sfx.play("limb", 3, 0.8 + minf(0.4, l * 0.04)); sfx.play("tick", 1, 1.0); buzz(25)
	var row = null; for f in feed: if f[0] == k: row = f
	if row: row[1] = 3.0; row[2] = 1.0; row[3] += n
	else:
		feed.push_front([k, 3.0, 1.0, n]); if feed.size() > 3: feed.pop_back()
	return 1.0 + 0.05 * l
func mult() -> float: return (1.0 + minf(3.0, combo * 0.006)) * (2.0 if mad > 0 else 1.0) * (1.0 + 0.35 * ex) * (1.0 + 0.25 * stg) * (1.0 + 0.10 * int(dep))
func eat(p: P, k := 1.0):
	kills += maxi(1, int(S * 0.7)) if pi == 5 else 1; combo += 1; if skn < SK.size() and combo >= SK[skn]: skn += 1; streak(skn - 1)
	comt = 1.7; surge = minf(0.38, surge + 0.05); var v = 52.0 * Place.D[pi].w * mult() * DB.worth(lv("gut")) * k * (maxf(1.0, S * 0.7) if pi == 5 else 1.0) * (2.5 if p.vo else 1.0) * (4.0 if p.gun > 0 else 1.0) * tally(CH[p.k], maxi(1, int(S * 0.7)) if pi == 5 else 1) * (7.0 if p.boss else 1.0); kg += v; gain += v; mass += 0.105 * pow(1.09, lv("gut")) * k * (0.60 if pi == 5 else pow(maxf(1.0, bulk() / maxf(R, 0.1)), 0.60)) * (4.0 if p.boss else 1.0); wob = minf(1.5, wob + 0.25); bile = minf(1.0, bile + 0.048 * (1.0 + 0.3 * lv("bile")))
	var n = DB.every(lv("again")); if n > 0: bonus += 1; if bonus >= n * (1.0 + 0.2 * given): bonus = 0; given += 1; life = minf(lmax, life + 1.0); note("+1 second", 0.9, Vector3(pos.x, R * 2 + 0.6, pos.z), 24)
	if p.boss: stop = 0.05
	if p.lure > 0.0: p.lure = 0.0; deed("called back by name", Vector3(p.x, 1.2, p.z)); sfx.play("giggle", 0, 0.7); wob = 2.0
	var r = bulk(); var nt = int((r - 0.5) / 0.6); if nt > tier: tier = nt; spurt()
func note(s: String, t: float, at: Vector3, sz: int):
	var w = s.get_slice(" ", 0 if s.unicode_at(0) > 57 else 1)
	for q in calls: if q[0] == s or (w in ["Wrecked", "drenched", "crushed", "chain", "inside"] and q[3] == w): q[0] = s; q[1] = maxf(q[1], t); q[2] = sz; return
	calls.push_front([s, t, sz, w]); if calls.size() > 3: calls.pop_back()
func buzz(ms: int): # one tap at a time: a flood of them stutters the phone
	var t = Time.get_ticks_msec(); if t - lastbz < 70 and ms < 40: return
	lastbz = t; Input.vibrate_handheld(ms, clampf(0.35 + ms * 0.01, 0.35, 1.0))
func sober(): # it is taken away again, and you want it back
	mad = 0.0; if taste == "": return
	if taste == "arms" and arms.size() > 1 + lv("arms"): var a = arms.pop_back(); if a.p and (a.p.st == HELD or a.p.st == TUG): a.p.st = FLEE
	if taste == "tongue" and tong.t >= 0 and lv("tongue") == 0: tong.t = -1.0; for p in tong.got: if p.st == LICKED: p.st = FLEE
	note(DB.U[taste].n + " gone. " + DB.fmt(DB.price(taste, save.lv.get(taste, 0))) + " to keep", 2.0, Vector3(pos.x, R * 2.2 + 0.7, pos.z), 25); taste = ""
func fneed() -> int: return int((10.0 - lv("frenzy")) * pow(1.85, frn) * [1.0, 1.4, 1.9, 2.8, 4.0, 4.0][pi])
const PART := ["head", "arm", "leg", "torso"]
func collect(m: int, xtra := false): # a limb finds its way home. extras fill the collection but never the frenzy, so the pace stays put
	var i = 0 if m == HEAD else (1 if m & 12 else (2 if m & 48 else 3)); lgot += 1; pkn += 1; pkt = 0.7; var worth = part(i)
	if xtra: lpop = maxf(lpop, 0.4); wob = minf(1.6, wob + 0.05); buzz(5); sfx.play("limb", -5, 0.8 + minf(0.6, pkn * 0.015)); return
	limbs += 1; lpop = 1.0; kg += worth * (45.0 if m == HEAD else 15.0) * Place.D[pi].w * DB.worth(lv("gut")) * (2.0 if mad > 0 else 1.0); mass += 0.012; wob = minf(1.6, wob + 0.12); buzz(6)
	var u = clampf(limbs / float(fneed()), 0, 1); sfx.play("limb", -3, 0.72 + 0.42 * u)
	if mad > 0: limbs = mini(limbs, fneed() / 2) # a frenzy feeds the next one, never itself
	elif limbs >= fneed(): frenzy()
func part(i: int) -> float: # every part you own is counted for good, and flies up to its place in the corner
	if not save.has("xp"): save.xp = {}
	var k: String = PART[i]; var was = float(save.xp.get(k, 0)); save.xp[k] = was + 1; var l = xl(was + 1)
	if l > xl(was): note("%s level %d" % [k.capitalize(), l], 1.3, pos, 26); sfx.play("tick", 1, 1.0); buzz(25)
	if fast or fly.size() > 17: cpop[i] = 1.0
	else: fly.append([i, cam.unproject_position(pos + Vector3(randf_range(-1, 1), 1, randf_range(-1, 1)) * R), 0.0])
	return 1.0 + 0.02 * l
func tear(g: Gib): # roll over a body and it comes apart under you
	var m = g.mask & ~48 if g.cut > 0 else (g.mask & 48 if g.cut < 0 else g.mask)
	if m & TORSO: collect(TORSO, true)
	if fast or not m & 62: return
	var q = P.new(); q.k = g.k; q.mask = g.mask; q.sc = g.sc; q.b = g.b.orthonormalized()
	for z in [HEAD, AL, AR, LL, LR]: if m & z: chunk(q, z, 0, Vector3(g.p.x, 0.4, g.p.z), vel * 0.5 + rv(3.5 + R * 1.3, 5.5), 0.25).xtra = true
	spray(Vector3(g.p.x, 0.4, g.p.z), 14, 3.0, vel * 0.3); splat(g.p.x, g.p.z, randf_range(1.2, 1.9), 4 + randi() % 4); sfx.play("rip", -4)
func frenzy(): # the reward: for a few seconds nothing can stop you
	taste = ""; for i in range(0, want.size()): var q = want[i][1]; if q != "place" and q != "frenzy" and q != "heart" and q != "burst" and q != "again" and q != "gut" and q != "musk" and i >= gi: taste = q; break
	mad = 5.0 + lv("frenzy"); limbs = 0; frn += 1; wob = 3.0; kick = 1.8; shake = 0.6; flash = 0.6; stop = 0.12; lastst = 9.0; sfx.play("frenzy", 4, clampf(1.1 - R * 0.07, 0.7, 1.1)); buzz(180); onlens(5); note("Frenzy", 1.4, Vector3(pos.x, R * 2.2 + 0.9, pos.z), 46)
	if taste == "arms": var a = Arm.new(); a.ph = randf() * 9; a.tip = pos; arms.append(a)
	elif taste == "tongue": tong.cd = 0.0
	elif taste == "bile" or taste == "splash" or taste == "shard" or taste == "pool" or taste == "scream": bile = 1.0

	spray(pos + Vector3(0, R, 0), 50, 6.0, Vector3.ZERO, 5.0); for i in 14: splat(pos.x, pos.z, R * 2 + randf_range(2, 3.5), 8 + i % 4, i / 14.0 * TAU)
	for p in ps: if p.st < LIVE and not p.boss and Vector2(p.x - pos.x, p.z - pos.z).length() < R + 3.4: p.vx = (p.x - pos.x) * 2; p.vz = (p.z - pos.z) * 2; fall(p, 1.3)
func spurt(): # a growth spurt: everything near gets knocked off its feet
	wob = 2.6; kick = 1.4; shake = maxf(shake, 0.35); stop = 0.045; sfx.play("grow", 2); buzz(45); for i in 7: bump(Vector3(randf_range(-1, 1), randf(), randf_range(-1, 1)).normalized(), 0.35)
	pops.append([["", "Bigger", "Huge", "Obscene", "Unspeakable", "Unspeakable", "Unspeakable"][mini(tier, 6)], 1.3, Vector3(pos.x, R * 2.2 + 0.8, pos.z), 38]); spray(pos + Vector3(0, R, 0), 26, 5.0, Vector3.ZERO, 4.0)
	for p in ps: if p.st < DOWN and Vector2(p.x - pos.x, p.z - pos.z).length() < R + 3.0: fall(p, 1.1)
func fall(p: P, t: float): if not p.boss: p.st = DOWN; p.t = t; p.vx *= 1.4; p.vz *= 1.4
func fear(): if not panic: panic = true; sfx.play("scream", 0); if save.runs == 0: hintt = minf(hintt, 0.6)
# ---------------------------------------------------------------- gore
func drop(p: Vector3, v: Vector3, r: float, bl := 0): if dn < DM: dp[dn] = p; dv[dn] = v; dr[dn] = r; db[dn] = bl; dn += 1
var pmats: Array = []
func gsz() -> float: return 1.0 + 0.42 * clampf(Rv - 1.0, 0.0, 4.0) # the mess grows with you, so it never shrinks to specks as the camera backs off
func gorelv() -> float: return 1.3 + 0.26 * stg + 0.16 * R
func total() -> int:
	var n = 0
	for k in save.lv: n += save.lv[k]
	return n
func spray(p: Vector3, n: int, sp: float, d := Vector3.ZERO, up := 3.2, bl := 0):
	if fast: return
	for i in int(n * gorelv() * (1.0 - 0.2 * thrift) / sqrt(gsz())): var a = randf() * TAU; var s = sp * sqrt(randf()); drop(p, Vector3(cos(a) * s, randf_range(0.3, 1.0) * up, sin(a) * s) + d * randf_range(0.3, 1.3), (0.012 + 0.046 * pow(randf(), 3.0)) * pow(gsz(), 1.5), bl)
func splat(x: float, z: float, s: float, k := -1, a := -99.0, al := 1.0, bl := false): if not fast: blood.add(k if k >= 0 else (randi() % 4 if randf() < 0.45 else 4 + randi() % 4), x, z, s * maxf(1.15, gsz()), a, al, bl)
func chunk(p: P, mask: int, cut: float, at: Vector3, v: Vector3, me := 0.0) -> Gib:
	var g = Gib.new(); g.k = p.k; g.mask = mask & (p.mask | 0); g.cut = cut; g.p = at; g.v = v; g.b = p.b if p.b != Basis() else Basis(Vector3.UP, p.a); g.ax = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized(); g.w = randf_range(5, 13); g.f = randf() * NF; g.me = maxf(maxf(me, p.me), 0.26); g.sc = p.sc
	g.cy = 1.62 if mask == HEAD else (1.38 if mask & 12 and not mask & 1 else (0.5 if (mask & 48 and not mask & 1) or cut < 0 else 1.38))
	if fast and mask in [HEAD, AL, AR, LL, LR] and mode == "run" and ending <= 0 and randf() < 0.6: collect(mask)
	if fast and lv("fling") == 0 and lv("crawl") == 0: return g
	var live = 0; for q in gibs: if not q.dead: live += 1
	if live > 120 - 22 * thrift: for i in gibs.size(): if not gibs[i].dead and (gibs[i].mush < 0.0 or gibs[i].mush >= 1.0) and gibs[i].crawl <= 0 and gibs[i].lump <= 0 and gibs[i].kill <= 0 and (live > 150 or gibs[i].t > 5.0 or (gibs[i].t > 2.0 and not gibs[i].mask in [HEAD, AL, AR, LL, LR])): gibs[i].dead = true; live -= 1; if live <= 120 - 22 * thrift: break
	gibs.append(g); return g
func rope(a: Gib, b: Gib, w := 0.036, l := 1.7): if ropes.size() < 64 and not fast: var r = Rope.new(); r.a = a; r.b = b; r.w = w * 1.6; r.len = l; r.s = randf() * 9; ropes.append(r)
func onlens(n: int):
	if fast: return
	for i in n: if lens.size() < 7: lens.append([randf_range(-0.04, 0.20) if randf() < 0.5 else randf_range(0.80, 1.04), randf_range(0.12, 0.85) * hud.size.y, randf_range(50, 150), randf_range(0.9, 1.7), 4 + randi() % 4])
func rv(s: float, up := 3.5) -> Vector3: var a = randf() * TAU; return Vector3(cos(a) * s * randf_range(0.4, 1), randf_range(0.5, 1) * up, sin(a) * s * randf_range(0.4, 1))
func throwat(at: Vector3) -> Vector3: # where a thrown body goes: the thickest part of the crowd
	var best = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized(); var bs = -1.0
	for i in 7: var p = ps[randi() % ps.size()] if ps.size() else null; if p and p.st < LIVE: var d = Vector3(p.x - at.x, 0, p.z - at.z); var l = d.length(); if l > 1.2 and l < 9: var s = randf() + 1.0 / l; if s > bs: bs = s; best = d / l
	return best
func halves(p: P, at: Vector3, axis: Vector3, force: float):
	var u = chunk(p, 63, 1.06, at + axis * 0.25, axis * force + Vector3(0, 2.4, 0)); var l = chunk(p, 49, -1.06, at - axis * 0.25, -axis * force + Vector3(0, 2.0, 0)); for i in 4: rope(u, l, [0.045, 0.028, 0.038, 0.02][i], randf_range(1.2, 2.6))
	spill(at, rv(1.4, 3.0), 1); if randf() < 0.6: spill(at, rv(2.5, 4.0), 2)
	spray(at, 46, 3.2, Vector3.ZERO, 3.8); splat(at.x, at.z, randf_range(1.3, 2.0), 4 + randi() % 4); splat(at.x, at.z, randf_range(1.0, 1.5), randi() % 4); for s in [-1, 1]: splat(at.x, at.z, randf_range(1.6, 2.4), 8 + randi() % 4, atan2(axis.z * s, axis.x * s))
	var fl = lv("fling"); if fl > 0: for g in [u, l]: var d = throwat(at); g.v = d * randf_range(9.5, 12.5) + Vector3(0, 2.6, 0); g.kill = [0, 9, 1, 5][fl]; g.w = 15
	elif lv("crawl") > 0 and crawling() < DB.crawlers(lv("crawl")): u.crawl = 9.0
	if fl > 0 and lv("crawl") > 0 and crawling() < DB.crawlers(lv("crawl")): u.crawl = 9.0
func crawling() -> int:
	var n = 0
	for g in gibs: if g.crawl > 0: n += 1
	return n
func shred(p: P, at: Vector3, f: float):
	spill(at, rv(f * 0.6, 5.0), 0); spill(at, rv(f * 0.5, 4.0), 1); spill(at, rv(f * 0.8, 5.0), 2)
	if not fast: bathe(at); for i in 4: drop(at, rv(f * 0.7, 6.0), randf_range(0.05, 0.10) * gsz())
	var c = chunk(p, TORSO, 1.1, at, rv(f * 0.6), 0.75); c.xtra = true; var c2 = chunk(p, TORSO, -1.1, at, rv(f * 0.6), 0.75); for m in [HEAD, AL, AR, LL, LR]: if p.mask & m: var g = chunk(p, m, 0, at + rv(0.3, 0.6), rv(f, 5)); if randf() < 0.6: rope(g, c if m < 16 else c2, 0.024, randf_range(0.8, 1.7))
	rope(c, c2, 0.045, 2.4); rope(c, c2, 0.03, 1.8); spray(at, 60, 4.2, Vector3.ZERO, 4.6); splat(at.x, at.z, randf_range(1.8, 2.6), 4 + randi() % 4); splat(at.x, at.z, randf_range(1.2, 1.8), randi() % 4)
	if lv("fling") > 1: c.v = throwat(at) * 11 + Vector3(0, 2.5, 0); c.kill = lv("fling")
func bathe(at: Vector3): # whoever stands too close wears it
	for q in ps: if q.st < LIVE and absf(q.x - at.x) < 3.4 and absf(q.z - at.z) < 3.4:
		q.bl = minf(0.62, q.bl + 0.20)
		if panic and not q.boss and q.gun == 0 and q.st != DOWN and q.mask & 60 == 60 and mode == "run" and randf() < 0.22: maim(q)
func waist(p: P, dt: float): # every roll drags them under, and they come back up with less
	p.t += dt * (0.42 + minf(0.55, vel.length() * 0.10)); var hd = Vector3(vel.x, 0, vel.z); hd = hd.normalized() * minf(0.7, vel.length() * 0.4) + Vector3(1.15 if sin(p.a) > 0 else -1.15, 0, 0.85); p.a = lerp_angle(p.a, atan2(hd.x, hd.z), 1.0 - exp(-3.5 * dt)); p.f += dt * 0.4
	var d = Vector3(sin(p.a), 0, cos(p.a)); var u = fposmod(p.t, 1.0); p.x = pos.x + d.x * R; p.z = pos.z + d.z * R; var rch = waistsz(p) * 0.95; var hand = pos + d * (R + rch)
	if u > 0.15 and u < 0.8: # fingernails on the ground
		p.dg -= dt * maxf(0.4, vel.length()); if p.dg <= 0.0: p.dg = 0.45; for s in [-1, 1]: if p.mask & ([AL, AR][int(s > 0)]): var h = hand + Vector3(d.z, 0, -d.x) * s * rch * 0.45; splat(h.x, h.z, 0.55 + 0.2 * R, 8 + randi() % 4, atan2(-vel.z, -vel.x), 0.9)
		if randf() < dt * 9: spray(pos + d * R + Vector3(0, 0.35 * R, 0), 3, 1.2, d * 1.5)
	if int(p.t) > p.n:
		p.n = int(p.t); var at = Vector3(p.x, 0.5 + R * 0.3, p.z) + d * 0.3; wob = minf(1.8, wob + 0.7); shake = maxf(shake, 0.18); bump(d, -0.22); sfx.play("gulp", 3, 0.7); sfx.play("crunch", 3, 0.8); sfx.play("rip", 1, 0.8); buzz(35); spray(at, 50, 3.0, d * 4.0, 4.0); splat(at.x + d.x, at.z + d.z, 2.2 + R * 0.4, 8 + randi() % 4, atan2(d.z, d.x)); p.bl = minf(0.6, p.bl + 0.16); p.me = minf(0.95, p.me + 0.34)
		if p.n < 3: var m = [AL, AR][(p.n + p.k) % 2]; var g = chunk(p, m, 0, at, d * 4.5 + rv(2.0, 4.5)); g.sc *= waistsz(p) / p.sc * 0.8; g.xtra = true; p.mask &= ~m; sfx.play("scream", 2, 1.0 + 0.12 * p.n)
		else: # and then only the parts it did not want
			p.st = DEAD; p.cut = 0.0; var hs = chunk(p, HEAD, 0, at, d * 5.0 + Vector3(0, 5.0, 0), 1.1); hs.sc *= waistsz(p) / p.sc * 0.8; spill(at, d * 4.0 + Vector3(0, 3.5, 0), 0, 0.95); spill(at, d * 3.0 + rv(1.0, 3.0), 1, 1.3); spill(at, d * 3.5 + rv(1.5, 3.0), 2, 1.5); deed("dragged under", at); wcd = randf_range(1.5, 3.5); sfx.play("burst", -4, 1.3)
func waistsz(p: P) -> float: return p.sc * clampf(1.15 + Rv * 0.55, 1.35, 3.4)
func maim(p: P): # you only clipped them. that is worse
	var o = []; for m in [AL, AR, LL, LR]: if p.mask & m: o.append(m)
	if o.is_empty(): return
	var m = o.pick_random(); var d = Vector3(p.x - pos.x, 0, p.z - pos.z).normalized(); var at = Vector3(p.x, 0.6 if m > 8 else 1.3, p.z); var g = chunk(p, m, 0, at, d * 2.5 + rv(2.0, 4.5)); g.xtra = true; p.mask &= ~m; p.bl = maxf(p.bl, 0.42); p.sp *= 0.62 if m <= 8 else 1.0; p.vx = d.x * 3.0; p.vz = d.z * 3.0; fall(p, 9.0 if m > 8 else 0.7)
	spray(at, 34, 2.0, d * 3.0, 4.0); splat(at.x, at.z, randf_range(1.6, 2.4), 8 + randi() % 4, atan2(d.z, d.x)); sfx.play("rip", 0, 0.85); sfx.play("scream", -4)
func limb(p: P, at: Vector3, d: Vector3):
	var o = []; for m in [AL, AR, LL, LR]: if p.mask & m: o.append(m)
	if o.is_empty(): return
	var m = o.pick_random(); chunk(p, m, 0, at, -d * 3 + rv(2, 4)); p.mask &= ~m; p.bl = minf(1, p.bl + 0.45); spray(at, 22, 1.6, -d * 3.4, 3); splat(at.x, at.z, randf_range(1.3, 2.0), 8 + randi() % 4, atan2(-d.z, -d.x)); sfx.play("rip", -3)
# ---------------------------------------------------------------- how you eat
func count(): # who is already busy dying on you: once a frame, not once a victim
	nchew = 0; nspk = 0; nstk = 0; nwst = 0
	for q in ps:
		match q.st:
			CHEW: nchew |= 1 << q.slot
			SPIKED: nspk += 1
			STUCK: nstk += 1
			WAIST: nwst += 1
const WHOM = ["Sam", "Alex", "Jamie", "Robin", "Casey", "Drew", "Morgan", "Riley", "Jo", "Charlie", "Frankie", "Taylor"]
const PLEA = ["%s, come back", "%s, it hurts", "Don't leave me, %s", "%s, help me out"]
func lure(): # one of the faces has seen somebody it knows
	calt = randf_range(6.0, 10.0); var b: P = null; var bd = 99.0
	for p in ps:
		if p.st == FLEE and not p.boss and p.gun == 0 and p.lure <= 0.0:
			var d = Vector2(p.x - pos.x, p.z - pos.z).length(); if d > R + 3.0 and d < R + 9.0 and d < bd: bd = d; b = p
	if b: b.lure = 5.0; b.hud = 0.0; note(PLEA.pick_random() % WHOM.pick_random(), 2.2, pos, 30); sfx.play("scream", 1, 0.62); laugh = 0.0; rings.append([b.x, b.z, 0.0, 1.5])
	else: calt = 1.5
func swallow(p: P):
	fear(); if p.boss and R < 1.5 and p.st != HELD: shove(p); return
	eat(p); var d = Vector3(p.x - pos.x, 0, p.z - pos.z); d = d.normalized() if d.length() > 0.01 else Vector3.FORWARD; bump(d, 0.34); buzz(9)
	var pinned = not fast and (p.st < LIVE or p.st == HELD) and not p.boss and p.cut == 0.0 and p.mask & TORSO and vel.length() > 1.2 and ngr < 7 - thrift # however thick the crowd is, somebody is always being ground up where you can see it
	if pinned and ((staro == null and scd <= 0.0 and p.mask & 63 == 63 and p.me < 0.45 and p.z > pos.z - R * 0.2) or (mad <= 0 and (ngr < 2 or randf() < 0.35))):
		hero -= 1.0; if p.st == HELD: p.x = pos.x + d.x * (R + 0.4); p.z = pos.z + d.z * (R + 0.4); p.y = 0.0
		grind(p, d); return
	if wcd <= 0.0 and p.st < LIVE and not p.boss and p.mask & 13 == 13: # halfway in, and still alive
		if nwst < 1 + int(bulk() > 2.4): nwst += 1; p.st = WAIST; p.t = 0.0; p.n = 0; p.a = atan2(d.x, d.z); p.bl = 0.30; p.me = 0.08; p.cut = 0.90; p.mask = 63; p.dg = 0.0; wcd = 1.2; sfx.play("squelch", 3, 0.7); sfx.play("scream", 2, 0.95); spray(Vector3(p.x, 0.5, p.z), 30, 2.4, d * 2.0); buzz(40); return
	var ch = nchew
	if stg >= 3 and p.st != SWELL: for i in 1 + int(stg >= 5): if randf() < 0.7: limb(p, Vector3(p.x, p.y + 1.1, p.z), d)
	var free = -1; for i in DB.maws(lv("maw")): if not ch & (1 << i): free = i; break
	if free >= 0: nchew |= 1 << free; deed("chewed alive", Vector3(p.x, 1.0, p.z)); p.st = CHEW; p.slot = free; p.t = 0; p.n = 0; sfx.play("scream", -2); return
	if nspk < DB.spikes(lv("ribs")) and randf() < 0.55: nspk += 1; deed("impaled", Vector3(p.x, 1.0, p.z)); p.st = SPIKED; p.d = Q.inverse() * (d + Vector3(0, randf_range(0.25, 1.3), 0)).normalized(); p.tw = randf() * TAU; p.t = 0; p.bl = 0.55; trophies += 1; spray(Vector3(p.x, 1, p.z), 26, 2.2, d * 2.5); sfx.play("crunch"); return
	if p.st < LIVE and (not p.boss or bulk() > 2.5) and (hero < 1.0 or nstk > 15): p.st = DEAD; mashn += 1; if mash.size() < 24: mash.append([p.x, p.z, p.k, p.a, p.mask, p.sc])
	if p.st == DEAD: deed("mashed flat", Vector3(p.x, 0.5, p.z)); return
	hero -= 1.0
	var over = p.st < LIVE and vel.length() > 1.6; var hit = clampf(1.0 - R * 0.09, 0.55, 1.0)
	if over: sfx.play("mash", 0.0, hit)
	if over and mad > 0: # frenzy: nobody survives being touched
		p.st = DEAD; p.b = Basis(Vector3.UP, p.a); shred(p, Vector3(p.x, 0.9, p.z), 4.5 + R); shake = minf(0.35, shake + 0.06); return
	if over and randf() < 0.34: # crushed flat, limbs popping out of the sides
		var sd = Vector3(vel.z, 0, -vel.x).normalized(); var ls = [AL, AR, LL, LR]; ls.shuffle(); for i in 2: if p.mask & ls[i]: chunk(p, ls[i], 0, Vector3(p.x, 0.35, p.z), sd * (3.2 if i else -3.2) + Vector3(0, 3.0, 0)); p.mask &= ~ls[i]
		var f = chunk(p, p.mask, 0, Vector3(p.x, 0.07, p.z), Vector3.ZERO, 0.45); f.on = true; f.flat = 0.24; f.cy = 0.92; var fd = (vel.normalized() + sd * randf_range(-0.5, 0.5)).normalized(); f.b = Basis(fd.cross(Vector3.UP).normalized(), fd, Vector3.UP).orthonormalized()
		p.st = DEAD; for s in [-1, 1]: splat(p.x, p.z, randf_range(1.6, 2.4), 8 + randi() % 4, atan2(sd.z * s, sd.x * s))
		splat(p.x, p.z, randf_range(1.3, 1.9), randi() % 4); spray(Vector3(p.x, 0.3, p.z), 26, 3.4, vel * 0.25, 2.2); shake = minf(0.3, shake + 0.05); return
	if stg < 3 and p.mask & 60 and randf() < 0.6: limb(p, Vector3(p.x, p.y + 1.0, p.z), d)
	p.b = Basis(Vector3.UP, p.a) if p.st < LIVE else p.b.orthonormalized(); p.o = Vector3(p.x, p.y, p.z); p.px = 0.0
	if p.st < LIVE and R > 0.95 and vel.length() > 2.0 and randf() < 0.34 and p.mask & 48: # run over: the legs stay behind
		var lg = chunk(p, 49, -1.06, Vector3(p.x, 0.5, p.z), vel * 0.35 + Vector3(0, 1.2, 0)); lg.w = 3; p.cut = 1.06; p.mask &= ~48; spray(Vector3(p.x, 0.7, p.z), 30, 2.4, vel * 0.5); splat(p.x, p.z, randf_range(1.6, 2.3), 8 + randi() % 4, atan2(vel.z, vel.x)); sfx.play("rip", -2); sfx.play("crunch", 1, 0.85); shake = minf(0.4, shake + 0.08)
	nstk += 1; p.st = STUCK; p.d = Q.inverse() * (d + Vector3(0, randf_range(0.15, 1.2), 0)).normalized(); p.tw = randf() * TAU; p.dg = randf_range(3.2, 5.2) + minf(3.0, R * 0.9); p.t = 0; p.bl = maxf(p.bl, 0.42); spray(Vector3(p.x, 0.9, p.z), 9, 1.7); splat(p.x, p.z, randf_range(0.7, 1.1)); if not over: sfx.play("squelch", -3, hit)
func crush(): # many people at once become one enormous, filthy event
	var n = mashn; mashn = 0; mrun += int(n * (maxf(1.0, S * 0.7) if pi == 5 else 1.0)); var d = vel.normalized() if vel.length() > 0.5 else Vector3.FORWARD; var sd = Vector3(d.z, 0, -d.x); var c = Vector3(); for m in mash: c += Vector3(m[0], 0, m[1])
	c /= maxf(1.0, mash.size()); coat = minf(1.0, coat + 0.05 * n); surge = minf(0.5, surge + 0.02 * n); wob = minf(3.2, wob + 0.12 * n); shake = minf(0.7, shake + 0.05 + 0.02 * n); kick = maxf(kick, minf(1.2, n * 0.09)); buzz(20 + mini(60, n * 4))
	sfx.play("mash", minf(6.0, 1.0 + n * 0.4), clampf(1.0 - n * 0.02 - R * 0.06, 0.5, 1.0)); sfx.play("crunch", minf(4.0, n * 0.3 - 1), 0.8); if n > 5: sfx.play("rip", 2, 0.75); sfx.play("burst", minf(0.0, n * 0.4 - 9), 0.8)
	if not fast:
		for i in mini(mash.size(), 2 + n / 3): # a bow wave of bodies, torn as they tumble over you
			var m = mash[i]; var q = P.new(); q.k = m[2]; q.mask = m[4]; q.sc = m[5]; q.b = Basis(Vector3.UP, m[3]); var at = Vector3(m[0], 0.9, m[1]); var v = d * (vel.length() + randf_range(1.0, 3.5)) + sd * randf_range(-3, 3) + Vector3(0, randf_range(3.5, 6.5), 0)
			if i % 3 == 0: var u = chunk(q, 63, 1.06, at, v, 0.4); var l = chunk(q, 49, -1.06, at, v * 0.7 + sd * randf_range(-2, 2), 0.4); for z in 2: rope(u, l, 0.05, 2.4)
			else: var g = chunk(q, q.mask, 0, at, v, 0.35); g.cy = 0.95
		for i in mini(10, n): var m = mash[i % mash.size()]; var q = P.new(); q.k = m[2]; chunk(q, [AL, AR, LL, LR, HEAD].pick_random(), 0, Vector3(m[0], 0.7, m[1]), d * randf_range(0, 4) + rv(3.5, 6), 0.2)
		for i in mini(7, n + 1): var m = mash[i % mash.size()]; spill(Vector3(m[0], 0.8, m[1]), d * randf_range(0, 3) + rv(3.0, 5.0), i % 3)
		for i in mini(16, n * 2): var m = mash[i % mash.size()]; var q = P.new(); q.k = m[2]; chunk(q, [AL, AR, LL, LR, HEAD].pick_random(), 0, Vector3(m[0], 0.7, m[1]), rv(5.0 + R, 6.5), 0.25).xtra = true # and a field of leftovers to go back for
	else: for i in n: if randf() < 0.6: collect([AL, LL].pick_random())
	spray(c + Vector3(0, 0.7, 0), mini(220, 30 + n * 14), 3.5 + minf(4.0, n * 0.25), d * 3.0, 4.0 + minf(3.0, n * 0.2)); var z = minf(7.5, 2.4 + 0.75 * sqrt(n))
	for s in [-1, 1]: splat(c.x, c.z, z, 8 + randi() % 4, atan2(d.z + sd.z * s * 0.9, d.x + sd.x * s * 0.9)); if n > 4: splat(c.x, c.z, z * 0.8, 8 + randi() % 4, atan2(sd.z * s, sd.x * s))
	splat(c.x, c.z, z * 0.7, randi() % 4); for i in mini(mash.size(), 8): splat(mash[i][0], mash[i][1], randf_range(1.4, 2.4), 4 + randi() % 4)
	if n > 3: onlens(mini(4, n / 4))
	mash.clear()
const TALL = [[0.3, "a rat"], [0.45, "a cat"], [0.7, "a fire hydrant"], [1.1, "a shopping cart"], [1.8, "any of them"], [2.6, "a bear"], [3.3, "an elephant"], [5.0, "a giraffe"], [7.5, "a house"], [12, "a brownstone"], [18, "a billboard"], [26, "a church"], [48, "an apartment block"], [93, "the Statue of Liberty"], [150, "a skyscraper"], [241, "the Woolworth Building"], [319, "the Chrysler Building"], [443, "the Empire State Building"], [541, "One World Trade Center"], [828, "every building on Earth"], [1600, "Central Park"], [3000, "New York"], [5000, "a mountain"], [8849, "Everest"]]
const RICH = [1.0, 1.0, 1.15, 1.6, 2.3, 1.0] # bigger places feed you faster: growth compounds
var mwas := 0.0
const GOAL = [4.0, 15.0, 22.0, 26.0, 32.0, 3000.0] # how tall you have to be before your time runs out
const MARK = ["", "Goal", "Enormous", "Monstrous", "Obscene", "Impossible"] # past the goal there is always a next one
const TINY = 0.32 # the lab starts with the world three times its size
func size_m() -> float: return raw() * 1.9 * S # never capped: every bite counts, however big you are
func mark(n: int) -> float: return GOAL[pi] * pow(1.4, n)
static func mt(v: float) -> String: return "%d cm" % int(v * 100 + 0.01) if v < 1.0 else (("%.1f m" % (floorf(v * 10.0 + 0.01) / 10.0)).replace(".0 m", " m") if v < 100.0 else ("%d m" % int(v) if v < 1000.0 else ("%.1f km" % (floorf(v / 100.0) / 10.0)).replace(".0 km", " km")))
var goaln := 0; var tall := 0.0; var eatp := true; var going := false; var bits: Array = []; var stk: Array = []; var bitc := 0; var bitt := 0.0; var bumpt := 0.0; var gpop := 0.0; var opened := false; var meats: Array = []; var gbar := 0.0; var tall0 := 0.0
func measure(): # the one thing that matters
	if mass > mwas and mwas > 0.0 and mass < mwas * 1.5: mass += (mass - mwas) * (RICH[pi] - 1.0)
	mwas = mass; tall = maxf(tall, size_m()) if ending <= 0 else tall
	while hgt < TALL.size() and tall > TALL[hgt][0]: note("Bigger than " + TALL[hgt][1], 2.0, Vector3(pos.x, R * 2.2 + 1.3, pos.z), 34); sfx.play("frenzy", -2, 0.75); shake = maxf(shake, 0.45); kick = maxf(kick, 1.2); buzz(80); hgt += 1
	if ending > 0 or tall < mark(goaln): return
	goaln += 1; gpop = 1.0; save.big = save.get("big", {}); var last = pi == Place.D.size() - 1
	if goaln == 1:
		if not last and int(save.get("out", 0)) <= pi: save.out = pi + 1; opened = true; note(Place.D[pi + 1].n + " is open", 3.0, pos, 40)
		life = minf(lmax, life + 8.0); flash = 1.0; onlens(7); sfx.play("frenzy", 4, 0.7); sfx.play("giggle", 3, 0.6); buzz(260); store(); if pi < 5: erupt()
		else: stop = 0.12; lastst = 9.0; kick = 2.4; wob = 4.0
		note("%s. Now keep growing" % mt(tall) if not last else "Bigger than New York", 3.0, pos, 46)
	else: note("%s  %s" % [MARK[mini(goaln, MARK.size() - 1)], mt(mark(goaln - 1))], 2.4, pos, 44); life = minf(lmax, life + 4.0); flash = 0.6; onlens(4); sfx.play("burst", 3, 0.7); sfx.play("frenzy", 1, 0.8); buzz(160); rings.append([pos.x, pos.z, 0.0, R + 8.0]); wob = 3.0; if not fast: for i in 6: spill(pos + Vector3(0, R * 1.4, 0), rv(3.0 + R, 6.0), i % 3, 1.4)
func zoom(f: float): # the monster stays, the world shrinks
	S /= f; mass = pow(raw() * f / 0.5, 1.0 / 0.44); R *= f; Rv *= f; pos *= f; look *= f; HX *= f; HZ *= f; ZB *= f; wscale *= f; blood.H *= f
	for p in ps: p.x *= f; p.z *= f; p.tx *= f; p.tz *= f; p.sc *= f; p.sp *= sqrt(f)
	for g in gibs: g.p.x *= f; g.p.z *= f; g.sc *= f
	for g in offal: g[0] *= f; g[5] *= f
	for p in pl.props: p.x *= f; p.z *= f; p.r *= f; p.h *= f; p.need *= f; p.n.position *= f; p.n.scale *= f
	for q in bits: q[0] *= f; q[1] *= f
	for q in stk: q[2] *= f
	fmat.set_shader_parameter("half_size", Vector2(blood.H, blood.H)); fmat.set_shader_parameter("sc", Place.D[pi].sc * S)
func replot(): # where the furniture stands
	pg.fill(-1); for i in pl.props.size(): var w = pl.props[i]; for ix in range(maxi(0, int((w.x - w.r + 36.1) * 1.2)), mini(GW, int((w.x + w.r + 36.9) * 1.2) + 1)): for iz in range(maxi(0, int((w.z - w.r + 36.1) * 1.2)), mini(GW, int((w.z + w.r + 36.9) * 1.2) + 1)): pg[ix + GW * iz] = i
func shrink(): # you begin as something somebody should have stepped on
	eatp = false; S = 1.0; zoom(1.0 / TINY); wscale = 1.0 / TINY; blood.H = 30.0; fmat.set_shader_parameter("half_size", Vector2(30, 30)); mass = pow(0.22 / 0.5, 1.0 / 0.44) * (1.0 + 0.04 * blv()); R = raw(); Rv = R; pos = Vector3(0, 0, 4.0); look = pos; cdist = 5.2; lmax += 20.0; life = lmax; r0 = R; regrid = 0.0; for i in 24: litter(1.5)
# what is lying about before you can eat anybody: [mesh, length in metres, how much it feeds you, limb]
const BITS = [["tooth", 0.05, 0.030, 0], ["claw", 0.09, 0.036, 0], ["eye", 0.075, 0.040, 0], ["organ", 0.15, 0.055, 0], ["head", 0.26, 0.095, HEAD], ["coil", 0.30, 0.085, 0], ["arm", 0.38, 0.12, AL], ["cage", 0.42, 0.12, 0], ["leg", 0.52, 0.16, LL]]
func litter(near: float): # laid in trails, so there is always a line to follow
	var sz = size_m(); var ok = []; for i in BITS.size(): if BITS[i][1] < sz * (1.25 if randf() < 0.8 else 3.2) and BITS[i][1] > sz * 0.10: ok.append(i)
	if ok.is_empty(): return
	var k = ok.pick_random(); if randf() < 0.55: k = maxi(k, ok.pick_random()) # lean towards the biggest you can manage
	var a = randf() * TAU; var l = randf_range(near, 11.0); var x = pos.x + cos(a) * l; var z = pos.z + sin(a) * l; var h = randf() * TAU
	for i in (randi_range(5, 9) if BITS[k][1] < 0.2 else randi_range(2, 4)):
		if absf(x) < HX - 0.6 and z > ZB + 0.6 and z < HZ - 0.6 and not pl.props.any(func(p): return Vector2(p.x - x, p.z - z).length() < p.r + R * 0.6): var kk: int = k if randf() < 0.5 else ok.pick_random(); bits.append([x, z, kk, randf() * TAU, 0.0, randi() % maxi(1, CH.size() - 1)]); splat(x, z, 0.7 + 1.6 * BITS[k][1] / S, 12 + randi() % 3, h, 0.9) # each one dragged itself, or was dragged
		h += randf_range(-0.5, 0.5); var st = (0.55 + BITS[k][1] / S) * randf_range(0.45, 1.45); var ww = randf_range(-0.35, 0.35); x += cos(h) * st - sin(h) * ww; z += sin(h) * st + cos(h) * ww
func tiny(dt: float): # until you are big enough to bring one down, you live off what they dropped
	if eatp and bits.is_empty(): return
	bitt -= dt; if bitt <= 0.0: bitc = 0
	var sz = size_m(); var w = 0
	for q in bits:
		var dx = pos.x - q[0]; var dz = pos.z - q[1]; var d = sqrt(dx * dx + dz * dz) + 0.001; var L = BITS[q[2]][1]
		if d > 15.0: continue
		if L < sz * 0.92 and d < R + 1.0 + 0.4 * L / S:
			q[4] += dt; var sp2 = minf(d, (2.0 + 26.0 * q[4]) * dt); q[0] += dx / d * sp2; q[1] += dz / d * sp2; q[3] += dt * 9.0
			if d < R * 0.92 + 0.12: gobble(q); continue
		elif L >= sz * 0.92 and d < R + 0.25 * L / S: q[0] -= dx / d * dt * 1.5; q[1] -= dz / d * dt * 1.5; q[3] += dt * 1.5 # still too big: you can only nudge it
		bits[w] = q; w += 1
	bits.resize(w)
	if eatp: return
	if bits.size() < 150: litter(5.0)
	kickt -= dt
	if R > 0.5: zoom(maxf(maxf(0.5 / R, 1.0 - 1.1 * dt), S)); regrid -= dt; if regrid <= 0.0: regrid = 0.3; replot()
	for m in meats: m.set_shader_parameter("lift", clampf(0.8 - S, 0.0, 0.35)) # up this close you can see what it is
	if S >= 0.999: ripe()
var kickt := 0.0
func gobble(q):
	var b = BITS[q[2]]; going = true; bitc += 1; bitt = 1.1; mass += 0.55 * b[2] * pow(1.09, lv("gut")); kg += 30.0 * b[1] * DB.worth(lv("gut")); wob = minf(1.4, wob + 0.10 + b[1]); buzz(6); bump(Vector3(randf_range(-1, 1), 0.3, randf_range(-1, 1)).normalized(), 0.16 + 0.3 * b[1])
	sfx.play("limb" if b[1] < 0.2 else "gulp", -4, minf(1.9, 0.85 + 0.035 * bitc)); if b[1] >= 0.2: sfx.play("squelch", -6, 1.2); spray(Vector3(q[0], 0.2, q[1]), 12, 1.6)
	splat(q[0], q[1], randf_range(0.5, 0.9) + b[1], randi() % 8)
	if b[3] and not fast: part(0 if b[3] == HEAD else (1 if b[3] == AL else 2))
	stk.append([q[2], Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized(), 1.0 / S, randf() * TAU, q[5]]); if stk.size() > 44: stk.pop_front()
func ripe(): # the first time the thing under the furniture looks up at them and is not smaller
	for m in meats: m.set_shader_parameter("lift", 0.0)
	eatp = true; S = 1.0; var d = Place.D[pi]; HX = d.hx; HZ = d.hz; ZB = -HZ + 0.4; wscale = 1.0; r0 = bulk(); blood.H = maxf(HX, HZ) * room(EXR.size()); blood.wipe = true; fmat.set_shader_parameter("half_size", Vector2(blood.H, blood.H)); fmat.set_shader_parameter("sc", d.sc); replot()
	if not fast: for i in 40: splat(pos.x + randf_range(-8, 8), pos.z + randf_range(-8, 8), randf_range(1.0, 3.0), i % 14, -99.0, randf_range(0.5, 1.0))
	for p in ps: p.sc = clampf(p.sc, 0.94, 1.06)
	fear(); flash = 0.7; stop = 0.12; lastst = 9.0; kick = 2.0; shake = 0.6; wob = 3.5; onlens(4); note("Now eat them", 2.6, pos, 46); sfx.play("burst", 3, 0.9); sfx.play("scream", 3, 0.9); sfx.play("giggle", 2, 0.8); buzz(200)
func underfoot(p: P, d: float): # they have not even noticed you yet
	if kickt > 0.0: return
	kickt = 0.9; var dx = (pos.x - p.x) / d; var dz = (pos.z - p.z) / d
	if size_m() < 0.5 or p.boss or p.mask & 48 == 0: # stepped on
		mass *= 0.95; vel = Vector3(dx, 0, dz) * 6.5; shake = 0.35; wob = 2.4; flash = maxf(flash, 0.15); sfx.play("thud", 0, 1.2); sfx.play("squelch", 0, 0.9); spray(pos + Vector3(0, R, 0), 26, 2.4, Vector3(dx, 0, dz) * 2.0); splat(pos.x, pos.z, 1.3, randi() % 4); buzz(30); note("Trodden on", 1.0, pos, 26); bump(Vector3(-dx, 0.2, -dz), -0.4)
		for i in mini(3, stk.size()): var q = stk.pop_back(); bits.append([pos.x + dx * (1.2 + i * 0.5), pos.z + dz * (1.2 + i * 0.4) + i * 0.3, q[0], q[3], 0.0, q[4]])
	else: # but you can reach an ankle
		var m = LL if p.mask & LL and (randf() < 0.5 or not p.mask & LR) else LR; var g = chunk(p, m, 0, Vector3(p.x, 0.6 * p.sc, p.z), Vector3(dx, 0, dz) * 2.0 + rv(1.0, 3.0)); g.xtra = true; p.mask &= ~m; p.bl = 0.8; fall(p, 60.0); mass += 0.10; going = true
		deed("ankle chewed through", Vector3(p.x, 1.0, p.z)); spray(Vector3(p.x, 0.5, p.z), 60, 3.0, Vector3(dx, 0, dz) * 2.0, 4.5); splat(p.x, p.z, 2.6, 8 + randi() % 4, randf() * TAU); sfx.play("rip", 3, 0.8); sfx.play("crunch", 3, 0.8); sfx.play("scream", 4, 0.85); shake = 0.4; wob = 2.0; buzz(60)
func city(dt: float): # New York shrinks round you as you grow, the way a real one would
	if R > 2.0 and S < 360.0: # keep the monster the same size on screen and scale the world instead
		var f = maxf(2.0 / R, 1.0 - 0.9 * dt); S /= f; mass = pow(R * f / 0.5, 1.0 / 0.44); R *= f; Rv *= f; pos *= f; look *= f; blood.H *= f; var q = maxf(0.3, 1.0 / S) / maxf(0.3, 1.0 / (S * f))
		for p in ps: p.x *= f; p.z *= f; p.tx *= f; p.tz *= f; p.sc *= q
		for g in gibs: g.p.x *= f; g.p.z *= f; g.sc *= q
		for p in pl.props: p.x *= f; p.z *= f; p.r *= f; p.h *= f; p.need *= f; p.n.position *= f; p.n.scale *= f
		for t in fallen: t[0].position *= f; t[0].scale *= f; t[2] *= f
		for t in junk: t[0] *= f; t[3] *= f
		for h in huds: h[0] *= f; h[1] *= f
		aim *= f
		if blood.H < 21.0: # fresh ground: the old mess is too small to see now
			blood.H = 48.0; blood.wipe = true; for i in 26: splat(pos.x + randf_range(-9, 9), pos.z + randf_range(-9, 9), randf_range(3, 7), i % 12)
		fmat.set_shader_parameter("half_size", Vector2(blood.H, blood.H))
	fmat.set_shader_parameter("S", S); regrid -= dt
	if regrid <= 0:
		regrid = 0.35; pl.grow_city(S, pos.x, pos.z, 46.0); for i in range(pl.props.size() - 1, -1, -1): var p = pl.props[i]; if p.r < 0.05: p.n.queue_free(); pl.props.remove_at(i)
		pg.fill(-1); for i in pl.props.size(): var q = pl.props[i]; for ix in range(maxi(0, int((q.x - q.r + 36.1) * 1.2)), mini(GW, int((q.x + q.r + 36.9) * 1.2) + 1)): for iz in range(maxi(0, int((q.z - q.r + 36.1) * 1.2)), mini(GW, int((q.z + q.r + 36.9) * 1.2) + 1)): pg[ix + GW * iz] = i
	for t in fallen: # it fills up, the windows go from the street to the roof, and then it folds
		var was: float = t[1]; t[1] += dt; var b: Node3D = t[0]; var wait = 0.55 if t[4] else 0.0; var u = clampf((t[1] - wait) / 0.95, 0.0, 1.0); b.set_instance_shader_parameter("bleed", clampf(t[1] / (0.75 if t[4] else 0.36), 0.0, 1.0)); b.scale.y = maxf(0.01, t[2] * (1.0 - u * u * u)); b.rotation.z = 0.18 * u * t[3]
		if t[4]:
			var h: MeshInstance3D = t[4]; h.position = b.position; h.set_instance_shader_parameter("box", Vector4(b.scale.x, t[2], h.get_meta("v"), t[1])); var rr = b.scale.x
			if t[1] < 0.8 and int(was * 14.0) != int(t[1] * 14.0): sfx.play("pop", -4, 0.7 + t[1] * 0.9); sfx.play("squelch", -3, 0.6 + t[1] * 0.5); shake = maxf(shake, 0.30); buzz(12); wob = maxf(wob, 0.8)
			for z in 3: if was < 0.35 + 0.2 * z and t[1] >= 0.35 + 0.2 * z: # what was in there with them
				for i in 3 - thrift / 2: var a = randf() * TAU; spill(b.position + Vector3(cos(a) * rr * 0.5, t[2] * (0.35 + 0.22 * z), sin(a) * rr * 0.5), Vector3(cos(a), 0.5, sin(a)) * (2.0 + rr * 0.6), [1, 1, 0, 2][randi() % 4], 1.25)
				for i in 7: var a = randf() * TAU; var l = rr * randf_range(0.8, 1.9) + 0.8; splat(b.position.x + cos(a) * l, b.position.z + sin(a) * l, randf_range(1.0, 1.6) + rr * 0.45, 8 + randi() % 4, a)
		if not fast and dn < DM - 30 and randf() < dt * 45: spray(b.position + Vector3(randf_range(-0.6, 0.6) * b.scale.x, b.scale.y * randf_range(0.2, 0.9), randf_range(-0.6, 0.6) * b.scale.z), 12, 4.0, Vector3.ZERO, 2.0)
		if u >= 1.0 and (not t[4] or t[1] > 1.7): b.queue_free(); t[5] = true; if t[4]: t[4].queue_free()
	fallen = fallen.filter(func(t): return not t[5]); if pl.hose: pl.hose.surface_get_material(0).set_shader_parameter("me", Vector3(pos.x, pos.z, Rv))
func loot(q, car: bool): # breaking things pays, and pays more the longer you keep it up
	wreck += 1; wrecks += 1; wreckt = 3.0; var v = 90.0 * Place.D[pi].w * DB.worth(lv("gut")) * mult() * maxf(0.6, minf(q.need, 6.0)) * (1.0 + 0.15 * (wreck - 1)) * tally(q.kind); var jack = (q.kind == "slot" and randf() < 0.22) or (q.kind == "cart" and randf() < 0.1)
	if jack: v *= 12.0; note("Jackpot", 1.8, Vector3(q.x, 2.4, q.z), 46); sfx.play("frenzy", 1, 1.0); bile = 1.0; buzz(100); if not fast: for i in 40: var a = randf() * TAU; junk.append([Vector3(q.x, 1.4, q.z), Vector3(cos(a) * randf_range(1, 6), randf_range(4, 9), sin(a) * randf_range(1, 6)), Basis(Vector3.UP, a), Vector3(0.13, 0.03, 0.13), Color(0.95, 0.62, 0.12), 0.0])
	kg += v; gain += v; mass += 0.10 * minf(q.need, 3.0); if panic: life = minf(lmax, life + 0.35)
	bile = minf(1.0, bile + 0.07); surge = minf(0.5, surge + 0.06)
	if car: # nobody told them to wear a seatbelt
		for i in 1 + randi() % 4: var m = P.new(); m.k = randi() % (CH.size() - 1); m.x = q.x; m.z = q.z; m.sc = maxf(0.3, 1.0 / S); eat(m, 1.0); if not fast: var g = chunk(m, 63, 0, Vector3(q.x, 1.2, q.z), rv(6, 8), 0.3); g.cy = 0.95; spray(g.p, 16, 3.0)
	if wreck >= 3: note("Wrecked x%d" % wreck, 1.0, Vector3(pos.x, R * 2.0 + 0.8, pos.z), 24 + mini(22, wreck * 2)); sfx.play("tick", 0, 0.7 + minf(0.6, wreck * 0.04))
	if wreck % 6 == 0: for i in 3: collect([AL, AR, LL, LR].pick_random())
func topple(q): # a whole building goes, with everyone in it
	var n: int = q.ppl; kills += n; combo += mini(n, 40); comt = 2.2; var v = 62.0 * Place.D[pi].w * mult() * DB.worth(lv("gut")) * n; kg += v; gain += v; mass *= 1.0 + clampf(q.r / bulk(), 0.1, 1.2) * 0.065; life = minf(lmax, life + 0.5); var jn = fallen.filter(func(t): return t[4] != null).size(); fallen.append([q.n, 0.0, q.n.scale.y, 1.0 if randf() < 0.5 else -1.0, pl.jets(q.n, q.n.scale.y) if not fast and (jn < 5 - thrift or (q.r > R * 0.8 and jn < 7 - thrift)) else null, false]); q.n.visible = true
	closeup(Vector3(q.x, 0, q.z))
	shake = minf(0.9, shake + 0.35); kick = maxf(kick, 1.2); wob = 3.0; sfx.play("burst", 3, 0.55); sfx.play("crunch", 4, 0.5); sfx.play("scream", 1); buzz(90); coat = minf(1.0, coat + 0.2); surge = minf(0.5, surge + 0.12); note("%s inside" % n, 1.4, Vector3(q.x, minf(q.h, 6.0), q.z), 30 + mini(20, n / 20)); onlens(2); var c = Vector3(q.x, 0, q.z)
	for i in 6: spray(c + Vector3(randf_range(-1, 1) * q.r, q.h * (0.15 + 0.13 * i), randf_range(-1, 1) * q.r), 34, 5.0 + q.r, Vector3.ZERO, 5.0)
	for i in 8: var a = randf() * TAU; splat(q.x, q.z, q.r * 2.0 + randf_range(2, 5), 8 + i % 4, a)
	splat(q.x, q.z, q.r * 2.6 + 1.5, randi() % 4)
	for z in 4: # the streets run with it
		var dr = Vector3([1, -1, 0, 0][z], 0, [0, 0, 1, -1][z]); for i in 4: var at = c + dr * (q.r * (1.1 + i * 0.85)) + Vector3(dr.z, 0, dr.x) * randf_range(-0.3, 0.3); splat(at.x, at.z, q.r * (1.9 - i * 0.22) + 0.6, 12 + randi() % 3 if i > 0 else 8 + randi() % 4, atan2(dr.z, dr.x))
	if not fast: for i in mini(26, 8 + n / 6): var m = P.new(); m.k = randi() % (CH.size() - 1); m.sc = maxf(0.3, 1.0 / S); var g = chunk(m, [63, 63, AL, LR, HEAD][i % 5], 0, c + Vector3(randf_range(-1, 1) * q.r, randf_range(0.3, 0.9) * q.h, randf_range(-1, 1) * q.r), rv(5, 5), 0.3); g.sc = m.sc
func tide(dt: float):
	wreckt -= dt; if wreckt <= 0: wreck = 0
	for g in teth: g[2] += dt
	teth = teth.filter(func(g): return g[2] < 1.0 and g[1].st == SWELL)
	if chaint > 0 and chaint <= dt * 1.5 and chain >= 8: note("%d chain" % chain, 1.6, Vector3(pos.x, R * 2.1 + 1.0, pos.z), 32 + mini(24, chain / 2)); sfx.play("burst", 1, 0.7); shake = maxf(shake, 0.5); bile = minf(1.0, bile + chain * 0.012)
	hero = minf(3.0, hero + dt * 6.0); masht -= dt; coat *= exp(-0.10 * dt)
	if mashn > 0 and masht <= 0: masht = 0.11; crush()
	elif masht < -0.5 and mrun > 0:
		if mrun >= 8: note("%d crushed" % mrun, 1.4, Vector3(pos.x, R * 2.1 + 0.8, pos.z), 28 + mini(26, mrun / 2)); bile = minf(1.0, bile + mrun * 0.01)
		mrun = 0
	# the terrified bunch up: that is what vomit is for
	hudt -= dt
	if hudt <= 0 and panic and huds.size() < 3 and ending <= 0:
		hudt = 5.0; for z in 12:
			var h = Vector3(randf_range(-HX + 3, HX - 3), 0, randf_range(ZB + 3, HZ - 3)); var far = Vector2(h.x - pos.x, h.z - pos.z).length()
			if far > R + 5.0 and far < R + 14.0 and (pg[int((h.x + 36.5) * 1.2) + GW * int((h.z + 36.5) * 1.2)] < 0):
				var m = [6, 11, 16, 22, 32, 34][pi] + 2 * lv("musk"); var hs = [h.x, h.z, 11.0]; huds.append(hs); var got: Array = []; for p in ps: if p.st < DOWN and not p.boss and p.hud <= 0: got.append([Vector2(p.x - h.x, p.z - h.z).length_squared(), p])
				got.sort_custom(func(a, b): return a[0] < b[0]); for i in mini(m, got.size()): var p = got[i][1]; var a = i * 2.4; var rr = 0.34 * sqrt(i); p.hud = 11.0; p.st = FLEE; p.t = 11.0; p.tx = clampf(h.x + cos(a) * rr, -HX + 1.4, HX - 1.4); p.tz = clampf(h.z + sin(a) * rr, ZB + 0.6, HZ - 1.4)
				break
	for h in huds: h[2] -= dt
	huds = huds.filter(func(h): return h[2] > 0); aimt -= dt
	if aimt <= 0: # vomit finds the thickest knot of people by itself
		aimt = 0.15; aimn = 0; var reach_ = R * 1.3 + 9.0 + 0.7 * lv("bile"); var tr = blast(); var c: Array = huds.duplicate(); for z in 8: if ps.size(): var q = ps[randi() % ps.size()]; if q.st < LIVE: c.append([q.x, q.z])
		if aim != Vector3(): c.append([aim.x, aim.z])
		for h in c:
			if Vector2(h[0] - pos.x, h[1] - pos.z).length() > reach_: continue
			var n = 0; for p in ps: if p.st < LIVE and absf(p.x - h[0]) < tr and absf(p.z - h[1]) < tr: n += 1
			if n > aimn: aimn = n; aim = Vector3(h[0], 0, h[1])
	for g in gush: # it lands
		g[2] -= dt; if g[2] > 0: continue
		var tr = blast(); for i in 12: var a = randf() * TAU; var dd = sqrt(randf()) * tr; splat(g[0] + cos(a) * dd, g[1] + sin(a) * dd, randf_range(1.8, 3.4), i % 8, -99.0, 1.0, true)
		shake = maxf(shake, 0.5); sfx.play("burst", -2, 0.9); sfx.play("squelch", 3, 0.6); drench(g[0], g[1], tr)
	gush = gush.filter(func(g): return g[2] > 0)
func blast() -> float: return 2.5 + 0.22 * lv("bile") + R * 0.35
func drench(x: float, z: float, r: float):
	var got = 0; for p in ps:
		if p.st >= LIVE or p.boss: continue
		var d = Vector2(p.x - x, p.z - z).length(); if d > r: continue
		got += 1; p.vo = true; p.hud = 0
		if randf() < 0.36: p.st = ACID; p.t = 0; p.step = 0; p.vx = 0; p.vz = 0; p.me = 0.3
		else: infect(p, links(), d * 0.09)
	if got > 0: sfx.play("scream", 0)
	if got > 3: bile = minf(0.75, bile + got * 0.03); var tb = minf(4.0, got * 0.12) if ending <= 0 else 0.0; life = minf(lmax, life + tb); note("%d drenched  +%.0f sec" % [got, maxf(1.0, tb)] if tb >= 0.9 else "%d drenched" % got, 1.6, Vector3(x, 1.6, z), 30 + mini(24, got)); stop = 0.06; kick = 1.4
func shove(p: P): # a big one is stronger than you until you outgrow him
	if p.t > 0 and p.st == GRAPPLE: return
	var d = Vector3(pos.x - p.x, 0, pos.z - p.z).normalized(); vel = d * 9.0; life -= 1.0; shake = 0.4; stop = 0.04; flash = 0.4; sfx.play("thud", 2); spray(pos + Vector3(0, R, 0), 24, 2.6, d * 2); pops.append(["-1 second", 0.9, Vector3(p.x, 2.7, p.z), 26]); bump(-d, -0.4); p.a = atan2(d.x, d.z)
func links() -> int: return 3 + 3 * lv("splash")
func closeup(at: Vector3): # the good ones are worth leaning in for
	if pcd <= 0.0 and not fast and thrift < 3 and burst_t <= 0.0 and Vector2(at.x - pos.x, at.z - pos.z).length() < R + 7.0: punch = 0.62; pcd = 5.0; pat = Vector3(at.x, 0, at.z)
func infect(p: P, gen: int, dl: float): if p.st < SWELL and p.st != STUCK and p.st != CHEW and p.st != SPIKED: p.st = SWELL; p.gen = gen; p.t = -dl; p.vx = 0; p.vz = 0; p.step = 0; p.sw = 0.2
func burstp(p: P):
	if p == staro: p.sc *= grow(p); stop = maxf(stop, 0.05); closeup(Vector3(p.x, 0, p.z)); shake = minf(0.5, shake + 0.12); onlens(2)
	p.st = DEAD; var at = Vector3(p.x, 1.0, p.z); var stay = not fast and p.mask & 48 == 48 and randf() < 0.55 and Vector2(p.x - pos.x, p.z - pos.z).length() > R + 0.9; eat(p, 0.9); deed("burst open", at); chain += 1; chaint = 1.7; sfx.play("pop", minf(3, chain * 0.12 - 2), 1.0 + minf(0.5, chain * 0.012)); shake = minf(0.45, shake + 0.07); buzz(12)
	if gibs.size() > 123: # a crowd going off together: the blast is bigger, the bits are shared
		for i in 2: chunk(p, [AL, AR, LL, LR, HEAD].pick_random(), 0, at, rv(6, 8), 0.4)
		spray(at, 44, 5.0, Vector3.ZERO, 6.5); splat(at.x, at.z, randf_range(3.0, 4.4), 4 + randi() % 4); splat(at.x, at.z, 3.6, 8 + randi() % 4)
	elif lv("splash") < 2 and lv("shard") == 0: halves(p, at, Vector3(cos(p.a), 0, sin(p.a)), 3.2)
	else: halves(p, at, Vector3(cos(p.a), 0, sin(p.a)), 3.8)
	if stay: # the legs have not been told
		for g in gibs: if g.cut == -1.06 and g.t == 0.0 and g.k == p.k and g.p.distance_to(at) < 0.6: g.dead = true
		p.st = LEGS; p.t = 0.0; p.mask = 49; p.cut = -1.06; p.sw = 0.0; p.me = 0.35; p.bl = 0.55; p.n = randi() % 2
	if chain % 9 == 5: closeup(at)
	if not fast: bathe(at)
	var z0 = gsz(); spray(at, 46, 5.2, Vector3.ZERO, 6.5, 1); spray(at, 40, 4.4, Vector3.ZERO, 7.5)
	if not fast:
		for i in 4: drop(at + rv(0.2, 0.3), rv(4.5, 7.5), randf_range(0.09, 0.15) * z0, 0) # wet lumps
		spill(at, rv(1.0, 4.5), 0, 1.15); spill(at, rv(1.6, 4.5), 1, 1.25); if randf() < 0.5: spill(at, rv(3.0, 5.0), 2, 1.3) # one chest, one bowel: big enough to know what you are looking at
		if gibs.size() < 110 and randf() < 0.4: # what was wearing the skin leaves without it
			var sk = chunk(p, 63, 0, at, rv(1.5, 4.5), 0.1); sk.flat = 0.14; sk.cy = 0.95; sk.me = 0.3; var gut_ = chunk(p, TORSO, -1.1, at, rv(3.0, 6.0), 1.2)
			for i in 3: rope(sk, gut_, randf_range(0.06, 0.10), randf_range(2.0, 4.0))
		if Vector2(p.x - pos.x, p.z - pos.z).length() < R + 2.5 and randf() < 0.3: onlens(1)
	for i in 3: var a = randf() * TAU; splat(p.x, p.z, randf_range(2.6, 3.8), 8 + randi() % 4, a, 1.0, i == 0)
	splat(p.x, p.z, 2.9, 4 + randi() % 4, -99.0, 1.0, true)
	if p.gen > 0: # their guts whip out and spear whoever is next
		var arms_ = 1 + int(lv("splash") >= 2) + int(lv("splash") >= 4) + (1 if randf() < 0.25 else 0); var rr = 3.2 + 0.35 * lv("splash")
		for z in arms_:
			var best: P = null; var bd = rr; for q in ps: if q.st < LIVE and not q.boss: var d = Vector2(q.x - p.x, q.z - p.z).length(); if d < bd: bd = d; best = q
			if not best: break
			best.vo = best.vo or p.vo; infect(best, p.gen - 1, 0.04 + 0.05 * z); best.n = 1; best.bl = 0.4; if teth.size() < 40: teth.append([at, best, 0.0]); spray(Vector3(best.x, 1.1, best.z), 7, 1.6)
		sfx.play("squelch", minf(3, chain * 0.15 - 2), 0.62 + minf(0.5, chain * 0.014))
	if lv("shard") > 0 and shards.size() < 52: for i in 3 + 2 * lv("shard"): var a = randf() * TAU; shards.append([at, Vector3(cos(a), randf_range(-0.05, 0.12), sin(a)), 0.0, 0])
const SPIT = 0.35; const PARRY = 0.5 # bile a spit costs, and how late you have to leave it
func aimed(p: P) -> bool: # would this shot hit you if it went off now
	if p.gun == 0 or p.take <= 0 or p.st != FLEE: return false
	if p.gun == 2: return Vector2(pos.x - p.gx, pos.z - p.gz).length() < 1.9 + R * 0.85
	var to = Vector2(pos.x - p.x, pos.z - p.z); var f = to.x * p.gx + to.y * p.gz; return f > 0 and f < 15.0 + R and absf(to.x * p.gz - to.y * p.gx) < R * 0.75 + 0.2
func parry(p: P): # left it to the last moment: the shot drowns and goes home
	var bomb = p.gun == 2; var to = Vector3(p.x - pos.x, 0, p.z - pos.z); p.take = 0; p.vo = true; var rr = 1.9 + R * 0.35
	if not fast: for i in 70: var tf = randf_range(0.22, 0.36); var e = to + Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5)); drop(pos + Vector3(0, R * 1.2, 0), Vector3(e.x / tf, 6.0 * tf + (1.0 - R * 1.2) / tf, e.z / tf), randf_range(0.03, 0.09), 1)
	if bomb:
		rings.append([p.x, p.z, 0.0, rr]); sfx.play("burst", 0, 1.1)
		for q in ps: if q != p and q.st < LIVE and not q.boss and Vector2(q.x - p.x, q.z - p.z).length() < rr: infect(q, 1, 0.2 + randf() * 0.1)
	infect(p, 1, 0.2); life = minf(lmax, life + 1.0); note("Spat it back  +1 sec", 1.4, pos, 34); stop = 0.08; lastst = 9.0; kick = 1.2; shake = maxf(shake, 0.4); wob = 2.4; buzz(90)
func vomit():
	if ending > 0 or fin or mode != "run": return
	var th = ps.filter(aimed) if mad <= 0 else []
	if bile >= SPIT: for p in th: if p.take <= PARRY: parry(p)
	if bile < 1.0:
		if th.size() and bile >= SPIT: bile -= SPIT; sfx.play("vomit", 1, 1.3); splat(pos.x, pos.z, R + 1.2, 4 + randi() % 4, -99.0, 1.0, true) # too early and the bile is wasted
		return
	bile = 0; fear(); hintt = 0; stop = 0.05; wob = 2.8; if aimn > 0: gush.append([aim.x, aim.z, 0.42])
	var jet = aim - pos if aimn > 0 else Vector3(); var from = pos + Vector3(0, R * 1.3, 0); if aimn > 0 and not fast: for i in 170: var tf = randf_range(0.36, 0.56); var e = jet + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * blast() * 0.7; drop(from, Vector3(e.x / tf, 6.0 * tf - from.y / tf, e.z / tf), randf_range(0.03, 0.10), 1 if randf() < 0.85 else 0)
	shake = 0.4; kick = 1.2; sfx.play("vomit", 3); buzz(70); var r = R * 1.3 + 2.9 + 0.4 * lv("bile"); var got := 0
	for i in (0 if fast else 120): var a = randf() * TAU; var s = randf_range(0.4, 1.0) * (3.0 + r * 1.3); drop(pos + Vector3(0, R * 1.4, 0), Vector3(cos(a) * s, randf_range(1.0, 5.5), sin(a) * s), randf_range(0.025, 0.085), 1 if randf() < 0.78 else 0)
	for i in 15: var a = i / 15.0 * TAU + randf() * 0.3; var d = randf_range(0.35, 1.0) * r; splat(pos.x + cos(a) * d, pos.z + sin(a) * d, randf_range(1.5, 2.9), 4 + i % 4 if i % 3 else i % 4, -99.0, 1.0, true)
	if lv("pool") > 0: for i in 5: var a = i / 5.0 * TAU + randf(); pools.append([pos.x + cos(a) * r * 0.72, pos.z + sin(a) * r * 0.72, 1.35 + 0.15 * lv("pool"), 3.0 + 3.0 * lv("pool")])
	var hl = lv("scream"); if hl > 0: sfx.play("burst", -4, 1.5)
	for p in ps:
		var d = Vector2(p.x - pos.x, p.z - pos.z).length(); if p.st >= LIVE: continue
		if d < r and not p.boss:
			got += 1; p.vo = true
			if randf() < 0.36: p.st = ACID; p.t = 0; p.step = 0; p.vx = 0; p.vz = 0; p.me = 0.25; if got % 3 == 0: sfx.play("scream", -3) # some melt where they stand, the rest blow up
			else: infect(p, links(), d * 0.05)
		elif hl > 0 and d < r + 4.0 + 1.5 * hl: p.st = FEAR; p.t = 1.4 + 0.5 * hl; p.n = 1 if randf() < [0, 0, 0.28, 0.65][hl] and not p.boss else 0; p.dg = randf_range(0.25, 1.0)
	if got > 2: bile = minf(0.5, got * 0.03); note("%d drenched" % got, 1.3, Vector3(pos.x, R * 2.0 + 0.8, pos.z + 0.6), 30 + mini(16, got)); shake = minf(0.8, 0.4 + got * 0.015)
func burst():
	ending = 3.2; onlens(7); stop = 0.14; shake = 1.1; kick = 2.4; flash = 0.7; sfx.play("burst", 5); buzz(260); kg += trophies * 62.0 * Place.D[pi].w * DB.worth(lv("gut")); var rr = R * 2.4 + 3.0 + lv("burst")
	for i in 16: var a = randf() * TAU; var d = randf() * rr * 0.6; splat(pos.x + cos(a) * d, pos.z + sin(a) * d, randf_range(1.6, 3.0) + R * 0.5, i % 8)
	for i in 16: splat(pos.x, pos.z, R * 2 + randf_range(2, 4), 8 + i % 4, i / 16.0 * TAU)
	for i in 22: spray(pos + Vector3(randf_range(-1, 1), randf_range(0.4, 1.4), randf_range(-1, 1)) * R, 14, 5 + R * 1.5, Vector3.ZERO, 6 + R)
	for p in ps:
		if p.st == STUCK or p.st == SPIKED or p.st == CHEW or p.st == WAIST: 
			p.st = DEAD; var o = p.o if p.o != Vector3() else pos
			if randf() < 0.6: halves(p, o, (o - pos).normalized() if o != pos else Vector3.RIGHT, 5 + R)
			else: shred(p, o, 6 + R)
		elif p.st < SWELL: var d = Vector2(p.x - pos.x, p.z - pos.z).length(); if d < rr: infect(p, links(), d * 0.05)
	if lv("burst") > 0: for i in 5 + 5 * lv("burst"): var g = Gib.new(); g.lump = randf_range(0.22, 0.4) + R * 0.06; g.mask = 0; g.p = pos + Vector3(0, R, 0); g.v = rv(6 + R * 1.6, 9); gibs.append(g)
	for a in arms: a.p = null
	tong.t = -1.0
func finish():
	fin = true; save.runs += 1; save.kg += kg; save.tot += kg; save.ate += kills; var best = kg > save.best; save.best = maxf(save.best, kg); store(); if fast: return
	var bg = save.get("big", {}); var hk = str(pi); var rec = tall > float(bg.get(hk, 0.0)); bg[hk] = maxf(tall, float(bg.get(hk, 0.0))); save.big = bg; store(); var at_ = pi; pi = home; mode = "den"; labor = 0.0; birth = 0.0; junk.clear(); lens.clear(); ps.clear(); gibs.clear(); offal.clear(); ropes.clear(); shards.clear(); pos = Vector3(0, 0, 3); R = 1.25; Rv = 0.2; R *= minf(1.3, grown()); vel = Vector3(); wob = 2; heap.visible = true; dn = 0; blood.wipe = true; junk.clear(); for q in pl.props: q.n.visible = Vector2(q.x, q.z - 3).length() > 4.6 + q.r
	var res = "%s tall. %s" % [mt(tall), ("%s is open" % Place.D[at_ + 1].n if opened else ("A new record" if rec else "Your best is " + mt(float(bg[hk])))) if goaln > 0 or at_ != home else "The goal is %s" % mt(GOAL[at_])]
	web.show_up(res); web.over = kills > 0; web.t2 = 0.0; web.got = [kills, kg, mt(tall), rec, Place.D[at_ + 1].n if opened else "", Place.D[at_].n, PART.map(func(q): return int(float(save.get("xp", {}).get(q, 0)) - float(xp0.get(q, 0)))), mt(GOAL[at_])]
	var ks = deeds.keys(); ks.sort_custom(func(x, y): return deeds[x] > deeds[y]); web.sheet = "%d people, %d limbs, %d wrecked, +%s.  " % [kills, lgot, wrecks, DB.fmt(kg)]; for q in ks.slice(0, 1): web.sheet += "%d %s" % [deeds[q], q]
	if depb > 0: web.sheet = RK[depb] + ".  " + web.sheet
	if blv() > blv0: web.sheet = "Body level %d. You now start %d%% bigger, for good.  +%s" % [blv(), roundi((grown() - 1.0) * 100), DB.fmt(kg)]
# ---------------------------------------------------------------- the loop
func _process(dt):
	if menu.panel.visible: return
	dt = minf(dt, 0.05); perf(dt); flash = maxf(0, flash - dt * 1.6); var sdt = dt
	lastst += dt
	var hold = stop >= 0.045 and lastst > 0.45 or holding; holding = false # only the big ones slow the world, and it eases in and out
	if hold and stop > 0: stop -= dt; holding = stop > 0; if not holding: lastst = 0.0; stop = 0.0
	else: stop = 0.0
	slo = lerpf(slo, 0.35 if holding else 1.0, 1.0 - exp((-38.0 if holding else -15.0) * dt)); sdt = dt * slo
	if mode == "run" and not fin and sdt > 0: sim(sdt)
	elif mode == "den":
		tt += dt; wob *= exp(-3.0 * dt); shake *= exp(-5.0 * dt); birth *= exp(-2.6 * dt); laugh = maxf(0.0, laugh - dt); var swell = 0.0
		for i in 14: bumps[i].w *= exp(-2.4 * dt)
		if labor > 0: labor -= dt; swell = clampf(1.0 - labor / 0.6, 0.0, 1.0); wob = 2.0 + 3.0 * swell; if randf() < dt * 14: bump(Vector3(randf_range(-1, 1), randf(), randf_range(-1, 1)).normalized(), 0.5 * swell)
		for p in ps: p.f += dt * 26.0; p.y = lerpf(p.y, R * 0.95, 1.0 - exp(-6.0 * dt))
		if labor <= 0 and swell > 0: deliver()
		innards(dt); flesh(dt); Rv = lerpf(Rv, R * (1.0 + 0.34 * swell * swell + 0.03 * sin(tt * 70.0) * swell), 1.0 - exp((-14.0 if labor > 0 else -5.0) * dt)); vel = Vector3(sin(tt * 0.7), 0, cos(tt * 0.5)) * 0.4; Q = Basis(Vector3.UP, dt * 0.25) * Q; fluids(dt)
	sfx.sick = stg; sfx.mad = lerpf(sfx.mad, 1.0 if mad > 0 and mode == "run" else 0.0, 1.0 - exp(-4.0 * dt)); sfx.mood(dt, 1.0 if panic and mode == "run" else 0.0, mode == "den"); blood.flush(dt); draw_world(dt); hud.queue_redraw()
func perf(_dt): # the screen runs at 60. hold that, and only then spend what is left on sharpness
	var us = Time.get_ticks_usec(); var fr = (us - lus) * 0.000001; lus = us; if fr > 0.25: return
	slow += 1 if fr > 0.0205 else 0; smooth += 1; fsum += fr
	if smooth < 60: return
	var v = get_viewport(); var bad = slow / float(smooth); fpsn = smooth / fsum; slow = 0; smooth = 0; fsum = 0.0
	if bad > 0.12:
		calm = 0; badn += 1; if badn < 2: return # one rough second is a hiccup, two is the phone
		badn = 0; if thrift < 3: thrift += 1; v.msaa_3d = Viewport.MSAA_2X; for o in pin: o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if thrift > 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		v.scaling_3d_scale = maxf(0.55, v.scaling_3d_scale - 0.06); top3d = minf(top3d, v.scaling_3d_scale + 0.03) # never climb back to where it stuttered: every change is a hitch of its own
	else:
		badn = 0; calm = calm + 1 if bad < 0.02 else 0
		if calm > 12 and v.scaling_3d_scale < top3d - 0.01: calm = 0; v.scaling_3d_scale = top3d
func sim(dt: float):
	if not fast: fetch(dt)
	tt += dt; odd = not odd; shake *= exp(-7 * dt); kick *= exp(-5 * dt); wob *= exp(-3.4 * dt); hintt -= dt; if comt > 0: comt -= dt; if comt <= 0: combo = 0; skn = 0
	if pkt > 0: pkt -= dt; if pkt <= 0: pkn = 0
	if chaint > 0: chaint -= dt; if chaint <= 0: chain = 0
	for i in 14: var b = bumps[i]; b.w *= exp(-3.2 * dt); bumps[i] = b
	if ending <= 0:
		surge *= exp(-1.1 * dt); lpop = maxf(0.0, lpop - dt * 5); if mad > 0: mad -= dt; if mad <= 0: sober()
		if panic or going: life -= dt * (1.0 if mad <= 0 else (0.0 if frn <= 2 else 0.75))
		if life < 6 and panic: beat -= dt; if beat <= 0: beat = 0.35 + life * 0.09; sfx.play("heart", 4); wob = maxf(wob, 0.9)
		if life <= 0: burst()
	else: ending -= dt; if ending <= 0: finish(); return
	wcd -= dt; depq -= dt; ldt = maxf(0.0, ldt - dt * 0.8); if depq < 0.0: dep = maxf(0.0, dep - dt * (0.22 + 0.13 * dep))
	R = girth(); Rv = lerpf(Rv, 0.01 if ending > 0 else R, 1.0 - exp((-22.0 if ending > 0 else -7.0) * dt))
	var sp = (3.5 + R * 0.95) * (1.0 + 0.035 * stg) * (1.0 + 0.12 * lv("slime")) * (1.0 + surge) * (1.32 if mad > 0 else 1.0); var want = Vector3(); if ending <= 0: var l = drag.length(); if l > 0.05: var k = minf(1.0, l); want = Vector3(drag.x, 0, drag.y) / l * sp * k
	vel = vel.lerp(want, 1.0 - exp((-10.5 if want.length() > vel.length() else -6.5) * dt)); var m = R * 0.9; pos.x = clampf(pos.x + vel.x * dt, -HX + m, HX - m); pos.z = clampf(pos.z + vel.z * dt, ZB + m, HZ - m)
	var v = vel.length(); if v > 0.05 and ending <= 0:
		Q = (Basis(Vector3(vel.z, 0, -vel.x) / v, v * dt / R * 0.5) * Q).orthonormalized(); trl += v * dt
		if trl > 0.45 + R * 0.28:
			trl = 0; splat(pos.x, pos.z, 1.1 + R * 1.5, 12 + randi() % 3, atan2(vel.z, vel.x), clampf(0.35 + kills * 0.02, 0.35, 0.7))
			if kills > 3 and randf() < 0.55: spill(pos - vel.normalized() * R * 0.9 + Vector3(0, 0.3, 0), rv(0.6, 0.6), 1 if randf() < 0.75 else 2, 0.9)
			if lv("slime") > 2: trail.append([pos.x, pos.z, 2.6, R * 0.8 + 0.3]); if trail.size() > 22: trail.pop_front()
	if panic and kills > 5 and ending <= 0: calt -= dt; if calt <= 0.0: lure()
	spawn -= dt
	if spawn <= 0 and ending <= 0:
		var n = pack(); spawn = (3.0 if rush else [13.0, 9.0, 8.0, 7.5, 7.5, 7.0][pi]) / n if panic else 1.0; var c = 0
		for p in ps: if p.st < LIVE: c += 1
		if c < n: person(true)
		if panic and c < n * 0.6: spawn *= 0.3 # eat faster than they come and they come faster: never an empty room
	laugh = maxf(0.0, laugh - dt); lcd -= dt
	if panic and ending <= 0 and lcd <= 0 and combo > 5: lcd = randf_range(5.0, 10.0); laugh = 1.0; sfx.play("giggle", -2, clampf(1.2 - R * 0.1, 0.7, 1.2))
	if pi < 5 and eatp and pi < int(save.get("out", 0)) and raw() > gorge * 1.12 and ending <= 0: onward(); return # only into places you have already earned
	if pi < 5 and raw() > gorge and ending <= 0 and mad <= 0: erupt()
	if pi == 5: city(dt)
	elif ex < EXR.size() and bulk() > r0 + EXR[ex] and ending <= 0: expand()
	if panic and not rush and life < 7.0 and mad <= 0 and ending <= 0: rush = true; note("Stampede", 1.6, Vector3(pos.x, R * 2.2 + 0.9, pos.z), 40); sfx.play("scream", 2); shake = maxf(shake, 0.4)
	if rush: for i in 3: var p = ps[randi() % ps.size()] if ps.size() else null; if p and p.st == FLEE and randf() < dt * 20: p.tx = clampf(pos.x + randf_range(-3, 3), -HX + 1.4, HX - 1.4); p.tz = clampf(pos.z + randf_range(-3, 3), ZB + 0.6, HZ - 1.4); p.t = 2.5
	wscale = lerpf(wscale, HX / Place.D[pi].hx, 1.0 - exp(-9 * dt)); wlow = lerpf(wlow, clampf(1.0 - (R - 0.9) * 0.42, 0.16, 1.0), 1.0 - exp(-3.0 * dt)); pl.shell.scale = Vector3(wscale, wlow / minf(S, 1.0), wscale); hunger(); rdy = maxf(0.0, rdy - dt); gaint -= dt
	if gain > 0 and gaint <= 0: gaint = 0.16; pops.append(["+" + DB.fmt(gain), 0.75, Vector3(pos.x + (1 if randf() < 0.5 else -1) * (R + randf_range(0.7, 1.2)), R * 0.9, pos.z + 0.3), 17 + mini(17, combo / 8)]); gain = 0.0
	if pops.size() > 12: pops.pop_front()
	for g in rings: g[2] += dt * 3.2
	rings = rings.filter(func(g): return g[2] < 1.0)
	innards(dt); furniture(dt); tide(dt); tiny(dt); if eatp: reach(dt); lick(dt)
	crowd(dt); flesh(dt); fluids(dt); measure(); gpop = maxf(0.0, gpop - dt)
func reach(dt: float):
	var re = R + 1.35 + 0.05 * lv("arms"); var cx = pos.x + vel.x * 0.09; var cz = pos.z + vel.z * 0.09
	for a in arms:
		a.cd -= dt; if a.p and (a.p.st != HELD and a.p.st != TUG and a.p.st != GRAPPLE): a.p = null; a.m = 0; a.mate = null
		if not a.p and a.cd <= 0 and ending <= 0:
			var b: P = null; var bd = re; var big: P = null
			for p in ps:
				if p.boss and (p.st < LIVE or p.st == GRAPPLE):
					if Vector2(p.x - cx, p.z - cz).length() < re + 0.4: big = p
				elif p.st < LIVE:
					var dx = p.x - cx; var dz = p.z - cz
					if absf(dx) < bd and absf(dz) < bd: var d = sqrt(dx * dx + dz * dz); if d < bd: bd = d; b = p
			if big and big.grips < 3 + save.runs / 12: b = big
			if not b: a.cd = 0.05
			if b:
				a.p = b; a.t = 0; a.from = a.tip; a.m = 1; fear(); sfx.play("whip", -8)
				if b.boss:
					if b.st != GRAPPLE: b.st = GRAPPLE; b.t = 0
					b.grips += 1
				else: b.st = HELD; b.t = 0
		if a.p:
			a.t += dt; var p = a.p; var d = Vector3(pos.x - p.x, 0, pos.z - p.z); var l = maxf(0.01, d.length()); d /= l
			if p.st == GRAPPLE: a.tip = a.from.lerp(Vector3(p.x, 1.5 * p.sc, p.z) + Vector3(sin(a.ph) * 0.35, cos(a.ph * 3) * 0.3, cos(a.ph) * 0.35), minf(1, a.t / 0.09)); continue
			if a.t < 0.085: a.tip = a.from.lerp(Vector3(p.x, 1.25, p.z), smoothstep(0, 1, a.t / 0.085)); continue
			if a.m == 1:
				a.m = 2; p.f = randf() * 9; spray(Vector3(p.x, 1.25, p.z), 5, 1.4); if randf() < 0.45: sfx.play("scream", -5)
				if arms.size() > 1 and (mad > 0 or randf() < [0.10, 0.22, 0.52, 0.65][lv("hooks")]): for b in arms: if b != a and not b.p and b.cd <= 0.12: p.st = TUG; p.t = 0; p.step = 0; p.fin = stg if randf() < 0.45 else randi() % (stg + 1); p.fin = mini(p.fin, 5); star(p, Vector3(p.x, 0, p.z)); a.m = 3; a.mate = b; b.p = p; b.m = 4; b.t = 0; b.from = b.tip; break
			if stg >= 1 and p.me < 0.16 * stg: p.me = minf(0.16 * stg, p.me + dt * 2.6)
			if p.st == TUG:
				if a.m == 3:
					p.t += dt; var k = clampf(p.t / [0.56, 0.62, 0.62, 0.66, 0.66, 0.66][p.fin], 0, 1); var g = pos + -d * (R + 0.85); p.x = lerpf(p.x, g.x, 1.0 - exp(-12 * dt)); p.z = lerpf(p.z, g.z, 1.0 - exp(-12 * dt)); p.y = lerpf(p.y, R * 0.9 + 0.75, 1.0 - exp(-11 * dt)); p.px = 1.0 + 0.34 * k * k; var ax = Vector3(-d.z, 0, d.x); p.d = ax; var hl = 0.82 * p.sc * p.px; var c = Vector3(p.x, p.y, p.z); a.tip = c + ax * hl; a.mate.tip = c - ax * hl; p.bl = maxf(p.bl, k * 0.5); if randf() < dt * 40: spray(c, 2, 1.2)
					torture(p, k, c, ax, dt)
					if k >= 1:
						p.b = Basis(ax.cross(Vector3.UP), ax, Vector3.UP).orthonormalized(); eat(p); p.st = DEAD; deed(FINN[p.fin], c)
						finisher(p, c, ax)
						sfx.play("rip", 3); sfx.play("crunch", 0); shake = minf(0.4, shake + 0.13); kick = maxf(kick, 0.3); stop = maxf(stop, 0.018); buzz(22); if randf() < 0.35: onlens(1)
						for q in [a, a.mate]: q.p = null; q.m = 0; q.cd = 0.34
						a.mate = null
				continue
			var fight = a.t < 0.36 and mad <= 0.0 and not fast; var s = ((7.0 + (a.t - 0.085) * 34.0) if not fight else 1.1 + 2.2 * maxf(0.0, sin(a.t * 38.0))) * dt; if fight and randf() < dt * 14: spray(Vector3(p.x, p.y + 1.25 * p.sc, p.z), 3, 1.5) # hauled off their feet, clawing at the hand that has them
			if p.n == 0 and l < R + 0.9: p.n = 1; if randf() < (0.8 if lv("hooks") > 0 else 0.5): limb(p, Vector3(p.x, p.y + 1.2, p.z), d)
			p.x += d.x * minf(s, l); p.z += d.z * minf(s, l); p.y = lerpf(p.y, 0.55 + 0.10 * sin(a.t * 41.0) if fight else maxf(0.35, R * 0.95 - 0.6), 1.0 - exp(-(16.0 if fight else 8.0) * dt)); p.a = atan2(-d.x, -d.z); a.tip = Vector3(p.x, p.y + 1.15, p.z)
			if l < R * 0.78 + 0.25: a.p = null; a.m = 0; a.cd = 0.50 * pow(0.92, lv("arms")) * (0.3 if mad > 0 else 1.0); swallow(p)
func torture(p: P, k: float, c: Vector3, ax: Vector3, dt: float): # what happens on the way to the end
	match p.fin:
		1: p.me = maxf(p.me, k * 1.02); p.bl = 0.7; if p.step < int(k * 4): p.step += 1; sfx.play("rip", -2, 0.8); spray(c + ax * (0.5 - k), 14, 2.0)
		2: p.px = 1.0 + 0.12 * k; if k > 0.5 and p.step == 0: p.step = 1; sfx.play("crunch", 3, 0.7); spray(c + ax * 0.62, 26, 1.6, ax * 3.0); shake = maxf(shake, 0.25)
		3: # one after another
			var ls = [AL, LR, AR, LL]; if p.step < mini(4, int(k * 5.0)):
				var m: int = ls[p.step]; p.step += 1; if p.mask & m: var s = 1.0 if m == AL or m == LL else -1.0; var o = c + ax * (0.45 if m < 16 else -0.35); p.b = Basis(ax.cross(Vector3.UP), ax, Vector3.UP).orthonormalized(); chunk(p, m, 0, o, (Vector3.UP * 0.5 + ax.cross(Vector3.UP) * s).normalized() * 5.5 + Vector3(0, 2, 0), 0.2); p.mask &= ~m; spray(o, 30, 1.8, ax.cross(Vector3.UP) * s * 3.0); sfx.play("rip", 1, 0.85 - 0.06 * p.step); sfx.play("crunch", 0, 0.8); shake = maxf(shake, 0.25); buzz(18)
		4: p.px = 1.0 + 0.10 * k; p.me = maxf(p.me, k * 0.55); p.bl = maxf(p.bl, k * 0.9); if randf() < dt * 90 * k: spray(c + ax * randf_range(-0.6, 0.6), 9, 2.4, Vector3(0, -1.5, 0), 1.0); if p.step < int(k * 5): p.step += 1; sfx.play("crunch", -2 + k * 3, 0.9 - 0.08 * p.step)
		5: p.px = 1.0 - 0.25 * k; p.sw = 0.9 * k * k; p.me = maxf(p.me, k * 1.15); if p.step < int(k * 3): p.step += 1; sfx.play("squelch", 2, 0.6); spray(c, 18, 2.6)
func finisher(p: P, c: Vector3, ax: Vector3):
	shake = maxf(shake, 0.3); match p.fin:
		1: # the skin goes one way, the person goes the other
			var sk = chunk(p, 63, 0, c, ax * 5.0 + Vector3(0, 3.0, 0), 0.0); sk.flat = 0.16; sk.cy = 0.95; sk.me = 0.12; var q = chunk(p, 63, 0, c, -ax * 2.4 + Vector3(0, 1.6, 0), 0.98); q.cy = 0.95; for i in 3: rope(sk, q, 0.03, 2.2)
			spray(c, 60, 3.4); splat(c.x, c.z, 2.6, 4 + randi() % 4)
		2: # head and spine in one pull
			var hd = chunk(p, HEAD, 0, c + ax * 0.7, ax * 5.5 + Vector3(0, 4.2, 0), 0.25); var bd = chunk(p, p.mask & ~HEAD, 0, c - ax * 0.2, -ax * 1.6 + Vector3(0, 1.2, 0), 0.3); bd.cy = 0.95; rope(hd, bd, 0.075, 1.5); rope(hd, bd, 0.03, 2.4)
			if not fast: for i in 9: junk.append([c + ax * (0.65 - i * 0.09), ax * (5.2 - i * 0.35) + Vector3(randf_range(-0.4, 0.4), 4.0 - i * 0.15, randf_range(-0.4, 0.4)), Basis(ax.cross(Vector3.UP).normalized(), ax, Vector3.UP).orthonormalized(), Vector3(0.10, 0.055, 0.09), Color(0.80, 0.70, 0.52), 0.0])
			spray(c + ax * 0.6, 80, 2.4, ax * 3.5, 6.0); splat(c.x + ax.x, c.z + ax.z, 3.2, 8 + randi() % 4, atan2(ax.z, ax.x))
		3: var t = chunk(p, p.mask, 0, c, Vector3(0, 4.5, 0) + rv(1.5, 1), 0.4); t.cy = 1.2; t.w = 16; spray(c, 70, 3.8, Vector3.ZERO, 5.0); splat(c.x, c.z, 3.0, 4 + randi() % 4)
		4: # wrung dry, then thrown away
			for s in [-1, 1]: splat(c.x, c.z, 3.4, 8 + randi() % 4, atan2(ax.z * s, ax.x * s))
			halves(p, c, ax, 5.0); spray(c, 90, 2.8, Vector3(0, -2, 0), 2.0); splat(c.x, c.z, 3.0, randi() % 4)
		5: p.sw = 0; shred(p, c, 5.5); spray(c, 90, 5.5, Vector3.ZERO, 6.0); splat(c.x, c.z, 4.2, 4 + randi() % 4); if not fast: for i in 3: var a = chunk(p, TORSO, 0, c, rv(4, 5), 1.0); var b2 = chunk(p, HEAD, 0, c, rv(5, 6), 0.9); rope(a, b2, 0.055, 3.2)
		_:
			if lv("hooks") >= 3: shred(p, c, 4.6)
			else: halves(p, c, ax, 3.6)
func lick(dt: float):
	var l = lv("tongue"); if l == 0 or ending > 0: return
	if tong.t < 0:
		tong.cd -= dt
		if tong.cd <= 0 and panic:
			var best = -1.0
			for i in 10:
				var a = i / 10.0 * TAU + randf() * 0.3; var d = Vector3(cos(a), 0, sin(a)); var c = 0.0
				for p in ps: if p.st < LIVE and not p.boss: var r = Vector3(p.x - pos.x, 0, p.z - pos.z); var f = r.dot(d); if f > R and f < R + 7.5 and (r - d * f).length() < 0.8: c += 1
				if c > best: best = c; tong.dir = d
			if best < 1: tong.cd = 0.5; return
			tong.t = 0.0; tong.len = R + 7.5; tong.got = []; sfx.play("whip", 0, 0.6); sfx.play("squelch", 0, 0.7)
	else:
		tong.t += dt; var out = clampf(tong.t / 0.16, 0, 1); var back = clampf((tong.t - 0.22) / 0.42, 0, 1); var e = (out - back * back) * tong.len; tong.tip = pos + tong.dir * maxf(R * 0.7, e) + Vector3(0, 0.9 + 0.3 * sin(tt * 30) * (1 - out), 0)
		if back <= 0:
			for p in ps: if tong.got.size() < 1 + 2 * l and p.st < LIVE and not p.boss: var r = Vector3(p.x - pos.x, 0, p.z - pos.z); var f = r.dot(tong.dir); if f > 0 and f < e + 0.3 and (r - tong.dir * f).length() < 0.85: p.st = LICKED; p.t = 0; p.dg = f; tong.got.append(p); p.bl = 0.25; sfx.play("scream", -2); spray(Vector3(p.x, 1, p.z), 6, 1.5)
		else:
			var i = 0
			for p in tong.got: if p.st == LICKED: var f = minf(p.dg, e - i * 0.35); i += 1; var o = pos + tong.dir * f; p.x = o.x + tong.dir.z * sin(i * 2.0) * 0.25; p.z = o.z - tong.dir.x * sin(i * 2.0) * 0.25; p.y = lerpf(p.y, 0.25, 0.3); p.a = atan2(-tong.dir.x, -tong.dir.z); if f < R * 0.85: p.y = 0.3; swallow(p)
		if back >= 1: tong.t = -1.0; tong.cd = maxf(1.6, 5.5 - 0.8 * l)
func crowd(dt: float):
	pops_left = 4; bites = 5; dies = 3; count(); gx.fill(-1); gn.resize(ps.size()); for i in ps.size(): var p = ps[i]; if p.st < LIVE: var c = int((p.x + 36.5) * 1.2) + GW * int((p.z + 36.5) * 1.2); gn[i] = gx[c]; gx[c] = i
	var k = 1.0 - exp(-6.5 * dt); var kt = 1.0 - exp(-8 * dt); var px = pos.x; var pz = pos.z; var touch = R * 0.86 + 0.18; var hk = R + 3.2; var fast_p = 2.6 + minf(1.3, R * 0.26); var alarm = R + 4.0 + tt * 0.6; var wx0 = look.x - cdist * 0.36 - 3.0; var wx1 = look.x + cdist * 0.36 + 3.0; var wz0 = look.z - cdist * 1.1 - 3.0; var wz1 = look.z + cdist * 0.52 + 3.0; if fast: wx0 = -99.0; wx1 = 99.0; wz0 = -99.0; wz1 = 99.0
	for i in ps.size():
		var p = ps[i]; p.f += dt; var dx = p.x - px; var dz = p.z - pz; var away = p.st < DOWN and (p.x < wx0 or p.x > wx1 or p.z < wz0 or p.z > wz1) # nobody is looking: every other frame, twice as far
		if away and odd != (i % 2 == 0): continue
		var d = sqrt(dx * dx + dz * dz) + 0.001; var mv = dt * (2.0 if away else 1.0)
		if p.st < LIVE:
			var vx = 0.0; var vz = 0.0; if absf(p.y) > 0.001: p.y *= 1 - k
			match p.st:
				DANCE:
					if pi != 2:
						var ex = p.tx - p.x; var ez = p.tz - p.z; var l = sqrt(ex * ex + ez * ez) + 0.001; vx = ex / l * 1.15 * p.sp; vz = ez / l * 1.15 * p.sp; if l < 0.7 or randf() < dt * 0.1: p.tx = randf_range(-HX + 1.4, HX - 1.4); p.tz = randf_range(ZB + 0.6, HZ - 1.4)
					if panic: if (d < alarm and randf() < dt * 5) or randf() < dt * 0.3: p.st = FLEE; if randf() < 0.5: sfx.play("scream", -7 - d * 0.5)
				FLEE:
					p.actt -= dt; if p.actt < 0.0: p.actt = randf_range(0.9, 2.8); p.act = [4, 4, 5, 5, 6, 7][randi() % 6]; if randf() < 0.10 and d < R + 7.0 and p.gun == 0 and not p.boss: fall(p, randf_range(0.5, 0.9)); p.vx *= 0.8; p.vz *= 0.8 # they go over their own feet
					var s = fast_p * p.sp; p.t -= dt; var ex = p.tx - p.x; var ez = p.tz - p.z; var l = sqrt(ex * ex + ez * ez) + 0.001; if p.t < 0 or l < 0.7: p.t = randf_range(1.4, 4); p.tx = randf_range(-HX + 1.4, HX - 1.4); p.tz = randf_range(ZB + 0.6, HZ - 1.4)
					if p.boss: ex = -dx; ez = -dz; l = d # he comes for you
					if p.gun > 0:
						p.hud = 0; p.wait -= dt; var keep = R + 5.5; var side = 1.0 if p.tw > 3.0 else -1.0; l = d; ex = dx * (1.0 if d < keep else -1.0) + dz * 0.7 * side; ez = dz * (1.0 if d < keep else -1.0) - dx * 0.7 * side
						if p.take > 0:
							s = 0.0; p.take -= dt; if p.gun == 1 and p.take > 0.4: var tg = Vector2(px + vel.x * 0.25 - p.x, pz + vel.z * 0.25 - p.z).normalized(); p.gx = tg.x; p.gz = tg.y
							if p.take <= 0: fire(p); p.wait = randf_range(2.6, 4.2)
						elif p.wait <= 0 and d < keep + 5.0 and ending <= 0: p.take = 1.05 if p.gun == 1 else 1.25; p.gx = px + vel.x * 0.55; p.gz = pz + vel.z * 0.55; sfx.play("tick", 4, 1.5)
					if p.hud > 0: p.hud -= dt; p.t = 1.0; if l < 0.8: s = 0.25
					vx = ex / l * s; vz = ez / l * s; if d < (hk if p.hud <= 0 else R + 1.0) and not p.boss and p.gun == 0: var q = minf(1, (1 - d / hk) * 1.5); vx = lerpf(vx, dx / d * s * 1.06, q); vz = lerpf(vz, dz / d * s * 1.06, q)
				DOWN:
					p.t -= dt; p.vx *= exp(-4 * dt); p.vz *= exp(-4 * dt); vx = p.vx; vz = p.vz; if p.t < 0: p.st = FLEE
					if p.mask & 48 != 48 and p.t > 0: vx += dx / d * 0.7; vz += dz / d * 0.7; p.a = lerp_angle(p.a, atan2(dx, dz), kt * 0.3) # no legs: they drag themselves
				FEAR:
					p.t -= dt; p.dg -= dt
					if p.t < 0 and not (p.n == 1 and p.dg < 0): p.st = FLEE
					elif p.n == 1 and p.dg < 0 and dies > 0: dies -= 1; p.n = 0; p.mask &= ~HEAD; p.st = DEAD; eat(p); var o = Vector3(p.x, 1.62, p.z); deed("head popped", o); spray(o, 34, 2.2, Vector3.ZERO, 5.2); splat(p.x, p.z, 1.5); sfx.play("pop", -1, 1.3); var g = chunk(p, 63 & ~HEAD, 0, Vector3(p.x, 0.95, p.z), Vector3(randf_range(-1, 1), 1.2, randf_range(-1, 1))); g.w = 3; g.cy = 0.95; continue
			if p.lure > 0.0 and p.st == FLEE: # they know that voice
				p.lure -= dt; var go = 0.0 if p.lure > 4.1 else 2.1; vx = -dx / d * go; vz = -dz / d * go; p.a = lerp_angle(p.a, atan2(-dx, -dz), kt)
			if odd == (i % 2 == 0): # neighbours: half the crowd each frame
				var c = int((p.x + 36.5) * 1.2) + GW * int((p.z + 36.5) * 1.2); p.dg = 0.0 if p.st < DOWN else p.dg; var sx = 0.0; var sz = 0.0
				for o in [c, c - 1, c + 1, c - GW, c + GW]:
					if o < 0 or o >= GW * GW: continue
					var j = gx[o]
					while j >= 0:
						if j != i: var q = ps[j]; var ax = p.x - q.x; var az = p.z - q.z; var e = ax * ax + az * az; if e < 0.27 and e > 0.0001: e = sqrt(e); var w = (0.52 - e) * 13 / e; sx += ax * w; sz += az * w
						j = gn[j]
				p.sx = sx; p.sz = sz
			vx += p.sx * 0.6; vz += p.sz * 0.6
			var wx = HX - 1.5 - absf(p.x); if wx < 0 and vx * p.x > 0: vx *= maxf(0.0, 1.0 + wx); vz += (2.4 if (vz > 0 if absf(vz) > 0.3 else p.z < 0) else -2.4) * minf(1.0, -wx)
			var wz = minf(HZ - 1.5 - p.z, p.z - ZB - 1.2); if wz < 0 and vz * (p.z - (HZ + ZB) * 0.5) > 0: vz *= maxf(0.0, 1.0 + wz); vx += (2.4 if (vx > 0 if absf(vx) > 0.3 else p.x < 0) else -2.4) * minf(1.0, -wz)
			var pc = pg[int((p.x + 36.5) * 1.2) + GW * int((p.z + 36.5) * 1.2)]
			if pc >= 0 and pc < pl.props.size(): var q = pl.props[pc]; var ax = p.x - q.x; var az = p.z - q.z; var rr = q.r + 0.25; var e = ax * ax + az * az; if e < rr * rr: e = sqrt(e) + 0.001; p.x = q.x + ax / e * rr; p.z = q.z + az / e * rr; vx += -az / e * 1.6; vz += ax / e * 1.6
			if trail.size() and p.st == FLEE: for t in trail: if absf(p.x - t[0]) < t[3] and absf(p.z - t[1]) < t[3] and randf() < dt * 5: fall(p, 0.95); break
			if pools.size() and not p.boss: for t in pools: if absf(p.x - t[0]) < t[2] and absf(p.z - t[1]) < t[2]: p.st = ACID; p.t = 0; p.step = 0; sfx.play("scream", -4); break
			var ox = p.x; var oz = p.z; p.vx = lerpf(p.vx, vx, k); p.vz = lerpf(p.vz, vz, k); p.x = clampf(p.x + p.vx * mv, -HX + 0.35, HX - 0.35); p.z = clampf(p.z + p.vz * mv, ZB, HZ - 0.35); var gone = sqrt((p.x - ox) * (p.x - ox) + (p.z - oz) * (p.z - oz))
			if (p.st == FLEE or (pi != 2 and p.st == DANCE)) and (gone > 0.35 * dt or p.take > 0): p.a = lerp_angle(p.a, atan2(p.x - ox, p.z - oz) if p.take <= 0 else atan2(-dx, -dz), kt)
			# feet follow the ground actually covered, so they never skate or jump
			var want := 1.0
			if p.lure > 0.0: want = clampf(gone / dt / (stride_w[p.k] * p.sc), 0.05, 1.8)
			elif p.st == FLEE: want = clampf(gone / dt / (stride_r[p.k] * p.sc), 0.7, 2.3)
			elif p.st == DANCE: want = 0.55 if pi == 2 else clampf(gone / dt / (stride_w[p.k] * p.sc), 0.35, 1.5)
			p.rate = lerpf(p.rate, want, 1.0 - exp(-7 * dt)); p.ph = fposmod(p.ph + p.rate * dt, 1.0)
			if not eatp: # giants. keep them out of the light, and out from under the camera
				if p.z > pos.z and dz < 4.5 and absf(dx) < 1.5: p.x += (1.0 if dx > 0 else -1.0) * dt * 2.2
				if d < R + 0.26 * p.sc and p.st < DOWN and ending <= 0: underfoot(p, d)
			elif d < touch and ending <= 0:
				if bites > 0: bites -= 1; fear(); swallow(p)
			elif panic and eatp and not fast and d < touch + 0.45 + R * 0.12 and vel.length() > 2.0 and p.st != DOWN and not p.boss and p.gun == 0 and p.mask & 60 == 60 and ending <= 0 and randf() < dt * 5: maim(p)
			if p.mask & 60 != 60 and randf() < dt * 16: drop(Vector3(p.x, 0.3 if p.st == DOWN else 1.2, p.z), rv(1.3, 2.4), randf_range(0.02, 0.045) * gsz()); if randf() < 0.3: splat(p.x, p.z, randf_range(0.7, 1.1), 12 + randi() % 3, -p.a + PI / 2, 0.8)
			continue
		match p.st:
			WAIST: waist(p, dt)
			LEGS: # nothing above the belt, still trying to get away
				p.t += dt; var go = (1.9 if p.n == 1 else 0.25) * (1.0 - smoothstep(0.9, 1.3, p.t)); p.x = clampf(p.x + sin(p.a) * go * dt, -HX + 0.4, HX - 0.4); p.z = clampf(p.z + cos(p.a) * go * dt, ZB, HZ - 0.4); p.ph = fposmod(p.ph + dt * 1.35 * (1.0 - smoothstep(0.9, 1.3, p.t)), 1.0)
				if randf() < dt * 60 * (1.0 if fmod(p.t, 0.34) < 0.15 else 0.18): drop(Vector3(p.x, 1.0 * p.sc, p.z), rv(0.7, 3.6), randf_range(0.03, 0.07) * gsz())
				if randf() < dt * 8: splat(p.x, p.z, randf_range(0.6, 1.0), 12 + randi() % 3, -p.a + PI / 2, 0.8)
				if p.t > 1.62 or (d < touch and p.t > 0.15): p.b = Basis(Vector3.UP, p.a) * Basis(Vector3.RIGHT, 1.3 * clampf((p.t - 1.25) / 0.37, 0.0, 1.0)); var lg = chunk(p, 49, -1.06, Vector3(p.x, 0.35, p.z), Vector3(sin(p.a) * 0.6, 0.2, cos(p.a) * 0.6)); lg.w = 0.6; p.st = DEAD
			STUCK: p.t += dt; var q = p.t / p.dg; p.me = clampf(q * 1.55 - 0.1, p.me, 1.15); p.bl = minf(0.72, p.bl + dt * 0.35); if q >= 1: p.st = DEAD; bump(Q * p.d, 0.30); wob = minf(1.6, wob + 0.35); spray(p.o, 8, 1.6, (Q * p.d) * 1.5); sfx.play("gulp", -7)
			CHEW:
				p.t += dt; var b = int(p.t / 0.17); if b > p.n:
					p.n = b; var o = p.o; var dr2 = mdir(p.slot); spray(o, 34, 2.6, dr2 * 2.6, 3.2); splat(o.x + dr2.x * 0.5, o.z + dr2.z * 0.5, randf_range(1.0, 1.6)); sfx.play("crunch", 0, 0.9); sfx.play("squelch", -5); shake = minf(0.3, shake + 0.045); bump(dr2, -0.22); p.bl = minf(1, p.bl + 0.3); buzz(10)
					match b:
						1: for m in [LL, LR]: if p.mask & m: chunk(p, m, 0, o, dr2 * 3 + rv(2, 3)); p.mask &= ~m
						2:
							p.cut = 1.08; var g = chunk(p, TORSO, -1.08, o, dr2 * 2.4 + rv(1.6, 2.5), 0.4)
							for j in 2: rope(g, chunk(p, AL if j else AR, 0, o, dr2 * 3 + rv(2.5, 3)), 0.03, 1.6)
							p.mask &= ~(AL | AR)
						3: p.mask = HEAD; p.cut = 0; chunk(p, TORSO, 1.08, o, dr2 * 2.6 + rv(2, 3), 0.7)
						_: chunk(p, HEAD, 0, o, dr2 * 4.4 + Vector3(0, 3.4, 0)); p.st = DEAD
			SPIKED:
				p.t += dt; p.bl = minf(1, p.bl + dt * 0.08); if p.t > 6: p.me = minf(0.55, p.me + dt * 0.04)
				if randf() < dt * 1.6: drop(p.o, Vector3(0, 0, 0), 0.03)
			SWELL:
				p.t += dt * ((0.72 if p.t < 1.35 else 0.36) if p == staro else 1.0 if p.n == 0 else 1.3); var q = clampf(p.t / 1.35, 0, 1); p.sw = 0.04 + 0.22 * smoothstep(0.18, 0.28, q) + 0.26 * smoothstep(0.40, 0.48, q) + 0.52 * smoothstep(0.60, 0.95, q) + (0.012 + 0.035 * q) * sin(p.t * (22.0 + 34.0 * q)) * (0.0 if q > 0.94 else 1.0); if p.t > 1.35: p.sw = 2.0 + minf(1.0, 0.75 * smoothstep(0.0, 0.05, p.t - 1.35) + 0.25 * smoothstep(0.16, 0.30, p.t - 1.35)); p.bl = maxf(p.bl, q * 0.25); p.me = maxf(p.me, q * 0.3); p.a = lerp_angle(p.a, 0.5 * sin(p.tw), 1.0 - exp(-9.0 * dt)) + sin(p.t * 31.0) * dt * 3.0
				if randf() < dt * (16.0 + 40.0 * q): drop(Vector3(p.x, 1.55, p.z), Vector3(sin(p.a) * 2.4, randf_range(0.6, 2.2), cos(p.a) * 2.4) + rv(0.6, 0.6), randf_range(0.025, 0.06) * gsz(), 1 if randf() < 0.7 else 0) # it comes out of their mouth first
				if staro == null and p.t > 0.05 and p.t < 0.7 and (starc or scd < -3.0): star(p, Vector3(p.x, 0, p.z))
				if p.step == 0 and p.t > 1.35: p.step = 1; spill(Vector3(p.x + sin(p.a) * 0.3, 1.0, p.z + cos(p.a) * 0.3), Vector3(sin(p.a) * 1.6, 1.2, cos(p.a) * 1.6), 1, 1.1); p.bl = maxf(p.bl, 0.55); sfx.play("squelch", 1, 0.55); splat(p.x, p.z, 1.5, 4 + randi() % 4, -99.0, 0.9, true)
				if d < touch and p.t > 0.1 and p != staro: p.t = maxf(p.t, 1.35) # roll into one and it goes off on you
				if p.step == 1 and p.t > 1.55: p.step = 2; spill(Vector3(p.x + sin(p.a) * 0.3, 0.95, p.z + cos(p.a) * 0.3), Vector3(sin(p.a) * 1.1, 0.6, cos(p.a) * 1.1), 2, 1.1); spray(Vector3(p.x, 1.0, p.z), 14, 1.6, Vector3(sin(p.a) * 2.0, 0.6, cos(p.a) * 2.0), 1.2); sfx.play("rip", 1, 0.8)
				if p.t > 1.78 and pops_left > 0: pops_left -= 1; burstp(p)
			ACID:
				p.t += dt; p.sw = 0.32 + 0.12 * sin(p.t * 14.0); if p.step == 0 and p.me > 0.9: p.step = 1; limb(p, Vector3(p.x, 1.1, p.z), Vector3(sin(p.a), 0, cos(p.a)))
				if randf() < dt * 5: splat(p.x, p.z, randf_range(0.8, 1.5), 4 + randi() % 4, -99.0, 0.8, randf() < 0.6)
				p.me = minf(1.9, p.me + dt * (0.75 + 0.25 * lv("pool"))); p.bl = minf(0.8, p.bl + dt * 0.5); p.x += sin(p.a) * 0.35 * dt; p.z += cos(p.a) * 0.35 * dt; if randf() < dt * 34: drop(Vector3(p.x, randf_range(0.6, 1.6), p.z), rv(0.8, 1.0), randf_range(0.03, 0.06) * gsz(), 1 if randf() < 0.55 else 0)
				if p.me >= 1.85 and dies > 0: dies -= 1; p.st = DEAD; eat(p); deed("melted down", Vector3(p.x, 0.7, p.z)); shred(p, Vector3(p.x, 0.7, p.z), 1.4); sfx.play("squelch", 0, 0.8)
			GRAPPLE:
				p.t += dt; p.a = atan2(-dx, -dz); var need = 3 + save.runs / 12; p.x += dx / d * dt * (1.5 - 0.45 * p.grips); p.z += dz / d * dt * (1.5 - 0.45 * p.grips); p.x = clampf(p.x, -HX + 0.5, HX - 0.5); p.z = clampf(p.z, ZB, HZ - 0.5)
				if p.grips >= need or bulk() > 2.1:
					if p.t > 0.5: var o = Vector3(p.x, 1.6, p.z); eat(p); deed("dismembered", o); p.st = DEAD; p.b = Basis(Vector3.UP, p.a); shred(p, o, 6); shred(p, o, 4); onlens(3); sfx.play("rip", 4); sfx.play("crunch", 3); shake = 0.6; kick = 0.8; for a in arms: if a.p == p: a.p = null; a.m = 0; a.cd = 0.4
				elif p.t > 1.5: p.st = FLEE; shove(p); p.grips = 0; p.t = 1.5; for a in arms: if a.p == p: a.p = null; a.m = 0; a.cd = 1.1
	var w = 0; for p in ps: if p.st != DEAD: ps[w] = p; w += 1
	ps.resize(w)
func grind(p: P, d: Vector3): # pinned by the feet under your edge, face up, and you keep coming
	ngr += 1; var vd_ = vel.normalized(); var o = (d + vd_ * 0.9).normalized(); if staro == null and scd <= 0.0: o = (o * 0.6 + Vector3(0.35 * signf(d.x), 0, 1.0)).normalized()
	var g = chunk(p, p.mask, 0, Vector3(p.x, 0.15, p.z), Vector3.ZERO, 0.0); g.on = true; g.mush = 0.0; g.gd = o; g.cy = 0.92; g.me = p.me; g.b = Basis(o.cross(Vector3.UP).normalized(), o, Vector3.UP).orthonormalized(); p.st = DEAD; if p.mask & 63 == 63 and p.me < 0.45: star(g, g.p)
	sfx.play("crunch", 1, 0.8); if randf() < 0.6: sfx.play("scream", -3)
func grinding(g: Gib, dt: float):
	var was = g.mush; var hard = ((0.62 if g.mush < 0.24 or g.mush > 0.64 else 0.27) if g == staro and g.mush > 0.10 else 0.17 if g == staro else 1.0) * (0.42 if (g.mush > 0.20 and g.mush < 0.27) or (g.mush > 0.42 and g.mush < 0.49) or (g.mush > 0.60 and g.mush < 0.66) else 1.35); g.mush = minf(1.0, g.mush + dt * hard); var k = g.mush # hips, ribs and skull hold for a moment. then they do not
	if k < 0.80: var ln = 0.92 * g.sc * gsz() * grow(g); g.p = Vector3(pos.x, 0.15, pos.z) + g.gd * (R * (0.95 if g == staro else 0.80) + ln * (1.0 - (0.75 if g == staro else 1.15) * k)); g.p.x = clampf(g.p.x, -HX, HX); g.p.z = clampf(g.p.z, ZB, HZ); if randf() < dt * 30: splat(g.p.x, g.p.z, randf_range(0.9, 1.5), 4 + randi() % 4)
	var fr = g.p + g.gd * (k * 2.35 - 0.92) * g.sc * gsz() * grow(g); var sd = Vector3(g.gd.z, 0, -g.gd.x)
	if g.step == 0 and k > 0.16: g.step = 1; sfx.play("crunch", 3, 0.75); for s in [-1, 1]: spray(fr, 12, 1.4, sd * s * 3.4 + Vector3(0, 0.8, 0), 1.0)
	elif g.step == 1 and k > 0.38: g.step = 2; sfx.play("mash", 2, 0.8); for s in [-1, 1]: spray(fr, 16, 1.6, sd * s * 4.2 + Vector3(0, 1.0, 0), 1.2); spill(fr + Vector3(0, 0.2, 0), sd * s * randf_range(1.6, 2.8) + g.gd * 1.2 + Vector3(0, 1.4, 0), 1 if s > 0 or g == staro else 2, 1.7 if g == staro else 1.0)
	elif g.step == 2 and k > 0.54: g.step = 3; sfx.play("crunch", 4, 0.62); splat(fr.x, fr.z, 2.0, randi() % 4); if randf() < 0.6: spill(fr + Vector3(0, 0.2, 0), g.gd * 1.6 + Vector3(0, 1.6, 0), 0, 1.0)
	elif g.step == 3 and k > 0.68: # and then the head goes
		g.step = 4; sfx.play("pop", 3, 0.7); sfx.play("squelch", 3, 0.7); spray(fr + Vector3(0, 0.15, 0), 40, 3.0, g.gd * 3.4 + Vector3(0, 1.6, 0), 2.6); splat(fr.x, fr.z, 2.4, 8 + randi() % 4, atan2(g.gd.z, g.gd.x)); for i in 3: drop(fr, g.gd * 3.0 + rv(1.6, 3.0), randf_range(0.05, 0.09) * gsz()); shake = minf(0.35, shake + 0.09); stop = maxf(stop, 0.012); buzz(28); if g == staro: stop = maxf(stop, 0.045); closeup(fr); spray(fr + Vector3(0, 0.3, 0), 50, 4.0, g.gd * 2.0 + Vector3(0, 3.0, 0), 3.4)
	if was < 1.0 and k >= 1.0: g.t = 0.0; for i in 2: splat(g.p.x, g.p.z, randf_range(1.5, 2.2), 4 + randi() % 4)
	if g.t > 12.0: g.p.y -= dt * 0.03; if g.p.y < 0.0: g.dead = true
var ngr := 0
var staro = null; var starl := 0.0; var stark := 0.0; var scd := 0.0; var starp := Vector3(); var starw := Vector3(); var starx := 1.0; var starc := true; var staror := Vector3() # the one death you are meant to watch
func star(o, at: Vector3) -> bool: # bigger, lit, with room round it. never two at once, and always on the side you can see
	if staro != null or scd > 0.0 or fast or thrift >= 3 or mode != "run" or at.z < pos.z - R * 0.4 or Vector2(at.x - pos.x, at.z - pos.z).length() > R + 5.0 or absf(at.x - pos.x) > R * 1.9 + 0.9: return false
	if o is P and (o.mask & 15 != 15 or o.me > 0.35 or not (starc or scd < -3.0)): return false # crushed and torn take turns
	staro = o; starc = not o is P; starl = 4.2; o.me = 0.0
	if o is P: o.bl = 0.0 # you have to see who it is first
	starp = at; starw = pos; starx = 1.0 if at.x > pos.x else -1.0; scd = maxf(1.1, 2.6 - 0.25 * stg); sfx.play("scream", 3, 0.8); return true
func grow(o) -> float: return lerpf(1.0, (1.0 + clampf((R - 0.5) * 1.0, 0.25, 1.15)) * maxf(1.0, 0.48 / maxf(0.2, o.sc)), smoothstep(0.0, 1.0, stark)) if o == staro and o != null else 1.0
func starlight(dt: float):
	if staro == null: scd -= dt; stark = maxf(0.0, stark - dt * 3.5); return
	starl -= dt; stark = minf(1.0, stark + dt * 6.0); var gone = staro.st == DEAD if staro is P else (staro.dead or staro.mush >= 1.0)
	var go_ = pos - starw; starw = pos
	if not gone and staro is P and staro.st == SWELL: # you have got hold of them. they come along, in front, where it can be watched
		var tx_ = pos.x + starx * (R * 0.30 + 0.20); var tz_ = pos.z + R * 1.1 + 1.45 * grow(staro); if tz_ > HZ - 0.3: tz_ = HZ - 0.3
		var ea = 1.0 - exp(-6.0 * dt); staro.x = clampf(lerpf(staro.x + go_.x, tx_, ea), -HX + 0.4, HX - 0.4); staro.z = lerpf(staro.z + go_.z, tz_, ea); staro.a = lerp_angle(staro.a, 0.35 * starx, ea)
		if randf() < dt * 22: splat(staro.x, staro.z, randf_range(0.7, 1.2), 4 + randi() % 4)
	if not gone and staro is P: staror = Vector3(staro.x, 0, staro.z)
	if not gone: starp = Vector3(staro.x, 0, staro.z) if staro is P else Vector3(staro.p.x, 0, staro.p.z)
	elif starl > 1.0: starl = 1.0 # long enough to see what is left
	if starl <= 0.0: staro = null; return
	for p in ps: # they get out of its way
		if p.st > FEAR or p == staro: continue
		var ex = p.x - starp.x; var ez = p.z - starp.z; if ez > 0.0: ez *= 0.55; ex += 0.3 * signf(ex + 0.01) # wider on the side you look from
		var l = sqrt(ex * ex + ez * ez) + 0.001; if l < 2.9: var u = minf(1.0, (2.9 - l) * 9.0 * dt) / l; p.x = clampf(p.x + ex * u, -HX + 0.4, HX - 0.4); p.z = clampf(p.z + ez * u, ZB, HZ - 0.4)
func flesh(dt: float): # everything that used to be a person
	starlight(dt); ngr = 0; for g in gibs: if g.mush >= 0.0 and g.mush < 0.68 and not g.dead: ngr += 1
	for g in gibs:
		g.t += dt; if g.dead: continue
		if g.mush >= 0.0: grinding(g, dt); continue
		if g.crawl > 0 and g.on:
			g.crawl -= dt; if not g.tgt or g.tgt.st >= LIVE: g.tgt = null; var bd = 7.0 if randf() < 0.22 else -1.0; if bd > 0.0: for p in ps: if p.st < LIVE and not p.boss: var d = absf(p.x - g.p.x) + absf(p.z - g.p.z); if d < bd: bd = d; g.tgt = p
			if g.tgt:
				var d = Vector3(g.tgt.x - g.p.x, 0, g.tgt.z - g.p.z); var l = d.length(); d /= maxf(l, 0.01); g.p += d * minf(l, (3.1 + 0.3 * lv("crawl")) * dt * (0.55 + 0.45 * sin(g.t * 13))); var up = d.lerp(Vector3.UP, 0.22).normalized(); g.b = g.b.slerp(Basis(up.cross(Vector3.UP).normalized() * -1.0, up, (up.cross(Vector3.UP).normalized() * -1.0).cross(up)).orthonormalized(), 1.0 - exp(-10 * dt))
				if randf() < dt * 5: splat(g.p.x, g.p.z, 0.8, 12 + randi() % 3, atan2(d.z, d.x), 0.6)
				if l < 0.55:
					var p = g.tgt; g.tgt = null; eat(p, 0.8); deed("eaten by the dead", Vector3(p.x, 0.8, p.z)); p.st = DEAD; p.b = Basis(Vector3.UP, p.a); var o = Vector3(p.x, 0.8, p.z)
					if randf() < 0.5: halves(p, o, Vector3(d.z, 0, -d.x), 2.2)
					else: limb(p, o, d); chunk(p, p.mask, 0, o, rv(1, 2)).cy = 0.95
					sfx.play("crunch", -2); g.crawl += 0.7
			if g.crawl <= 0: g.t = 0
			continue
		var ismb = g.mask == HEAD or g.mask == AL or g.mask == AR or g.mask == LL or g.mask == LR or (g.mask == TORSO and g.xtra)
		if ismb and (eatp or size_m() > (0.30 if g.mask == HEAD else (0.42 if g.mask & 12 else 0.55))) and g.lump <= 0 and g.kill <= 0 and ending <= 0 and g.t > 0.28 and mode == "run":
			var dx = pos.x - g.p.x; var dz = pos.z - g.p.z; var dd = sqrt(dx * dx + dz * dz) + 0.001
			if dd < R + (8.0 if mad > 0 else (1.4 if g.xtra else 4.6)):
				g.on = true; g.pull += dt; var sp2 = minf(dd, (1.6 + 22.0 * g.pull * g.pull + vel.length() * 0.85) * dt); g.p.x += dx / dd * sp2; g.p.z += dz / dd * sp2; g.p.y = lerpf(g.p.y, 0.14 + 0.10 * absf(sin(g.t * 16)), 0.3)
				var f2 = Vector3(dx / dd, 0.12, dz / dd).normalized(); var rt = f2.cross(Vector3.UP).normalized(); g.b = g.b.orthonormalized().slerp(Basis(rt, f2, rt.cross(f2)).orthonormalized(), 1.0 - exp(-9 * dt)); if g.mask == HEAD: g.b = Basis(rt, -dt * 12) * g.b
				if randf() < dt * 7: splat(g.p.x, g.p.z, 0.45, 12 + randi() % 3, atan2(dz, dx), 0.5)
				if dd < R * 0.88 + 0.1: g.dead = true; collect(g.mask, g.xtra)
				continue
		if not g.on:
			g.v.y -= 12 * dt; g.p += g.v * dt; if absf(g.p.x) > HX - 0.2: g.p.x = clampf(g.p.x, -HX + 0.2, HX - 0.2); g.v.x *= -0.4
			if g.p.z < ZB - 0.3 or g.p.z > HZ - 0.2: g.p.z = clampf(g.p.z, ZB - 0.3, HZ - 0.2); g.v.z *= -0.4
			g.b = Basis(g.ax, g.w * dt) * g.b; if randf() < dt * 24: drop(g.p, g.v * 0.3, randf_range(0.012, 0.034))
			if g.kill > 0 and g.p.y < 1.9: for p in ps: if p.st < LIVE and absf(p.x - g.p.x) < 0.6 and absf(p.z - g.p.z) < 0.6: hit(g, p); if g.kill <= 0: break
			if g.p.y < 0.13 + g.lump * 0.6:
				if g.lump > 0:
					g.dead = true; var o = g.p; spray(o, 40, 4.5, Vector3.ZERO, 5); splat(o.x, o.z, 2.6); splat(o.x, o.z, 1.8, 4); sfx.play("pop", 2, 0.7); shake = minf(0.6, shake + 0.2)
					for p in ps: if p.st < LIVE and Vector2(p.x - o.x, p.z - o.z).length() < 2.3: infect(p, links(), randf() * 0.1)
					continue
				g.p.y = 0.14
				if g.v.y < -2.6:
					g.v = Vector3(g.v.x * 0.5, -g.v.y * 0.3, g.v.z * 0.5); g.w *= 0.5; g.kill = 0; splat(g.p.x, g.p.z, randf_range(0.7, 1.3)); if randf() < 0.35: sfx.play("squelch", -11)
				else: g.on = true; g.kill = 0; splat(g.p.x, g.p.z, randf_range(0.6, 1.1), randi() % 4); var u = g.b * Vector3.UP; var f = Vector3(u.x, u.y * 0.1, u.z).normalized(); g.b = (Basis(Quaternion(u, f)) * g.b).orthonormalized()
		elif ending <= 0 and Vector2(g.p.x - pos.x, g.p.z - pos.z).length() < R * (0.95 if g.mask & TORSO else 0.72):
			g.dead = true; mass += 0.008 if mode == "run" else 0.0; if mode == "run": tear(g)
			if randf() < 0.2: sfx.play("gulp", -12)
		elif g.t > 15: g.p.y -= dt * 0.12; if g.p.y < -0.35: g.dead = true
	var w = 0; for g in gibs: if not g.dead: gibs[w] = g; w += 1
	gibs.resize(w); w = 0
	for r in ropes:
		r.t += dt
		if r.a.dead or r.b.dead or r.t > 11: continue
		if r.a.p.distance_to(r.b.p) > r.len + 0.9: spray((r.a.p + r.b.p) * 0.5, 5, 1.0); continue
		ropes[w] = r; w += 1
	ropes.resize(w); w = 0
	for s in shards:
		s[2] += dt; s[0] += s[1] * 17 * dt; var done = s[2] > 0.42
		if not done: for p in ps: if p.st < LIVE and not p.boss and absf(p.x - s[0].x) < 0.4 and absf(p.z - s[0].z) < 0.4: eat(p, 0.9); deed("skewered on bone", s[0]); p.st = DEAD; p.b = Basis(Vector3.UP, p.a); limb(p, s[0], -s[1]); var g = chunk(p, p.mask, 0, Vector3(p.x, 0.95, p.z), s[1] * 5 + Vector3(0, 2, 0)); g.cy = 0.95; g.w = 6; spray(s[0], 16, 1.5, s[1] * 4); sfx.play("crunch", -6, 1.3); s[3] += 1; done = s[3] >= lv("shard"); break
		if not done: shards[w] = s; w += 1
	shards.resize(w)
	for t in pools: t[3] -= dt; if randf() < dt * 5: splat(t[0] + randf_range(-0.6, 0.6), t[1] + randf_range(-0.6, 0.6), randf_range(1.0, 1.8), randi() % 4, -99.0, 0.7, true)
	pools = pools.filter(func(t): return t[3] > 0); for t in trail: t[2] -= dt
	while trail.size() and trail[0][2] < 0: trail.pop_front()
func hit(g: Gib, p: P):
	g.kill -= 1; sfx.play("thud", -3); spray(Vector3(p.x, 1.1, p.z), 12, 1.6, g.v * 0.4)
	if lv("fling") == 1 or p.boss: p.vx = g.v.x * 0.8; p.vz = g.v.z * 0.8; fall(p, 1.5); return
	eat(p, 0.9); deed("killed with a corpse", Vector3(p.x, 1.0, p.z)); p.st = DEAD; p.b = Basis(Vector3.UP, p.a); var o = Vector3(p.x, 1.0, p.z); if randf() < 0.4: halves_quiet(p, o, g.v.normalized())
	else: var c = chunk(p, p.mask, 0, o, g.v * 0.7 + Vector3(0, 2.6, 0)); c.cy = 0.95; c.w = 10
	g.v *= 0.86
func halves_quiet(p: P, at: Vector3, d: Vector3): var u = chunk(p, 63, 1.06, at, d * 5 + rv(1, 3)); var l = chunk(p, 49, -1.06, at, d * 2 + rv(1, 2)); rope(u, l, 0.04, 1.8); rope(u, l, 0.026, 1.3); spray(at, 24, 2.4, d * 3); splat(at.x, at.z, 1.8, 8 + randi() % 4, atan2(d.z, d.x))
func fluids(dt: float):
	var i = 0
	while i < dn:
		var v = dv[i]; v.y -= 12 * dt; var p = dp[i] + v * dt
		if p.y < 0.02:
			if dr[i] > 0.02 * gsz() * gsz() or randf() < 0.25 / (gsz() * gsz()): splat(p.x, p.z, dr[i] * randf_range(5, 10), 15 if randf() < 0.6 else 4 + randi() % 4, atan2(v.z, v.x), 1.0, db[i] == 1)
			dn -= 1; dp[i] = dp[dn]; dv[i] = dv[dn]; dr[i] = dr[dn]; db[i] = db[dn]
		else: dp[i] = p; dv[i] = v; i += 1
func mdir(i: int) -> Vector3: var f = atan2(vel.x, vel.z) if vel.length() > 0.6 else 0.35; var a = f + [0.0, 2.2, -2.0, 1.1, -1.1, PI][i]; return Vector3(sin(a), [0.5, 0.55, 0.6, 1.0, 1.1, 0.7][i], cos(a)).normalized()
# ---------------------------------------------------------------- drawing
func stump(b: Basis, o: Vector3, k: int, q: int, f: int, out: float): # the torn end of something, wherever the pose has put it
	if nst >= 190: return
	var t: PackedFloat32Array = jt[k][q][0]; var i = f * 6; var d = (b * Vector3(t[i + 3], t[i + 4], t[i + 5])).normalized() * out; var r = GIRTH[q] * b.y.length()
	setm("stump", nst, upto(d, k + q * 2.0).scaled_local(Vector3(r, r, r)), o + b * Vector3(t[i], t[i + 1], t[i + 2])); nst += 1
func put(k: int, b: Basis, o: Vector3, f0: float, f1: float, mx: float, cut: float, bl: float, me: float, sw: float, mask: int):
	var one = ONE.find(mask) if cut == 0.0 else -1; var a: PackedFloat32Array; var i: int
	if one >= 0:
		var z = k * 5 + one; if lcnt[z] >= LCAP: return
		a = lbuf[z]; lbuf[z] = NOB; i = lcnt[z] * 20; lcnt[z] += 1
	else:
		var n = pcnt[k]; if n >= CAP: return
		pcnt[k] = n + 1; a = pbuf[k]; pbuf[k] = NOB; i = n * 20
	a[i] = b.x.x; a[i + 1] = b.y.x; a[i + 2] = b.z.x; a[i + 3] = o.x; a[i + 4] = b.x.y; a[i + 5] = b.y.y; a[i + 6] = b.z.y; a[i + 7] = o.y; a[i + 8] = b.x.z; a[i + 9] = b.y.z; a[i + 10] = b.z.z; a[i + 11] = o.z; a[i + 12] = bl; a[i + 13] = me; a[i + 14] = sw; a[i + 15] = mask; a[i + 16] = f0; a[i + 17] = f1; a[i + 18] = mx; a[i + 19] = cut
	if one >= 0: lbuf[k * 5 + one] = a
	else: pbuf[k] = a
	if (mask & 63 == 63 and cut == 0.0) or sw < -0.5 or mx >= 2.0: return # a face you grew has no torn neck
	var f = int(f0 if mx < 0.5 else f1)
	if one >= 0: stump(b, o, k, one, f, -1.0); return
	if not mask & TORSO: return
	if cut != 0.0: stump(b, o, k, 5, f, -1.0 if cut > 0 else 1.0)
	if cut >= 0.0: for q in 3: if not mask & ONE[q]: stump(b, o, k, q, f, 1.0)
	if cut <= 0.0: for q in [3, 4]: if not mask & ONE[q]: stump(b, o, k, q, f, 1.0)
func spill(at: Vector3, v: Vector3, k: int, s := 1.0): # 0 ribcage, 1 bowel, 2 organ
	if fast: return
	offal.append([at, v, Basis(Vector3.UP, randf() * TAU), Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized(), k, s * (1.0 if S < 1.6 else 0.62) * pow(gsz(), 1.45) * randf_range(1.15, 1.6), 0.0, false])
	while offal.size() > 96 - 18 * thrift: offal.pop_front()
func innards(dt: float):
	for g in offal:
		g[6] += dt
		if not g[7]:
			g[1].y -= 13.0 * dt; g[0] += g[1] * dt; g[2] = Basis(g[3], dt * 7.0) * g[2]; g[0].x = clampf(g[0].x, -HX + 0.3, HX - 0.3); g[0].z = clampf(g[0].z, ZB, HZ - 0.3)
			if randf() < dt * 18: drop(g[0], g[1] * 0.2, randf_range(0.02, 0.05) * gsz())
			if g[0].y < 0.06:
				g[0].y = 0.02; g[7] = true; splat(g[0].x, g[0].z, 1.5, randi() % 4); splat(g[0].x + g[1].x * 0.1, g[0].z + g[1].z * 0.1, 1.7, 8 + randi() % 4, atan2(g[1].z, g[1].x)); if randf() < 0.4: sfx.play("squelch", -7, 0.8)
				g[2] = Basis(Vector3.UP, randf() * TAU) * (Basis(Vector3.RIGHT, randf_range(1.1, 1.9)) if g[4] == 0 else Basis()); if g[4] == 0: g[0].y = 0.10 * g[5]
		elif g[6] > 0.8 and mode == "run" and ending <= 0 and Vector2(g[0].x - pos.x, g[0].z - pos.z).length() < R * 0.72: g[6] = -1.0; splat(g[0].x, g[0].z, 1.8, 4 + randi() % 4); sfx.play("squelch", -5)
	offal = offal.filter(func(g): return g[6] >= 0.0)
func setm(name: String, n: int, b: Basis, o: Vector3, c := Color(-1, 0, 0)):
	var a: PackedFloat32Array = mbuf[name]; var s = 12 if c.r < 0 else 16; var i = n * s; if i + s > a.size(): return
	a[i] = b.x.x; a[i + 1] = b.y.x; a[i + 2] = b.z.x; a[i + 3] = o.x; a[i + 4] = b.x.y; a[i + 5] = b.y.y; a[i + 6] = b.z.y; a[i + 7] = o.y; a[i + 8] = b.x.z; a[i + 9] = b.y.z; a[i + 10] = b.z.z; a[i + 11] = o.z
	if s == 16: a[i + 12] = c.r; a[i + 13] = c.g; a[i + 14] = c.b; a[i + 15] = 1.0
	mbuf[name] = a
func done(name: String, n: int): var u: MultiMesh = mm[name]; n = mini(n, u.instance_count); u.visible_instance_count = n; if n > 0: rs.multimesh_set_buffer(u.get_rid(), mbuf[name])
func upto(d: Vector3, tw := 0.0) -> Basis: var x = d.cross(Vector3(0.1, 0.2, 1)).normalized(); var b = Basis(x, d, x.cross(d)); return b * Basis(Vector3.UP, tw) if tw != 0.0 else b
func far_off(r: float) -> float: return 5.0 + 2.4 * r if r <= 0.3 else 2.6 + 10.4 * r + 4.6 * maxf(0.0, r - 0.6) # you never cover more than about a third of the width of the picture, whatever size you are
var fdir: Array = []; var mugs: Array = []
func faces(vw: Vector3, wd: Vector3): # the few faces that matter get the best places, and nothing else is allowed to grow over them
	fdir.clear(); var most = 2 if Rv < 1.0 else (3 if Rv < 1.7 else 6); var nf = 13 if Rv < 1.7 else 29
	for i in nf:
		var y = 1.0 - (i * 2 + 1) / float(nf); var w = sqrt(1.0 - y * y); var d = Q * Vector3(sin(i * 2.39996 + 2.1) * w, y, cos(i * 2.39996 + 2.1) * w); var see = d.dot(vw)
		if fdir.size() >= most: return
		if see > 0.34 and d.dot(wd) < 0.70 and not clear_of(d, 0.52): fdir.append([i, d, smoothstep(0.34, 0.50, see)])
func fsize(i: int, big: float) -> float: return lerpf((minf(1.5, Rv * 3.0) + Rv * 4.6 + maxf(0.0, Rv - 1.8) * 1.2) * (0.84 + 0.30 * fmod(i * 0.618, 1.0)), Rv * (6.6 if fdir.size() and fdir[0][0] == i else 3.0 + 1.2 * fmod(i * 0.618, 1.0)), big) # one great face when you are small, a crowd of them when you are huge
func clear_of(d: Vector3, near: float) -> bool: # true when a face is already there
	if Rv >= 1.7: near = 1.0 - (1.0 - near) * 0.62
	for q in fdir: if d.dot(q[1]) > near: return true
	return false
func scraps(o: Dictionary):
	for q in bits: scrap(o, q[2], Basis(Vector3.UP, q[3]), Vector3(q[0], 0.0, q[1]), 1.0 / S, q[5], false)
	if ending > 0 or mode != "run": return
	for q in stk: var d = Q * q[1]; if d.y > -0.6: scrap(o, q[0], upto(d, q[3]) * Basis(Vector3.RIGHT, 0.9), Vector3(pos.x, Rv * 0.80, pos.z) + d * Rv * 0.96, minf(q[2], 1.7) * (1.0 + 0.4 * maxf(0.0, Rv - 0.5)), q[4], true)
func scrap(o: Dictionary, k: int, b: Basis, p: Vector3, s: float, who: int, up: bool): # everything is drawn a little larger than life, so you can see what it was
	match BITS[k][0]:
		"tooth": o.tooth.append([b * (Basis() if up else Basis(Vector3.RIGHT, 1.4)) * Basis.from_scale(Vector3(0.045, 0.085, 0.045) * s), p + Vector3(0, 0.0 if up else 0.03, 0)])
		"claw": o.claw.append([b * (Basis(Vector3.RIGHT, -PI / 2) if up else Basis()) * Basis.from_scale(Vector3.ONE * s * 0.82), p if not up else p + Vector3(0, 0.0 if up else 0.03, 0)])
		"eye": var e = 0.046 * s * (0.70 + 0.65 * absf(sin(who * 2.3 + 0.7))) if not up else 0.055 * s; o.eye.append([(b if up else b * Basis(Vector3.RIGHT, 0.12 * sin(p.x * 7.0 + p.z * 3.0))) * Basis.from_scale(Vector3(e, e, e)), p + Vector3(0, 0.0 if up else e * 0.86, 0)])
		"organ": o.organ.append([b * Basis.from_scale(Vector3.ONE * s * 0.85), p + Vector3(0, 0.02, 0)])
		"coil": o.coil.append([b * Basis.from_scale(Vector3.ONE * s * 0.9), p + Vector3(0, 0.02, 0)])
		"cage": o.cage.append([b * (Basis() if up else Basis(Vector3.RIGHT, 1.5)) * Basis.from_scale(Vector3.ONE * s * 0.95), p + Vector3(0, 0.1 * s, 0)])
		_:
			var m: int = BITS[k][3]; var cy = 1.62 if m == HEAD else (1.38 if m == AL else 0.5); var lb = (b * (Basis() if up else Basis(Vector3.RIGHT, 1.5))).scaled_local(Vector3.ONE * s * (1.25 if m == HEAD else 1.0)); var fr = fposmod(tt * (9.0 if up else 2.0) + who * 5.0, NF); var fi = floorf(fr)
			put(who, lb, p + Vector3(0, 0.0 if up else 0.09 * s, 0) - lb.y * cy, NR + ND + fi, NR + ND + fmod(fi + 1, NF), fr - fi, 0.0, 0.55, 0.2, 0, m)
func draw_world(dt: float):
	for i in pcnt.size(): pcnt[i] = 0
	lcnt.fill(0); nst = 0; var far_ = cdist > 15.5 or thrift > 1
	if far_ != lom and mode == "run": lom = far_; for i in pm.size(): pm[i].mesh = lo_[i] if lom else hi_[i]
	pl.solid.set_shader_parameter("gore", clampf(0.30 + kills * 0.006, 0.0, 1.0)); for m in pinm: m.set_shader_parameter("scream", (0.8 + 0.35 * sin(tt * 7.0)) if (panic and mode == "run") or (mode == "den" and not ps.is_empty()) else 0.0)
	var no = [0, 0, 0]; for g in offal: setm(["cage", "coil", "organ"][g[4]], no[g[4]], g[2].scaled_local(Vector3.ONE * g[5] * minf(1.0, 0.5 + g[6] * 4.0)), g[0]); no[g[4]] += 1
	var loose = {"cage": [], "coil": [], "organ": [], "tooth": [], "claw": [], "eye": []}; scraps(loose); var no_ = 0; var nvl = 0
	for i in 3: for q in loose[["cage", "coil", "organ"][i]]: setm(["cage", "coil", "organ"][i], no[i], q[0], q[1]); no[i] += 1
	done("cage", no[0]); done("coil", no[1]); done("organ", no[2])
	var c = Vector3(pos.x, Rv * 0.80, pos.z); var t = tt; var den = mode == "den"; var on = ending <= 0
	var vx0 = look.x - cdist * 0.34 - 2.2; var vx1 = look.x + cdist * 0.34 + 2.2; var vz0 = look.z - cdist * (1.05 if S < 3.0 else 0.72) - 2.5; var vz1 = look.z + cdist * 0.50 + 2.5
	var wd = Vector3.ZERO; for p in ps: if p.st == WAIST: wd = Vector3(sin(p.a), 0.15, cos(p.a)).normalized() # nothing else hangs where someone is trying to climb out
	var ten: Array = []; var nten = 0; var ncol = 0; for m in pinm: m.set_shader_parameter("ball", maxf(0.5, Rv))
	var nsh := 0
	for p in ps:
		if p.st < HELD and (p.x < vx0 or p.x > vx1 or p.z < vz0 or p.z > vz1): continue
		var b: Basis; var o: Vector3; var f0: float; var f1: float; var mx: float; var fr: float; var clip := 10; var sw = p.sw; var mk := p.mask
		match p.st:
			DANCE: fr = p.ph * (ND if pi == 2 else NW); clip = 1 if pi == 2 else 3
			FLEE: clip = 3 if p.lure > 0.0 else (0 if p.gun > 0 or p.boss else (8 if p.mask & 12 != 12 else p.act)); fr = p.ph * CN[clip]
			DOWN: clip = 9; fr = fposmod(p.f * 0.95, 1.0) * 16
			LEGS: clip = 8 if p.n == 1 else 12; fr = (p.ph if p.n == 1 else fposmod(p.f * 1.9, 1.0)) * CN[clip]
			SWELL: clip = 11; fr = fposmod(p.f * 1.7, 1.0) * 12
			ACID: clip = 11; fr = fposmod(p.f * 1.1, 1.0) * 12
			STUCK: clip = 2; fr = fposmod(p.f * 1.15, 1.0) * NF
			SPIKED: fr = fposmod(p.f * (0.95 if p.t < 6 else 0.15), 1.0) * 16
			FEAR: clip = 11; fr = fposmod(p.f * 0.8, 1.0) * 12
			WAIST: clip = 2; fr = fposmod(p.f * 1.5, 1.0) * NF
			_: fr = fposmod(p.f * 1.6, 1.0) * 16
		var n: int = CN[clip]; var base: int = CB[clip]; var fi = floorf(fr); mx = fr - fi; f0 = base + fmod(fi, n); f1 = base + fmod(fi + 1, n); var s = p.sc * (1.0 + 0.32 * smoothstep(0.9, 1.9, Rv)) * grow(p)
		if clip != p.clip: p.bt = 0.0 if p.clip >= 0 else 1.0; p.clip = clip
		if p.bt < 1.0: p.bt += dt / 0.18; var e = smoothstep(0.0, 1.0, p.bt); f1 = f0 if mx < 0.5 else f1; f0 = p.last; mx = e
		else: p.last = f0 if mx < 0.5 else f1
		match p.st:
			STUCK:
				s *= 1.0 + maxf(0.0, Rv - 1.4) * 0.45 * minf(1.0, p.t * 3.0); var d = Q * p.d; var e = clampf(p.t / 0.32, 0.0, 1.0); if (d.y < -0.78 or d.dot(wd) > 0.62) and e >= 1.0: p.o = c + d * Rv; continue
				var q = p.t / p.dg; var up = (Q * Vector3(sin(p.tw), cos(p.tw) * 0.7, cos(p.tw * 1.7))); up = (up - d * up.dot(d)).normalized(); var lie = Basis(up.cross(d), up, d)
				var sink = -0.05 - 0.36 * q * q * (1.0 + 0.1 * sin(t * 9.0 + p.tw)); var yy = 0.92 * s; o = c + d * (Rv + sink * s) - up * yy; b = lie.scaled_local(Vector3(s, s, s)); p.o = c + d * Rv; sw = -1.0; if e >= 1.0 and ncol < 40: var gr = minf(1.0, (p.t - 0.32) * 4.0); setm("collar", ncol, Basis(up.cross(d) * 0.20 * s, d * 0.17 * s * gr, -up * 0.36 * s), c + d * Rv * 0.94); ncol += 1
				if e < 1.0: # yanked off their feet, stretching, then slapped flat against you
					if p.px == 0.0: p.px = 1.0; p.vx = p.x; p.vz = p.z
					var g = e * e * (3.0 - 2.0 * e); var str = sin(e * PI); var mid0 = Vector3(p.vx, p.y, p.vz) + p.b.y * yy; var mid = mid0.lerp(c + d * (Rv + sink * s), g) + Vector3(0, 0.35 * str, 0); var away = mid - c; var al = away.length(); var keep = Rv * 1.04 + 0.10 * str
					if al < keep: mid = c + (away / al if al > 0.05 else d) * keep
					b = p.b.slerp(lie.orthonormalized(), g); o = mid - b.y * yy * (1.0 + 0.5 * str); b = b.scaled_local(Vector3(s * (1.0 - 0.22 * str), s * (1.0 + 0.5 * str), s * (1.0 - 0.22 * str))); sw = -g
				if nten < 22 and d.y > -0.4 and q < 0.75: # wet straps close over them and pull
					var cl = smoothstep(0.05, 0.22, q); for z in 2: var sd = up * (0.30 if z else -0.28) * s; var side = b.x.normalized() * 0.52; var lift = d * (0.42 - 0.5 * q); ten.append([c + (d * Rv + sd - side).normalized() * Rv * 0.97, c + d * Rv + sd * 0.9 + lift + side * (1.0 - cl) * -0.7, c + d * Rv * 0.97 + sd * 0.8 + side * (2.0 * cl - 1.0) + lift * (1.0 - cl), 0.055 + Rv * 0.012, p.tw + z]); nten += 1
			WAIST:
				var u = fposmod(p.t, 1.0); var out = smoothstep(0.0, 0.16, u) * (1.0 - smoothstep(0.82, 1.0, u)); s = waistsz(p); var hd = Vector3(sin(p.a), 0, cos(p.a)); var th = sin(t * 11.0 + p.tw) * 0.10 + sin(t * 17.0) * 0.05
				var ax = (hd + Vector3.UP * (0.24 + 0.20 * sin(t * 4.3) * out) + Vector3(hd.z, 0, -hd.x) * th * 2.5).normalized(); var fr_ = (Vector3.UP * 0.75 + hd * -0.35 + Vector3(0, 0, 0.35)); fr_ = (fr_ - ax * fr_.dot(ax)).normalized()
				b = Basis(ax.cross(fr_), ax, fr_).scaled_local(Vector3(s, s, s)); var hip = Vector3(pos.x, 0.14 * s + Rv * 0.26, pos.z) + hd * Rv * 1.02 - ax * (1.0 - out) * 0.95 * s; o = hip - b.y * 0.95; p.o = hip + ax * 0.4 * s; p.b = b.orthonormalized(); f1 = f0 if u < 0.02 else f1; if ncol < 40: var cs = 0.165 * s; setm("collar", ncol, upto((ax + hd * 0.6).normalized(), 0.4).scaled_local(Vector3(cs, cs * (0.9 + 0.5 * out), cs)), Vector3(pos.x, 0.14 * s + Rv * 0.26, pos.z) + hd * Rv * 0.95); ncol += 1
				var sd = b.x.normalized(); for z in 2: if nten < 26: var sg = -1.0 if z else 1.0; var rt = Vector3(pos.x, 0.14 * s + Rv * 0.26, pos.z) + hd * Rv * 0.92 + sd * sg * 0.34 * s; ten.append([rt, hip + ax * (0.03 + 0.05 * z) * s + sd * sg * 0.18 * s + fr_ * 0.13 * s, hip + ax * (0.05 + 0.07 * z) * s - sd * sg * 0.10 * s + fr_ * 0.12 * s, 0.022 * s, p.tw + z]); nten += 1
			SPIKED:
				var d = Q * p.d; if d.y < -0.7: p.o = c + d * Rv; continue
				b = (upto(d, p.tw) * Basis(Vector3.RIGHT, 1.45)).scaled_local(Vector3(s, s, s)); p.o = c + d * (Rv * 1.02 + 0.16); o = p.o - b.y * 1.12
			CHEW: var d = mdir(p.slot); var bit = fposmod(p.t / 0.17, 1.0); b = (upto(d, 0.6) * Basis(Vector3.FORWARD, 0.26 * sin(p.t * 47))).scaled_local(Vector3(s, s, s)); var into = [0.55, 0.92, 1.15, 1.45][mini(p.n, 3)]; o = c + d * (Rv * 0.98 - into + 0.06 * bit); p.o = c + d * (Rv + 0.12)
			TUG: b = Basis(p.d.cross(Vector3.UP), p.d, Vector3.UP).orthonormalized(); var j = Vector3(randf(), randf(), randf()) * 0.05 * (p.px - 1.0) * 3; o = Vector3(p.x, p.y, p.z) - p.d * 0.95 * s * p.px + j; var wr = clampf(p.t / 0.58, 0, 1) if p.fin == 4 else 0.0; b = (b * Basis(Vector3.UP, wr * wr * 15.0)).scaled_local(Vector3(s * (1.0 - 0.5 * wr), s * p.px, s * (1.0 - 0.5 * wr)))
			HELD: b = (Basis(Vector3.UP, p.a) * Basis(Vector3.RIGHT, -minf(1.0, p.f * 0.3 if p.y < 0.1 else 0.75) if not den else 0.12 * sin(t * 31.0))).scaled_local(Vector3(s, s, s)); p.b = b.orthonormalized(); o = Vector3(p.x, p.y, p.z)
			LICKED: b = (Basis(Vector3.UP, p.a) * Basis(Vector3.RIGHT, 1.1)).scaled_local(Vector3(s, s, s)); o = Vector3(p.x, p.y + 0.2, p.z)
			DOWN: var q = clampf((1.6 - p.t) * 5, 0.0, 1.0) * minf(1, p.t * 5) if p.mask & 48 == 48 else 1.0; b = (Basis(Vector3.UP, p.a) * Basis(Vector3.RIGHT, 1.42 * q)).scaled_local(Vector3(s, s, s)); o = Vector3(p.x, 0.16 * q, p.z)
			SWELL: # doubled over their own belly, then it bends them back the other way
				var hs_ = fposmod(p.sc * 47.0, 1.0); b = (Basis(Vector3.UP, p.a + (hs_ - 0.5) * 0.9) * Basis(Vector3.FORWARD, 0.05 * sin(p.t * 27.0) * minf(p.sw, 1.0))).scaled_local(Vector3.ONE * s * (1.0 + 0.06 * clampf(p.sw, 0.0, 1.0))); o = Vector3(p.x, p.y, p.z); mk |= (1 + int(p.sc * 4700.0) % 30) << 6
				if p == staro: for z in 3: if nten < 26: var sg = float(z - 1); var ho = Vector3(p.x, 0, p.z) + Vector3(sg * 0.17, [1.30, 0.95, 1.30][z], -0.05 if z == 1 else 0.02) * s; var ro_ = c + (ho + Vector3([0.9, -0.5, -0.2][z] * Rv, 0.25, 0) - c).normalized() * Rv * 0.92; var ln_ = (ho - ro_).length(); ten.append([ro_, (ro_ + ho) * 0.5 + Vector3([0.16, -0.10, 0.24][z] * ln_, (-0.14 - 0.05 * z) * ln_ + 0.05 * sin(t * 9.0 + z), 0), ho, [0.062, 0.034, 0.047][z] * minf(s, 2.2), 0.5 + z * 2.3])
				if p.bt >= 1.0: f1 = 228 + int(fposmod(p.f * 1.7, 1.0) * 12) % 12; mx = smoothstep(0.16, 0.40, p.t / 1.35)
			LEGS: b = (Basis(Vector3.UP, p.a) * Basis(Vector3.RIGHT, 1.3 * pow(clampf((p.t - 1.25) / 0.37, 0.0, 1.0), 2.0)) * Basis(Vector3.FORWARD, 0.09 * sin(p.t * 9.0))).scaled_local(Vector3.ONE * s); o = Vector3(p.x, 0.10 * clampf((p.t - 1.25) / 0.37, 0.0, 1.0), p.z)
			FEAR: b = Basis(Vector3.UP, p.a).scaled_local(Vector3(s, s, s)); o = Vector3(p.x + sin(t * 70 + p.f) * 0.025, 0, p.z)
			_: b = Basis(Vector3.UP, p.a).scaled_local(Vector3(s, s, s)); o = Vector3(p.x, p.y, p.z); p.b = Basis(Vector3.UP, p.a)
		if p.st >= HELD and p.st != SWELL and p.st != WAIST and p.st != LEGS: p.bl = maxf(p.bl, 0.30 if p.st == STUCK else 0.44)
		put(p.k, b, o, f0, f1, mx, p.cut, p.bl, p.me, sw, mk)
		if p.st == SWELL and p.t > 0.18 and p.t < 1.50 and mugs.size() and nsh < 14: # a second head comes up beside their own, and it is not on their side
			nsh += 1; var gq = smoothstep(0.18, 0.80, p.t); var kq: int = mugs[int(p.tw * 11.0 + p.k + 1) % mugs.size()]; var bq_ = bodies[CH[kq]]; var bb = b.orthonormalized(); var sdq = 1.0 if int(p.sc * 900.0) % 2 else -1.0; var fq_ = (bb.z * 0.9 + (cam.position - o).normalized() * 0.8 + bb.x * sdq * (0.45 + 0.3 * sin(t * 7.0 + p.tw))).normalized(); var uq = (bb.y + bb.x * sdq * (0.55 + 0.12 * sin(t * 11.0))).normalized(); uq = (uq - fq_ * uq.dot(fq_)).normalized(); var fsq = s * (0.40 + 1.25 * gq); var hq = Basis(uq.cross(fq_), uq, fq_) * (bq_.face as Basis).transposed()
			put(kq, hq.scaled_local(Vector3.ONE * fsq), o + b * Vector3(0.21 * sdq, 1.42 + 0.14 * gq, 0.10 + 0.07 * gq) - hq * ((bq_.nose as Vector3) * fsq) + fq_ * 0.07 * fsq, NR, NR, 2.02 + 0.1 * [0, 3, 5][int(p.tw * 3.0) % 3], 0.0, 0.26, 0.10, 0, HEAD)
		if p.st == SWELL and p.t > 0.92 and p.t < 1.36 and mugs.size() and nvl < 9: # somebody else is coming out of them, face first
			var gw = smoothstep(0.92, 1.25, p.t); var k2: int = mugs[int(p.tw * 7.0 + p.k) % mugs.size()]; var by2 = bodies[CH[k2]]; var bo_ = b.orthonormalized(); var tw2 = 0.22 * sin(t * 9.0 + p.tw); var fz2 = (bo_.z * 0.7 + (cam.position - o).normalized() * 1.1 + bo_.x * 0.25 * sin(t * 6.0) + bo_.y * tw2).normalized(); var ux2 = (bo_.y - fz2 * bo_.y.dot(fz2)).normalized(); var fs2 = s * (0.6 + 1.5 * gw); var wh = int(p.sc * 470.0) % 3; var at2 = o + b * [Vector3(0, 1.14, 0.17 + 0.46 * minf(p.sw, 1.3)), Vector3(0.10, 1.30, 0.17 + 0.42 * minf(p.sw, 1.3)), Vector3(-0.10, 1.00, 0.17 + 0.48 * minf(p.sw, 1.3))][wh]; fs2 *= [1.15, 1.0, 1.35][wh]
			put(k2, (Basis(ux2.cross(fz2), ux2, fz2) * (by2.face as Basis).transposed()).scaled_local(Vector3.ONE * fs2), at2 - (Basis(ux2.cross(fz2), ux2, fz2) * (by2.face as Basis).transposed()) * ((by2.nose as Vector3) * fs2), NR, NR, 2.02 + 0.1 * [0, 3, 5][int(p.tw * 5.0) % 3], 0.0, 0.26, 0.10, 0, HEAD)
			setm("veil", nvl, Basis(ux2.cross(fz2) * 0.088 * fs2, fz2 * 0.070 * fs2, -ux2 * 0.124 * fs2), at2 - fz2 * 0.092 * fs2 + ux2 * 0.018 * fs2); nvl += 1
	var nshard = 0; var lump = 0
	for g in gibs:
		if g == staro: staror = g.p - g.b.y * g.cy * g.sc * gsz() * grow(g)
		if g.mush >= 0.0: var fm = fposmod(minf(g.t if g.mush < 1.0 else 9.0, 0.95) * 30.0 + g.f, NF); var fmi = floorf(fm); var gm = g.sc * gsz() * grow(g); put(g.k, g.b.scaled_local(Vector3.ONE * gm), g.p + Vector3(0, 0.15 * (gm - 1.0), 0) - g.b.y * g.cy * gm, NR + ND + fmi, NR + ND + fmod(fmi + 1, NF), fm - fmi, 0.0, minf(0.72, 0.03 + g.mush * 0.6 if g == staro else 0.40 + g.mush * 0.6), g.me, 4.0 + g.mush, g.mask); continue
		if g.lump > 0: setm("drop", lump, Basis().scaled(Vector3.ONE * g.lump), g.p, Color(0.35, 0.03, 0.03)); lump += 1; continue
		var gs = g.sc * (1.24 if not g.mask & TORSO else 1.0) * (1.0 + (gsz() - 1.0) * clampf(g.t * 3.0, 0.0, 1.0)); var fr = fposmod(g.f + (g.t * (28.0 if g.crawl > 0 or g.pull > 0 else 10.0) if not g.on or g.crawl > 0 or g.pull > 0 else 0.0), NF); var fi = floorf(fr); put(g.k, g.b.scaled_local(Vector3(gs * (1.12 if g.flat < 1 else 1.0), gs * (1.06 if g.flat < 1 else 1.0), gs * g.flat)), g.p + Vector3(0, 0.1 * (gs - g.sc), 0) - g.b.y * g.cy * gs, NR + ND + fi, NR + ND + fmod(fi + 1, NF), fr - fi, g.cut, 0.36, g.me, 0, g.mask)
	var nj = 0; for q in junk: var jd = 1.0 if stark <= 0.0 else lerpf(1.0, clampf(Vector2(q[0].x - starp.x, minf(0.0, q[0].z - starp.z) + maxf(0.0, q[0].z - starp.z - 2.2)).length() / 1.7 - 0.55, 0.02, 1.0), stark); setm("junk", nj, q[2].scaled_local(q[3] * jd), q[0], q[4].lerp(Color(0.045, 0.022, 0.020), 0.85) * (1.0 - 0.5 * stark)); nj += 1
	done("junk", nj)
	# your body
	if pl.glass: pl.glass.set_shader_parameter("body", Vector4(c.x, c.y, c.z, Rv if on else 0.0))
	if pl.hose: pl.hose.surface_get_material(0).set_shader_parameter("body", Vector4(c.x, c.y, c.z, Rv if on else 0.0))
	var big := smoothstep(1.35, 1.95, Rv) # from here on you are not one monster with a face, you are a place with people in it
	var inv = Q.inverse(); heap.position = c; heap.visible = Rv > 0.05 and on; hm.set_shader_parameter("R", Rv); hm.set_shader_parameter("wob", wob); hm.set_shader_parameter("tm", t); hm.set_shader_parameter("q", inv); slv += ((vel * 0.62 - slp) * 95.0 - slv * 7.5) * minf(dt, 0.034); slp += slv * minf(dt, 0.034); hm.set_shader_parameter("vel", slp); hm.set_shader_parameter("bump", bumps); hm.set_shader_parameter("gorge", bile); hm.set_shader_parameter("coat", maxf(coat, 0.3)); fmat.set_shader_parameter("aim", Vector4(aim.x, aim.z, blast(), 1.0) if bile >= 1.0 and aimn > 3 and mode == "run" else Vector4(0, 0, 0, 0))
	tm_arm.set_shader_parameter("tm", t); tm_gut.set_shader_parameter("tm", t); tm_vine.set_shader_parameter("tm", t); var ne = 0; var nt = 0; var nm = 0; var nr = 0; var na = 0; var nc = 0; var bone = Color(1, 1, 1)
	if on:
		var tot = total(); var cp = cam.position; fdir.clear(); if ending <= 0 and not den and CH.size() > 1: faces((cp - c).normalized(), wd)
		var fu = PackedVector4Array(); var fa_ = PackedFloat32Array(); for z in 6: var fk = inv * (fdir[z][1] as Vector3) if z < fdir.size() else Vector3.ZERO; fu.append(Vector4(fk.x, fk.y, fk.z, fdir[z][2] if z < fdir.size() else 0.0)); fa_.append(minf(0.75, 0.100 * fsize(fdir[z][0], big) / Rv) if z < fdir.size() else 1.0)
		hm.set_shader_parameter("face", fu); hm.set_shader_parameter("facea", fa_); var pu = PackedVector4Array(); var pv = (cp - c).normalized(); var px_ = Vector3.UP.cross(pv).normalized(); var py_ = pv.cross(px_)
		for z in 2: # somebody is still trying to get out. it does not let them
			var pc = t + z * 3.5; var pn = floorf(pc / 7.0) * 2.0 + z; var pt = fposmod(pc, 7.0); var pd = pv; for w_ in 5: pd = (pv + px_ * 0.62 * sin(pn * 2.4 + w_ * 1.9) + py_ * (0.05 + 0.42 * sin(pn * 3.7 + w_ * 2.6))).normalized(); if not clear_of(pd, 0.66): break
			var pk = inv * pd; pu.append(Vector4(pk.x, pk.y, pk.z, smoothstep(0.0, 0.45, pt) * (1.0 - smoothstep(1.25, 1.65, pt)) * (1.0 + 0.10 * sin(t * 21.0)) if ending <= 0 and not den and Rv > 0.3 else 0.0))
		hm.set_shader_parameter("press", pu); hm.set_shader_parameter("pressa", lerpf(0.44, 0.30, big))
		for i in mini(46, 3 + int(tot * 0.75) + tier * 2):
			var ld = Vector3(sin(i * 2.4) * cos(i * 1.31), sin(i * 1.31) * 0.95 + 0.18, cos(i * 2.4) * cos(i * 1.31)).normalized(); var d = Q * ld; if d.y < -0.4 or clear_of(d, 0.72): continue
			var r = Rv * (0.050 + 0.115 * pow(fmod(i * 0.37 + 0.2, 1.0), 1.6)) * (0.75 + 0.35 / (Rv + 0.4)) * (1.0 + 0.7 * birth); var o = c + d * Rv * 0.955; var blink = 0.1 if sin(t * 0.9 + i * 4.1) > 0.985 else 1.0; var e = ((cp - o).normalized() * (0.75 if i % 3 else 0.2) + d * 0.9 + Vector3(sin(i * 2.3), 0.3 * cos(i * 3.1), cos(i * 1.7)) * (0.30 if i % 3 else 0.7) + (Vector3(sin(t * 1.7 + i), 0, cos(t * 1.3 + i * 2)) * 0.22 if laugh <= 0 else Vector3(sin(t * 13.0 + i * 1.7), 0, cos(t * 13.0 + i * 1.7)) * 0.75)).normalized(); 
			if i % 11 == 0 and Rv > 0.4 and nt < 200: # this one has teeth where the lashes were, and it bites when it blinks
				r *= 1.7; blink = 0.35 + 0.65 * smoothstep(-0.6, 0.2, sin(t * 2.6 + i)); var eb = upto(e); for j in 26: var a = j / 26.0 * TAU; var out = eb * Vector3(cos(a), 0, sin(a)); var lean = (e * (0.75 + 0.2 * sin(j * 3.7)) - out * (1.25 - 0.8 * blink)).normalized(); var tg = e.cross(out).normalized(); tg = (tg - lean * tg.dot(lean)).normalized(); setm("tooth", nt, Basis(tg, lean, tg.cross(lean)).scaled_local(Vector3(r * 0.21, r * (0.42 + 0.26 * absf(sin(j * 2.3))), r * 0.21)), o + eb * Vector3(cos(a) * r * 1.06, r * 0.34, sin(a) * r * (0.30 + 0.76 * blink)), Color(1, 1, 1).lerp(Color(0.42, 0.31, 0.16), absf(sin(j * 1.9)))); nt += 1
			setm("eye", ne, upto(e).scaled_local(Vector3(r, r * (1.0 + 0.12 * wob), r * blink)), o); ne += 1
		for i in maxi(1, DB.maws(lv("maw"))):
			var d = mdir(i); var ch: P = null; for p in ps: if p.st == CHEW and p.slot == i: ch = p
			var op = (0.45 + 0.55 * absf(cos(ch.t / 0.17 * PI))) if ch else ((0.35 + 0.65 * absf(sin(t * 25.0 + i))) if laugh > 0 else 0.5 + 0.35 * sin(t * (4 + i) + i * 2)); var r = Rv * ((0.36 if i == 0 else 0.29) if lv("maw") > 0 else 0.24) + (0.12 if ch else 0.0); r *= 1.0 + (0.8 if born == "maw" else 0.25) * birth; var b = upto(d); var o = c + d * Rv * 0.96
			setm("maw", nm, b.scaled_local(Vector3(r * 1.1, r * 0.17, r * (0.35 + 0.55 * op))), o); nm += 1; for z in 3: if ten.size() < 40: var x_ = (z - 1) * 0.52 + 0.08 * sin(t * 1.7 + z); var dz = 0.32 + 0.50 * op; ten.append([o + b * Vector3(x_ * r, r * 0.42, -dz * r), o + b * Vector3((x_ + 0.06 * sin(t * 3.0 + z)) * r, r * (0.36 - 0.10 * op), 0.0) + Vector3(0, -0.18 * r * op, 0), o + b * Vector3((x_ + 0.12) * r, r * 0.42, dz * r), 0.011 * r, i * 5.0 + z]) # spit, or something like it
			var n = 20 if i == 0 else 15
			for ring in 3: for j in n: var a = (j + ring * 0.5) / n * TAU + 0.05 * sin(j * 5.3 + i); var q = 1.0 - ring * 0.21; var lp = Vector3(cos(a) * r * 1.02 * q, r * (0.30 - ring * 0.2), sin(a) * r * (0.32 + 0.55 * op) * q); var dn2 = (b * Vector3(-cos(a) * 0.55, 0.62, -sin(a) * (0.5 + 0.7 * (1.0 - op)))).normalized(); var L = r * (0.24 + 0.52 * pow(fmod(j * 0.618 + ring * 0.4, 1.0), 1.4)) * (1.0 - ring * 0.2) * 0.72; var tg = (b * Vector3(-sin(a), 0.0, cos(a) * (0.32 + 0.55 * op))).normalized(); dn2 = (dn2 + tg * 0.34 * sin(j * 7.7 + ring * 2.0)).normalized(); tg = (tg - dn2 * tg.dot(dn2)).normalized(); var rot_ = fmod(j * 0.37 + ring * 0.21 + i * 0.13, 1.0); if rot_ < 0.88: setm("tooth", nt, Basis(tg, dn2, tg.cross(dn2)).scaled_local(Vector3(r * (0.085 + 0.070 * fmod(j * 0.417 + ring * 0.3, 1.0) - 0.015 * ring), L * 1.12, r * 0.12)), o + b * lp, Color(0.52, 0.44, 0.33).lerp(Color(0.34, 0.22, 0.12), rot_) if rot_ > 0.24 else Color(0.17, 0.10, 0.055)); nt += 1
		var nb = 0; for i in 5 * stg: # boils that fill and burst
			var ld = Vector3(sin(i * 2.7 + 2) * cos(i * 1.7), sin(i * 1.7) * 0.8 + 0.3, cos(i * 2.7 + 2) * cos(i * 1.7)).normalized(); var d = Q * ld; if d.y < -0.3 or clear_of(d, 0.84): continue
			var u = fposmod(t * (0.16 + 0.05 * (i % 4)) + i * 0.37, 1.0); var br = Rv * (0.045 + 0.085 * u * u) * (1.0 + 0.05 * sin(t * 30 * u)); if u < 0.03 and mode == "run" and randf() < 0.35: spray(c + d * Rv * 1.08, 7, 1.0, d * 2.4, 1.6, 1)
			setm("boil", nb, upto(d).scaled_local(Vector3(br, br * 0.75, br)), c + d * Rv * 0.98, Color(0.32, 0.075, 0.085).lerp(Color(0.40, 0.25, 0.16), u * u * u)); nb += 1
		done("boil", nb)
		var tors := 0; var spd = vel.length(); wph += dt * (0.35 + spd * 0.75 / (0.6 + Rv * 0.5)); clk += dt * spd; if ending <= 0 and not den and kills > 0 and CH.size() > 1: # you walk on them now, and their knees go the wrong way
			var hd = vel / spd if spd > 0.4 else Vector3(0, 0, 1); var nl = mini(3 + kills / 5, 10 - 2 * thrift); var ls = 0.42 + Rv * 0.68; if clk > 1.1 + Rv * 0.5: clk = 0.0; sfx.play("thud", -13, 1.7)
			for i in nl:
				var an = (i + 0.5) / nl * TAU + 0.25 * sin(i * 3.7); var od = Vector3(sin(an), 0, cos(an)); if od.dot(wd) > 0.62: continue
				var u = fposmod(wph + i * 0.618, 1.0); var up = (Vector3.UP - od * (0.46 + 0.10 * sin(i * 2.3))).normalized(); var fw = -hd * 0.85 + od * 0.5; fw = (fw - up * fw.dot(up)).normalized(); var lb = Basis(up.cross(fw), up, fw); var fr = u * NR; var fi = floorf(fr); var L_ = LL if i % 2 else LR
				put((i * 3 + 1) % (CH.size() - 1), lb.scaled_local(Vector3.ONE * ls), Vector3(pos.x, 0.0, pos.z) + od * (Rv * 0.90 + 0.40 * ls), fi, fmod(fi + 1, NR), fr - fi, 0.0, 0.22 + 0.08 * (i % 3), 0.0, 0.0, L_)
		if stg >= 2 or lgot > 0: for i in mini(7 + int(coat * 5) + int(Rv * 2.0) + int(big * 6.0), (4 * (stg - 1) if stg >= 2 else 0) + int(lgot * 0.7) + int(coat * 10)): # arms, then legs, of people you ate, still moving
			var ld = Vector3(sin(i * 2.9 + 4) * cos(i * 1.13), sin(i * 1.13) * 0.8 + 0.25, cos(i * 2.9 + 4) * cos(i * 1.13)).normalized(); var d = Q * ld; if d.y < -0.35 or d.dot(wd) > 0.62 or clear_of(d, 0.70): continue
			var leg = false; var hb = upto(d, i * 1.3) * Basis(Vector3.FORWARD, 0.55 * signf(sin(t * (5 + i % 3) + i * 2)) * pow(absf(sin(t * (5 + i % 3) + i * 2)), 0.35)); var fr = fposmod(t * 22.0 + i * 7.0, NF); var fi = floorf(fr); var hs = lerpf(0.75 + Rv * 0.34 + maxf(0.0, Rv - 1.4) * 0.55, Rv * (0.46 + 0.22 * fmod(i * 0.618, 1.0)), big)
			if leg: hb = hb * Basis(Vector3.RIGHT, PI)
			put(i % (CH.size() - 1), hb.scaled_local(Vector3.ONE * hs), c + d * Rv * 0.93 - hb.y * (0.86 if leg else 1.40) * hs, NR + ND + fi, NR + ND + fmod(fi + 1, NF), fr - fi, 0, 0.26, 0.10 * (i % 4), 0, LL if leg else (AL if i % 2 else AR))
		if ending <= 0 and not den and CH.size() > 1 and Rv > 0.75: for i in (15 if big < 0.5 else 30): # still alive in there, up to the ribs
			var ld = Vector3(sin(i * 2.39996 + 0.7) * cos(i * 1.7), sin(i * 1.7) * 0.75 + 0.20, cos(i * 2.39996 + 0.7) * cos(i * 1.7)).normalized(); var d = Q * ld; if d.y < -0.25: continue
			var vw = (cp - c).normalized(); var se = d.dot(vw); if se < -0.35 or se > 0.66 or d.dot(wd) > 0.60 or clear_of(d, 0.70) or tors >= mini(2 + kills / 6, 6 + int(big * 4.0) - thrift): continue
			tors += 1; var pull = smoothstep(-0.35, -0.12, se) * (1.0 - smoothstep(0.50, 0.66, se)); var hs = lerpf(0.78 + Rv * 0.66 + maxf(0.0, Rv - 1.8) * 0.35, Rv * 0.66, big) * (0.92 + 0.16 * fmod(i * 0.618, 1.0)) * (1.0 + 0.03 * sin(t * 7.0 + i)); var up = (d - vw * d.dot(vw) * 0.90 + Vector3(sin(t * 3.1 + i * 2), 0, cos(t * 2.7 + i)) * 0.26).normalized(); var fz = cp - (c + d * Rv); fz = (fz - up * fz.dot(up)).normalized(); var hb = Basis(up.cross(fz), up, fz); var fr = fposmod(t * 17.0 + i * 5.0, NF); var fi = floorf(fr)
			put(i % (CH.size() - 1), hb.scaled_local(Vector3.ONE * hs), c + d * Rv * 0.92 - hb.y * (0.98 + 0.55 * (1.0 - pull)) * hs, NR + ND + fi, NR + ND + fmod(fi + 1, NF), fr - fi, 0.90, 0.36 + 0.08 * (i % 3), 0.07 + 0.12 * float(i % 4 == 3), 0, TORSO | HEAD | (AL if i % 4 else 0) | (AR if i % 5 else 0)); if ncol < 40: var cs = 0.160 * hs; setm("collar", ncol, upto((d * 0.75 + hb.y.normalized() * 0.5).normalized(), i * 1.0).scaled_local(Vector3(cs, cs * (0.6 + 0.7 * pull), cs)), c + d * Rv * 0.94); ncol += 1
		if ending <= 0 and not den and CH.size() > 1: # and their faces, which it kept, and grew
			var vw = (cp - c).normalized(); var bare = []; for q in CH.size() - 1: if not CH[q] in ["worker", "chef", "cop", "soldier", "vest"]: bare.append(q)
			for fq in (fdir if bare.size() else []):
				var i: int = fq[0]; var d: Vector3 = fq[1]
				var k: int = bare[(i + i / bare.size()) % bare.size()]; var by = bodies[CH[k]]; var ns: Vector3 = by.nose; var fb: Basis = by.face
				var out = (d + vw * 1.0).normalized(); var up = Vector3.UP * 0.8 + Vector3(0, 0, -0.6) + Q * Vector3(sin(i * 3.0), 0.0, cos(i * 3.0)) * 0.55; up = (up - out * up.dot(out)).normalized(); up = up.rotated(out, 0.10 * sin(t * 2.3 + i * 1.9))
				var hb = Basis(up.cross(out), up, out) * fb.transposed(); var fs = fsize(i, big) * (1.0 + 0.03 * sin(t * 6.3 + i)); var at = c + d * Rv * lerpf(0.80, lerpf(1.02, 0.97, big), fq[2]) + out * 0.058 * fs
				put(k, hb.scaled_local(Vector3.ONE * fs), at - hb * (ns * fs), NR, NR, 2.02 + 0.1 * [0, 1, 3, 4, 5, 6, 3][i % 7], 0.0, 0.33 + 0.05 * (i % 4), 0.10, 0, HEAD)
				if nvl < 12: setm("veil", nvl, Basis(up.cross(out) * 0.076 * fs, out * 0.070 * fs, -up * 0.108 * fs), at - out * 0.090 * fs + up * 0.018 * fs); nvl += 1
				var sx = hb.x.normalized(); for z in 3: if ten.size() < 40: var sg = -1.0 if (z + i) % 2 else 1.0; var ex_ = at + hb * Vector3.ZERO; ten.append([c + (at + (sx * sg * 0.24 + up * (0.16 - 0.17 * z)) * fs - c).normalized() * Rv * 0.98, ex_ + (sx * sg * 0.15 + up * (0.10 - 0.10 * z)) * fs - out * 0.01 * fs, ex_ + (sx * sg * (0.075 - 0.02 * z) + up * (0.075 - 0.085 * z)) * fs - out * 0.035 * fs, 0.026 * fs, i * 3.0 + z])
		if lv("ribs") > 0: for i in 8 + 9 * lv("ribs"): var ld = Vector3(sin(i * 2.39996 + 1) * cos(i * 0.93), sin(i * 0.93) * 0.9 + 0.2, cos(i * 2.39996 + 1) * cos(i * 0.93)).normalized(); var d = Q * ld; if d.y > -0.45: var L = (0.22 + Rv * (0.34 + 0.16 * fmod(i * 0.71, 1.0))) * (1.0 + (1.3 if born == "ribs" else 0.3) * birth); setm("rib", nr, upto((d + Q * Vector3(sin(i * 5), cos(i * 3), sin(i * 2)) * 0.28).normalized(), i).scaled_local(Vector3(L * 0.2, L, L * 0.2)), c + d * Rv * 0.9, bone); nr += 1
		var idx = 0
		for a in arms:
			var an = idx / float(arms.size()) * TAU + sin(t * 0.5 + idx) * 0.25; idx += 1
			var jk = floorf(t * 1.7 + a.ph * 3.1); var j0 = sin(jk * 12.9 + a.ph * 7.0); var j1 = sin(jk * 7.7 + a.ph * 5.0); if not a.p: var L = (Rv * 0.95 + 0.72) * (0.72 + 0.75 * fmod(a.ph * 0.618 + idx * 0.37, 1.0) + 0.16 * j1) * (1.0 + 0.8 * birth) + birth * 0.5 * sin(t * 31.0 + a.ph * 3.0); an += 0.34 * j0; var g = c + Vector3(cos(an) * L, 0.0, sin(an) * L) - vel * 0.07; g.y = 0.07 + (Rv * 0.9 + 0.5 * absf(j0) if j1 > 0.72 else 0.10 * maxf(0.0, j0)); a.tip = a.tip.lerp(g, 1.0 - exp((-16.0 if fposmod(t * 1.7 + a.ph * 3.1, 1.0) < 0.35 else -2.5) * dt)) # most of them hang and drag, until something in there twitches
			var tip = a.tip; var dx = Vector3(tip.x - c.x, 0, tip.z - c.z); dx = dx.normalized() if dx.length() > 0.01 else Vector3.RIGHT; var sh = c + dx * Rv * 0.72 + Vector3(0, Rv * 0.32, 0); var w = 0.075 + Rv * 0.04; var el = (sh + tip) * 0.5 + Vector3(sin(jk + a.ph) * 0.34, 0.34 * j1 + 0.05, cos(jk * 1.7 + a.ph) * 0.34) * (0.6 + 0.4 * Rv) * (0.25 if a.p else 1.0) + (Vector3(-dx.z, 0, dx.x) * (0.30 if idx % 2 else -0.30) + Vector3(0, 0.46 + 0.14 * j1, 0)) * (0.0 if a.p else 0.5 + 0.55 * Rv); el.y = maxf(el.y, 0.10); setm("arm", na, Basis(sh, el, tip), Vector3(w * 1.6, w * 0.62, a.ph)); na += 1
			var fd = (tip - el).normalized(); for j in 4: var q = j / 4.0 * TAU + a.ph; var side = fd.cross(Vector3(0.3, 1, 0.2)).normalized().rotated(fd, q); setm("claw", nc, upto((fd + side * (0.25 if a.p else 0.75)).normalized(), q).scaled_local(Vector3(w * 0.60, w * 2.1, w * 0.60)), tip + side * w * 0.40, Color(1, 1, 1)); nc += 1
		if tong.t >= 0 and tong.has("tip"): var s0 = c + tong.dir * Rv * 0.8; var s2: Vector3 = tong.tip; setm("arm", na, Basis(s0, (s0 + s2) * 0.5 + Vector3(0, -0.25 + 0.35 * sin(t * 26), 0), s2), Vector3(0.17 + Rv * 0.05, 0.13, 3.3)); na += 1
	for i in CH.size(): var u: MultiMesh = pm[i]; u.visible_instance_count = pcnt[i]; if pcnt[i] > 0: rs.multimesh_set_buffer(u.get_rid(), pbuf[i])
	for i in lmm.size(): var u: MultiMesh = lmm[i]; if u.visible_instance_count != lcnt[i] or lcnt[i] > 0: u.visible_instance_count = lcnt[i]; if lcnt[i] > 0: rs.multimesh_set_buffer(u.get_rid(), lbuf[i])
	done("stump", nst); done("collar", ncol)
	for q in loose.eye: if no_ < 90: setm("orb", no_, q[0], q[1]); no_ += 1
	done("orb", no_)
	for q in loose.tooth: setm("tooth", nt, q[0], q[1], bone); nt += 1
	var nh = 0; for q in loose.claw: setm("hand", nh, q[0], q[1]); nh += 1
	done("hand", mini(nh, 70)); done("veil", nvl)
	done("eye", ne); done("tooth", nt); done("maw", nm); done("rib", nr); done("arm", na); done("claw", nc)
	var ng = 0
	if on: for q in ten: setm("gut", ng, Basis(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.7, q[4])); ng += 1
	var nv = 0
	for g in teth: if nv < 40: var q: P = g[1]; var e = Vector3(q.x, 1.05, q.z); var u = clampf(g[2] / 0.09, 0, 1); var tp = g[0].lerp(e, u); var th = 0.10 * gsz() * (1.0 + 0.3 * sin(t * 30.0 + g[0].x)); setm("vine", nv, Basis(g[0], (g[0] + tp) * 0.5 + Vector3(0, 0.9 * (1.0 - g[2] * 1.4), 0), tp), Vector3(th, th * 0.55, g[0].x)); nv += 1
	done("vine", nv)
	for r in ropes: var a = r.a.p; var b = r.b.p; var l = a.distance_to(b); var sag = maxf(0.0, r.len - l) * 0.42; var m = (a + b) * 0.5 + Vector3(sin(r.s) * sag, -sag, cos(r.s) * sag); m.y = maxf(m.y, -minf(a.y, b.y) + 0.06); var th = r.w * clampf(1.4 - l / r.len * 0.6, 0.45, 1.1); setm("gut", ng, Basis(a, m, b), Vector3(th, th, r.s)); ng += 1
	if on and not den: for i in mini(6, tier + 2): if ng < 146: var d = Vector3(sin(i * 2.1 + t * 0.1), 0.05, cos(i * 2.1 + t * 0.1)); var s0 = c + d * Rv * 0.93; var e = s0 + d * (0.35 + Rv * 0.3) - vel * 0.16; e.y = 0.05; setm("gut", ng, Basis(s0, (s0 + e) * 0.5 + Vector3(0, -0.1, 0), e), Vector3(0.05 + Rv * 0.015, 0.035, i)); ng += 1
	done("gut", ng)
	for s in shards: setm("shard", nshard, upto(s[1]).scaled_local(Vector3(0.07, 0.42, 0.07)), s[0], bone); nshard += 1
	done("shard", nshard)
	var tl: Array = []; var tw_: Array = []
	for p in ps: if p.gun > 0 and p.take > 0 and p.st == FLEE and tl.size() < 6: tl.append(Vector4(p.x, p.z, p.gx, p.gz)); tw_.append(Vector2(1.0 - p.take / 1.05, 0.0) if p.gun == 1 else Vector2(1.0 - p.take / 1.25, 1.9 + R * 0.35))
	while tl.size() < 6: tl.append(Vector4.ZERO); tw_.append(Vector2(-1, 0))
	fmat.set_shader_parameter("tele", tl); fmat.set_shader_parameter("telk", tw_); fmat.set_shader_parameter("tw", R * 0.35 + 0.35)
	fmat.set_shader_parameter("me", Vector3(pos.x, pos.z, Rv if on else 0.0)); var sv = Vector4(starp.x, starp.z, 2.0, smoothstep(0.0, 1.0, stark) if on else 0.0); fmat.set_shader_parameter("star", sv); RenderingServer.global_shader_parameter_set("spot", Vector4(sv.x, sv.y, 2.6, sv.w)); var so_ = Vector4(staror.x, staror.z, 0.0 if staro != null and starl > 0.6 else 1.0, sv.w); for m in pmats: m.set_shader_parameter("star", so_)
	fmat.set_shader_parameter("ring", Vector4(rings[-1][0], rings[-1][1], rings[-1][3] * sqrt(rings[-1][2]), 1.0 - rings[-1][2]) if rings.size() else Vector4(0, 0, 0, 0))
	for i in mini(dn, DM - lump): var v = dv[i]; var s = v.length() + 0.01; var ropy = db[i] == 1; var r = dr[i] * (0.55 if ropy else 1.0); var hq = fmod(dr[i] * 7919.0, 1.0); var str_ = 0.42 if hq > 0.72 else 0.86; r *= str_ * clampf(1.45 - 1.5 * dp[i].y / cam.position.y, 0.10, 1.0); setm("drop", lump, upto(v / s).scaled_local(Vector3(r, r * (1 + minf(s, 9.0) * (0.60 if ropy else (0.17 if hq > 0.72 else 0.03))), r * (0.6 + 0.5 * hq))), dp[i], [Color(0.25, 0.002, 0.004).lerp(Color(0.13, 0.001, 0.003), hq), Color(0.13, 0.12, 0.028), Color(0.80, 0.72, 0.50)][db[i]]); lump += 1
	done("drop", lump)
	for i in 3:
		var a = t * (0.5 + 0.13 * i) + i * 2; var l = spots[i]; var to = Vector3(cos(a) * 7 + l.position.x * 0.3, 0, sin(a * 1.3) * 7); var run = not den
		match pi:
			0: to = pos + Vector3(cos(t * 3.4 + i * PI), 0, sin(t * 3.4 + i * PI)) * 7; run = run and panic
			1: run = run and (i == 2 or fposmod(t * 2.6 + i * 0.5, 1.0) < 0.5); l.position = pos + Vector3([-7, 7, 0][i], 9, -4); to = pos + Vector3([-2, 2, 0][i], 0, -2)
		l.look_at(to, Vector3(0.1, 0, 1)); var d = (to - l.position).normalized(); cones[i].visible = run and pi == 2; if cones[i].visible: cones[i].transform = Transform3D(upto(-d), l.position + d * 4.75)
		l.visible = run
	if den:
		cam.position = Vector3(0, 7.6, 14.2 - 1.1 * birth) + Vector3(sin(tt * 61.0), sin(tt * 53.0), 0) * shake * 0.12; cam.look_at(Vector3(0, web.look_y(), 3), Vector3.UP); key.position = Vector3(-4, 8, 8); key.look_at(Vector3(0, 0.8, 3), Vector3.UP); return
	lead = lead.lerp(vel * 0.22, 1.0 - exp(-2.6 * dt)); var k = 1.0 - exp(-9.0 * dt); punch = maxf(0.0, punch - dt); pcd -= dt; var lean = (pat - pos) * 0.5; lean.x = clampf(lean.x, -cdist * 0.05, cdist * 0.05); lean.z = clampf(lean.z, -cdist * 0.14, cdist * 0.14); look = look.lerp((pos + lean if punch > 0.0 else pos + lead) + Vector3(0, 0, (0.7 + R * 0.5) * stark), k); if burst_t > 0.0: burst_t -= dt; if burst_t <= 0.0: cdist += 2.0 + R * 0.8 # right up in it, then all the way out
	cdist = lerpf(cdist, (far_off(R) + (0.8 if mad > 0 else 0.0)) * (0.92 if burst_t > 0.0 else 1.0 + 0.12 * stark), 1.0 - exp((-7.0 if burst_t > 0.0 or punch > 0.0 else -2.2 if cdist < far_off(R) else -1.5) * dt)); var D = cdist - minf(kick * 0.6, cdist * 0.05); var sk = shake * shake * 0.55; var j = Vector3(sin(tt * 61.0) + sin(tt * 37.0 + 1.0), sin(tt * 53.0 + 2.0) + sin(tt * 41.0), 0) * sk; cam.position = Vector3(look.x, D * 0.78, look.z + D * 0.63) + j; cam.look_at(Vector3(look.x, R * 0.55, look.z - 0.4) + j * 0.5, Vector3.UP); var far = maxf(0.0, R - 1.0); key.spot_range = 36.0 + far * 9.0; key.spot_angle = minf(56.0, 38.0 + far * 5.0); key.light_energy = Place.D[pi].key[1] * 0.86 * (1.0 + 2.0 * far); env.fog_density = lerpf(0.012 / (1.0 + 0.9 * far), 0.0105, big); env.fog_light_color = Place.D[pi].fog.lerp(Color(0.085, 0.110, 0.150), big * 0.85); env.ambient_light_energy = Place.D[pi].amb * 2.1 * (1.0 + 1.5 * minf(far, 2.0)); key.position = pos + Vector3(-5.5 - far, 13 + R + far, 4.5 + far); key.look_at(pos, Vector3(0, 0, -1))
func overlay(W: float, H: float): # what lands on the glass
	for l in lens:
		l[3] -= get_process_delta_time(); l[1] += get_process_delta_time() * l[2] * 0.10; var k: int = l[4]; hud.draw_texture_rect_region(stamps, Rect2(l[0] * W - l[2] * 0.5, l[1] - l[2] * 0.5, l[2], l[2]), Rect2((k % 4) * 256 + 4, (k / 4) * 256 + 4, 246, 246), Color(0.34, 0.004, 0.01, clampf(l[3], 0, 1) * 0.8))
	lens = lens.filter(func(l): return l[3] > 0)
	if flash > 0: hud.draw_rect(Rect2(0, 0, W, H), Color(0.45, 0.0, 0.01, flash * 0.40 * (1.0 - 0.9 * stark)))
func draw_hud():
	if mode != "run": overlay(hud.size.x, hud.size.y); return
	var W = hud.size.x; var H = hud.size.y; var top = 14.0 + maxf(0.0, DisplayServer.get_display_safe_area().position.y / maxf(1.0, DisplayServer.window_get_size().y) * H if OS.has_feature("mobile") else 0.0)
	var lf = clampf(life / lmax, 0, 1); hud.draw_rect(Rect2(16, top, W - 32, 9), Color(0.12, 0.02, 0.02, 0.85)); hud.draw_rect(Rect2(16, top, (W - 32) * lf, 9), Color(0.86, 0.13, 0.09).lerp(Color(1, 0.7, 0.4), 0.5 + 0.5 * sin(tt * 14) if life < 6 and panic else 0.0)); if kills != kseen: kseen = kills; kbump = 1.0
	kbump = maxf(0.0, kbump - get_process_delta_time() * 5.0); tx(anton, "%d eaten" % kills, Vector2(W - 16, top + 40), 25 + int(8.0 * kbump), Color(1, 0.95, 0.88).lerp(Color(1.0, 0.62, 0.30), kbump), 2); var mnow = floorf(mult()); if mnow != mseen: mseen = mnow; mshow = 1.6
	mshow = maxf(0.0, mshow - get_process_delta_time())
	var goal = mark(goaln); var from = mark(goaln - 1) if goaln > 0 else tall0; var gu = clampf((tall - from) / maxf(0.01, goal - from), 0, 1); gbar = lerpf(gbar, gu, 0.18) if gu >= gbar - 0.02 else gu; var gw = W * 0.54; var gold = Color(1.0, 0.78, 0.36); var near = gbar > 0.85
	tx(anton, mt(tall), Vector2(16, top + 48), 36 + int(14.0 * gpop + 3.0 * minf(1.0, wob)), Color(1, 0.96, 0.90).lerp(gold, gpop), 0) # how big you are. the one number that matters
	hud.draw_rect(Rect2(14, top + 55, gw + 4, 15), Color(0.04, 0.0, 0.0, 0.9)); hud.draw_rect(Rect2(16, top + 57, gw, 11), Color(0.16, 0.03, 0.03, 0.95)); hud.draw_rect(Rect2(16, top + 57, gw * gbar, 11), (Color(0.80, 0.08, 0.06) if goaln == 0 else gold).lerp(Color.WHITE, gpop + (0.25 + 0.25 * sin(tt * 11.0) if near else 0.0))); hud.draw_rect(Rect2(16, top + 58, gw * gbar, 3), Color(1, 0.8, 0.7, 0.28))
	if title <= 0.6: var tw_ = anton.get_string_size(mt(tall), HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x; tx(anton, "/ " + mt(goal), Vector2(24 + tw_ + 10.0 * gpop, top + 48), 22, gold if goaln > 0 or near else Color(0.90, 0.74, 0.62), 0); if goaln > 0: tx(bold, MARK[mini(goaln + 1, MARK.size() - 1)], Vector2(16, top + 90), 17, gold, 0) # size, target, one thick bar
	if panic or going: var cc = Vector2(W / 2 + 26, top + 32); var ck = Color(1, 0.95, 0.88) if life >= 6 else Color(1, 0.35, 0.2); hud.draw_circle(cc, 11, Color(0.05, 0, 0, 0.8)); hud.draw_arc(cc, 9, 0, TAU, 24, ck, 2.0, true); hud.draw_line(cc, cc + Vector2(0, -6), ck, 2.0); hud.draw_line(cc, cc + Vector2.from_angle(tt * 3.0) * 5.0, ck, 2.0)
	if panic or going: tx(anton, "%d" % ceili(maxf(0.0, life)), Vector2(W / 2 + 54, top + 42), 27 + (int(6.0 * absf(sin(tt * 7.0))) if life < 6 else 0), Color(1, 0.95, 0.88) if life >= 6 else Color(1, 0.35, 0.2), 1)
	if gi < want.size(): # the next thing you want, filling up as you eat
		var nx = want[gi]; var had = gsum; var u = clampf((save.kg + kg - had) / nx[0], 0, 1); nbar = lerpf(nbar, u, 0.2) if absf(nbar - u) < 0.6 else u; var by = top + (97 if goaln > 0 else 80)
		if nbar > 0.7 or rdy > 0.0: hud.draw_rect(Rect2(16, by, W * 0.42, 5), Color(0.10, 0.03, 0.02, 0.85)); hud.draw_rect(Rect2(16, by, W * 0.42 * nbar, 5), Color(1.0, 0.66, 0.22).lerp(Color.WHITE, rdy + (0.35 + 0.35 * sin(tt * 10) if nbar > 0.85 else 0.0))); tx(bold, "Next: " + gname(nx[1]), Vector2(16, by + 20), 14 + int(5 * rdy), Color(1.0, 0.82, 0.55), 0)
	if mult() > 1.05 and mshow > 0.0 and mode == "run": tx(anton, "x%.1f" % mult(), Vector2(W - 16, top + 70), 17 + mini(9, int(mult())), Color(1, 0.75, 0.35) if mad <= 0 else Color(1, 0.45, 0.25), 2)
	if mode == "run" and (dep >= 0.15 or ldt > 0.0) and stark < 0.4: # how sick this is getting
		var rk = int(dep); var hot = rk / 5.0; var rc = Color(0.93, 0.70, 0.50).lerp(Color(1.0, 0.16, 0.10), hot); var jx = sin(tt * 47.0) * hot * 2.5; if rk > 0: tx(anton, RK[rk], Vector2(16 + jx, top + 144 + cos(tt * 39.0) * hot * 2.0), 23 + 2 * rk, rc, 0)
		hud.draw_rect(Rect2(16, top + 151, 104, 6), Color(0.10, 0.02, 0.02, 0.85)); hud.draw_rect(Rect2(16, top + 151, 104 * fmod(dep, 1.0), 6), rc); if ldt > 0.0: tx(bold, ldeed.capitalize(), Vector2(16, top + 173), 14 + int(3 * ldt), Color(1, 0.88, 0.78, clampf(ldt * 3.0, 0, 1)), 0)
	hf = maxf(0.0, 1.0 - 1.4 * stark) # words vanish for the kill, they do not ghost
	for p in pops: p[1] -= get_process_delta_time(); var a = clampf(p[1] * 3, 0, 1); if not cam.is_position_behind(p[2]): var q = cam.unproject_position(p[2]) / (Vector2(get_viewport().size) / hud.size if get_viewport().size.x != int(hud.size.x) else Vector2.ONE) if false else cam.unproject_position(p[2]); tx(anton, p[0], Vector2(clampf(q.x, 90, W - 90), maxf(q.y, top + 150)) - Vector2(0, (1.2 - p[1]) * 30), p[3], Color(1, 0.93, 0.82, a), 1)
	while pops.size() > 3: pops.pop_front()
	pops = pops.filter(func(p): return p[1] > 0); hf = 1.0
	collection(W, top)
	var fy = top + 116.0 # small running tally, top right
	for f in (feed.slice(0, 1) if stark < 0.4 else []):
		f[1] -= get_process_delta_time(); f[2] = maxf(0.0, f[2] - get_process_delta_time() * 5.0); var a = clampf(f[1] * 2.0, 0, 1); var cn = float(save.xp.get(f[0], 0)); var l = xl(cn); var n0 = 12.0 * (pow(1.7, l) - 1.0); var n1 = 12.0 * (pow(1.7, l + 1) - 1.0)
		tx(bold, "%s  %d" % [WHO.get(f[0], f[0].capitalize()), int(cn)], Vector2(W - 16, fy), 13 + int(3 * f[2]), Color(1, 0.92, 0.82, a), 2); hud.draw_rect(Rect2(W - 86, fy + 4, 70, 3), Color(0.12, 0.03, 0.03, 0.8 * a)); hud.draw_rect(Rect2(W - 86, fy + 4, 70 * clampf((cn - n0) / (n1 - n0), 0, 1), 3), Color(1.0, 0.66, 0.22, a).lerp(Color(1, 1, 1, a), f[2])); fy += 22.0
	feed = feed.filter(func(f): return f[1] > 0)
	var cy = top + 206.0 + (H * 0.27 - top - 120.0 if title > 0 else 0.0)
	hf = maxf(0.0, 1.0 - 1.4 * stark); if calls.size() > 1: calls.resize(1) # one thing said at a time
	for i in calls.size(): var q = calls[i]; q[1] = minf(q[1], 1.3) - get_process_delta_time(); var z = int(clampf(q[2] * 0.74, 22, 34) * [1.0, 0.72, 0.56][i]); z = int(minf(z, z * W * 0.62 / maxf(1.0, anton.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, z).x))); tx(anton, q[0], Vector2(16, cy), z, Color(1, 0.94, 0.84, clampf(q[1] * 8.0, 0, 1)), 0); cy += z * 1.05 + 5
	calls = calls.filter(func(q): return q[1] > 0); hf = 1.0
	var bw = minf(W * 0.62, 280); var br = Rect2((W - bw) / 2, H - 82, bw, 44); var now = bile >= SPIT and mad <= 0 and ending <= 0 and ps.any(func(p): return p.take <= PARRY and aimed(p)); var full = bile >= 1 or now; hud.draw_rect(br, Color(0.06, 0.07, 0.02, 0.85)); hud.draw_rect(Rect2(br.position, Vector2(bw * (1.0 if now else bile), 44)), Color(1.0, 0.95, 0.45) if now else Color(0.72, 0.80, 0.14).lerp(Color.WHITE, 0.18 + 0.18 * sin(tt * 9)) if full else Color(0.44, 0.49, 0.10)); hud.draw_rect(br, Color(0.90, 0.95, 0.45) if full else Color(0.30, 0.34, 0.12), false, 2); tx(anton, "Vomit now!" if now else (("Vomit on %d" % aimn if aimn > 3 else "Tap to vomit") if full else "Bile"), br.get_center() + Vector2(0, 8), 21, Color(0.10, 0.11, 0.02) if full else Color(0.85, 0.88, 0.62), 1, false)
	if title > 0: title -= get_process_delta_time(); tx(anton, Place.D[pi].n, Vector2(W / 2, H * 0.27), 46, Color(1, 0.93, 0.84, clampf(title, 0, 1)), 1); tx(anton, "Get to %s" % mt(mark(goaln)), Vector2(W / 2, H * 0.27 + 36), 30, Color(1.0, 0.78, 0.36, clampf(title, 0, 1)), 1); if blv() > 0: tx(bold, "Body level %d: %d%% bigger" % [blv0, roundi((pow(1.0 + 0.04 * blv0, 0.44) - 1.0) * 100)], Vector2(W / 2, H * 0.27 + 62), 18, Color(1, 0.75, 0.35, clampf(title, 0, 1)), 1)
	var ly = br.position.y - 30; var lw = bw; var lx = br.position.x; var fz = mad > 0; var lu = clampf(mad / (5.0 + lv("frenzy")), 0, 1) if fz else clampf(limbs / float(fneed()), 0, 1); limu = lerpf(limu, lu, 0.25)
	hud.draw_rect(Rect2(lx, ly, lw, 20), Color(0.09, 0.015, 0.02, 0.85)); hud.draw_rect(Rect2(lx, ly, lw * limu, 20), Color(1.0, 0.24, 0.10).lerp(Color(1, 0.8, 0.5), 0.5 + 0.5 * sin(tt * 22)) if fz else Color(0.62, 0.07, 0.06).lerp(Color(1, 0.6, 0.45), lpop)); hud.draw_rect(Rect2(lx, ly, lw, 20), Color(0.85, 0.35, 0.28) if limu > 0.8 or fz else Color(0.40, 0.12, 0.10), false, 2)
	tx(anton, ("Frenzy" if taste == "" else "Frenzy: " + DB.U[taste].n) if fz else "Limbs  %d / %d" % [limbs, fneed()], Vector2(W / 2, ly + 16), 15 + int(4 * lpop), Color(1, 0.93, 0.85), 1)
	if fz: for i in 5: var th = 26.0 - i * 5; hud.draw_rect(Rect2(th * 0.5, th * 0.5, W - th, H - th), Color(0.8, 0.02, 0.0, (0.10 + 0.05 * sin(tt * 12)) * (i + 1) * 0.35), false, th)
	if hintt > 0: tx(bold, hint, Vector2(W / 2, H - 138), 24, Color(1, 0.95, 0.88, clampf(hintt * 2, 0, 1)), 1)
	overlay(W, H)
func collection(W: float, top: float): # your parts, top right: each has its own count, level and bar
	var dt = get_process_delta_time()
	cshow = maxf(0.0, cshow - dt); for i in 4: if cpop[i] >= 1.0: csel = i; cshow = 1.5
	for i in 4: cpop[i] = maxf(0.0, cpop[i] - dt * 4.0)
	if cshow > 0.0 and stark < 0.4: # the part you just took, big, then gone
		var i = csel; var al = clampf(cshow * 5.0, 0, 1); var c = Vector2(W - 34, top + 172); var cn = float(save.get("xp", {}).get(PART[i], 0)); var l = xl(cn); var n0 = 12.0 * (pow(1.7, l) - 1.0); var n1 = 12.0 * (pow(1.7, l + 1) - 1.0)
		picon(i, c, 1.9 + 0.7 * cpop[i], Color(0.93, 0.62, 0.50, al).lerp(Color(1, 1, 1, al), cpop[i])); tx(anton, str(int(cn)) if cn < 10000 else "%.1fk" % (cn / 1000.0), c + Vector2(-20, 9), 24, Color(1, 0.92, 0.82, al), 2)
		hud.draw_rect(Rect2(W - 86, c.y + 24, 70, 5), Color(0.12, 0.03, 0.03, 0.8 * al)); hud.draw_rect(Rect2(W - 86, c.y + 24, 70 * clampf((cn - n0) / (n1 - n0), 0, 1), 5), Color(1.0, 0.66, 0.22, al).lerp(Color(1, 1, 1, al), cpop[i]))
	for f in fly: # they fly to the corner, unless somebody is busy dying
		f[2] += dt * 2.4; var u = clampf(f[2], 0, 1); var e = u * u * (3.0 - 2.0 * u); var to = Vector2(W - 34, top + 172); if stark < 0.4: picon(f[0], f[1].lerp(to, e) + Vector2(-46.0 * sin(u * PI), 0), 1.7 - 0.7 * e, Color(1, 0.74, 0.62))
		if u >= 1: cpop[f[0]] = 1.0
	fly = fly.filter(func(f): return f[2] < 1.0)
func picon(i: int, c: Vector2, s: float, col: Color):
	for z in 2: # dark outline, then the part
		var w = (4.0 if z == 0 else 0.0); var k = Color(0.08, 0, 0, 0.9) if z == 0 else col
		match i:
			0: hud.draw_circle(c + Vector2(0, -2) * s, 6.5 * s + w * 0.5, k); hud.draw_line(c + Vector2(0, 2) * s, c + Vector2(0, 9) * s, k, 5 * s + w)
			1: hud.draw_polyline(PackedVector2Array([c + Vector2(-6, -8) * s, c + Vector2(-3, 3) * s, c + Vector2(6, 0) * s]), k, 4.5 * s + w); hud.draw_circle(c + Vector2(7, -1) * s, 3.2 * s + w * 0.5, k)
			2: hud.draw_polyline(PackedVector2Array([c + Vector2(-2, -10) * s, c + Vector2(0, 0) * s, c + Vector2(-2, 8) * s, c + Vector2(6, 8) * s]), k, 5 * s + w)
			3: hud.draw_line(c + Vector2(0, -8) * s, c + Vector2(0, 2) * s, k, 14 * s + w); hud.draw_line(c + Vector2(0, 1) * s, c + Vector2(0, 9) * s, k, 10 * s + w)
var hf := 1.0 # the words get out of the way when there is something to look at
func tx(f: Font, s: String, p: Vector2, sz: int, c: Color, al := 0, ol := true):
	if hf < 0.05: return
	var o = p; c.a *= hf
	if al == 1: o.x -= 400
	elif al == 2: o.x -= 800
	if ol: hud.draw_string_outline(f, o, s, [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][al], 800, sz, 7, Color(0.05, 0, 0, c.a * 0.8))
	hud.draw_string(f, o, s, [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][al], 800, sz, c)
# ---------------------------------------------------------------- input: drag to roll, tap to vomit. WASD and space on a PC
func held(a, b) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
func _unhandled_input(e):
	if mode != "run": return
	if e is InputEventScreenTouch:
		if e.pressed:
			if pid < 0: pid = e.index; ts = e.position; tt0 = Time.get_ticks_msec(); moved = 0
			else: vomit()
		elif e.index == pid:
			pid = -1; drag = Vector2()
			if moved < 12 and Time.get_ticks_msec() - tt0 < 280: vomit()
	elif e is InputEventScreenDrag and e.index == pid:
		var d = e.position - ts; moved = maxf(moved, d.length()); if d.length() > 62: ts += d * (1.0 - 62.0 / d.length()); d = e.position - ts
		drag = d / 44.0 if d.length() > 6 else Vector2()
	elif e is InputEventKey or e is InputEventJoypadButton:
		if e.pressed and not e.is_echo() and ((e is InputEventKey and e.physical_keycode == KEY_SPACE) or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_A)): vomit()
		if e is InputEventKey: drag = Vector2(held(KEY_D, KEY_RIGHT) - held(KEY_A, KEY_LEFT), held(KEY_S, KEY_DOWN) - held(KEY_W, KEY_UP)).limit_length(1)
	elif e is InputEventJoypadMotion: var s = Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); drag = s if s.length() > 0.18 else Vector2()
func worse(): # you just crossed a line
	flash = 0.9; wob = 4.0; onlens(6); sfx.play("burst", 0, 0.8); sfx.play("giggle", 3, 0.6); buzz(200); web.note = ["", "Boils swell and burst. New kill: skinned alive", "Their arms grow out of you. New kill: spine rip", "Skin peels at your touch. New kill: plucked apart", "Their legs grow back too. New kill: wrung out", "The floor is turning into you. New kill: inside out", "There is no word for what you are."][stg]
