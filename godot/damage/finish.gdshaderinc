#include "res://damage/crumple.gdshaderinc"
uniform float metal = 0.0;
uniform float coat = 0.0;
uniform float coat_roughness = 0.25;
uniform vec3 lamp = vec3(0.0);
uniform float glow = 0.0;
uniform bool single_decal = false;

uniform sampler2D silt : filter_linear_mipmap, repeat_enable;
uniform vec4 sediment = vec4(0.0);

// Unregelmäßige Kleckse mit kleinen Satellitentropfen in Fahrzeugkoordinaten.
float spatter(vec2 uv, float coverage) {
	vec2 cell = floor(uv);
	vec3 h = fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
	h += dot(h,h.yzx+33.33);
	h = fract((h.xxy+h.yzz)*h.zyx);
	vec2 d = fract(uv)-.5-(h.xy-.5)*.49;
	float radius = min(.43,.025+.31*h.z*h.z)*smoothstep(h.y*.55,h.y*.55+.33,coverage);
	float aa = clamp(length(fwidth(uv))*.42,.016,.25);
	return smoothstep(-aa,aa,radius-length(d))*smoothstep(.0,.13,radius);
}

#ifdef WORKSHOP_HOOD
uniform vec4 bonnet;
uniform bool moving_panel;
#endif

void fragment() {
	#ifdef WORKSHOP_HOOD
	bool lid = shell_m.x > bonnet.x && shell_m.x < bonnet.y && abs(shell_m.z) < bonnet.z && shell_m.y > bonnet.w;
	if (moving_panel != lid) discard;
	#endif
	vec4 base = texture(livery, UV) * paint;
	// Randdreiecke der Tür liegen teilweise außerhalb des Startnummernfelds.
	if (single_decal && (any(lessThan(UV,vec2(0.0))) || any(greaterThan(UV,vec2(1.0))))) discard;
	if (base.a < cutout) discard;
	ALBEDO = base.rgb;
	ROUGHNESS = roughness;
	SPECULAR = specular;
	METALLIC = metal;
	CLEARCOAT = coat;
	CLEARCOAT_ROUGHNESS = coat_roughness;
	EMISSION = lamp + glow*base.rgb;
	bool luminous = glow>0.0 || dot(lamp,lamp)>0.0;
	#ifdef FUTURO
	// Der GLX hat nur einen Texturatlas. Lichtbänder aus Farbe und Einbauort ableiten.
	vec2 surface = texture(finish_map,UV).gb;
	ROUGHNESS = clamp(surface.x,0.22,0.92);
	METALLIC = min(surface.y,0.82);
	NORMAL_MAP = texture(relief,UV).rgb;
	float pink = smoothstep(.055,.37,min(base.r,base.b)-base.g);
	float blue = smoothstep(.07,.42,base.b-base.r);
	float lens = 0.0;
	if (shell_m.x>1.72 && shell_m.y>.40 && abs(shell_m.z)>.40) {
		lens = max(blue, smoothstep(.45,.9,min(base.r,base.g)));
	} else if (shell_m.x< -1.78 && shell_m.y<.85 && abs(shell_m.z)>.26) {
		lens = max(pink, smoothstep(.45,.9,min(base.r,base.b)));
	}
	EMISSION = vec3(1.,.04,.42)*pink*1.6 + vec3(.035,.38,1.)*blue*1.1 + lamp*lens;
	luminous = pink+blue+lens>.25;
	float paint_mask = 1.-smoothstep(.028,.12,max(base.r,base.b)-base.g);
	paint_mask *= 1.-smoothstep(.12,.45,max(base.b,base.r));
	NORMAL_MAP_DEPTH = mix(.54,.075,paint_mask);
	// Schräges Raster mit versetzten Einschlüssen verhindert regelmäßige Punktreihen.
	vec3 cell = mat3(vec3(.8,.6,0.),vec3(-.48,.64,.6),vec3(.36,-.48,.8))*shell_m*186.;
	vec3 seed = grain(floor(cell));
	float spot = 1.-smoothstep(.056,.274,length(fract(cell)-.27-.46*seed));
	float detail = 1.-smoothstep(.5,1.8,length(fwidth(cell)));
	vec3 facet = normalize(NORMAL+.47*((seed.x-.5)*TANGENT+(seed.y-.5)*BINORMAL));
	float glint = pow(max(0.,dot(facet,VIEW)),14.);
	float flake = detail*spot*seed.z*paint_mask;
	ALBEDO = mix(base.rgb,vec3(.004,.005,.007)+base.rgb*.155,paint_mask);
	ALBEDO += vec3(.57,.71,.88)*flake*(.51+glint);
	METALLIC = mix(METALLIC,.72,paint_mask);
	ROUGHNESS = mix(ROUGHNESS,.31-.20*flake,paint_mask);
	CLEARCOAT = .74*paint_mask;
	CLEARCOAT_ROUGHNESS = .16;
	NORMAL_MAP.xy += (seed.xy-.5)*flake*1.35;
	#endif
	if (dot(sediment,vec4(1.0))>0.0 && !luminous) {
		float rear = 1.-smoothstep(-1.78,-.60,shell_m.x);
		float side = smoothstep(-.30,.30,shell_m.z);
		vec2 layer = mix(sediment.xz,sediment.yw,side);
		float amount = mix(layer.x,layer.y,rear);
		float height = shell_m.y;
		float flank = smoothstep(.44,.80,abs(shell_m.z));
		float outside = max(flank,.88*rear);
		// Nach hinten ansteigende Spritzbahnen ab beiden Radhäusern.
		float streak = height+.29*shell_m.x;
		float fan = exp(-abs(streak-.68)*4.) + exp(-abs(streak+.09)*5.)*rear;
		vec2 uv = vec2(shell_m.x+shell_m.z*.79,streak+.1*shell_m.z);
		float coarse = texture(silt,uv*vec2(.62,2.4)).r;
		float grain = texture(silt,uv*vec2(2.3,4.)).r;
		float level = amount*(.27+.79*outside+.30*fan);
		float falloff = 1.-smoothstep(.26,1.28+.24*rear,height);
		float dirt = level*falloff;
		float spots = spatter(uv*vec2(9.,13.),dirt)+spatter(uv*vec2(33.,37.),dirt+.03);
		float crust = smoothstep(.42,.85,dirt+coarse*.43+grain*.19-.24);
		float mask = clamp(.35*dirt+.67*crust+.96*spots*smoothstep(.02,.24,dirt),0.,.97);
		vec3 soil = vec3(.115,.062,.030)*(.44+.68*coarse+.51*grain);
		ALBEDO = mix(ALBEDO,OUTPUT_IS_SRGB ? pow(soil,vec3(.4545)) : soil,mask);
		ROUGHNESS = mix(ROUGHNESS,.54+.32*grain,mask);
		METALLIC *= 1.-mask;
		CLEARCOAT *= 1.-mask;
	}
}
