shader_type spatial;
render_mode cull_back;
// Bei geschlossener Haube ist das Schnittvolumen leer.
#define WORKSHOP_HOOD
#define FUTURO
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D finish_map : filter_linear_mipmap_anisotropic;
// Kleine Aluminiumplättchen unter dem Klarlack. Ursprung in der unverformten
// Karosserie, damit sie an den Blechen haften und mit der Entfernung ausblenden.
vec3 grain(vec3 p) {
	p = fract(p*vec3(.1031,.1030,.0973));
	p += dot(p,p.yxz+33.33);
	return fract((p.xxy+p.yxx)*p.zyx);
}
#include "res://damage/finish.gdshaderinc"
