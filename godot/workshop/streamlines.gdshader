shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// Koordinaten in Metern. Die Bänder teilen sich die Verdrängung um die Karosserie.
uniform vec4 envelope; // Front, Heck, Höhe Haube, Dach
uniform float half_width;
uniform vec3 trim; // Flügel, Splitter, Diffusor
uniform float travel;
uniform float wind;
uniform bool smoke;
varying float wake;
varying float phase;
varying float lane;
varying float strength;

float hash(vec2 p) {
	return fract(52.982 * fract(dot(p,vec2(.06711056,.00583715))));
}
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void vertex() {
	float x = VERTEX.x;
	float y = VERTEX.y;
	float z = VERTEX.z;
	lane = UV2.x;
	float side = UV2.y;
	float edge = envelope.x + trim.y;
	float approach = 1.-smoothstep(edge-.12,edge+1.25,x);
	float rear = -x-envelope.y;
	wake = smoothstep(-.35,3.8,rear);
	float hood = envelope.z*approach;
	float roof = (envelope.w-envelope.z)*(1.-smoothstep(-.28,1.22,x));
	float rise = (hood+roof)*(1.-wake);
	float wing = trim.x*.022*exp(-pow(abs(rear-.7),2.)*.38);
	phase = x+travel-.42*approach+.17*roof;
	float eddy = sin(phase*2.7+lane*2.)+.5*sin(phase*5.1+lane);
	if (side<.5) {
		// Stromröhre über Haube und Dach, mit Aufwind hinter dem Flügel.
		y += (rise+wing)*exp(-.67*y);
		z *= 1.+.12*approach*(1.-wake);
	} else if (side<1.5) {
		z += sign(z)*(.44+.35*half_width)*approach*(1.-wake)*exp(-.72*(abs(z)-.4));
		y += .06*rise;
	} else {
		y *= 1.-.52*approach*(1.-wake);
		y += .015*trim.z*smoothstep(-.5,1.8,rear);
	}
	float amp = wake*(.042+.003*trim.x+.011*max(0.,trim.z-11.))*wind;
	y += amp*eddy;
	z += amp*cos(phase*3.1+lane);
	float width = smoke ? (.036+wake*.24+.026*sin(phase*3.5+lane)) : .008;
	vec3 facing = transpose(mat3(MODELVIEW_MATRIX))*vec3(0.,0.,1.);
	vec3 across = normalize(cross(vec3(1.,0.,0.),facing)+vec3(0.,.0001,0.));
	VERTEX = vec3(x,max(.01,y),z)+across*width*(UV.y*2.-1.);
	strength = (1.-smoothstep(5.,8.5,abs(x)))*smoothstep(.0,.045,wind);
}
void fragment() {
	float d = abs(UV.y*2.-1.);
	float a = strength;
	if (smoke) {
		vec2 p = vec2(phase*2.9+lane,UV.y*3.+lane);
		float cloud = noise2(p)+.53*noise2(p*2.1)+.26*noise2(p*5.4);
		a *= (1.-smoothstep(.0,1.,d)) * smoothstep(.19,1.46,cloud) * .79;
		ALBEDO = vec3(.98,1.03,1.12);
	} else {
		float pulse = pow(.5+.5*cos(phase*4.+lane*.35),10.);
		a *= (.64+pulse*.36)*(1.-smoothstep(.50,1.,d));
		ALBEDO = mix(vec3(.005,.56,.91),vec3(.2,1.45,1.75),pulse);
	}
	ALPHA = a;
}
