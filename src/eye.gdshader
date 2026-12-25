shader_type spatial;
// a stolen eye: bloodshot, wet, and half shut under a lid of your own meat
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform sampler2D flesh : filter_linear_mipmap, repeat_enable; uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable; varying vec3 v; varying float id;
void vertex() { v = VERTEX; id = float(INSTANCE_ID); float lid = max(smoothstep(0.30, 0.42, -v.z), smoothstep(0.50, 0.62, v.z)); VERTEX *= 1.0 + 0.16 * lid; }
void fragment() {
	float k = fract(id * 0.618); float up = 0.22 + 0.30 * k; float dn = 0.46 + 0.22 * fract(id * 0.37); vec3 h = texture(fleshh, v.xz * 0.7 + k).rgb; float e = (h.r - 0.5) * 0.10;
	float lid = max(smoothstep(up, up + 0.03, -v.z + e), smoothstep(dn, dn + 0.03, v.z + e)); float rim = max(smoothstep(up - 0.13, up, -v.z + e), smoothstep(dn - 0.13, dn, v.z + e));
	vec3 c = texture(tex, UV).rgb; if (v.y > 0.86) { c = mix(vec3(0.05, 0.06, 0.07), vec3(0.30, 0.36, 0.38), dot(c, vec3(0.5))) * smoothstep(0.985, 0.968, v.y); c += vec3(0.05); } // human, and going cloudy
	 float iris = smoothstep(0.90, 0.86, v.y); float vein = smoothstep(0.47, 0.54, texture(fleshh, v.xz * 1.5 + v.y + k).r); c = mix(c, c * vec3(0.78, 0.56, 0.46), iris * 0.85); c = mix(c, vec3(0.42, 0.012, 0.010), iris * (0.34 + 0.62 * vein)); c = mix(c, vec3(0.36, 0.01, 0.01), rim * 0.85);
	vec3 f = pow(texture(flesh, v.xz * 0.6 + k).rgb, vec3(2.2)) * vec3(0.85, 0.42, 0.42); ALBEDO = mix(c, f * (0.5 + 0.7 * h.r), lid); ROUGHNESS = mix(0.03, 0.16, lid); SPECULAR = 0.7; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(h - 0.5, 0.0)).xyz * 0.8 * lid);
}
