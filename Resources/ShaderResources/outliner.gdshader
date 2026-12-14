shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always;

// Godot asigna automáticamente el frame actual del AnimatedSprite3D a esta variable
uniform sampler2D texture_albedo : source_color, filter_nearest;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_width : hint_range(0.0, 10.0) = 1.0;
uniform bool enable_outline = true;

uniform bool y_billboard = false;
uniform bool rainbow = false;
uniform bool enable_modulate = false;
uniform float rainbow_frequency : hint_range(0.1, 5.0) = 0.5;
uniform float rainbow_blend : hint_range(0.0, 1.0) = 0.5;

// Rango de matiz (Hue) en espacio HSV normalizado [0.0, 1.0]
uniform float hue_min : hint_range(0.0, 1.0) = 0.0;
uniform float hue_max : hint_range(0.0, 1.0) = 1.0;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);



vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));

	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec4 to_gray(vec4 tex) {
	float avg = (tex.r + tex.g + tex.b) / 3.0;
	return vec4(vec3(avg), tex.a);
}

void fragment() {
	vec4 tex_col = texture(texture_albedo, UV);
	vec3 hsv = rgb2hsv(tex_col.rgb);

	// 1. Calcular tinte / arcoíris sobre el píxel original
	vec3 active_tint = tint_color.rgb;
	if (rainbow) {
		float phase = 6.2831853 * rainbow_frequency * TIME;
		vec3 rainbow_rgb = vec3(
			0.5 + 0.5 * sin(phase),
			0.5 + 0.5 * sin(phase + 2.0943951), // 120°
			0.5 + 0.5 * sin(phase + 4.1887902)  // 240°
		);
		active_tint = mix(active_tint, rainbow_rgb, rainbow_blend);
	}

	vec4 body_col = tex_col;
	if (hsv.r >= hue_min && hsv.r <= hue_max) {
		// body_col = to_gray(tex_col);
		if (enable_modulate){
			body_col.rgb = active_tint;
		}
		body_col.rgb *= active_tint;
	}

	// 2. Contorno alrededor de píxeles opacos
	bool is_outline = false;
	if (enable_outline && outline_width > 0.0 && tex_col.a < 0.1) {
		vec2 px = vec2(outline_width) / vec2(textureSize(texture_albedo, 0));

		float a1 = texture(texture_albedo, UV + vec2(px.x, 0.0)).a;
		float a2 = texture(texture_albedo, UV + vec2(-px.x, 0.0)).a;
		float a3 = texture(texture_albedo, UV + vec2(0.0, px.y)).a;
		float a4 = texture(texture_albedo, UV + vec2(0.0, -px.y)).a;

		if (max(max(a1, a2), max(a3, a4)) > 0.1) {
			is_outline = true;
		}
	}

	if (is_outline) {
		ALBEDO = outline_color.rgb;
		ALPHA = outline_color.a;
	} else {
		ALBEDO = body_col.rgb;
		ALPHA = body_col.a;
	}

	ALPHA_SCISSOR_THRESHOLD = 0.1;
}