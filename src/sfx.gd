class_name Sfx extends Node
var pool: Array[AudioStreamPlayer] = []; var bank := {}; var last := {}; var i := 0; var a: AudioStreamPlayer; var b: AudioStreamPlayer; var heat := 0.0; var place := 0; var mad := 0.0; var sick := 0; var lpf: AudioEffectLowPassFilter
const N = {"squelch": 6, "rip": 5, "crunch": 6, "scream": 14, "pop": 4, "gulp": 4, "whip": 3, "thud": 3, "vomit": 0, "burst": 0, "heart": 0, "grow": 0, "giggle": 6, "mash": 6, "limb": 5, "frenzy": 0, "tick": 0}
const GAP = {"scream": 0.20, "squelch": 0.03, "crunch": 0.035, "rip": 0.045, "pop": 0.03, "gulp": 0.06, "whip": 0.04, "thud": 0.04, "giggle": 3.5, "mash": 0.045, "limb": 0.04}
# nothing in here is allowed to be shrill: [pitch, volume] trims on top of what is asked for
const SOFT = {"scream": [0.74, -5.0], "giggle": [0.62, -5.0], "whip": [0.5, -5.0], "rip": [0.72, 0.0], "crunch": [0.74, -1.0], "squelch": [0.8, 0.0]}
func _ready():
	for k in N:
		bank[k] = []
		if N[k] == 0: bank[k].append(load("res://snd/%s.wav" % k))
		for j in N[k]: bank[k].append(load("res://snd/%s%d.wav" % [k, j]))
	AudioServer.add_bus(); AudioServer.set_bus_name(1, "Music"); lpf = AudioEffectLowPassFilter.new(); lpf.cutoff_hz = 20000; AudioServer.add_bus_effect(1, lpf); var lim = AudioEffectHardLimiter.new(); AudioServer.add_bus_effect(0, lim)
	AudioServer.add_bus(); AudioServer.set_bus_name(2, "Gore"); var top = AudioEffectLowPassFilter.new(); top.cutoff_hz = 3800; AudioServer.add_bus_effect(2, top)
	for j in 26: var p = AudioStreamPlayer.new(); add_child(p); pool.append(p)
	a = _m("music"); b = _m("panic"); b.volume_db = -60
func _m(n):
	var p = AudioStreamPlayer.new(); var s: AudioStreamOggVorbis = load("res://snd/%s.ogg" % n); s.loop = true; p.stream = s; p.bus = "Music"; add_child(p); p.play(); return p
func play(k: String, vol := 0.0, pitch := 1.0):
	var t = Time.get_ticks_msec() * 0.001
	if t - last.get(k, -9.0) < GAP.get(k, 0.0): return
	last[k] = t; i = (i + 1) % pool.size(); var p = pool[i]; p.stream = bank[k].pick_random(); var m = SOFT.get(k, [1.0, 0.0]); p.volume_db = vol + m[1]; p.pitch_scale = pitch * m[0] * randf_range(0.94, 1.06); p.bus = "Gore"; p.play()
func mood(dt: float, panic: float, muffled: bool):
	heat = lerpf(heat, panic, 1.0 - exp(-2.5 * dt)); a.volume_db = linear_to_db([0.30, 0.42, 0.62, 0.5, 0.42, 0.55][mini(place, 5)]); b.volume_db = linear_to_db(maxf(0.0008, heat * 0.55)); lpf.cutoff_hz = lerpf(lpf.cutoff_hz, 420.0 if muffled else lerpf([380.0, 900.0, 18000.0, 4200.0, 2400.0, 1200.0][mini(place, 5)], 18000.0, heat), 1.0 - exp(-4.0 * dt))
	var pit = [0.80, 0.90, 1.0, 1.05, 0.96, 0.82][mini(place, 5)] * (1.0 - 0.03 * sick) * (1.0 + 0.09 * mad); a.pitch_scale = pit; b.pitch_scale = pit # the further gone you are, the more the music sags
