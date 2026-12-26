shader_type spatial;
render_mode skip_vertex_transform;
// one tube per instance: the matrix columns are shoulder, elbow, hand, and (thickness, tip thickness, seed)
vec4 lin(vec4 c) { return vec4(pow(c.rgb, vec3(2.2)), c.a); } // colour maps are decoded here so every GPU agrees
uniform sampler2D flesh : filter_linear_mipmap, repeat_enable; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable;
uniform float knob = 0.2; uniform vec3 tint : source_color = vec3(1.0); uniform float tm = 0.0; uniform float slick = 0.2; uniform float lit = 0.0; uniform float elbow = 1.0;
varying vec2 u;
void vertex() {
	vec3 a = MODEL_MATRIX[0].xyz, b = MODEL_MATRIX[1].xyz, c = MODEL_MATRIX[2].xyz, w = MODEL_MATRIX[3].xyz; float t = VERTEX.y + 0.5; vec3 p0 = mix(a, b, t), p1 = mix(b, c, t); vec3 g = normalize(p1 - p0 + 1e-5); vec3 x = normalize(cross(g, vec3(0.13, 0.2, 1.0))), z = cross(x, g);
	vec3 n = normalize(x * VERTEX.x + z * VERTEX.z); float r = mix(w.x, w.y, t) * (1.0 + knob * 0.40 * sin(t * 23.0 + w.z * 9.0 - tm * 3.0) + knob * 0.75 * sin(t * 9.0 + w.z)) * (1.0 + 0.22 * exp(-pow((fract(t * 1.1 - tm * 0.45 + w.z * 0.37) - 0.5) * 7.0, 2.0))); r *= smoothstep(-0.02, 0.02, t) * (1.0 - smoothstep(0.995, 1.0, t) * 0.4);
	u = vec2(atan(VERTEX.x, VERTEX.z) / 6.283, t * length(c - a) * 0.8 + w.z); VERTEX = (VIEW_MATRIX * vec4((mix(p0, p1, t) * 1.0 + b * (elbow - 1.0) * 2.0 * t * (1.0 - t)) / (1.0 + (elbow - 1.0) * 2.0 * t * (1.0 - t)) + n * r, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
void fragment() { vec2 us = vec2(u.y * 0.55, u.x); vec3 h = texture(fleshh, us).rgb; vec3 h2 = texture(fleshh, us * vec2(1.7, 2.0) + 0.4).rgb; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(h.r - 0.5, h2.r - 0.5, h.g - 0.36, 0.0)).xyz * 0.75); float sk = smoothstep(0.36, 0.43, h.g * 0.45 + h2.g * 0.25 + h.r * 0.35 - 0.02); float fa = smoothstep(0.44, 0.52, h2.g) * (1.0 - sk); ALBEDO = lin(texture(flesh, u * vec2(1.0, 1.3))).rgb * tint * (0.60 + 0.9 * h.r); ALBEDO = mix(ALBEDO, vec3(0.42, 0.28, 0.10) * tint, fa * 0.6); ALBEDO = mix(ALBEDO, mix(vec3(0.40, 0.285, 0.23), vec3(0.17, 0.070, 0.11), smoothstep(0.30, 0.52, h2.g)) * (0.7 + 0.5 * h.r) * mix(vec3(1.0), vec3(0.40, 0.22, 0.45), smoothstep(0.15, 0.6, h2.b)), sk * 0.94); ROUGHNESS = mix(slick + 0.06 + h2.g * 0.35, 0.62, sk * 0.85); EMISSION = tint * lit * (0.25 + 0.5 * h.r) + ALBEDO * 0.07; SPECULAR = mix(0.6, 0.3, sk); BACKLIGHT = vec3(0.05, 0.01, 0.008); CLEARCOAT = 0.35 * (1.0 - sk); CLEARCOAT_ROUGHNESS = 0.1; }
