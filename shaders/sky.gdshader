shader_type sky;
render_mode use_half_res_pass;
// Blends day / sunset / night HDRI panoramas (Poly Haven) and adds a sun & moon disc.
uniform sampler2D day_tex : source_color, filter_linear;
uniform sampler2D sunset_tex : source_color, filter_linear;
uniform sampler2D night_tex : source_color, filter_linear;
uniform float day_w = 1.0;
uniform float sunset_w = 0.0;
uniform float night_w = 0.0;
uniform float rot = 0.0;
uniform float exposure = 1.0;
uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 sun_col : source_color = vec3(1.0, 0.95, 0.85);

vec2 pano(vec3 d) {
	float a = atan(d.x, -d.z) + rot;
	return vec2(fract(a / (2.0 * PI) + 0.5), acos(clamp(d.y, -1.0, 1.0)) / PI);
}
void sky() {
	vec3 d = EYEDIR;
	vec2 uv = pano(d);
	vec3 c = texture(day_tex, uv).rgb * day_w + texture(sunset_tex, uv).rgb * sunset_w + texture(night_tex, uv).rgb * night_w;
	c *= exposure;
	float s = dot(d, normalize(sun_dir));
	c += sun_col * smoothstep(0.9994, 0.9998, s) * 30.0 * (1.0 - night_w);
	c += sun_col * pow(max(s, 0.0), 64.0) * 0.6 * (1.0 - night_w);
	float m = dot(d, normalize(-sun_dir));
	c += vec3(0.8, 0.85, 1.0) * smoothstep(0.9993, 0.9997, m) * 4.0 * night_w;
	if (d.y < 0.0) c = mix(c, vec3(0.08, 0.09, 0.1) * (day_w + 0.2), smoothstep(0.0, -0.2, d.y));
	COLOR = c;
}
