shader_type spatial;
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D alb : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D nm : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D ro : filter_linear_mipmap, repeat_enable; uniform sampler2D blood : filter_linear; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform vec2 half_size = vec2(17.0); uniform sampler2D flesh : filter_linear_mipmap, repeat_enable; uniform float sc = 0.17; uniform float dim = 0.6; uniform int marks = 2; uniform float rot = 0.0; uniform vec4 ring = vec4(0.0);
varying vec2 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	vec2 u = w / (half_size * 2.0) + 0.5; vec2 e = vec2(1.0 / 2048.0, 0.0); vec4 b = texture(blood, u); float n = texture(fleshh, w * 0.7).r;
	float r = b.r + (n - 0.5) * 0.16 * step(0.03, b.r); float m = smoothstep(0.16, 0.30, r); float deep = smoothstep(0.35, 0.95, r); float bile = clamp(b.g * 1.3 - b.r * 0.25, 0.0, 1.0); float mb = smoothstep(0.14, 0.3, b.g + (n - 0.5) * 0.15);
	vec3 c = lin(texture(alb, w * sc)).rgb; float lu = dot(c, vec3(0.333)); c = mix(vec3(lu), c, 0.6); if (marks != 3) { c = c / (lu + 0.22) * lu * 0.62; } c *= dim;
	if (marks == 1) { // road paint and pavement
		float ax = abs(w.x); float wear = smoothstep(0.25, 0.55, n + 0.25 * texture(ro, w * 0.11).r); float ln = step(abs(ax - 0.16), 0.055); ln = max(ln, step(abs(ax - 3.9), 0.06) * step(fract(w.y * 0.22), 0.5)); float cw = step(abs(w.y - 1.5), 1.5) * step(ax, 8.2) * step(fract(w.x * 0.72), 0.5); ln *= 1.0 - step(abs(w.y - 1.5), 2.0);
		c = mix(c, vec3(0.42, 0.27, 0.03), ln * wear * step(ax, 0.4)); c = mix(c, vec3(0.42), max(ln * step(1.0, ax), cw) * wear * 0.85); float pv = step(9.0, ax); vec2 q = abs(fract(w * 0.62) - 0.5); c = mix(c, vec3(0.15, 0.145, 0.14) * (0.7 + 0.5 * n) * (1.0 - 0.75 * step(0.48, max(q.x, q.y))), pv); c = mix(c, vec3(0.22), step(abs(ax - 8.93), 0.09)); }
	if (marks == 4) { float d = length(w - vec2(0.0, -6.0)); float rg = max(step(abs(d - 8.4), 0.22), step(abs(d - 4.2), 0.12)); float st = step(abs(abs(w.x) - 16.6), 0.16) * step(abs(w.y), 24.0); c = mix(c, vec3(0.055, 0.022, 0.018), max(rg, st)); }
	 c = mix(c, c * vec3(0.5, 0.16, 0.14), smoothstep(0.03, 0.2, b.r) * 0.8); c = mix(c, mix(vec3(0.17, 0.002, 0.003), vec3(0.035, 0.0005, 0.001), deep), m); c = mix(c, vec3(0.115, 0.15, 0.016) * (0.5 + n), mb * bile * 0.85);
	float gr = 0.0; if (rot > 0.0) { // the floor turns into you
		float gn = texture(fleshh, w * 0.045).r * 0.6 + n * 0.4; gr = smoothstep(0.72 - rot * 0.42, 0.80 - rot * 0.42, gn); vec3 f = lin(texture(flesh, w * 0.32)).rgb * vec3(0.62, 0.30, 0.32); f *= 0.8 + 0.35 * sin(TIME * 5.0 + w.x * 0.4 + w.y * 0.3) * texture(fleshh, w * 0.32).b + 0.1; c = mix(c, f, gr * (1.0 - m * 0.75)); }
	float wet = max(max(m, mb), gr * 0.85); vec2 g = vec2(texture(blood, u + e.xy).r - texture(blood, u - e.xy).r, texture(blood, u + e.yx).r - texture(blood, u - e.yx).r); vec3 t = texture(nm, w * sc).xyz * 2.0 - 1.0; t.xy *= 1.0 - wet * 0.85; vec2 rip = (texture(fleshh, w * 0.45 + 0.2).rg - texture(fleshh, w * 0.45 + vec2(0.203, 0.2)).rg) * 0.5;
	vec3 nn = normalize(vec3(t.x - g.x * 1.5 + rip.x * wet, 1.0, -t.y - g.y * 1.5 + rip.y * wet)); NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	if (ring.w > 0.0) { float rd = abs(length(w - ring.xy) - ring.z); EMISSION = vec3(1.6, 0.12, 0.04) * exp(-rd * rd * 7.0) * ring.w; }
	ALBEDO = c; ROUGHNESS = mix(texture(ro, w * sc).r, 0.06, wet); SPECULAR = mix(0.4, 0.65, wet);
}
