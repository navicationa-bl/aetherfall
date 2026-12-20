shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never;
uniform vec3 col : source_color = vec3(0.65, 0.3, 1.0);
void fragment() {
	vec2 p = UV - 0.5; float r = length(p) * 2.0; float a = atan(p.y, p.x);
	float sw = sin(a * 5.0 + r * 14.0 - TIME * 4.0) * 0.5 + 0.5;
	float core = smoothstep(1.0, 0.0, r);
	vec3 c = mix(col, vec3(1.0, 0.85, 1.0), pow(core, 3.0));
	ALBEDO = c * 3.0 * core * (0.35 + 0.65 * sw) * smoothstep(1.0, 0.85, r);
}
