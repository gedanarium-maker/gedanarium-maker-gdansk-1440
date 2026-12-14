// Wspólne funkcje shaderów – przeniesione z mapy „Średniowieczny Gdańsk” (three.js, med/02_mat.js, 04_terrain.js).
// Oświetlenie odtwarza materiały three.js: MeshToonMaterial (budynki) i MeshLambertMaterial (teren)
// z HemisphereLight (otoczenie) i DirectionalLight (słońce z cieniem).

uniform vec3 u_niebo : source_color = vec3(0.7913, 0.8550, 1.0);   // HemisphereLight: kolor nieba (e6eeff)
uniform vec3 u_ziemia : source_color = vec3(0.1022, 0.0685, 0.0423); // HemisphereLight: kolor ziemi (5a4a3a)
uniform float u_polkula_moc = 0.95;

float mh(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float mvn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mh(i), mh(i + vec2(1.0, 0.0)), f.x), mix(mh(i + vec2(0.0, 1.0)), mh(i + vec2(1.0, 1.0)), f.x), f.y);
}
float gh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(gh(i), gh(i + vec2(1.0, 0.0)), f.x), mix(gh(i + vec2(0.0, 1.0)), gh(i + vec2(1.0, 1.0)), f.x), f.y);
}

uniform vec3 u_slonce = vec3(2.3, 2.1236, 1.8270); // DirectionalLight: kolor fff6e8 (liniowo) * moc 2,3
// Uwaga (Godot 4.3, renderer Compatibility, sprawdzone 14 XII 2026): wynik light() silnik przelicza
// z liniowego na sRGB, ale materiałów „unshaded” już nie – te przeliczamy sami (na_srgb).
// Mapa rysuje scenę do bufora pośredniego, więc bez tonemappingu: liniowo -> obcięcie do [0, 1] -> sRGB.
// Dlatego w środowisku tonemapping jest wyłączony (liniowy).
vec3 na_srgb(vec3 c) {
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}
vec3 z_srgb(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}
vec3 ekran_lit(vec3 lin) { return clamp(lin, 0.0, 1.0); }
vec3 ekran(vec3 lin) { return na_srgb(clamp(lin, 0.0, 1.0)); }

// światło otoczenia z półkuli (three.js: irradiance * BRDF_Lambert = albedo / PI)
vec3 polkula(vec3 albedo, vec3 n_swiat) {
	return albedo * mix(u_ziemia, u_niebo, 0.5 * n_swiat.y + 0.5) * u_polkula_moc / PI;
}
