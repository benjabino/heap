shader_type spatial;
render_mode cull_disabled;
// wet insides: the colour says what it is, the flesh map makes it glisten
global uniform vec4 spot; float stage(vec3 w, float lo) { return 1.0 - spot.w * lo * smoothstep(spot.z * 0.55, spot.z * 1.15, length(w.xz - spot.xy)); } // everything but the one death goes dark
uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable; uniform float grain = 3.0; uniform float lift = 0.0; uniform float dry = 0.0; varying vec3 op; varying vec3 on;
void vertex() { op = VERTEX; on = abs(NORMAL); }
void fragment() {
	vec2 u = (on.y > on.x && on.y > on.z ? op.xz : (on.x > on.z ? op.zy : op.xy)) * grain; vec3 h = texture(fleshh, u).rgb; vec3 h2 = texture(fleshh, u * 2.7 + 0.3).rgb;
	vec3 c = COLOR.rgb * (0.45 + 0.95 * h.r); c = mix(c, vec3(0.16, 0.002, 0.004), smoothstep(0.55, 0.72, h2.r) * mix(0.75, 0.28, smoothstep(0.16, 0.42, COLOR.g))); c = mix(c, vec3(0.075, 0.03, 0.10), smoothstep(0.055, 0.012, abs(h.g - 0.42)) * dry * 0.6);
	vec3 N = normalize(NORMAL + (VIEW_MATRIX * vec4(h.r - 0.5, h2.r - 0.5, h.g - 0.5, 0.0)).xyz * 0.7); NORMAL = N; c *= 1.0 + lift * 1.7; ALBEDO = c; EMISSION = c * lift * 0.22; ROUGHNESS = 0.10 + 0.22 * h2.g + dry * 0.42; SPECULAR = 0.7 - dry * 0.35; BACKLIGHT = vec3(0.03, 0.004, 0.003);
 float sd_ = stage((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, 0.44); ALBEDO *= sd_; EMISSION *= sd_; SPECULAR *= sd_;
}
