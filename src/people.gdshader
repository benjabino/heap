shader_type spatial;
render_mode cull_disabled;
// every pose is a row in a texture, so hundreds of people cost almost nothing on the CPU
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D tp : filter_nearest; uniform sampler2D tn : filter_nearest;
uniform sampler2D alb : filter_linear_mipmap_anisotropic; uniform sampler2D nmap : filter_linear_mipmap;
uniform sampler2D flesh : filter_linear_mipmap, repeat_enable; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform int rest_row = 24; uniform vec2 lay = vec2(0.5, 1.0); uniform float scream = 0.0; uniform vec2 eyc = vec2(-0.079, 0.932); varying flat float id; varying flat float fus; float offace(vec2 uv) { return length(vec2((uv.x - lay.x) / lay.y * 2.0 / 0.118, (uv.y - 0.350) / 0.135)); } vec2 eyeat(vec2 uv) { return vec2(((uv.x - lay.x) / lay.y - eyc.x) / 0.0195, (uv.y - eyc.y) / 0.0575); } varying flat float head; uniform float ball = 1.0;
varying vec3 rs; varying float vis; varying flat vec4 st; varying flat float cut;
vec3 fp(float f, int v) { return texelFetch(tp, ivec2(v, int(f)), 0).xyz; }
vec3 fn(float f, int v) { return texelFetch(tn, ivec2(v, int(f)), 0).xyz; }
void vertex() {
	int v = int(UV2.y + 0.5); vec4 a = INSTANCE_CUSTOM; st = COLOR; cut = a.w; id = float(INSTANCE_ID); fus = step(1.5, a.z); // colour: blood, melt, swell, part mask
	vec3 p = mix(fp(a.x, v), fp(a.y, v), a.z); vec3 n = normalize(mix(fn(a.x, v), fn(a.y, v), a.z)); rs = texelFetch(tp, ivec2(v, rest_row), 0).xyz;
	float bel = exp(-pow((rs.y - 1.05) / 0.42, 2.0)); float sw = max(st.z, 0.0);
	bel *= 1.0 - smoothstep(0.17, 0.30, abs(rs.x)); p += n * sw * (0.06 + 0.25 * bel + 0.05 * sin(rs.y * 23.0 + rs.x * 17.0) * sw); p.xz *= 1.0 + sw * 0.25 * bel;
	float sore = pow(max(0.0, sin(rs.y * 19.0 + rs.x * 5.0) * sin(rs.x * 27.0 + rs.y * 7.0) * cos(rs.z * 21.0 + rs.y * 3.0)), 1.5); p += n * min(sw, 1.6) * (0.07 * sore + 0.05 * smoothstep(1.45, 1.6, rs.y)); // sores, and a head filling up
	float me = st.y; float h = 0.5 + 0.25 * sin(rs.y * 6.0 + rs.x * 11.0) + 0.25 * sin(rs.x * 9.0 - rs.z * 13.0 + 1.7); float held = step(st.z, -0.01);
	p += n * me * 0.045 * sin(rs.y * 31.0 + rs.x * 23.0); p.y -= me * 0.38 * max(0.0, p.y - 0.25) * h * (1.0 - held); p.z *= 1.0 - held * min(0.45, me * 0.3); p.xz -= n.xz * me * 0.05;
	if (st.z < 0.0) { // held against the monster: the whole body bends round it
		float k = -st.z; float rb = max(ball, 0.62); float th = (p.y - 0.92) / rb * k; float rr = rb / max(k, 0.001) + p.z; float dy = p.y - 0.92; vec3 w = vec3(p.x, 0.92 + rr * sin(th), rr * cos(th) - rb / max(k, 0.001)); float c1 = cos(th), s1 = sin(th); n = vec3(n.x, n.y * c1 + n.z * s1, -n.y * s1 + n.z * c1); p = k > 0.01 ? w : p; }
	head = step(0.5, UV2.x) * step(UV2.x, 1.5); if (head > 0.5) { float hx = abs(UV.x - lay.x) / lay.y * 2.0; float jw = smoothstep(0.405, 0.435, UV.y) * smoothstep(0.62, 0.50, UV.y) * smoothstep(0.17, 0.07, hx) * scream; p.y -= 0.042 * jw; float bug = clamp(scream, 0.0, 1.2); if (length(eyeat(UV)) < 1.12) { p += n * (0.0075 + 0.0012 * sin(TIME * 31.0 + id * 2.0)) * bug; } p.xz += vec2(sin(TIME * 61.0 + id * 3.0), cos(TIME * 53.0 + id * 5.0)) * 0.0035 * bug; } // the jaw drops
	vis = mod(floor(st.w / exp2(floor(UV2.x + 0.5)) + 0.001), 2.0); if (fus > 0.5) { float own = step(1.12, length(eyeat(UV))); float mel = smoothstep(0.95, 1.6, offace(UV)) * own; p += n * mel * (0.016 + 0.014 * sin(rs.y * 61.0 + rs.x * 47.0)); if (own > 0.5 && (abs(UV.x - lay.x) / lay.y > 0.166 || UV.y > 0.62)) { vis = 0.0; } } // the hair is gone and the scalp has joined the rest
	VERTEX = p; NORMAL = n;
}
void fragment() {
	vec2 fu = vec2(rs.x + rs.z * 0.8, rs.y) * 1.15; vec3 H = texture(fleshh, fu).rgb; vec3 H2 = texture(fleshh, fu * 3.1 + 0.37).rgb;
	float jag = (H2.r - 0.5) * 0.17; float cd = 9.0;
	if (vis < 0.5) discard;
	if (cut > 0.01) { cd = rs.y + jag - cut; } else if (cut < -0.01) { cd = -cut - rs.y - jag; }
	if (cd < 0.0) discard;
	float me = st.y; float nn = H.r * 0.6 + H2.r * 0.4; vec3 raw = lin(texture(flesh, fu * 1.7)).rgb;
	float bt = 0.86 - st.x * 0.68; float bd = smoothstep(bt, bt + 0.1, nn) * step(0.001, st.x); bd = max(bd, 1.0 - smoothstep(0.015, 0.2, cd + 0.2 * (nn - 0.5)));
	float skin = smoothstep(0.9 - me * 0.85, 0.96 - me * 0.85, nn); float bone = smoothstep(1.55 - me, 1.62 - me, nn);
	vec3 c = lin(texture(alb, UV)).rgb; c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.78) * 0.88; c *= mix(vec3(1.0), vec3(0.60, 0.50, 0.38), smoothstep(0.30, 0.50, H.g) * 0.85); c = mix(c, raw, skin); c = mix(c, vec3(0.62, 0.50, 0.33) * (0.5 + 0.7 * H2.r), bone); c = mix(c, vec3(0.17, 0.003, 0.005) * (0.55 + 0.9 * H.r), bd * 0.86);
	if (fus > 0.5 && length(eyeat(UV)) > 1.12) { float of = offace(UV) + (H.r - 0.5) * 0.55; vec3 tis = mix(raw * vec3(0.85, 0.42, 0.42), vec3(0.40, 0.25, 0.085), smoothstep(0.42, 0.52, H2.g) * 0.7) * (0.5 + 0.8 * H.r); c = mix(c, tis, smoothstep(0.98, 1.10, of)); c = mix(c, vec3(0.10, 0.002, 0.004), smoothstep(0.13, 0.02, abs(of - 1.02)) * 0.9); }
	float maw = 0.0; if (head > 0.5 && scream > 0.01) { // the mouth will not close, and the eyes have started to run
		float hx = (UV.x - lay.x) / lay.y * 2.0; float ax = abs(hx); float hy = UV.y; float rag = (H2.r - 0.5) * 0.012; float o = clamp(scream, 0.0, 1.0);
		float mo = length(vec2(hx / 0.034, (hy - 0.424) / (0.006 + 0.027 * o))) + rag * 12.0; float lip = smoothstep(1.55, 1.08, mo); c = mix(c, raw * vec3(0.62, 0.22, 0.22), lip * 0.9); float hole = smoothstep(1.06, 0.98, mo);
		vec3 inn = mix(vec3(0.010, 0.001, 0.002), vec3(0.20, 0.035, 0.040), smoothstep(0.020, 0.008, length(vec2(hx, (hy - 0.446) * 1.2)))); float gap = smoothstep(0.10, 0.22, abs(fract(hx / 0.0105 + 0.5) - 0.5)); float top = step(hy, 0.4075 + 0.0035 * cos(hx * 50.0)); float bot = step(0.4435 - 0.002 * cos(hx * 90.0), hy);
		inn = mix(inn, vec3(0.50, 0.43, 0.27) * (0.55 + 0.6 * H2.r) * mix(0.25, 1.0, gap), max(top, bot * 0.75) * o); c = mix(c, inn, hole); maw = hole;
		vec2 e = vec2(ax - 0.046, hy - 0.284); float sock = smoothstep(0.046, 0.014, length(e * vec2(1.0, 1.35)) + rag); c = mix(c, vec3(0.16, 0.012, 0.022), sock * 0.80); float run = smoothstep(0.0065, 0.003, abs(ax - 0.044 + 0.004 * sin(hy * 90.0))) * smoothstep(0.285, 0.30, hy) * smoothstep(0.40, 0.33, hy); c = mix(c, vec3(0.17, 0.002, 0.004), run * 0.9); }
	float ball_ = 0.0; if (head > 0.5 && scream > 0.01) { vec2 e = eyeat(UV); float er = length(e); if (er < 1.12) { // bulging, bloodshot, pinned open, looking everywhere for a way out
		ball_ = 1.0; float tk = floor(TIME * 5.0 + id * 0.37); vec2 look = (fract(sin(vec2(tk * 12.9 + id, tk * 78.2 + id * 1.7)) * 43758.5) - 0.5) * vec2(0.55, 0.38) + 0.05 * vec2(sin(TIME * 47.0), cos(TIME * 41.0)); float ir = length(e - look);
		float ve = smoothstep(0.10, 0.02, abs(H2.g - 0.36)) * smoothstep(0.25, 0.85, er); c = mix(vec3(0.70, 0.63, 0.54), vec3(0.42, 0.025, 0.025), clamp(ve * 0.8 + smoothstep(0.70, 1.05, er) * 0.75, 0.0, 1.0)); c = mix(c, mix(vec3(0.16, 0.20, 0.20), vec3(0.42, 0.47, 0.44), smoothstep(0.10, 0.30, ir)), smoothstep(0.36, 0.32, ir)); c = mix(c, vec3(0.05), smoothstep(0.045, 0.02, abs(ir - 0.345))); c = mix(c, vec3(0.003), smoothstep(0.090, 0.065, ir)); } }
	float gz = abs(H.g - 0.36 + (H2.r - 0.5) * 0.12); float gw = smoothstep(0.45, 0.85, st.x) * 0.075 * (1.0 - ball_); float gash = smoothstep(gw, gw * 0.55, gz) * step(0.02, gw) * smoothstep(0.42, 0.50, H.r); float lipp = smoothstep(gw * 1.7, gw, gz) * step(0.02, gw) * smoothstep(0.42, 0.50, H.r); c = mix(c, vec3(0.34, 0.20, 0.09), lipp * 0.7); c = mix(c, raw * vec3(0.8, 0.35, 0.33) * (0.5 + H2.r), gash); // opened up, with fat along the lips of it
	float sick = clamp(st.z, 0.0, 1.0); float ve = smoothstep(0.42, 0.30, abs(H.r - 0.35) * 2.0 + 0.2); c = mix(c, vec3(0.20, 0.035, 0.075) + 0.10 * H.r, sick * (0.35 + 0.5 * ve) * (1.0 - bd)); c = mix(c, raw, smoothstep(1.02 - sick * 0.42, 1.06 - sick * 0.42, H2.r * 0.5 + H.r * 0.5)); float gl = 0.0; if (sick > 0.0) { // vomit sickness: bile under the skin, black veins, then the seams go
		float ripe = clamp(st.z * 1.05 - 0.12, 0.0, 1.0); vec3 pus = mix(vec3(0.105, 0.115, 0.075), vec3(0.20, 0.185, 0.135), H2.r); pus = mix(pus, vec3(0.085, 0.014, 0.040), smoothstep(0.40, 0.62, H.g) * 0.75); pus = mix(pus, raw * vec3(0.75, 0.30, 0.30), smoothstep(0.46, 0.60, H.r) * (0.4 + 0.6 * ripe)); pus = mix(pus, vec3(0.42, 0.37, 0.20), smoothstep(0.70, 0.78, H2.r) * smoothstep(0.42, 0.52, H.r) * 0.8); c = mix(c, pus, (1.0 - bd) * min(1.0, 0.45 + ripe * 0.5) * smoothstep(0.0, 0.25, sick)); c = mix(c, vec3(0.05, 0.015, 0.03), ve * 0.55 * (1.0 - ripe * 0.6));
		float seam = smoothstep(0.03 + 0.07 * ripe, 0.01, abs(H.r - 0.5 + (H2.r - 0.5) * 0.35)) * smoothstep(0.35, 0.75, ripe); c = mix(c, vec3(0.30, 0.004, 0.006), seam); gl = (0.10 + 0.16 * ripe) * (0.6 + 0.4 * sin(TIME * (12.0 + 22.0 * ripe))) * (1.0 - 0.6 * bd); EMISSION = (mix(vec3(0.05, 0.06, 0.015), vec3(0.5, 0.01, 0.01), seam) * gl); }
	float ro = mix(mix(0.66, 0.15, sick), 0.17 + 0.2 * H.g, max(skin, bd)); vec3 nt = texture(nmap, UV).xyz * 2.0 - 1.0;
	if (!FRONT_FACING && head > 0.5) { c *= 0.45; nt = vec3(0.0, 0.0, 1.0); } else if (!FRONT_FACING) { c = raw * vec3(0.55, 0.32, 0.32); c = mix(c, vec3(0.72, 0.58, 0.38), smoothstep(0.62, 0.68, texture(fleshh, rs.xy * vec2(1.2, 4.3)).r) * 0.85); ro = 0.13; nt = vec3(0.0, 0.0, 1.0); }
	vec3 q0 = dFdx(VERTEX), q1 = dFdy(VERTEX); vec2 d0 = dFdx(UV), d1 = dFdy(UV); vec3 N = normalize(NORMAL); vec3 r1 = cross(q1, N), r0 = cross(N, q0); vec3 T = r1 * d0.x + r0 * d1.x, B = r1 * d0.y + r0 * d1.y; float im = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-12));
	NORMAL = normalize(T * im * nt.x - B * im * nt.y + N * max(nt.z, 0.2)); ALBEDO = c; if (ball_ > 0.5) { ALBEDO = c; EMISSION += c * 0.10; } ROUGHNESS = mix(mix(ro, 0.75, maw), 0.05, ball_); SPECULAR = mix(0.5, 0.12, maw); EMISSION += vec3(0.16, 0.12, 0.11) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * (0.45 + 0.9 * head); BACKLIGHT = vec3(0.03, 0.006, 0.005) * (1.0 - bd);
}
