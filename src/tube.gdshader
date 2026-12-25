shader_type spatial;
render_mode skip_vertex_transform;
// one tube per instance: the matrix columns are shoulder, elbow, hand, and (thickness, tip thickness, seed)
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D flesh : filter_linear_mipmap, repeat_enable; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform float knob = 0.2; uniform vec3 tint : source_color = vec3(1.0); uniform float tm = 0.0; uniform float slick = 0.2; uniform float lit = 0.0;
varying vec2 u;
void vertex() {
	vec3 a = MODEL_MATRIX[0].xyz, b = MODEL_MATRIX[1].xyz, c = MODEL_MATRIX[2].xyz, w = MODEL_MATRIX[3].xyz; float t = VERTEX.y + 0.5; vec3 p0 = mix(a, b, t), p1 = mix(b, c, t); vec3 g = normalize(p1 - p0 + 1e-5); vec3 x = normalize(cross(g, vec3(0.13, 0.2, 1.0))), z = cross(x, g);
	vec3 n = normalize(x * VERTEX.x + z * VERTEX.z); float r = mix(w.x, w.y, t) * (1.0 + knob * sin(t * 31.0 + w.z * 9.0 - tm * 7.0) + knob * 0.7 * sin(t * 13.0 + w.z)); r *= smoothstep(-0.02, 0.02, t) * (1.0 - smoothstep(0.995, 1.0, t) * 0.4);
	u = vec2(atan(VERTEX.x, VERTEX.z) / 6.283, t * length(c - a) * 0.8 + w.z); VERTEX = (VIEW_MATRIX * vec4(mix(p0, p1, t) + n * r, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
void fragment() { vec3 h = texture(fleshh, u * vec2(1.0, 1.3)).rgb; vec3 h2 = texture(fleshh, u * vec2(2.0, 3.1) + 0.4).rgb; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(h.r - 0.5, h2.r - 0.5, h.g - 0.36, 0.0)).xyz * 1.1); float sk = smoothstep(0.50, 0.56, h.r * 0.6 + h2.r * 0.4); float fa = smoothstep(0.42, 0.50, h2.g); ALBEDO = lin(texture(flesh, u * vec2(1.0, 1.3))).rgb * tint * (0.35 + 0.9 * h.r); ALBEDO = mix(ALBEDO, vec3(0.42, 0.28, 0.10) * tint, fa * 0.6); ALBEDO = mix(ALBEDO, mix(vec3(0.34, 0.21, 0.165), vec3(0.14, 0.05, 0.08), smoothstep(0.35, 0.55, h2.g)), sk * 0.7); ROUGHNESS = slick + 0.10 + h2.g * 0.5; EMISSION = tint * lit * (0.25 + 0.5 * h.r); SPECULAR = 0.6; BACKLIGHT = vec3(0.05, 0.01, 0.008); CLEARCOAT = 0.22; CLEARCOAT_ROUGHNESS = 0.1; }
