shader_type spatial;
uniform vec3 base_col : source_color = vec3(0.16, 0.17, 0.2);
uniform vec3 arrow_col : source_color = vec3(1.0, 0.76, 0.19);
uniform float speed = 0.8;
void fragment() {
	vec2 uv = UV;
	float v = fract(uv.y * 2.0 - TIME * speed);
	float chevron = step(abs(uv.x - 0.5) * 0.9, v - 0.45) * step(v, 0.7) * step(abs(uv.x - 0.5), 0.3);
	ALBEDO = mix(base_col, arrow_col, chevron);
	EMISSION = arrow_col * chevron * 0.6;
	METALLIC = 0.6; ROUGHNESS = 0.5;
}
