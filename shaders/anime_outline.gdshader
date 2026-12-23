shader_type spatial;
render_mode cull_front, depth_draw_opaque, specular_disabled;

uniform vec4 outline_color : source_color = vec4(0.14, 0.10, 0.16, 1.0);
uniform float outline_width = 0.0025;

void vertex() {
	VERTEX += NORMAL * outline_width;
}

void fragment() {
	ALBEDO = outline_color.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float atten = clamp(ATTENUATION, 0.0, 1.0);
	float light_lum = dot(LIGHT_COLOR, vec3(0.299, 0.587, 0.114));
	// Extruded backfaces ignore NdotL so lit outlines stay crisp while darkness/occluded rooms go black.
	float lit_factor = smoothstep(0.015, 0.18, atten) * smoothstep(0.06, 0.35, light_lum);
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + LIGHT_COLOR * (0.85 * lit_factor), vec3(1.05));
}
