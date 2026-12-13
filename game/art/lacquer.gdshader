shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform int style;
varying vec3 world;
varying vec3 axis;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=abs(normalize(MODEL_NORMAL_MATRIX*NORMAL));
}
void fragment(){
	if(style==4){
		float fade=smoothstep(3.3,4.45,length(VERTEX));
		float dither=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
		if(fade<1. && dither>=fade) discard;
	}
	vec2 p=axis.y>.65?world.xz:vec2(axis.x>.6?world.z:world.x,world.y);
	vec2 q=p;
	if(style==1 || style==4){ q=axis.y>.65?p*vec2(.24,2.6):p*vec2(2.5,.28); }
	float a=texture(grain,q*.35).r;
	float b=texture(grain,q*1.7).r;
	float grit=texture(grain,p*4.).r;
	float wet=smoothstep(.43,.71,texture(grain,p*.085).r+.17*(a-.5));
	vec3 base=COLOR.rgb;
	float fleck=1.+(a-.5)*.46+(b-.5)*.43+(grit-.5)*.42;
	float bump=a*.4+b*.4+grit*.2;
	if(style==1 || style==4){
		float rings=sin((q.y+q.x)*34.+a*13.+b*2.);
		fleck+=rings*.074;
		base=mix(base,vec3(.58,.355,.175),.24*smoothstep(.52,.79,a*.55+b*.45));
		bump+=.13*rings;
	}
	if(style==2){
		float seam=abs(fract(world.z*3.3)-.5);
		fleck*=.58+.42*smoothstep(.0,.045,seam);
		bump+=.15*smoothstep(.0,.045,seam);
	}
	if(style==3){
		vec2 edge=min(UV,1.-UV);
		float bevel=smoothstep(.001,.035,min(edge.x*1.65,edge.y)+.012*(a-.5));
		bump=.38*bevel+bump*.72;
		fleck*=mix(.49,1.,bevel);
		float d=abs(abs(world.x)-3.9+.35*(b-.5));
		float warm=exp(-d*2.8)*max(0.,cos(.632*(world.z-21.)-.9));
		EMISSION=vec3(1.,.39,.095)*warm*(.12+.41*wet)*(.4+b);
	}
	vec3 normal=normalize(NORMAL);
	vec3 du=dFdx(VERTEX), dv=dFdy(VERTEX);
	vec3 r1=cross(dv,normal),r2=cross(normal,du);
	float det=dot(du,r1);
	NORMAL=normalize(normal-sign(det)*(style==3?.008:.004)*(dFdx(bump)*r1+dFdy(bump)*r2)/max(abs(det),.000001)*(1.-wet*.59));
	ALBEDO=base*fleck*mix(1.,.68,wet);
	ROUGHNESS=mix(.72,.18,wet);
	SPECULAR=.56;
	float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),4.);
	EMISSION+=vec3(.095,.21,.31)*rim*wet*axis.y;
}
