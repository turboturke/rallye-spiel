shader_type spatial;
varying vec3 pos;
void vertex() {
	pos = VERTEX;
}
void fragment() {
	vec2 f = abs(fract(pos.xz+.5)-.5);
	vec2 edge = 1.-smoothstep(vec2(.003),vec2(.003)+fwidth(pos.xz),f);
	float marks = max(edge.x,edge.y)*(1.-smoothstep(4.,14.,length(pos.xz)));
	float stripe = 1.-smoothstep(.012,.024,abs(abs(pos.z)-2.4));
	float pad = 1.-smoothstep(3.47,3.5,length(pos.xz));
	float ring = 1.-smoothstep(.01,.025,abs(length(pos.xz)-3.36));
	ALBEDO = vec3(.17-.085*pad+.064*marks+.16*stripe+.15*ring);
	ROUGHNESS = .78;
}
