shader_type spatial;
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D alb : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D nm : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D ro : filter_linear_mipmap, repeat_enable; uniform sampler2D blood : filter_linear; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform vec2 half_size = vec2(17.0); uniform sampler2D flesh : filter_linear_mipmap, repeat_enable; uniform float sc = 0.17; uniform float dim = 0.6; uniform int marks = 2; uniform float rot = 0.0; uniform float S = 1.0; uniform vec4 ring = vec4(0.0); uniform vec3 me = vec3(0.0); uniform vec4 aim = vec4(0.0); uniform vec4 tele[6]; uniform vec2 telk[6]; uniform float tw = 0.5;
varying vec2 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	vec2 u = w / (half_size * 2.0) + 0.5; vec2 e = vec2(1.0 / 2048.0, 0.0); vec4 b = texture(blood, u) * step(max(abs(u.x - 0.5), abs(u.y - 0.5)), 0.499); float n = texture(fleshh, w * 0.7).r; b.r = max(b.r, smoothstep(0.50, 0.72, texture(fleshh, w * 0.06).r) * step(0.499, max(abs(u.x - 0.5), abs(u.y - 0.5))) * 0.8);
	float r = b.r + (n - 0.5) * 0.16 * step(0.03, b.r); float m = smoothstep(0.16, 0.30, r); float deep = smoothstep(0.35, 0.95, r); float bile = clamp(b.g * 1.3 - b.r * 0.25, 0.0, 1.0); float mb = smoothstep(0.14, 0.3, b.g + (n - 0.5) * 0.15);
	float fresh = smoothstep(0.50, 0.92, b.r + (n - 0.5) * 0.25); vec3 c = lin(texture(alb, w * sc)).rgb; float lu = dot(c, vec3(0.333)); c = mix(vec3(lu), c, 0.6); if (marks != 3) { c = c / (lu + 0.22) * lu * 0.62; } c *= dim;
	if (marks == 1) { // road paint and pavement
		float ax = abs(w.x); float wear = smoothstep(0.25, 0.55, n + 0.25 * texture(ro, w * 0.11).r); float ln = step(abs(ax - 0.16), 0.055); ln = max(ln, step(abs(ax - 3.9), 0.06) * step(fract(w.y * 0.22), 0.5)); float cw = step(abs(w.y - 1.5), 1.5) * step(ax, 8.2) * step(fract(w.x * 0.72), 0.5); ln *= 1.0 - step(abs(w.y - 1.5), 2.0);
		c = mix(c, vec3(0.42, 0.27, 0.03), ln * wear * step(ax, 0.4)); c = mix(c, vec3(0.42), max(ln * step(1.0, ax), cw) * wear * 0.85); float pv = step(9.0, ax); vec2 q = abs(fract(w * 0.62) - 0.5); c = mix(c, vec3(0.15, 0.145, 0.14) * (0.7 + 0.5 * n) * (1.0 - 0.75 * step(0.48, max(q.x, q.y))), pv); c = mix(c, vec3(0.22), step(abs(ax - 8.93), 0.09)); }
	if (marks == 5) { // streets that line up with the blocks at every size
		vec2 W = w * S; float ch = max(abs(W.x), abs(W.y)); float oc = max(0.0, floor(log2(max(ch, 1.0) / 80.0))); float pi_ = 40.0 * exp2(oc); vec2 q = fract(W / pi_) - 0.5; float mx = max(abs(q.x), abs(q.y)); float plaza = step(ch, 40.0);
		float walk = (1.0 - smoothstep(0.355, 0.362, mx)) * (1.0 - plaza); vec2 tl = abs(fract(W / (pi_ * 0.05)) - 0.5); c = mix(c, vec3(0.17, 0.165, 0.16) * (0.75 + 0.4 * n) * (1.0 - 0.5 * step(0.46, max(tl.x, tl.y))), walk);
		vec2 e = 0.5 - abs(q); float ln = step(min(e.x, e.y), 0.006) * step(0.5, fract((e.x < e.y ? W.y : W.x) / (pi_ * 0.09))) * step(0.15, max(e.x, e.y)) * (1.0 - plaza); c = mix(c, vec3(0.45, 0.32, 0.05), ln); }
	if (marks == 4) { float d = length(w - vec2(0.0, -6.0)); float rg = max(step(abs(d - 8.4), 0.22), step(abs(d - 4.2), 0.12)); float st = step(abs(abs(w.x) - 16.6), 0.16) * step(abs(w.y), 24.0); c = mix(c, vec3(0.055, 0.022, 0.018), max(rg, st)); }
	 if (marks == 1 || marks == 5) { c = mix(c, vec3(0.13, 0.004, 0.005) * (0.5 + n), smoothstep(0.55, 0.25, texture(ro, w * sc).r) * 0.75 * smoothstep(0.40, 0.58, texture(fleshh, w * 0.023 + 0.13).r)); } // the puddles are not rain
	c = mix(c, c * vec3(0.5, 0.16, 0.14), smoothstep(0.03, 0.2, b.r) * 0.8); float clot = smoothstep(0.52, 0.66, texture(fleshh, w * 1.7 + 0.4).r) * smoothstep(0.30, 0.55, r); c = mix(c, mix(vec3(0.140, 0.005, 0.006), vec3(0.082, 0.0035, 0.0045), deep) * (0.45 + 1.1 * n) * mix(vec3(0.62, 0.95, 0.85), vec3(1.15, 0.9, 0.9), fresh), m); c = mix(c, lin(texture(flesh, w * 0.8)).rgb * vec3(0.26, 0.085, 0.08), clot * m * 0.8); c = mix(c, mix(vec3(0.085, 0.088, 0.045), vec3(0.24, 0.225, 0.15), smoothstep(0.50, 0.64, texture(fleshh, w * 2.3).r)) * (0.5 + n), mb * bile * 0.85);
	float gr = 0.0; if (rot > 0.0) { // the floor turns into you
		float gn = texture(fleshh, w * 0.045).r * 0.6 + n * 0.4; gr = smoothstep(0.72 - rot * 0.42, 0.80 - rot * 0.42, gn); vec3 f = lin(texture(flesh, w * 0.32)).rgb * vec3(0.62, 0.30, 0.32); f *= 0.8 + 0.35 * sin(TIME * 5.0 + w.x * 0.4 + w.y * 0.3) * texture(fleshh, w * 0.32).b + 0.1; c = mix(c, f, gr * (1.0 - m * 0.75)); }
	vec2 dg = mat2(vec2(0.86, 0.51), vec2(-0.51, 0.86)) * w; float sme = smoothstep(0.50, 0.70, texture(fleshh, dg * vec2(0.030, 0.21)).r) * smoothstep(0.42, 0.60, texture(fleshh, w * 0.037 + 0.61).r); c = mix(c, vec3(0.085, 0.007, 0.005) * (0.5 + n), sme * 0.75 * (1.0 - m)); // dragged, and dried brown
	if (me.z > 0.0) { c *= mix(1.0, 0.45, max(m, sme) * smoothstep(me.z * 1.6, me.z * 3.4 + 1.5, length(w - me.xy))); c *= 1.0 - 0.72 * smoothstep(me.z * 1.75, me.z * 0.75, length(w - me.xy)); } // it sits in its own shadow
	float wet = max(max(m * (0.10 + 0.90 * fresh), mb * 0.55), gr * 0.85); vec2 g = vec2(texture(blood, u + e.xy).r - texture(blood, u - e.xy).r, texture(blood, u + e.yx).r - texture(blood, u - e.yx).r); vec3 t = texture(nm, w * sc).xyz * 2.0 - 1.0; t.xy *= 0.34 * (1.0 - wet * 0.85); vec2 rip = (texture(fleshh, w * 0.45 + 0.2).rg - texture(fleshh, w * 0.45 + vec2(0.203, 0.2)).rg) * 0.38;
	vec3 nn = normalize(vec3(t.x - g.x * 0.8 + rip.x * wet, 1.0, -t.y - g.y * 0.8 + rip.y * wet)); NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	vec3 em0 = vec3(0.0); if (ring.w > 0.0) { float rd = abs(length(w - ring.xy) - ring.z); em0 = vec3(0.45, 0.02, 0.01) * exp(-rd * rd * 7.0) * ring.w; }
	vec3 em = vec3(0.0); if (aim.w > 0.0) { float ad = length(w - aim.xy); float ph = atan(w.y - aim.y, w.x - aim.x); em = vec3(0.26, 0.27, 0.07) * (smoothstep(0.10, 0.0, abs(ad - aim.z * (1.0 + 0.04 * sin(TIME * 9.0)))) * step(0.35, fract(ph * 1.91 + TIME * 0.8)) * 1.6 + 0.10 * step(ad, aim.z)); }
	for (int i = 0; i < 6; i++) { // where it is about to hurt
		float k = telk[i].x; if (k < 0.0) { continue; } float hot = 0.6 + 0.4 * sin(TIME * (14.0 + 26.0 * k)); vec3 rc = vec3(2.0, 0.05, 0.02);
		if (telk[i].y > 0.0) { float dd = length(w - tele[i].zw) / telk[i].y; em += rc * (step(dd, 1.0) * (0.16 + 0.5 * step(dd, k)) + 1.2 * smoothstep(0.08, 0.0, abs(dd - 1.0))) * hot; }
		else { vec2 o = w - tele[i].xy; float f = dot(o, tele[i].zw); float sd = abs(o.x * tele[i].w - o.y * tele[i].z); float on = step(0.4, f) * step(f, 15.0); em += rc * on * (step(sd, tw) * (0.12 + 0.55 * step(f, 15.0 * k)) + smoothstep(0.07, 0.0, abs(sd - tw))) * hot; } }
	EMISSION = em + em0;
	ALBEDO = c; ROUGHNESS = mix(max(0.62, texture(ro, w * sc).r), 0.20 + 0.22 * n, wet); SPECULAR = mix(0.4, 0.10, wet);
}
