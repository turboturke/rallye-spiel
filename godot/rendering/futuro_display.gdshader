shader_type spatial;
render_mode unshaded;
// Geschwindigkeit, Gang und Drehzahlanteil. Eine Fläche für die gesamte LED-Anzeige.
uniform vec3 values = vec3(0.,1.,0.);
const int digits[10] = int[10](63,6,91,79,102,109,125,7,127,111);

float digit(vec2 p,int n) {
	if (abs(p.x)>.53 || abs(p.y)>1.0) return 0.;
	int bits = n<0 ? 80 : digits[clamp(n,0,9)];
	vec2 q = vec2(abs(p.x),abs(abs(p.y)-.45));
	bool hor = q.y>q.x;
	int i = hor ? (abs(p.y)<.45 ? 6 : (p.y<0. ? 0 : 3)) :
		(p.x>0. ? (p.y<0. ? 1 : 2) : (p.y<0. ? 5 : 4));
	float d = abs(max(q.x,q.y)-.45);
	return ((bits >> i)&1)==1 ? 1.-smoothstep(.056,.097,d) : .035;
}

void fragment() {
	vec3 cyan = vec3(.07,.88,1.);
	vec3 pink = vec3(1.,.04,.29);
	vec2 p = (UV-vec2(.5,.47))*vec2(12.,3.23);
	int speed = int(round(values.x));
	float readout = digit(p+vec2(1.45,0.),speed/100)+digit(p+vec2(.15,0.),(speed/10)%10)+digit(p-vec2(1.15,0.),speed%10);
	vec3 led = cyan*readout+pink*digit(p-vec2(3.55,0.),int(values.y));
	if (UV.y<.119 && fract(UV.x*38.)<.81) led = (UV.x>.84 ? pink : cyan)*(UV.x<values.z ? 1. : .09);
	ALBEDO = vec3(.003,.008,.016)+led*1.65;
}
