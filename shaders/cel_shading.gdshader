shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform vec4 shadow_tint : source_color = vec4(0.42, 0.40, 0.60, 1.0);
uniform vec4 min_shadow_color : source_color = vec4(0.03, 0.03, 0.055, 1.0);
uniform float shadow_threshold : hint_range(-0.5, 0.5) = 0.0;
uniform float shadow_softness : hint_range(0.001, 0.2) = 0.035;
uniform vec4 rim_color : source_color = vec4(1.0, 0.96, 0.98, 1.0);
uniform float rim_amount : hint_range(0.0, 1.0) = 0.28;
uniform float rim_threshold : hint_range(0.0, 1.0) = 0.68;
uniform bool use_alpha_scissor = true;
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float vertex_push : hint_range(-0.02, 0.05) = 0.0;
uniform float diffuse_boost : hint_range(0.1, 4.0) = 1.0;
uniform float dark_detail_lift : hint_range(0.0, 2.0) = 0.9;
uniform float blood_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 blood_color : source_color = vec3(0.45, 0.02, 0.02);
uniform sampler2D blood_mask : hint_default_black, filter_linear_mipmap;

float _blood_hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float _blood_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = _blood_hash(i);
	float b = _blood_hash(i + vec2(1.0, 0.0));
	float c = _blood_hash(i + vec2(0.0, 1.0));
	float d = _blood_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float _blood_fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 3; i++) {
		v += amp * _blood_noise(p);
		p *= 2.03;
		amp *= 0.5;
	}
	return v / 0.875;
}

void vertex() {
	if (abs(vertex_push) > 0.00001) {
		VERTEX += NORMAL * vertex_push;
	}
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV) * albedo_color;
	float max_ch = max(tex.r, max(tex.g, tex.b));
	float dark_mask = 1.0 - smoothstep(0.015, 0.09, max_ch);
	vec3 lifted = pow(max(tex.rgb, vec3(0.002)), vec3(0.76));
	vec3 base_albedo = mix(tex.rgb, lifted, dark_mask * clamp(dark_detail_lift, 0.0, 1.0));
	if (blood_amount > 0.001) {
		float stain_mask = 0.0;
		ivec2 mask_size = textureSize(blood_mask, 0);
		if (mask_size.x > 4 || mask_size.y > 4) {
			stain_mask = clamp(texture(blood_mask, UV).r * blood_amount, 0.0, 1.0);
		} else {
			float coarse = _blood_fbm(UV * 5.5);
			float fine = _blood_fbm(UV * 15.0 + vec2(4.3 + coarse * 1.4, 8.9));
			float speckles = smoothstep(0.68, 0.82, _blood_noise(UV * 34.0)) * 0.28;
			float pattern = clamp(coarse * 0.58 + fine * 0.42 + speckles * 0.35, 0.0, 1.0);
			float thresh = mix(0.75, 0.36, blood_amount);
			stain_mask = smoothstep(thresh, thresh + 0.06, pattern) * smoothstep(0.0, 0.12, blood_amount);
		}
		vec3 stained_color = mix(blood_color, blood_color * 0.65, stain_mask * 0.4);
		base_albedo = mix(base_albedo, stained_color, stain_mask);
	}
	ALBEDO = base_albedo;
	if (use_alpha_scissor) {
		ALPHA = tex.a;
		ALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;
	}
}

void light() {
	float NdotL = dot(NORMAL, LIGHT);
	float atten = clamp(ATTENUATION, 0.0, 1.0);
	float light_lum = dot(LIGHT_COLOR, vec3(0.299, 0.587, 0.114));
	// Fully gate occluded/out-of-range lights to 0 while keeping soft shadow tint in lit rooms.
	float light_reach = smoothstep(0.02, 0.11, atten) * mix(0.55, 1.0, atten);
	float tint_gate = smoothstep(0.06, 0.35, light_lum);
	float light_step = smoothstep(shadow_threshold, shadow_threshold + shadow_softness, NdotL) * atten;
	float max_ch = max(ALBEDO.r, max(ALBEDO.g, ALBEDO.b));
	float min_ch = min(ALBEDO.r, min(ALBEDO.g, ALBEDO.b));
	float dark_mask = 1.0 - smoothstep(0.02, 0.14, max_ch);
	float gray_cloth_mask = (1.0 - smoothstep(0.04, 0.24, max_ch)) * (1.0 - smoothstep(0.015, 0.055, max_ch - min_ch));
	float white_cloth_mask = smoothstep(0.68, 0.82, max_ch) * smoothstep(0.06, -0.01, ALBEDO.r - ALBEDO.b);
	float cloth_mask = max(dark_mask, max(gray_cloth_mask, white_cloth_mask));
	vec3 effective_tint = mix(shadow_tint.rgb, max(shadow_tint.rgb, vec3(0.74, 0.74, 0.82)), cloth_mask) * tint_gate;
	vec3 lit_or_shadow = mix(effective_tint, vec3(1.0), light_step);
	vec3 effective_min = mix(min_shadow_color.rgb, max(min_shadow_color.rgb, vec3(0.055, 0.054, 0.068)), max(dark_mask, gray_cloth_mask)) * tint_gate;
	vec3 shaded = max(ALBEDO * lit_or_shadow, effective_min);
	float diffuse_scale = mix(0.32, 0.85 * diffuse_boost, tint_gate);
	vec3 lit_contrib = shaded * LIGHT_COLOR * (diffuse_scale * light_reach);
	DIFFUSE_LIGHT = min(DIFFUSE_LIGHT + lit_contrib, vec3(0.95));

	if (rim_amount > 0.001) {
		float NdotV = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		float rim = smoothstep(rim_threshold, rim_threshold + 0.06, 1.0 - NdotV) * light_step * (1.0 - max(dark_mask, gray_cloth_mask));
		SPECULAR_LIGHT = min(SPECULAR_LIGHT + rim_color.rgb * rim * rim_amount * LIGHT_COLOR * tint_gate, vec3(0.22));
	}
}
