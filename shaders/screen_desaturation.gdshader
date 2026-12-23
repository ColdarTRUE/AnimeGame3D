shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float desaturation : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 screen_col = textureLod(screen_texture, SCREEN_UV, 0.0);
	float luminance = dot(screen_col.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 grayscale = vec3(luminance);
	COLOR = vec4(mix(screen_col.rgb, grayscale, clamp(desaturation, 0.0, 1.0)), 1.0);
}
