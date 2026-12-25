shader_type spatial;
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D flesh : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fleshn : filter_linear_mipmap, repeat_enable; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform float R = 0.5; uniform float wob = 0.0; uniform float tm = 0.0; uniform mat3 q; uniform vec3 vel; uniform vec4 bump[14]; uniform float gorge = 0.0; uniform float coat = 0.0; uniform vec4 face[3];
varying vec3 vd; varying vec3 no; varying float bl; varying vec4 tis;
float h3(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) { vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
vec3 surf(vec3 d) {
	vec3 k = q * d; float f = 1.0 + 0.24 * (n3(k * 2.1 + tm * 0.22) - 0.5) + 0.13 * (n3(k * (4.2 + R) - tm * 0.3) - 0.5) + wob * 0.05 * sin(tm * 19.0 + k.y * 8.0 + k.x * 5.0) + 0.018 * sin(tm * 6.3) + coat * 0.16 * (n3(k * 7.0) - 0.4);
	for (int i = 0; i < 14; i++) { float a = dot(k, bump[i].xyz); f += bump[i].w * exp((a - 1.0) * (9.0 + 5.0 * R)); }
	vec3 p = d * R * f; float l = length(vel); if (l > 0.01) { float s = dot(d, vel / l); p += vel * R * 0.05 * s * abs(s); p.y *= 1.0 - min(0.12, l * 0.012); }
	p.y *= 0.95; float fl = -R * 0.80; if (p.y < fl) { p.xz *= 1.0 + (fl - p.y) * 0.45 / R; p.y = fl + 0.01; } return p;
}
void vertex() {
	vec3 d = normalize(VERTEX); vec3 a = abs(d.y) < 0.9 ? vec3(0, 1, 0) : vec3(1, 0, 0); vec3 t1 = normalize(cross(d, a)), t2 = cross(d, t1);
	vec3 p = surf(d), pa = surf(normalize(d + t1 * 0.03)), pb = surf(normalize(d + t2 * 0.03)); vec3 n = normalize(cross(pa - p, pb - p)); if (dot(n, d) < 0.0) { n = -n; }
	bl = 0.0; vec3 k = q * d; for (int i = 0; i < 14; i++) { bl += max(0.0, bump[i].w) * exp((dot(k, bump[i].xyz) - 1.0) * 12.0); }
	tis = vec4(n3(k * 1.5 + 7.0), n3(k * 1.9 + 19.0), n3(k * 1.7 + 41.0), n3(k * 1.3 + 63.0)); // which part of whom is showing here
	vd = k; no = q * n; VERTEX = p; NORMAL = n;
}
void fragment() {
	float s = 0.55 + R * 0.33; vec3 p = vd * s; vec3 w = pow(abs(normalize(vd)), vec3(5.0)); w /= w.x + w.y + w.z;
	vec3 c = lin(texture(flesh, p.zy)).rgb * w.x + lin(texture(flesh, p.xz + 0.31)).rgb * w.y + lin(texture(flesh, p.xy + 0.67)).rgb * w.z;
	vec3 h = texture(fleshh, p.zy).rgb * w.x + texture(fleshh, p.xz + 0.31).rgb * w.y + texture(fleshh, p.xy + 0.67).rgb * w.z;
	vec3 nx = texture(fleshn, p.zy).xyz * 2.0 - 1.0, ny = texture(fleshn, p.xz + 0.31).xyz * 2.0 - 1.0, nz = texture(fleshn, p.xy + 0.67).xyz * 2.0 - 1.0;
	vec3 d = texture(fleshn, p.xy * 3.7 + p.z * 2.0).xyz * 2.0 - 1.0; vec3 o = vec3(0.0, nx.y, nx.x) * w.x + vec3(ny.x, 0.0, ny.y) * w.y + vec3(nz.x, nz.y, 0.0) * w.z + vec3(d.xy, 0.0) * 0.55; float mh = texture(fleshh, p.xy * 3.7 + p.z * 2.0).r;
	float ed = (h.r - 0.47) * 0.45; float skn = smoothstep(0.48, 0.51, tis.x + ed * 0.6); float crease = sin(vd.x * 9.0 + 14.0 * tis.y + vd.z * 13.0 + 6.0 * tis.w); o = mix(o * 1.1, o * 0.30 + vec3(0.10, 0.05, 0.12) * pow(abs(crease), 6.0), skn); // skin is drawn tight and smooth over whatever is under it
	NORMAL = normalize((VIEW_MATRIX * vec4(transpose(q) * normalize(normalize(no) + o), 0.0)).xyz);
	float beat = 0.5 + 0.5 * sin(tm * 6.3); c *= 0.80 + 0.35 * h.r; c = mix(c, vec3(0.42, 0.02, 0.03), h.b * (0.25 + 0.5 * beat) * 0.6); c = mix(c, vec3(0.85, 0.42, 0.34), clamp(bl * 1.1, 0.0, 0.55)); c = mix(c, vec3(0.42, 0.44, 0.06), gorge * 0.22 * h.r);
	c = mix(vec3(dot(c, vec3(0.45, 0.4, 0.15))), c, 1.05) * vec3(0.90, 0.50, 0.54); if (coat > 0.02) { // crushed people: rags, skin and pulp packed into the meat
		vec3 q0 = vd * 5.0 + 0.6 * h; vec3 id = floor(q0); float a = h3(id + 3.1); float b0 = h3(id + 11.7); vec3 rag = a < 0.3 ? vec3(0.05, 0.09, 0.24) : (a < 0.5 ? vec3(0.50, 0.46, 0.42) : (a < 0.75 ? vec3(0.62, 0.33, 0.23) : vec3(0.045, 0.04, 0.045)));
		float on = step(1.0 - coat * 0.72, b0) * smoothstep(0.30, 0.50, h.r + 0.25 * d.x); c = mix(c, mix(rag, vec3(0.22, 0.006, 0.01), 0.45 * h.g + 0.2), on); }
	float fatt = smoothstep(0.605, 0.625, tis.y + ed); float gutt = smoothstep(0.575, 0.595, tis.z + ed * 0.5); float org = smoothstep(0.64, 0.70, tis.w + ed);
	vec3 bruise = mix(vec3(0.40, 0.205, 0.150), vec3(0.17, 0.045, 0.095), smoothstep(0.46, 0.66, tis.w + 0.12 * h.g)); bruise = mix(bruise, vec3(0.33, 0.25, 0.085), smoothstep(0.50, 0.32, tis.z) * 0.65); bruise = mix(bruise, vec3(0.40, 0.045, 0.040), smoothstep(0.62, 0.50, tis.x) * 0.75 + 0.25 * smoothstep(0.55, 0.75, tis.y)); vec3 fatc = mix(vec3(0.52, 0.36, 0.13), vec3(0.36, 0.15, 0.07), h.g);
	float loop = 0.5 + 0.5 * sin(vd.x * 17.0 + 5.0 * tis.x + 9.0 * sin(vd.y * 3.1 + 4.0 * tis.y) + vd.z * 8.0); vec3 gutc = mix(vec3(0.10, 0.018, 0.026), mix(vec3(0.42, 0.19, 0.17), vec3(0.30, 0.17, 0.19), h.g), smoothstep(0.0, 0.55, loop));
	c = mix(c, vec3(0.055, 0.010, 0.022) * (0.6 + h.r), org * 0.9); c = mix(c, gutc * (0.65 + 0.6 * h.r), gutt * 0.92); c = mix(c, fatc * (0.5 + 0.9 * h.r), fatt * 0.92); c = mix(c, bruise * (0.86 + 0.28 * h.r), skn * 0.97);
	c = mix(c, vec3(0.56, 0.40, 0.15) * (0.6 + 0.7 * h.r), smoothstep(0.030, 0.012, abs(tis.x + ed - 0.490)) * 0.95); float vv = abs(fract(tis.y * 5.0 + tis.w * 3.0 + 0.30 * h.g) - 0.5); float veins = smoothstep(0.075, 0.015, vv) * skn; c = mix(c, vec3(0.075, 0.035, 0.115), veins * 0.62); c *= 1.0 - 0.45 * pow(abs(crease), 14.0) * skn;
	float torn = smoothstep(0.09, 0.0, abs(tis.x + ed - 0.455)) * 0.8; c = mix(c, vec3(0.09, 0.002, 0.004), torn); float tr = mix(mix(clamp(h.g * 0.75, 0.05, 1.0), 0.10, max(gutt, org)), 0.27, skn * 0.9);
	float hol = 0.0; for (int i = 0; i < 3; i++) { hol = max(hol, face[i].w * smoothstep(0.70, 0.86, dot(normalize(vd), face[i].xyz) + ed * 0.1)); } c *= mix(vec3(1.0), vec3(0.36, 0.20, 0.20), hol); // it sinks and darkens around a face
	float fz = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0); EMISSION = vec3(0.30, 0.20, 0.17) * fz * (0.35 + 0.65 * h.r) * (0.55 + 0.30 * clamp(R - 1.2, 0.0, 2.5));
	ALBEDO = max(c * mix(0.62 + 0.76 * mh, 0.88 + 0.24 * mh, skn), vec3(0.0)); ROUGHNESS = clamp(tr + (0.5 - mh) * 0.35, 0.05, 1.0); SPECULAR = 0.6; CLEARCOAT = 0.5; CLEARCOAT_ROUGHNESS = 0.09; BACKLIGHT = vec3(0.07, 0.010, 0.008); RIM = 0.25; RIM_TINT = 0.8;
}
