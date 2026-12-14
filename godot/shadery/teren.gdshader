// Teren – port materiału gruntu z mapy (med/04_terrain.js): trawa, ziemia, ulice (błoto, koleiny, kałuże), place.
// UV2.x = rodzaj gruntu (tc), UV.xy = kierunek ulicy, UV2.y = odległość od osi ulicy (sdi).
// Oświetlenie jak MeshLambertMaterial (bez progów toon).
shader_type spatial;
render_mode cull_back, specular_disabled, ambient_light_disabled;
#include "res://shadery/wspolne.gdshaderinc"

varying float vTc;
varying vec3 vSd;
varying vec3 vGW;
varying vec3 vWN;
varying vec3 vAlb; // kolor powierzchni (liniowy) przekazywany z fragment() do light()

void vertex() {
	vTc = UV2.x;
	vSd = vec3(UV.x, UV.y, UV2.y);
	vGW = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vWN = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 base = COLOR.rgb; vec2 p = vGW.xz; float t = floor(vTc + 0.5);
	float fw = fwidth(p.x * 4.0);
	vec3 col = base;
	if (t < 0.5) {
		// trawa
		float pch = gn(p * 0.18) * 0.6 + gn(p * 0.9) * 0.4;
		float c1 = gn(p * 2.7), c2 = gn(p * 7.0 + 3.0), c3 = gn(p * 16.0 + 7.0);
		vec3 g = base * (0.84 + 0.26 * pch);
		g *= 0.86 + 0.18 * c1 + 0.12 * c2 * (1.0 - smoothstep(0.3, 1.0, fw)) + 0.08 * c3 * (1.0 - smoothstep(0.15, 0.6, fw));
		g = mix(g, g * vec3(1.2, 1.12, 0.78), smoothstep(0.62, 0.85, gn(p * 0.6 + 11.0)) * 0.55);
		g = mix(g, g * vec3(0.78, 0.9, 0.78), smoothstep(0.6, 0.8, c2) * 0.4);
		float fl = smoothstep(0.93, 0.97, gn(p * 9.0 + 2.0)) * (1.0 - smoothstep(0.2, 0.6, fw));
		g = mix(g, mix(vec3(0.94, 0.9, 0.72), vec3(0.85, 0.6, 0.78), gn(p * 3.0)), fl * 0.6);
		col = g;
	} else if (t < 1.5) {
		// ziemia
		float s = gh(floor(p * 6.0)); float n = gn(p * 0.7);
		vec3 d = base * (0.86 + 0.2 * n);
		d = mix(d, d * 0.78, step(0.86, s) * (1.0 - smoothstep(0.4, 1.0, fw)));
		d = mix(d, d * 1.15, step(0.93, gh(floor(p * 9.0) + 2.0)) * (1.0 - smoothstep(0.3, 0.9, fw)));
		col = d;
	} else if (t < 2.5) {
		// ulica: ubite błoto, koleiny, odciski kopyt, kałuże, kładki z desek, kamienie
		vec2 dir = normalize(vSd.xy + vec2(1e-4, 0.0));
		float al = dot(p, dir), sd = vSd.z, asd = abs(sd);
		float n2 = gn(p * 1.3), n3 = gn(p * 4.0);
		float fade = 1.0 - smoothstep(0.35, 1.0, fw);
		float n4 = gn(p * 9.0), n5 = gn(p * 2.3 + 4.0);
		vec3 mud = base * (0.72 + 0.22 * n2 + 0.14 * n3 + 0.1 * n4 * fade);
		mud = mix(mud, base * vec3(1.45, 1.35, 1.2), smoothstep(0.58, 0.82, gn(p * 0.45 + 7.0)) * 0.55);
		mud = mix(mud, base * 0.62, smoothstep(0.6, 0.85, n5) * 0.5);
		vec2 cq = p / 0.18; vec2 cf = fract(cq) - 0.5; float cid = gh(floor(cq) + 9.0);
		float clod = smoothstep(0.35, 0.15, length(cf + (vec2(gh(floor(cq) + 2.0), gh(floor(cq) + 6.0)) - 0.5) * 0.4));
		mud *= 1.0 + (clod * (cid - 0.5) * 0.35) * fade;
		float wob = (gn(vec2(al * 0.08, 3.0)) - 0.5) * 0.9;
		float rut = 0.0;
		for (int s = -1; s <= 1; s += 2) {
			float c = float(s) * 0.78 + wob; float dd = abs(sd - c);
			rut = max(rut, (1.0 - smoothstep(0.08, 0.22, dd)) * (0.6 + 0.4 * gn(vec2(al * 0.5, float(s)))));
		}
		mud = mix(mud, mud * 0.45, rut * 0.85 * fade);
		mud = mix(mud, mud * 1.25, (1.0 - smoothstep(0.22, 0.4, abs(asd - 0.78 - wob * sign(sd)))) * (1.0 - rut) * 0.5 * fade);
		vec2 hp = vec2(al, sd + 0.15 * sin(al * 0.7)) / vec2(0.62, 0.42);
		vec2 hc = floor(hp); vec2 hf = fract(hp) - 0.5; float hid = gh(hc + 11.0);
		hf += (vec2(gh(hc + 3.0), gh(hc + 5.0)) - 0.5) * 0.35;
		float hr = length(hf * vec2(1.0, 1.25));
		float shoe = smoothstep(0.24, 0.17, hr) * smoothstep(0.08, 0.13, hr) * step(-0.05, hf.x * sign(hid - 0.5));
		float hoofZone = (1.0 - smoothstep(0.55, 1.1, asd)) * step(0.55, hid);
		float cup = smoothstep(0.2, 0.08, hr) * hoofZone;
		mud = mix(mud, mud * 0.4, (shoe * hoofZone * 0.95 + cup * 0.45) * fade);
		vec2 fp = vec2(al / 0.34, (sd - sign(sd) * 1.6) / 0.2); vec2 fc = floor(fp); vec2 ff = fract(fp) - 0.5;
		float foot = smoothstep(0.3, 0.2, length(ff * vec2(1.6, 1.0))) * step(0.72, gh(fc + 2.2)) * (1.0 - smoothstep(0.9, 1.8, abs(asd - 1.6)));
		mud = mix(mud, mud * 0.7, foot * 0.7 * fade);
		vec2 sq = p / 0.42; vec2 sf = fract(sq) - 0.5; float sid = gh(floor(sq) + 4.4);
		float stone = smoothstep(0.3, 0.22, length(sf + (vec2(gh(floor(sq)), gh(floor(sq) + 1.0)) - 0.5) * 0.3)) * step(0.86, sid) * smoothstep(0.5, 0.75, gn(p * 0.15 + 3.0));
		mud = mix(mud, vec3(0.55, 0.53, 0.5) * (0.8 + 0.3 * sid), stone * fade);
		float plankZone = step(0.66, gn(vec2(al * 0.045, 9.0))) * (1.0 - smoothstep(1.6, 2.4, asd));
		float pu = al / 0.32; float pid = gh(vec2(floor(pu), 7.0));
		float seam = 1.0 - smoothstep(0.0, 0.12, fract(pu)) * smoothstep(1.0, 0.88, fract(pu));
		float broken = step(0.82, gh(vec2(floor(pu), floor(sd * 1.5))));
		vec3 wood = vec3(0.36, 0.28, 0.2) * (0.75 + 0.4 * pid) * (0.85 + 0.25 * gn(vec2(pu * 3.0, sd * 2.0)));
		wood = mix(wood, wood * 0.4, seam);
		mud = mix(mud, wood, plankZone * (1.0 - broken) * fade + plankZone * (1.0 - broken) * (1.0 - fade) * 0.6);
		float pud = smoothstep(0.74, 0.78, gn(p * 0.38 + 1.7) + rut * 0.16) * (1.0 - plankZone * (1.0 - broken));
		vec3 water = mix(base * 0.3, vec3(0.42, 0.48, 0.52), 0.35 + 0.15 * smoothstep(0.6, 0.9, gn(p * 2.0)));
		water = mix(water, base * 0.25, smoothstep(0.78, 0.74, gn(p * 0.38 + 1.7) + rut * 0.16 - 0.02) * 0.6);
		mud = mix(mud, water, pud * 0.9);
		vec2 sp2 = vec2(dot(p, vec2(0.8, 0.6)), dot(p, vec2(-0.6, 0.8))) * vec2(3.0, 22.0); vec2 sc2 = floor(sp2);
		float straw = step(0.96, gh(sc2 + 1.1)) * smoothstep(0.5, 0.2, abs(fract(sp2.y) - 0.5)) * smoothstep(0.0, 0.2, fract(sp2.x)) * smoothstep(1.0, 0.7, fract(sp2.x)) * fade * smoothstep(0.4, 0.7, gn(p * 0.6 + 2.0));
		mud = mix(mud, vec3(0.7, 0.6, 0.34), straw * 0.75);
		col = mud;
	} else if (t < 3.5) {
		// otwarty grunt w mieście: błoto z kępami trawy
		float gw = clamp((base.g - base.r) * 7.0 + 0.1, 0.0, 1.0);
		float n2 = gn(p * 1.7), n3 = gn(p * 4.5), fade = 1.0 - smoothstep(0.35, 1.0, fw);
		vec3 c = base * (0.82 + 0.22 * n2 + 0.12 * n3 * fade);
		vec2 cq = p / 0.2; float clod = smoothstep(0.35, 0.15, length(fract(cq) - 0.5 + (vec2(gh(floor(cq)), gh(floor(cq) + 3.0)) - 0.5) * 0.4));
		c *= 1.0 + clod * (gh(floor(cq) + 8.0) - 0.5) * 0.3 * fade * (1.0 - gw);
		vec2 fq = p / vec2(0.36, 0.26); float fpp = smoothstep(0.32, 0.2, length((fract(fq) - 0.5) * vec2(1.0, 1.6))) * step(0.9, gh(floor(fq) + 1.7)) * fade;
		c = mix(c, c * 0.68, fpp * (1.0 - gw));
		float pud = smoothstep(0.83, 0.86, gn(p * 0.4 + 9.0)) * (1.0 - gw);
		c = mix(c, mix(base * 0.3, vec3(0.42, 0.48, 0.52), 0.35), pud * 0.85);
		float tuft = step(0.8, gh(floor(p * 4.0))) * gw * fade;
		c = mix(c, c * vec3(0.8, 0.95, 0.75), tuft * 0.6);
		float straw = step(0.97, gh(floor(p * 7.0) + 4.0)) * fade;
		c = mix(c, vec3(0.7, 0.6, 0.34), straw * 0.7);
		col = c;
	} else {
		float n = gn(p * 1.3);
		col = base * (0.8 + 0.3 * n);
	}
	vAlb = col;
	ALBEDO = vec3(1.0);
}

// Lambert: słońce * cos kąta * cień
void light() {
	vec3 lin = vAlb * clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * u_slonce / PI + polkula(vAlb, vWN);
	DIFFUSE_LIGHT = ekran_lit(lin);
}
