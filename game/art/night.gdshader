shader_type sky;
float hash(vec2 p){
	return fract(sin(dot(p, vec2(13.51,74.93)))*43758.54);
}
float noise(vec2 p){
	vec2 f=fract(p); vec2 u=f*f*(3.-2.*f); vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
void sky(){
	vec3 d=EYEDIR;
	vec3 moon=normalize(vec3(.24,.31,-1.));
	float r=distance(moon,d);
	vec3 s=mix(vec3(.44,.39,.58),vec3(.075,.18,.36),smoothstep(-.06,.24,d.y));
	s=mix(s,vec3(.02,.04,.13),smoothstep(.15,.72,d.y));
	vec2 uv=d.xz/(.17+max(d.y,0.));
	vec2 drift=uv*vec2(1.5,4.)+vec2(TIME*.004,0.);
	float cloud=noise(drift)*.5+noise(drift*2.)*.25+noise(drift*4.)*.125+noise(drift*8.)*.0625;
	s+=vec3(.28,.51,.54)*exp(-r*5.);
	float star=step(.997,hash(floor(uv*125.)))*(1.-smoothstep(.02,.24,length(fract(uv*125.)-.5)));
	s+=star*max(0.,d.y)*1.6;
	s+=vec3(.6,.61,.52)*exp(-r*16.);
	s=mix(s,vec3(1.,.958,.786)-(noise(d.xy*85.)*.4+noise(d.xy*29.)*.6)*.17,1.-smoothstep(.071,.072,r));
	s=mix(s,vec3(.15,.23,.38),smoothstep(.38,.74,cloud)*.62);
	COLOR=s;
}
