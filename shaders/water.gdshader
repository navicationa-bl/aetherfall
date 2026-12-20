shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_always, specular_schlick_ggx;
// Stylized-realistic water: scrolling normal maps, depth tint, refraction, fresnel; SSR provides reflections.
uniform vec3 shallow : source_color = vec3(0.12, 0.45, 0.5);
uniform vec3 deep : source_color = vec3(0.02, 0.1, 0.18);
uniform sampler2D n1 : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D n2 : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(wp.x * 0.15 + TIME * 1.1) * 0.08 + cos(wp.z * 0.12 + TIME * 0.8) * 0.08;
}
void fragment() {
	vec2 uv = wp.xz * 0.04;
	vec3 nm = mix(texture(n1, uv + TIME * vec2(0.02, 0.01)).rgb, texture(n2, uv * 1.7 - TIME * vec2(0.015, 0.025)).rgb, 0.5);
	NORMAL_MAP = nm; NORMAL_MAP_DEPTH = 0.6;
	float d = texture(depth_tex, SCREEN_UV).r;
	vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0); up.xyz /= up.w;
	float depth = clamp((-up.z - (-VERTEX.z)) * 0.12, 0.0, 1.0);
	vec2 ruv = SCREEN_UV + (nm.xy - 0.5) * 0.02;
	vec3 refr = textureLod(screen_tex, ruv, 0.0).rgb;
	vec3 col = mix(shallow, deep, depth);
	ALBEDO = mix(refr * shallow * 2.0, col, clamp(depth * 1.3, 0.0, 1.0));
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ROUGHNESS = 0.04; METALLIC = 0.0; SPECULAR = 0.6;
	ALPHA = clamp(0.75 + depth * 0.25 + fres, 0.0, 1.0);
	EMISSION = vec3(1.0) * smoothstep(0.0, 0.05, 0.05 - depth) * 0.15;
}
