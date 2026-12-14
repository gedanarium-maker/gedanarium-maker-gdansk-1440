// Budynki, nabrzeże, rekwizyty – port materiału MED.mat z mapy (toon + wzory proceduralne wg atrybutu mk).
// Atrybut mk jest w UV2.x. Kolory wierzchołków (COLOR) są liniowe, jak w three.js.
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled;
#include "res://shadery/wspolne.gdshaderinc"

// progi oświetlenia toon (gradientMap w mapie: 105, 150, 190, 225, 255)
const float TOON[5] = float[5](0.41176, 0.58824, 0.74510, 0.88235, 1.0);

varying float vK;
varying vec3 vW;
varying vec3 vWN;
varying vec3 vAlb; // kolor powierzchni (liniowy) przekazywany z fragment() do light()

void vertex() {
	vK = UV2.x;
	vW = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vWN = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 base = COLOR.rgb;
	vec3 col = base;
	float k = floor(vK + 0.5);
	float ay = abs(vWN.y);
	vec2 tg = normalize(vec2(-vWN.z, vWN.x) + vec2(1e-5));
	float u = dot(vW.xz, tg);
	if (k == 1.0 && ay < 0.5) {
		// cegła: wątek gotycki, zendrówki
		float cy = vW.y / 0.42; float row = floor(cy); float fv = fract(cy);
		float uu = u / 1.26 + mod(row, 2.0) * 0.32;
		float cell = floor(uu); float fu = fract(uu) * 1.26;
		float hdr = step(0.84, fu);
		float eu = hdr > 0.5 ? fu - 0.84 : fu; float lu = hdr > 0.5 ? 0.42 : 0.84;
		float id = mh(vec2(cell * 2.0 + hdr, row));
		float fwv = fwidth(cy), fwu = fwidth(uu) * 1.26;
		float mv = 1.0 - smoothstep(0.0, 0.08 + fwv, fv) * smoothstep(1.0, 0.92 - fwv, fv);
		float mu = 1.0 - smoothstep(0.0, 0.05 + fwu, eu) * smoothstep(lu, lu - 0.05 - fwu, eu);
		float mortar = max(mv, mu);
		vec3 mcol = mix(base, vec3(0.62, 0.56, 0.48), 0.45);
		vec3 bc = base * (0.84 + 0.30 * id);
		bc = mix(bc, base * vec3(0.50, 0.42, 0.46), hdr * step(0.6, id) * 0.85);
		vec3 nearc = mix(bc, mcol, mortar);
		vec3 farc = mix(base * 0.92, mcol, 0.16);
		col = mix(nearc, farc, smoothstep(0.35, 0.8, max(fwv, fwidth(uu))));
	} else if (k == 2.0 && ay < 0.985) {
		// dachówka karpiówka
		float cy = vW.y / 0.24; float row = floor(cy); float fv = fract(cy);
		float uu = u / 0.36 + mod(row, 2.0) * 0.5; float cell = floor(uu); float lx = fract(uu) * 2.0 - 1.0;
		float id = mh(vec2(cell, row));
		float edge = fv - 0.32 * (1.0 - lx * lx);
		float fw = fwidth(cy);
		float line = (1.0 - smoothstep(0.0, 0.12 + fw, edge)) * step(0.0, edge + 0.09);
		float patchy = mvn(vW.xz * 0.35 + vW.y * 0.2);
		vec3 tc = base * (0.84 + 0.26 * id) * (0.86 + 0.18 * fv) * (0.9 + 0.2 * patchy);
		col = mix(base * (0.92 + 0.14 * patchy), mix(tc, base * 0.42, line * 0.8), 1.0 - smoothstep(0.3, 0.7, fw));
	} else if (k == 3.0) {
		// tynk / wapno
		float n1 = mvn(vec2(u, vW.y) * 0.9), n2 = mvn(vec2(u, vW.y) * 6.0);
		float drip = mvn(vec2(u * 3.0, vW.y * 0.25));
		col = base * (0.9 + 0.12 * n1 + 0.05 * n2) * (1.0 - 0.07 * smoothstep(0.55, 0.9, drip));
	} else if ((k == 4.0 || k == 5.0) && ay > 0.6) {
		// pokład z desek (poziomy)
		vec2 dA = normalize(vec2(0.98, 0.2)); vec2 dB = vec2(-dA.y, dA.x);
		float a = dot(vW.xz, dB), b = dot(vW.xz, dA);
		float pu = a / 0.28; float row = floor(pu); float id = mh(vec2(row, 7.1));
		float pv = b / 3.2 + id * 3.0; float fv = fract(pv); float id2 = mh(vec2(row, floor(pv)));
		float fw = fwidth(pu), fwv = fwidth(pv);
		float seam = 1.0 - smoothstep(0.0, 0.07 + fw, fract(pu)) * smoothstep(1.0, 0.93 - fw, fract(pu));
		float butt = 1.0 - smoothstep(0.0, 0.012 + fwv, fv) * smoothstep(1.0, 0.988 - fwv, fv);
		float grain = mvn(vec2(row * 9.3 + fract(pu) * 1.5, b * 2.2)) * 0.6 + mvn(vec2(row * 3.1, b * 9.0)) * 0.4;
		float knot = smoothstep(0.93, 0.99, mh(vec2(row, floor(b * 1.3)))) * (1.0 - smoothstep(0.0, 0.18, length(vec2(fract(pu) - 0.5, fract(b * 1.3) - 0.5) * vec2(1.0, 2.0))));
		float dirt = mvn(vW.xz * 0.45) * 0.6 + mvn(vW.xz * 2.1) * 0.4;
		vec3 wc = base * (0.74 + 0.42 * id2) * (0.84 + 0.26 * grain);
		wc = mix(wc, vec3(0.30, 0.26, 0.21), smoothstep(0.55, 0.85, dirt) * 0.45);
		wc = mix(wc, vec3(0.62, 0.6, 0.55) * dot(base, vec3(0.5)) * 2.2, smoothstep(0.7, 0.95, mvn(vW.xz * 0.2 + 3.0)) * 0.25);
		wc = mix(wc, base * 0.35, knot * 0.8);
		float cr = max(seam * 0.9, butt * 0.75);
		col = mix(mix(wc, base * 0.25, cr), base * 0.86, smoothstep(0.45, 0.95, fw));
	} else if (k == 4.0 || k == 5.0) {
		// deski pionowe (4) lub poziome (5)
		float a = k == 4.0 ? u : vW.y; float b = k == 4.0 ? vW.y : u;
		float pu = a / (k == 4.0 ? 0.26 : 0.22); float id = mh(vec2(floor(pu), 3.7));
		float fw = fwidth(pu);
		float seam = 1.0 - smoothstep(0.0, 0.08 + fw, fract(pu)) * smoothstep(1.0, 0.92 - fw, fract(pu));
		float grain = mvn(vec2(floor(pu) * 13.1 + fract(pu) * 2.0, b * 1.8));
		vec3 wc = base * (0.78 + 0.34 * id) * (0.88 + 0.2 * grain);
		col = mix(mix(wc, base * 0.38, seam * 0.85), base * 0.9, smoothstep(0.4, 0.9, fw));
	} else if (k == 6.0) {
		// strzecha
		float s = mvn(vec2(u * 7.0, vW.y * 0.9)) * 0.6 + mvn(vec2(u * 23.0, vW.y * 2.0)) * 0.4;
		float rows = fract(vW.y / 0.5);
		float patchy = mvn(vW.xz * 0.4);
		col = base * (0.68 + 0.42 * s) * (0.82 + 0.18 * smoothstep(0.0, 0.35, rows)) * mix(1.0, 0.82, patchy * step(0.5, patchy));
	} else if (k == 7.0 && ay < 0.985) {
		// gont
		float cy = vW.y / 0.2; float row = floor(cy); float fv = fract(cy);
		float uu = u / 0.16 + mod(row, 2.0) * 0.5; float id = mh(vec2(floor(uu), row));
		float fw = fwidth(cy);
		float joint = (1.0 - smoothstep(0.0, 0.1 + fw, fv)) + (1.0 - smoothstep(0.0, 0.07 + fwidth(uu), fract(uu))) * 0.6;
		vec3 sc = base * (0.8 + 0.3 * id) * (0.85 + 0.2 * fv);
		col = mix(base, mix(sc, base * 0.45, clamp(joint, 0.0, 1.0) * 0.8), 1.0 - smoothstep(0.3, 0.7, fw));
	} else if (k == 8.0 && ay > 0.6) {
		// bruk z kamieni polnych
		vec2 q = vW.xz / 0.32; vec2 cq = floor(q); vec2 fq = fract(q) - 0.5;
		float best = 9.0, sec = 9.0; vec2 bid = vec2(0.0);
		for (int i = -1; i <= 1; i++) {
			for (int j = -1; j <= 1; j++) {
				vec2 o = vec2(float(i), float(j)); vec2 h = vec2(mh(cq + o), mh(cq + o + 17.3)) - 0.5;
				float d = length(o + h * 0.7 - fq);
				if (d < best) { sec = best; best = d; bid = cq + o; } else if (d < sec) { sec = d; }
			}
		}
		float edge = smoothstep(0.02, 0.12 + fwidth(q.x) * 2.0, sec - best);
		float id = mh(bid + 3.1), dirt = mvn(vW.xz * 0.6);
		vec3 sc = base * (0.72 + 0.5 * id) * mix(vec3(1.0), vec3(1.05, 0.98, 0.9), step(0.6, mh(bid + 9.0)));
		sc = mix(sc, vec3(0.28, 0.24, 0.19), smoothstep(0.55, 0.85, dirt) * 0.35);
		col = mix(vec3(0.24, 0.2, 0.16), sc, mix(edge, 0.85, smoothstep(0.3, 0.8, fwidth(q.x))));
	} else if (k == 8.0) {
		// kamień / ciosy
		float cy = vW.y / 0.5; float row = floor(cy); float fv = fract(cy);
		float uu = u / 0.8 + mh(vec2(row, 1.3)); float id = mh(vec2(floor(uu), row));
		float fw = fwidth(cy);
		float j = (1.0 - smoothstep(0.0, 0.07 + fw, fv)) + (1.0 - smoothstep(0.0, 0.05 + fwidth(uu), fract(uu)));
		col = mix(base * (0.8 + 0.3 * id), base * 0.55, clamp(j, 0.0, 1.0) * 0.75 * (1.0 - smoothstep(0.3, 0.7, fw)));
	} else if (k == 9.0) {
		float n1 = mvn(vW.xz * 1.7 + vW.y * 1.3), n2 = mvn(vW.xz * 5.0 - vW.y * 4.0);
		col = base * (0.78 + 0.3 * n1 + 0.16 * n2);
	} else if (k == 10.0) {
		// szyba gomółkowa / okno
		vec2 g = vec2(u, vW.y) / 0.16; vec2 f = fract(g);
		float lead = 1.0 - smoothstep(0.0, 0.12, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)));
		col = mix(base * (0.9 + 0.25 * mh(floor(g))), base * 0.35, lead * 0.6 * (1.0 - smoothstep(0.3, 0.8, fwidth(g.x))));
	} else if (k == 11.0) {
		// belki szachulca
		float g2 = mvn(vec2(u * 0.7 + vW.y * 0.7, (u - vW.y) * 6.0));
		col = base * (0.8 + 0.3 * g2);
	} else if (k == 12.0) {
		float g2 = mvn(vec2(u * 9.0, vW.y * 1.2));
		col = base * (0.7 + 0.45 * g2);
	} else if (k == 13.0) {
		float g2 = mvn(vec2(u * 14.0, vW.y * 14.0));
		col = base * (0.8 + 0.3 * g2);
	}
	vAlb = col;
	ALBEDO = vec3(1.0);
}

// toon: słońce w 5 progach (jak MeshToonMaterial z gradientMap), cień mnoży słońce; do tego półkula
void light() {
	float d = dot(NORMAL, LIGHT) * 0.5 + 0.5;
	float g = TOON[clamp(int(d * 5.0), 0, 4)];
	vec3 lin = vAlb * g * ATTENUATION * u_slonce / PI + polkula(vAlb, vWN);
	DIFFUSE_LIGHT = ekran_lit(lin);
}
