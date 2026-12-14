// Obrys z bufora głębi – port końcowego przebiegu mapy (sylwetki i załamania przyciemniane tuszem).
// Prostokąt na cały ekran; czyta obraz sceny i głębię. Mapa: uOutline = 1, uOrtho = 1, uZEff = połowa kadru / tg 16°.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shadery/wspolne.gdshaderinc"

uniform sampler2D ekran_tex : hint_screen_texture, filter_nearest;
uniform sampler2D glebia_tex : hint_depth_texture, filter_nearest;
uniform float z_eff = 209.2;
uniform vec3 tusz = vec3(0.035, 0.022, 0.015);

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);
}

float lin_z(vec2 uv, mat4 inv_proj) {
	float d = texture(glebia_tex, uv).r;
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
	return -v.z / v.w;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = 1.0 / VIEWPORT_SIZE;
	vec3 c = z_srgb(texture(ekran_tex, uv).rgb);
	float d0 = texture(glebia_tex, uv).r;
	if (d0 < 0.9999) {
		float z = lin_z(uv, INV_PROJECTION_MATRIX);
		float zl = lin_z(uv - vec2(px.x, 0.0), INV_PROJECTION_MATRIX), zr = lin_z(uv + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
		float zu = lin_z(uv + vec2(0.0, px.y), INV_PROJECTION_MATRIX), zd = lin_z(uv - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
		float e = max(max(zl - z, zr - z), max(zu - z, zd - z)) / z_eff;
		float lap = abs(zl + zr + zu + zd - 4.0 * z) / z_eff;
		float edge = max(step(0.035, e), step(0.03, lap) * 0.6);
		c = mix(c, tusz, 0.62 * edge);
	}
	ALBEDO = na_srgb(clamp(c, 0.0, 1.0));
}
