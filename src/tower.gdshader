shader_type spatial;
// windows are drawn by maths, so a thousand floors cost nothing
instance uniform vec3 dims = vec3(24.0, 40.0, 0.5); instance uniform float bleed = 0.0; uniform vec4 body = vec4(0.0); varying vec3 wp; varying vec3 op; varying vec3 on;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
// whatever stands between the camera and you goes down into the street
float sunk(float x, float z, float r) { if (body.w <= 0.0) { return 1.0; } float n = (z - r - body.z) / body.w; return mix(1.0, 0.07, smoothstep(-1.2, 0.4, n) * smoothstep(5.5, 3.5, max(0.0, abs(x - body.x) - r) / body.w) * smoothstep(0.35, 1.0, body.w)); }
void vertex() { VERTEX.y *= sunk(MODEL_MATRIX[3].x, MODEL_MATRIX[3].z, length(MODEL_MATRIX[0].xyz) * 0.5); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; op = VERTEX * vec3(dims.x, dims.y, dims.x); on = NORMAL; }
void fragment() {
	float gone = 0.0;
	if (body.w > 0.0) { // nothing is allowed to stand between you and your own body
		vec3 ax = body.xyz - CAMERA_POSITION_WORLD; float al = length(ax); ax /= al; vec3 fp = wp - CAMERA_POSITION_WORLD; float s = dot(fp, ax); float off = length(fp - ax * s) * al / max(s, 0.01); float ed = 0.10 * sin(wp.x * 5.0 + sin(wp.y * 3.0) * 2.0) + 0.09 * sin(wp.z * 7.0 + wp.y * 4.0) + 0.05 * sin((wp.x + wp.z) * 19.0);
		if (s < al - body.w * 0.2 && off < body.w * (1.75 + ed)) { discard; } gone = s < al - body.w * 0.2 ? smoothstep(2.15, 1.80, off / body.w - ed) : 0.0; }
	vec3 n = abs(on); vec2 u = n.x > n.z ? op.zy : op.xy; float t = dims.z; vec3 wall = t < 0.3 ? vec3(0.21, 0.085, 0.055) : (t < 0.6 ? vec3(0.26, 0.23, 0.19) : (t < 0.8 ? vec3(0.10, 0.115, 0.135) : vec3(0.33, 0.32, 0.30)));
	float fl = max(3.4, dims.y / 70.0); vec2 g = u / vec2(fl * 0.85, fl); vec2 id = floor(g); vec2 f = fract(g); vec2 fw = fwidth(g); float far = clamp(max(fw.x, fw.y) * 1.6 - 0.35, 0.0, 1.0);
	float sty = fract(t * 7.3 + dims.y * 0.13); wall *= 0.42; f.x = sty < 0.45 ? 0.5 + (f.x - 0.5) * 1.45 : f.x; if (sty > 0.70) { f.x = fract(g.x * 0.5) * 0.76 + 0.12; id.x = floor(g.x * 0.5); } float grime = h2(vec2(floor(u.x * 1.7), t)) * 0.55 + 0.45 * h2(vec2(floor(u.x * 0.43), t + 3.0)); wall *= 0.55 + 0.75 * grime * (0.6 + 0.4 * sin(u.y * 0.21 + grime * 9.0)); wall *= 1.0 + 0.5 * step(f.y, 0.10) - 0.45 * step(0.93, f.y);
	float win = smoothstep(0.16, 0.16 + fw.x + 0.02, f.x) * smoothstep(0.86, 0.86 - fw.x - 0.02, f.x) * smoothstep(0.22, 0.22 + fw.y + 0.02, f.y) * smoothstep(0.88, 0.88 - fw.y - 0.02, f.y); win = mix(win, 0.42, far) * step(n.y, 0.6);
	float r = mix(h2(id + t * 91.0), 0.5, far); float on_ = mix(step(0.80, r), 0.20, far); vec3 lit = mix(vec3(1.0, 0.62, 0.26), vec3(0.75, 0.85, 1.0), step(0.9, r));
	ALBEDO = mix(wall * (0.75 + 0.35 * h2(floor(u / 1.3))), vec3(0.012, 0.015, 0.020), win) * COLOR.rgb; float roof = step(0.6, n.y); float r2 = h2(floor(op.xz / 0.65)); float pool = 0.0; if (roof > 0.5) { vec2 rp = op.xz / 2.6; vec2 ri = floor(rp), rf = fract(rp); rf = rf * rf * (3.0 - 2.0 * rf); float rn = mix(mix(h2(ri), h2(ri + vec2(1.0, 0.0)), rf.x), mix(h2(ri + vec2(0.0, 1.0)), h2(ri + vec2(1.0, 1.0)), rf.x), rf.y); vec2 seam = abs(fract(op.xz / 7.0) - 0.5); ALBEDO = mix(wall, vec3(0.20, 0.21, 0.23), 0.55) * (0.62 + 0.45 * rn) * (0.92 + 0.13 * r2) * (1.0 - 0.5 * step(0.485, max(seam.x, seam.y))); vec2 sp = op.xz / 0.9; float fi = 0.5 + 0.25 * sin(sp.x * 1.7 + 2.0 * sin(sp.y * 0.9)) + 0.25 * sin(sp.y * 2.3 + 2.0 * sin(sp.x * 1.1 + 1.0)); pool = smoothstep(0.60, 0.68, rn * 0.62 + fi * 0.34 + r2 * 0.05 + 0.16 * bleed); }
	float who = step(0.45, h2(id + 7.7 + t)) * (1.0 - far); vec2 b = vec2(f.x - 0.5 + 0.10 * (h2(id) - 0.5) + 0.03 * sin(TIME * 13.0 + r * 40.0), f.y); float man = max(smoothstep(0.115, 0.09, length(b - vec2(0.0, 0.60))), smoothstep(0.17, 0.14, abs(b.x)) * step(b.y, 0.50)); man = max(man, smoothstep(0.045, 0.03, abs(abs(b.x) - 0.21)) * step(0.36, b.y) * step(b.y, 0.70 + 0.08 * sin(TIME * 17.0 + r * 60.0)));
	lit = mix(lit, vec3(0.03, 0.004, 0.003), man * who * win); // somebody is at that window, banging on it
	if (bleed > 0.0) { // it fills with them, then every window lets go, from the street to the roof
		float hy = op.y / dims.y; float go = bleed * 1.9 - hy * 0.95 - 0.30 * h2(id + 3.3); float fill = smoothstep(-0.30, -0.02, go); float out_ = step(0.0, go); float col = h2(vec2(id.x, t)); float drip = clamp(go * (2.0 + 5.0 * h2(vec2(id.x, 9.0 + t))), 0.0, 1.0);
		float run = drip * smoothstep(0.46, 0.20, abs(f.x - 0.5) * (1.0 + 0.8 * col) + 0.05 * sin(u.y * 3.0 + col * 20.0)); float blot = smoothstep(0.75 - bleed * 0.75, 0.80 - bleed * 0.75, h2(floor(u / (fl * 0.5))) * 0.9) * out_;
		ALBEDO = mix(ALBEDO, mix(vec3(0.20, 0.003, 0.006), vec3(0.085, 0.0015, 0.003), mix(h2(floor(u / (fl * vec2(0.6, 2.5)))), 0.6, step(0.6, n.y))), clamp(max(run * step(n.y, 0.6), blot * step(n.y, 0.6) + pool * bleed * 0.95), 0.0, 1.0) * (1.0 - win * out_ * 0.7)); lit = mix(lit, vec3(0.42, 0.006, 0.004) * (1.0 - 0.85 * man * who), fill); on_ = max(on_, fill * 0.9) * (1.0 - out_ * 0.96); win = max(win, run * 0.6 * step(n.y, 0.6)); }
	ALBEDO = mix(ALBEDO, vec3(0.10, 0.003, 0.005), gone); on_ *= 1.0 - gone;
	EMISSION = lit * win * on_ * (0.55 + 0.6 * fract(r * 17.0)) + ALBEDO * vec3(0.055, 0.075, 0.105); // a city is never quite dark
	 ROUGHNESS = mix(0.8, 0.12, win); SPECULAR = mix(0.3, 0.7, win); if (bleed > 0.0) { ROUGHNESS = mix(ROUGHNESS, 0.12, bleed * (1.0 - roof)); } if (roof > 0.5) { ROUGHNESS = mix(0.95, 0.55, pool * bleed); SPECULAR = 0.15; }
}
