// Motława – port wody z mapy (animowane fale, jaśniejszy brzeg, głębia z tekstury odległości od brzegu).
// Jak w mapie: woda bez tonemappingu, tylko przeliczenie liniowy -> sRGB (zob. wspolne.gdshaderinc).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform sampler2D t_dist : filter_linear, repeat_disable;
uniform vec4 obszar = vec4(0.0, 0.0, 1.0, 1.0); // x0, z0, x1, z1 wycinka tekstury
uniform vec3 u_gleboka = vec3(0.012286, 0.059511, 0.132868);
uniform vec3 u_plytka = vec3(0.043735, 0.194618, 0.351533);
uniform vec3 u_piana = vec3(0.672443, 0.806952, 0.863157);
uniform vec3 u_niebo = vec3(0.539479, 0.623960, 0.623960);
uniform float u_slonce_y = 0.85;

varying vec3 vW;

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 na_srgb(vec3 c) {
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

void vertex() {
	vW = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uvd = (vW.xz - obszar.xy) / (obszar.zw - obszar.xy);
	float d = texture(t_dist, uvd).r;
	if (d < 0.002) { discard; }
	float depth = clamp((d * 255.0 - 1.0) / 254.0, 0.0, 1.0);
	vec2 p = vW.xz;
	float tt = TIME;
	float w1 = n(p * 0.45 + vec2(tt * 0.35, tt * 0.12));
	float w2 = n(p * 1.1 - vec2(tt * 0.42, -tt * 0.51));
	float w = w1 * 0.6 + w2 * 0.4;
	vec3 c = mix(u_plytka, u_gleboka, smoothstep(0.0, 0.55, depth));
	c = mix(c, u_niebo, 0.18 + 0.12 * w);
	float spark = smoothstep(0.86, 0.95, w2 * 0.75 + w1 * 0.4) * smoothstep(0.08, 0.3, depth);
	c += u_piana * spark * 0.22 * max(u_slonce_y, 0.2);
	c *= 0.94 + 0.12 * w1;
	float shore = 1.0 - smoothstep(0.0, 0.07, depth);
	c = mix(c, u_piana * 0.8 + u_plytka * 0.2, shore * (0.35 + 0.25 * sin(tt * 1.3 + p.x * 0.3 + p.y * 0.2)));
	c = mix(c, u_plytka * 0.55, (1.0 - smoothstep(0.0, 0.03, depth)) * 0.6);
	ALBEDO = na_srgb(clamp(c, vec3(0.0), vec3(1.0)));
}
