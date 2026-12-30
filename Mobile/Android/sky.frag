#version 300 es
precision highp float;
layout(std140) uniform Scene {
  mat4 vp,shadow;
  vec4 eye,sun,right,vertical,dir,player,options,summitA,summitB,summitC,environment,fireSource,fireTarget,spellLight,impactLight;
} s;
in vec2 pos;
out vec4 result;
void main(){
 vec3 ray=normalize(s.dir.xyz+s.right.xyz*pos.x+s.vertical.xyz*pos.y);
 float night=s.options.z;
 vec3 horizon=mix(mix(vec3(.67,.82,.96),vec3(.09,.11,.25),night),vec3(.96,.58,.46),s.options.y);
 vec3 zenith=mix(vec3(.11,.48,.98),vec3(.015,.02,.084),night);
 vec3 sky=mix(horizon,zenith,smoothstep(.0,.8,ray.y));
 float l=max(0.,dot(ray,s.sun.xyz));
 sky+=vec3(1.,.84,.57)*(.37*pow(l,36.)+smoothstep(.997,.999,l));
 if(s.environment.x< -1.5)sky=vec3(.035,.16,.21);
 result=vec4(sky,1.);
}
