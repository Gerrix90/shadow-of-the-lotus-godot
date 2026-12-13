shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec3 eye=normalize(CAMERA_POSITION_WORLD-wp);
	float n=sin(wp.z*39.+2.*TIME+sin(wp.x*7.))+sin(wp.z*62.+wp.x*3.-TIME*1.4)+sin(wp.x*12.+wp.z*24.+TIME);
	vec3 r=reflect(-eye,normalize(vec3(n*.043,1.,.09*sin(wp.z*20.+TIME))));
	vec3 col=mix(vec3(.022,.104,.176),vec3(.21,.44,.58),pow(1.-abs(eye.y),3.));
	col+=vec3(.31,.58,.68)*pow(max(0.,dot(r,normalize(vec3(.24,.31,-1.)))),32.);
	col+=vec3(.84,.83,.67)*pow(max(0.,dot(r,normalize(vec3(.24,.31,-1.)))),330.);
	float strip=sin(wp.x*6.+n*.81)+sin(wp.x*3.+wp.z*.22+n*.45);
	col+=vec3(.95,.39,.12)*pow(max(0.,strip*.5),3.)*(1.-smoothstep(10.,19.,wp.z))*.49;
	vec2 uv=wp.xz;
	uv.x+=n*.2;
	for (int i=-1;i<=1;i++){
		float center=float(i)*16.;
		float w=abs(uv.x-center);
		float edge=i==0?2.32:1.72;
		float lamp=exp(-abs(w-edge)*2.4);
		col=mix(col,vec3(.045,.09,.16),.67*(1.-smoothstep(0.,edge+.12,w)));
		col+=vec3(1.,.36,.09)*lamp*(.33+.27*n);
	}
	col+=vec3(.12,.24,.33)*smoothstep(1.9,2.85,n);
	ALBEDO=col;
}
