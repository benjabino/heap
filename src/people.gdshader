shader_type spatial;
render_mode cull_disabled;
// every pose is a row in a texture, so hundreds of people cost almost nothing on the CPU
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D tp : filter_nearest; uniform sampler2D tn : filter_nearest;
uniform sampler2D alb : filter_linear_mipmap_anisotropic; uniform sampler2D nmap : filter_linear_mipmap;
uniform sampler2D flesh : filter_linear_mipmap, repeat_enable; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform int rest_row = 24; uniform float ball = 1.0;
varying vec3 rs; varying float vis; varying flat vec4 st; varying flat float cut;
vec3 fp(float f, int v) { return texelFetch(tp, ivec2(v, int(f)), 0).xyz; }
vec3 fn(float f, int v) { return texelFetch(tn, ivec2(v, int(f)), 0).xyz; }
void vertex() {
	int v = int(UV2.y + 0.5); vec4 a = INSTANCE_CUSTOM; st = COLOR; cut = a.w; // colour: blood, melt, swell, part mask
	vec3 p = mix(fp(a.x, v), fp(a.y, v), a.z); vec3 n = normalize(mix(fn(a.x, v), fn(a.y, v), a.z)); rs = texelFetch(tp, ivec2(v, rest_row), 0).xyz;
	float bel = exp(-pow((rs.y - 1.05) / 0.42, 2.0)); float sw = max(st.z, 0.0);
	bel *= 1.0 - smoothstep(0.17, 0.30, abs(rs.x)); p += n * sw * (0.06 + 0.25 * bel + 0.05 * sin(rs.y * 23.0 + rs.x * 17.0) * sw); p.xz *= 1.0 + sw * 0.25 * bel;
	float me = st.y; float h = 0.5 + 0.25 * sin(rs.y * 6.0 + rs.x * 11.0) + 0.25 * sin(rs.x * 9.0 - rs.z * 13.0 + 1.7); float held = step(st.z, -0.01);
	p += n * me * 0.045 * sin(rs.y * 31.0 + rs.x * 23.0); p.y -= me * 0.38 * max(0.0, p.y - 0.25) * h * (1.0 - held); p.z *= 1.0 - held * min(0.45, me * 0.3); p.xz -= n.xz * me * 0.05;
	if (st.z < 0.0) { // held against the monster: the whole body bends round it
		float k = -st.z; float rb = max(ball, 0.62); float th = (p.y - 0.92) / rb * k; float rr = rb / max(k, 0.001) + p.z; float dy = p.y - 0.92; vec3 w = vec3(p.x, 0.92 + rr * sin(th), rr * cos(th) - rb / max(k, 0.001)); float c1 = cos(th), s1 = sin(th); n = vec3(n.x, n.y * c1 + n.z * s1, -n.y * s1 + n.z * c1); p = k > 0.01 ? w : p; }
	vis = mod(floor(st.w / exp2(floor(UV2.x + 0.5)) + 0.001), 2.0); VERTEX = p; NORMAL = n;
}
void fragment() {
	vec2 fu = vec2(rs.x + rs.z * 0.8, rs.y) * 1.15; vec3 H = texture(fleshh, fu).rgb; vec3 H2 = texture(fleshh, fu * 3.1 + 0.37).rgb;
	float jag = (H2.r - 0.5) * 0.17; float cd = 9.0;
	if (vis < 0.5) discard;
	if (cut > 0.01) { cd = rs.y + jag - cut; } else if (cut < -0.01) { cd = -cut - rs.y - jag; }
	if (cd < 0.0) discard;
	float me = st.y; float nn = H.r * 0.6 + H2.r * 0.4; vec3 raw = lin(texture(flesh, fu * 1.7)).rgb;
	float bt = 0.86 - st.x * 0.72; float bd = smoothstep(bt, bt + 0.1, nn) * step(0.001, st.x); bd = max(bd, 1.0 - smoothstep(0.015, 0.2, cd + 0.2 * (nn - 0.5)));
	float skin = smoothstep(0.9 - me * 0.85, 0.96 - me * 0.85, nn); float bone = smoothstep(1.55 - me, 1.62 - me, nn);
	vec3 c = lin(texture(alb, UV)).rgb; c = mix(c, raw, skin); c = mix(c, vec3(0.62, 0.50, 0.33) * (0.5 + 0.7 * H2.r), bone); c = mix(c, vec3(0.17, 0.003, 0.005) * (0.55 + 0.9 * H.r), bd * 0.86);
	float sick = clamp(st.z, 0.0, 1.0); float ve = smoothstep(0.42, 0.30, abs(H.r - 0.35) * 2.0 + 0.2); c = mix(c, vec3(0.20, 0.035, 0.075) + 0.10 * H.r, sick * (0.35 + 0.5 * ve) * (1.0 - bd)); c = mix(c, raw, smoothstep(1.02 - sick * 0.42, 1.06 - sick * 0.42, H2.r * 0.5 + H.r * 0.5)); float ro = mix(mix(0.66, 0.24, sick), 0.17 + 0.2 * H.g, max(skin, bd)); vec3 nt = texture(nmap, UV).xyz * 2.0 - 1.0;
	if (!FRONT_FACING) { c = raw * vec3(0.55, 0.32, 0.32); c = mix(c, vec3(0.72, 0.58, 0.38), smoothstep(0.62, 0.68, texture(fleshh, rs.xy * vec2(1.2, 4.3)).r) * 0.85); ro = 0.13; nt = vec3(0.0, 0.0, 1.0); }
	vec3 q0 = dFdx(VERTEX), q1 = dFdy(VERTEX); vec2 d0 = dFdx(UV), d1 = dFdy(UV); vec3 N = normalize(NORMAL); vec3 r1 = cross(q1, N), r0 = cross(N, q0); vec3 T = r1 * d0.x + r0 * d1.x, B = r1 * d0.y + r0 * d1.y; float im = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-12));
	NORMAL = normalize(T * im * nt.x - B * im * nt.y + N * max(nt.z, 0.2)); ALBEDO = c; ROUGHNESS = ro; SPECULAR = 0.5; BACKLIGHT = vec3(0.10, 0.02, 0.015) * (1.0 - bd);
}
