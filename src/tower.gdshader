shader_type spatial;
// windows are drawn by maths, so a thousand floors cost nothing
instance uniform vec3 dims = vec3(24.0, 40.0, 0.5); instance uniform float bleed = 0.0; varying vec3 op; varying vec3 on;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { op = VERTEX * vec3(dims.x, dims.y, dims.x); on = NORMAL; }
void fragment() {
	vec3 n = abs(on); vec2 u = n.x > n.z ? op.zy : op.xy; float t = dims.z; vec3 wall = t < 0.3 ? vec3(0.21, 0.085, 0.055) : (t < 0.6 ? vec3(0.26, 0.23, 0.19) : (t < 0.8 ? vec3(0.10, 0.115, 0.135) : vec3(0.33, 0.32, 0.30)));
	float fl = max(3.4, dims.y / 70.0); vec2 g = u / vec2(fl * 0.85, fl); vec2 id = floor(g); vec2 f = fract(g); vec2 fw = fwidth(g); float far = clamp(max(fw.x, fw.y) * 1.6 - 0.35, 0.0, 1.0);
	float win = smoothstep(0.16, 0.16 + fw.x + 0.02, f.x) * smoothstep(0.86, 0.86 - fw.x - 0.02, f.x) * smoothstep(0.22, 0.22 + fw.y + 0.02, f.y) * smoothstep(0.88, 0.88 - fw.y - 0.02, f.y); win = mix(win, 0.42, far) * step(n.y, 0.6);
	float r = mix(h2(id + t * 91.0), 0.5, far); float on_ = mix(step(0.62, r), 0.32, far); vec3 lit = mix(vec3(1.0, 0.62, 0.26), vec3(0.75, 0.85, 1.0), step(0.9, r));
	ALBEDO = mix(wall * (0.75 + 0.35 * h2(floor(u / 1.3))), vec3(0.02, 0.028, 0.038), win) * COLOR.rgb; if (n.y > 0.6) { ALBEDO = wall * 0.45; }
	if (bleed > 0.0) { // everyone inside comes out through the windows
		float col = h2(vec2(id.x, t)); float len = bleed * (2.0 + 9.0 * h2(vec2(id.x, floor(id.y / 6.0)))); float run = step(fract((g.y + col * 6.0) / 6.0), clamp(len / 6.0, 0.0, 1.0)) * smoothstep(0.5, 0.2, abs(f.x - 0.5) * (1.2 + col)); float sm = max(run, smoothstep(1.0 - bleed, 1.1 - bleed, h2(floor(u / (fl * 0.5))) * 0.9)); ALBEDO = mix(ALBEDO, vec3(0.24, 0.004, 0.008), clamp(sm, 0.0, 1.0)); lit = mix(lit, vec3(0.9, 0.03, 0.02), bleed); }
	EMISSION = lit * win * on_ * (0.55 + 0.6 * fract(r * 17.0)); ROUGHNESS = mix(0.8, 0.12, win); SPECULAR = mix(0.3, 0.7, win);
}
