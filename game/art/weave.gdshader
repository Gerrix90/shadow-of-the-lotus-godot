shader_type spatial;
render_mode cull_disabled;
void fragment(){
	float brass=step(0.62,COLOR.r)*step(.36,COLOR.g);
	float thread=sin(UV.x*780.)*sin(UV.y*850.);
	float weave=sin(300.*(UV.x+UV.y))*sin(303.*(UV.x-UV.y));
	float scale=1.-smoothstep(.001,.007,length(fwidth(UV)));
	vec3 N=normalize(NORMAL);
	float edge=pow(1.-clamp(abs(dot(N,VIEW)),0.,1.),3.);
	ALBEDO=COLOR.rgb*(.94+scale*(.14*thread+.13*weave));
	ROUGHNESS=mix(.69,.24,brass);
	METALLIC=brass*.68;
	EMISSION=(vec3(.105,.19,.26)+COLOR.rgb*.23)*edge*(.52+.48*N.y)+brass*COLOR.rgb*.32;
}
