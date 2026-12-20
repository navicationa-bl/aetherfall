shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never;
uniform vec3 col : source_color = vec3(1.0, 0.5, 0.2);
uniform float prog = 0.0;
void fragment() {
	float u = UV.x; float r = UV.y;
	float head = prog * 1.6;
	float sweep = smoothstep(head - 0.6, head, u) * (1.0 - smoothstep(head, head + 0.04, u));
	float edge = pow(r, 3.0);
	vec3 c = mix(col, vec3(1.0), edge * 0.7);
	ALBEDO = c * 4.0 * (edge * 0.9 + 0.1) * sweep * (1.0 - prog);
}
