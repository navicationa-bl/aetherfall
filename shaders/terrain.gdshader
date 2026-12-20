shader_type spatial;
render_mode blend_mix, cull_back, diffuse_burley, specular_schlick_ggx;
// PBR splat terrain: blends 7 Poly Haven materials by slope, height, region masks and noise.
uniform sampler2D grass_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paving_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paving_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 city_rect;
uniform vec3 outpost;
uniform vec3 palace;
varying vec3 wpos;
varying vec3 wnrm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { s += a * vnoise(p); p *= 2.03; a *= 0.5; } return s; }

void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }

vec3 tex2(sampler2D t, vec2 uv, float far) { return mix(texture(t, uv).rgb, texture(t, uv * 0.21).rgb, far); }

void fragment() {
	float dist = length(wpos - CAMERA_POSITION_WORLD);
	float far = smoothstep(25.0, 140.0, dist);
	vec2 uv = wpos.xz * 0.22;
	float slope = 1.0 - wnrm.y;
	float n = fbm(wpos.xz * 0.03);
	float n2 = fbm(wpos.xz * 0.11 + 13.0);
	// weights
	float w_rock = smoothstep(0.22, 0.42, slope + (n2 - 0.5) * 0.12);
	float w_sand = smoothstep(2.6, 0.8, wpos.y) * (1.0 - w_rock);
	float w_snow = smoothstep(95.0, 125.0, wpos.y + n * 20.0) * (1.0 - smoothstep(0.35, 0.6, slope));
	float w_dirt = smoothstep(0.45, 0.75, n + (wpos.x < -80.0 && wpos.z > 80.0 ? 0.18 : 0.0)) * (1.0 - w_rock);
	vec2 cd = abs(wpos.xz - city_rect.xy) - city_rect.zw;
	float w_city = 1.0 - smoothstep(0.0, 6.0, max(cd.x, cd.y));
	float w_out = 1.0 - smoothstep(outpost.z - 25.0, outpost.z, length(wpos.xz - outpost.xy));
	float w_pal = 1.0 - smoothstep(palace.z - 10.0, palace.z, length(wpos.xz - palace.xy));
	// rock uses triplanar on steep slopes
	vec3 bw = pow(abs(wnrm), vec3(4.0)); bw /= (bw.x + bw.y + bw.z);
	vec3 rock = texture(rock_alb, wpos.zy * 0.12).rgb * bw.x + texture(rock_alb, wpos.xz * 0.12).rgb * bw.y + texture(rock_alb, wpos.xy * 0.12).rgb * bw.z;
	vec3 col = tex2(grass_alb, uv, far) * mix(vec3(0.55, 0.85, 0.42), vec3(0.75, 0.95, 0.5), n);
	vec3 nrm = texture(grass_nor, uv).rgb;
	col = mix(col, tex2(dirt_alb, uv * 1.3, far), w_dirt); nrm = mix(nrm, texture(dirt_nor, uv * 1.3).rgb, w_dirt);
	col = mix(col, tex2(sand_alb, uv, far), w_sand); nrm = mix(nrm, texture(sand_nor, uv).rgb, w_sand);
	col = mix(col, rock, w_rock); nrm = mix(nrm, texture(rock_nor, wpos.xz * 0.12).rgb, w_rock);
	col = mix(col, tex2(snow_alb, uv, far), w_snow); nrm = mix(nrm, texture(snow_nor, uv).rgb, w_snow);
	col = mix(col, tex2(paving_alb, wpos.xz * 0.18, far), max(w_out * 0.85, w_pal)); nrm = mix(nrm, texture(paving_nor, wpos.xz * 0.18).rgb, max(w_out * 0.85, w_pal));
	col = mix(col, tex2(asphalt_alb, wpos.xz * 0.15, far), w_city); nrm = mix(nrm, texture(asphalt_nor, wpos.xz * 0.15).rgb, w_city);
	ALBEDO = col;
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = mix(1.0, 0.3, far);
	ROUGHNESS = mix(0.92, 0.6, w_city + w_snow * 0.5);
	SPECULAR = 0.35;
}
