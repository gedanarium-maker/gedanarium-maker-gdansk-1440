// Obrys tuszem – czworokąty zbudowane z odcinków obrysu mapy w płaszczyźnie stałej kamery.
shader_type spatial;
#include "res://shadery/wspolne.gdshaderinc"
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 kolor = vec3(0.0122, 0.0056, 0.0037); // 1d110b (liniowo)
void fragment() {
	ALBEDO = ekran(kolor);
}
