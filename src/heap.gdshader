shader_type spatial;
float sq(float x) { return x * x; } // pow() of a negative number is not a number on a phone
global uniform vec4 spot; float stage(vec3 w, float lo) { return 1.0 - spot.w * lo * smoothstep(spot.z * 0.55, spot.z * 1.15, length(w.xz - spot.xy)); } // everything but the one death goes dark
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D flesh : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fleshn : filter_linear_mipmap, repeat_enable; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform float R = 0.5; uniform float wob = 0.0; uniform float tm = 0.0; uniform mat3 q; uniform vec3 vel; uniform vec4 bump[14]; uniform float gorge = 0.0; uniform float coat = 0.0; uniform vec4 face[6]; uniform float facea[6]; uniform vec4 press[2]; uniform float pressa = 0.42;
varying vec3 vd; varying vec3 no; varying float bl; varying vec4 tis;
float h3(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x) { vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float pf(vec2 p) { // somebody pushing to get out: skull, brow, nose, two eye pits and a mouth, all under your skin
	float ax = abs(p.x); float f = exp(-(p.x * p.x * 2.7 + p.y * p.y * 1.15) * 1.25); f += 0.20 * exp(-sq((p.y - 0.42) * 6.0) - p.x * p.x * 3.5) + 0.36 * exp(-p.x * p.x * 95.0) * smoothstep(0.42, -0.10, p.y) * smoothstep(-0.22, -0.10, p.y) + 0.16 * exp(-sq((ax - 0.40) * 6.0) - sq((p.y + 0.10) * 6.0));
	f -= 0.46 * exp(-sq((ax - 0.25) * 6.2) - sq((p.y - 0.17) * 6.6)); f += 0.12 * exp(-sq((length(vec2(p.x * 1.6, p.y + 0.56)) - 0.36) * 10.0)) - 0.55 * exp(-sq(p.x * 5.6) - sq((p.y + 0.56) * 3.6)); return f;
}
vec2 pat(vec3 k, vec3 d, out vec3 x, out vec3 y) { y = q * vec3(0.0, 0.8, -0.6); y = normalize(y - d * dot(y, d)); x = cross(y, d); return vec2(dot(k, x), dot(k, y)) / pressa; }
float fa(vec3 k, int i) { vec3 fc = face[i].xyz; vec3 y = q * vec3(0.0, 0.8, -0.6); y = normalize(y - fc * dot(y, fc)); vec3 x = cross(y, fc); vec2 e = vec2(dot(k, x), dot(k, y)); if (dot(k, fc) < 0.0) { return 9.0; } return length(vec2(e.x / 0.88, e.y > 0.0 ? e.y / 0.82 : e.y / 1.22)) / facea[i]; } // how far from the middle of a face, on a face-shaped ruler
vec3 surf(vec3 d) {
	vec3 k = q * d; float f = 1.0 + 0.24 * (n3(k * 2.1 + tm * 0.22) - 0.5) + 0.13 * (n3(k * (4.2 + R) - tm * 0.3) - 0.5) + wob * 0.05 * sin(tm * 19.0 + k.y * 8.0 + k.x * 5.0) + 0.018 * sin(tm * 6.3) + 0.034 * sin(tm * 1.9 + k.x * 1.3) + 0.085 * exp(-sq((d.y - 1.25 + 2.7 * fract(tm * 0.27)) * 4.5)) - 0.045 * exp(-sq((d.y - 1.60 + 2.7 * fract(tm * 0.27)) * 4.5)) + coat * 0.16 * (n3(k * 7.0) - 0.4) - 0.20 * smoothstep(1.3, 1.95, R) * pow(1.0 - abs(2.0 * n3(k * 2.7 + 11.0) - 1.0), 5.0);
	for (int i = 0; i < 14; i++) { float a = dot(k, bump[i].xyz); f += bump[i].w * exp((a - 1.0) * (9.0 + 5.0 * R)); }
	for (int i = 0; i < 6; i++) { if (face[i].w > 0.0) { float a = fa(k, i); f += face[i].w * facea[i] * (0.31 * (0.55 + 0.9 * n3(k * 4.0 + 5.0)) * exp(-sq((a - 1.10) * (a < 1.10 ? 4.6 : 2.4))) - 0.12 * smoothstep(0.95, 0.55, a)); } } // it swells up over the edge of every face
	vec3 p = d * R * f; float l = length(vel); if (l > 0.01) { float s = dot(d, vel / l); p += vel * R * 0.05 * s * abs(s); p.y *= 1.0 - min(0.12, l * 0.012); }
	p.y *= 0.95; float fl = -R * 0.80; if (p.y < fl) { p.xz *= 1.0 + (fl - p.y) * 0.45 / R; p.y = fl + 0.01; } return p;
}
void vertex() {
	vec3 d = normalize(VERTEX); vec3 a = abs(d.y) < 0.9 ? vec3(0, 1, 0) : vec3(1, 0, 0); vec3 t1 = normalize(cross(d, a)), t2 = cross(d, t1);
	vec3 p = surf(d), pa = surf(normalize(d + t1 * 0.03)), pb = surf(normalize(d + t2 * 0.03)); vec3 n = normalize(cross(pa - p, pb - p)); if (dot(n, d) < 0.0) { n = -n; }
	bl = 0.0; vec3 k = q * d; for (int i = 0; i < 14; i++) { bl += max(0.0, bump[i].w) * exp((dot(k, bump[i].xyz) - 1.0) * 12.0); }
	tis = vec4(n3(k * 1.5 + 7.0), n3(k * 1.9 + 19.0), n3(k * 1.7 + 41.0), n3(k * 1.3 + 63.0)); // which part of whom is showing here
	for (int i = 0; i < 2; i++) { if (press[i].w > 0.01 && dot(k, press[i].xyz) > 0.4) { vec3 x, y; p += d * R * pressa * 0.62 * press[i].w * pf(pat(k, press[i].xyz, x, y)); } }
	vd = k; no = q * n; VERTEX = p; NORMAL = n;
}
void fragment() {
	float s = 0.55 + R * 0.33; vec3 p = vd * s; vec3 w = pow(abs(normalize(vd)), vec3(5.0)); w /= w.x + w.y + w.z;
	vec3 c = lin(texture(flesh, p.zy)).rgb * w.x + lin(texture(flesh, p.xz + 0.31)).rgb * w.y + lin(texture(flesh, p.xy + 0.67)).rgb * w.z;
	vec3 h = texture(fleshh, p.zy).rgb * w.x + texture(fleshh, p.xz + 0.31).rgb * w.y + texture(fleshh, p.xy + 0.67).rgb * w.z;
	vec3 nx = texture(fleshn, p.zy).xyz * 2.0 - 1.0, ny = texture(fleshn, p.xz + 0.31).xyz * 2.0 - 1.0, nz = texture(fleshn, p.xy + 0.67).xyz * 2.0 - 1.0;
	vec3 d = texture(fleshn, p.xy * 3.7 + p.z * 2.0).xyz * 2.0 - 1.0; vec3 o = vec3(0.0, nx.y, nx.x) * w.x + vec3(ny.x, 0.0, ny.y) * w.y + vec3(nz.x, nz.y, 0.0) * w.z + vec3(d.xy, 0.0) * 0.55; vec3 mv = texture(fleshh, p.xy * 3.7 + p.z * 2.0).rgb; float mh = mv.r;
	float ed = (h.r - 0.47) * 0.45; float skn = smoothstep(0.48, 0.51, tis.x + ed * 0.6); float crease = sin(vd.x * 9.0 + 14.0 * tis.y + vd.z * 13.0 + 6.0 * tis.w); o = mix(o * 1.1, o * 0.62 + vec3(0.10, 0.05, 0.12) * pow(abs(crease), 6.0) * 0.25, skn); // skin is drawn tight and smooth over whatever is under it
	vec3 k0 = normalize(vd); vec3 pn = vec3(0.0); float pale = 0.0; float pit = 0.0; for (int i = 0; i < 2; i++) { if (press[i].w > 0.01 && dot(k0, press[i].xyz) > 0.6) { vec3 x, y; vec2 e = pat(k0, press[i].xyz, x, y); float f0 = pf(e); float a_ = press[i].w * 0.62; pn -= (x * (pf(e + vec2(0.03, 0.0)) - f0) + y * (pf(e + vec2(0.0, 0.03)) - f0)) / 0.03 * a_; float ax = abs(e.x);
		pale = max(pale, press[i].w * smoothstep(0.30, 0.85, f0)); pit = max(pit, press[i].w * max(smoothstep(0.75, 0.25, length(vec2(ax - 0.25, e.y - 0.17)) / 0.21), smoothstep(0.80, 0.35, length(vec2(e.x * 1.75, e.y + 0.56)) / 0.33))); } } o *= 1.0 - 0.75 * pale;
	NORMAL = normalize((VIEW_MATRIX * vec4(transpose(q) * normalize(normalize(no) + o + pn), 0.0)).xyz);
	float beat = 0.5 + 0.5 * sin(tm * 6.3); c *= 0.80 + 0.35 * h.r; c = mix(c, vec3(0.42, 0.02, 0.03), h.b * (0.25 + 0.5 * beat) * 0.6); c = mix(c, vec3(0.85, 0.42, 0.34), clamp(bl * 1.1, 0.0, 0.55)); c = mix(c, vec3(0.42, 0.44, 0.06), gorge * 0.22 * h.r);
	c = mix(vec3(dot(c, vec3(0.45, 0.4, 0.15))), c, 1.05) * vec3(0.98, 0.72, 0.66); if (coat > 0.02) { // crushed people: rags, skin and pulp packed into the meat
		vec3 q0 = vd * 5.0 + 0.6 * h; vec3 id = floor(q0); float a = h3(id + 3.1); float b0 = h3(id + 11.7); vec3 rag = a < 0.3 ? vec3(0.05, 0.09, 0.24) : (a < 0.5 ? vec3(0.50, 0.46, 0.42) : (a < 0.75 ? vec3(0.62, 0.33, 0.23) : vec3(0.045, 0.04, 0.045)));
		float on = step(1.0 - coat * 0.72, b0) * smoothstep(0.30, 0.50, h.r + 0.25 * d.x); c = mix(c, mix(rag, vec3(0.22, 0.006, 0.01), 0.45 * h.g + 0.2), on); }
	float fatt = smoothstep(0.605, 0.625, tis.y + ed); float gutt = smoothstep(0.575, 0.595, tis.z + ed * 0.5); float org = smoothstep(0.64, 0.70, tis.w + ed);
	vec3 bruise = mix(vec3(0.55, 0.42, 0.345), vec3(0.25, 0.125, 0.190), smoothstep(0.46, 0.66, tis.w + 0.12 * h.g)); bruise = mix(bruise, vec3(0.37, 0.30, 0.165), smoothstep(0.50, 0.32, tis.z) * 0.60); bruise = mix(bruise, vec3(0.40, 0.045, 0.040), smoothstep(0.58, 0.50, tis.x) * 0.55 + 0.15 * smoothstep(0.55, 0.75, tis.y)); vec3 fatc = mix(vec3(0.62, 0.49, 0.27), vec3(0.38, 0.19, 0.09), h.g);
	float loop = 0.5 + 0.5 * sin(vd.x * 17.0 + 5.0 * tis.x + 9.0 * sin(vd.y * 3.1 + 4.0 * tis.y) + vd.z * 8.0); vec3 gutc = mix(vec3(0.10, 0.018, 0.026), mix(vec3(0.42, 0.21, 0.23), vec3(0.27, 0.14, 0.23), h.g), smoothstep(0.0, 0.55, loop));
	c = mix(c, vec3(0.055, 0.010, 0.022) * (0.6 + h.r), org * 0.9); c = mix(c, gutc * (0.65 + 0.6 * h.r), gutt * 0.92); c = mix(c, fatc * (0.5 + 0.9 * h.r), fatt * 0.92); c = mix(c, bruise * (0.86 + 0.28 * h.r), skn * 0.97);
	c = mix(c, vec3(0.56, 0.40, 0.15) * (0.6 + 0.7 * h.r), smoothstep(0.030, 0.012, abs(tis.x + ed - 0.490)) * 0.95); float veins = max(smoothstep(0.15, 0.60, h.b), 0.55 * smoothstep(0.15, 0.6, mv.b)) * skn; c = mix(c, vec3(0.085, 0.030, 0.095), veins * 0.72); c *= mix(vec3(1.0), mix(vec3(0.70, 0.52, 0.50), vec3(1.10, 1.06, 0.98), smoothstep(0.32, 0.62, mv.g * 0.5 + h.g * 0.5)), skn); c *= 1.0 - 0.08 * pow(abs(crease), 14.0) * skn;
	float torn = smoothstep(0.09, 0.0, abs(tis.x + ed - 0.455)) * 0.8; c = mix(c, vec3(0.09, 0.002, 0.004), torn); float tr = mix(mix(clamp(h.g * 0.75, 0.05, 1.0), 0.10, max(gutt, org)), 0.62, skn * 0.95);
	{ vec3 k2_ = vd * (2.2 + R * 0.9); float bl1 = n3(k2_ * 1.9 + 3.0); float bl2 = n3(k2_ * 5.1 + 17.0); vec3 rot_ = c * mix(vec3(1.0), vec3(0.52, 0.34, 0.62), smoothstep(0.52, 0.72, bl1)); rot_ = mix(rot_, rot_ * vec3(0.80, 0.92, 0.50), smoothstep(0.44, 0.28, bl1) * 0.75); rot_ *= 0.72 + 0.50 * bl2; float str_ = pow(abs(sin(vd.x * 21.0 + 5.0 * bl1 + vd.y * 9.0 + 3.0 * bl2)), 18.0) * smoothstep(0.45, 0.65, bl2); rot_ = mix(rot_, vec3(0.30, 0.045, 0.055), str_ * 0.45);
		float sore_ = smoothstep(0.735, 0.80, bl2 * 0.62 + mv.g * 0.45 + 0.10 * h.r); rot_ = mix(rot_, vec3(0.42, 0.30, 0.10), smoothstep(0.69, 0.745, bl2 * 0.62 + mv.g * 0.45 + 0.10 * h.r) * 0.45); rot_ = mix(rot_, vec3(0.135, 0.006, 0.010) * (0.6 + 1.1 * h.r), sore_); c = mix(c, rot_, skn); tr = mix(tr, 0.14, sore_ * skn); torn = max(torn, sore_ * skn * 0.9); }
	float bigg = smoothstep(1.3, 1.95, R); if (bigg > 0.0) { float fold = pow(1.0 - abs(2.0 * n3(vd * 2.7 + 11.0) - 1.0), 5.0); c *= mix(vec3(1.0), vec3(0.74, 0.62, 0.66), bigg * skn); c = mix(c, vec3(0.44, 0.31, 0.12) * (0.4 + 0.9 * h.r), bigg * smoothstep(0.40, 0.55, fold + ed * 1.4) * 0.60); c = mix(c, vec3(0.050, 0.002, 0.005), bigg * smoothstep(0.50, 0.80, fold + ed * 0.6)); tr = mix(tr, 0.12, bigg * smoothstep(0.35, 0.7, fold)); }
	float hol = 0.0; float seam = 0.0; for (int i = 0; i < 6; i++) { if (face[i].w > 0.0) { float a = fa(k0, i) + ed * 0.5; hol = max(hol, face[i].w * smoothstep(1.30, 0.90, a)); seam = max(seam, face[i].w * smoothstep(1.02, 0.86, a)); } } c *= mix(vec3(1.0), vec3(0.80, 0.62, 0.60), hol); c = mix(c, vec3(0.115, 0.004, 0.007) * (0.6 + h.r), seam * 0.92); c = mix(c, mix(vec3(0.33, 0.13, 0.115), vec3(0.50, 0.385, 0.31), smoothstep(0.25, 0.9, pale)) * (0.70 + 0.40 * h.r) * mix(vec3(1.0), vec3(0.45, 0.28, 0.42), veins), min(1.0, pale * 1.6) * 0.88); c = mix(c, vec3(0.030, 0.002, 0.005), pit * 0.92); // it sinks and darkens around a face
	float fz = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0); float up_ = clamp(dot(NORMAL, normalize((VIEW_MATRIX * vec4(0.25, 0.35, -0.9, 0.0)).xyz)) + 0.25, 0.0, 1.0); EMISSION = vec3(0.17, 0.25, 0.36) * fz * up_ * (0.45 + 0.55 * h.r) * (0.75 + 0.30 * clamp(R - 1.2, 0.0, 2.5));
	float wetc = max(max(torn, seam), smoothstep(0.52, 0.66, mv.g) * skn * 0.35); wetc = max(wetc, 1.0 - skn) * (1.0 - pale * 0.7); tr = mix(tr, 0.12, max(torn, seam) * 0.8); tr = mix(tr, 0.46, pale);
	EMISSION += c * 0.10 * (1.0 - pit); ALBEDO = max(c * 1.08 * mix(0.62 + 0.76 * mh, 0.88 + 0.24 * mh, skn), vec3(0.0)); ROUGHNESS = clamp(tr + (0.5 - mh) * 0.35, 0.05, 1.0); SPECULAR = mix(0.30, 0.60, wetc); CLEARCOAT = 0.55 * wetc; CLEARCOAT_ROUGHNESS = 0.07; BACKLIGHT = mix(vec3(0.07, 0.010, 0.008), vec3(0.09, 0.035, 0.026), skn);
 float sd_ = stage((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, 0.14); ALBEDO *= sd_; EMISSION *= sd_; SPECULAR *= sd_;
}
