#version 300 es
precision highp float;
layout(std140) uniform Scene {
  mat4 vp,shadow;
  vec4 eye,sun,right,vertical,dir,player,options,summitA,summitB,summitC,environment,fireSource,fireTarget,spellLight,impactLight;
} s;
in vec3 world;
in vec4 pigment;
in vec4 normal;
in float visibility;
out vec4 result;
void main(){
 if(visibility<0.) discard;
 vec3 v=s.eye.xyz-world;
 float dist=length(v);
 v/=max(dist,0.001);
 vec3 n=normal.xyz;
 if(dot(n,n)<.05) n=cross(dFdx(world),dFdy(world));
 n=normalize(n);
 if(dot(n,v)<0.) n=-n;
 float sun=max(0.,dot(n,s.sun.xyz));
 float rim=pow(max(0.,1.-dot(n,v)),3.);
 vec3 col=pigment.rgb;
 float night=s.options.z;
 float tag=normal.w;
 vec3 ambient=mix(vec3(.61,.62,.78),vec3(.24,.27,.54),night);
 vec3 direct=mix(vec3(.64,.56,.42),vec3(.35,.39,.66),night)*sun;
 if(s.environment.x< -1.5){ ambient=vec3(.30,.50,.63); direct=vec3(.25,.55,.53)*sun; }
 float light=max(0.,pigment.a);
 float spec=max(0.,dot(n,normalize(v+s.sun.xyz)));
 col*=ambient+direct+light+rim*.18;
 if(tag==11.||pigment.a<0.){
   float ripple=sin(world.x*2.+s.options.w*2.)*sin(world.z*2.3+s.options.w);
   col+=vec3(.04,.22,.28)*(.42+ripple*.31+rim)+vec3(.88,.76,.46)*pow(spec,42.);
 } else if(tag==5.||tag==6.||tag>=13.) {
   col+=vec3(.64,.49,.28)*(pow(spec,34.)+.24*rim);
 } else if(tag==4.||tag==12.) {
   col*=1.+.055*sin(world.x*2.7+world.z*4.)*sin(world.y*5.+world.x*2.2);
 }
 vec3 spark=world-s.spellLight.xyz, hit=world-s.impactLight.xyz;
 col+=vec3(1.,.32,.09)*(s.spellLight.w/(1.+.025*dot(spark,spark))+s.impactLight.w/(1.+.03*dot(hit,hit)));
 vec3 fog=mix(vec3(.67,.82,.96),vec3(.09,.11,.25),night);
 fog=mix(fog,vec3(.96,.58,.46),s.options.y);
 if(s.environment.x< -1.5)fog=vec3(.035,.16,.21);
 col=mix(vec3(dot(col,vec3(.21,.72,.07))),col,1.+.22*s.options.x);
 float density=s.environment.x< -1.5 ? .011 : .0023;
 result=vec4(mix(col,fog,1.-exp(-density*max(0.,dist-24.))),1.);
}
