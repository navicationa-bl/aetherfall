shader_type spatial;
render_mode blend_add, unshaded, cull_back, depth_draw_opaque;
uniform vec3 col : source_color = vec3(0.3, 0.85, 1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float scan = 0.6 + 0.4 * sin(wp.y * 60.0 - TIME * 6.0);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float flick = 0.9 + 0.1 * sin(TIME * 23.0);
	ALBEDO = col * (0.25 + fres * 1.6) * scan * flick * 1.5;
}
