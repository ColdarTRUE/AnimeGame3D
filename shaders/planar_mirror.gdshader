shader_type spatial;
render_mode unshaded;

uniform sampler2D mirror_tex : source_color, filter_linear;
uniform vec4 mirror_tint : source_color = vec4(1.06, 1.09, 1.12, 1.0);
uniform float edge_vignette : hint_range(0.0, 0.35) = 0.08;

void fragment() {
	vec2 sample_uv = vec2(1.0 - UV.x, UV.y);
	vec3 refl = texture(mirror_tex, sample_uv).rgb * mirror_tint.rgb;
	vec2 centered = UV * 2.0 - 1.0;
	float vignette = 1.0 - dot(centered, centered) * edge_vignette;
	ALBEDO = refl * clamp(vignette, 0.78, 1.0);
}
