shader_type spatial;
render_mode cull_disabled;
// two hundred and forty windows letting go at once. every jet is flown here, so a whole tower costs one draw and no thinking
instance uniform vec4 box = vec4(1.0, 2.0, 0.0, 0.0); // side, height, which of the three towers, seconds since you hit it
uniform vec3 me = vec3(0.0, 0.0, 0.0); varying float wet; uniform vec4 body = vec4(0.0);
float sunk(float x, float z, float r) { if (body.w <= 0.0) { return 1.0; } float n = (z - r - body.z) / body.w; return mix(1.0, 0.07, smoothstep(-1.2, 0.4, n) * smoothstep(5.5, 3.5, max(0.0, abs(x - body.x) - r) / body.w) * smoothstep(0.35, 1.0, body.w)); }
void vertex() {
	float s = VERTEX.x; float y = UV.y; float seed = UV2.y; float s2 = fract(seed * 7.31); float s3 = fract(seed * 13.7); float side = box.x; float h = 0.5; float ok = 1.0; float cx = 0.0; float u = UV.x;
	if (box.z < 0.5) { ok = step(y, 0.92); } else if (box.z < 1.5) { h = y < 0.42 ? 0.5 : (y < 0.71 ? 0.38 : 0.25); ok = step(y, 0.88); } else { h = 0.48; if (y > 0.76) { u = u * 0.48; cx = UV2.x < 1.5 ? -0.25 : 0.0; } ok = step(y, 0.95); }
	float fa = UV2.x * 1.5707963; vec3 dir = round(vec3(sin(fa), 0.0, cos(fa))); vec3 tang = vec3(dir.z, 0.0, -dir.x); if (y > 0.76 && box.z > 1.5 && UV2.x > 0.5 && UV2.x < 1.5) { h = 0.0; }
	vec3 A = (dir * h + tang * u * h * 1.84 + vec3(cx * abs(dir.z), 0.0, 0.0)) * side; A.y = y * box.y * sunk(MODEL_MATRIX[3].x, MODEL_MATRIX[3].z, side * 0.5);
	float age = box.w - (0.10 + y * 0.42 + seed * 0.20); float hold = 0.38 + 0.40 * s2; float a = mix(max(0.0, age - hold), max(0.0, age), s); float sp = (2.2 + side * 0.75) * (0.55 + 0.9 * s3);
	vec3 v0 = dir * sp + tang * (s2 - 0.5) * sp * 0.7 + vec3(0.0, sp * (0.15 + 0.5 * seed), 0.0); vec3 p = A + v0 * a; p.y -= 6.0 * a * a; vec3 vd = normalize(v0 - vec3(0.0, 12.0 * a, 0.0) + vec3(0.0, 0.0, 0.001));
	float r = (0.022 + side * 0.013) * (0.6 + 0.9 * s3) * (0.45 + 0.75 * s) * (1.0 + 0.35 * sin(s * 10.0 + seed * 50.0 - box.w * 16.0)) * smoothstep(0.0, 0.10, 1.0 - s + 0.03) * (1.0 - smoothstep(1.25, 1.7, box.w));
	float bead = smoothstep(0.25, 0.75, 0.5 + 0.5 * sin(a * 13.0 + seed * 60.0)); r *= mix(1.0, 0.85 * smoothstep(0.45, 0.8, bead) * step(0.50, fract(seed * 91.0 + floor(a * 4.0) * 0.37)), smoothstep(0.03, 0.14, a)) * (1.0 - 0.25 * smoothstep(0.5, 1.1, a)); vec3 wp = (MODEL_MATRIX * vec4(p, 1.0)).xyz; float over = smoothstep(me.z * 1.35, me.z * 1.0, abs(wp.x - me.x)) * step(me.y - me.z * 0.9, wp.z) * smoothstep(me.z * 3.2, me.z * 2.2, wp.z - me.y); r *= 1.0 - over; r *= clamp(length(wp - CAMERA_POSITION_WORLD) / max(length(vec3(me.x, 0.0, me.y) - CAMERA_POSITION_WORLD), 0.1) * 1.5 - 0.55, 0.12, 1.0);
	vec3 e1 = normalize(cross(vd, vec3(0.13, 1.0, 0.21))); vec3 e2 = cross(vd, e1); vec3 n = e1 * VERTEX.y + e2 * VERTEX.z; if (age <= 0.0 || ok < 0.5) { r = 0.0; p = vec3(0.0, -40.0, 0.0); } if (p.y < 0.04) { p.y = 0.04; r *= 0.7; }
	VERTEX = p + n * r; NORMAL = n; wet = s2;
}
void fragment() { ALBEDO = mix(vec3(0.34, 0.004, 0.006), vec3(0.17, 0.002, 0.004), wet); ROUGHNESS = 0.10; SPECULAR = 0.75; BACKLIGHT = vec3(0.10, 0.004, 0.004); }
