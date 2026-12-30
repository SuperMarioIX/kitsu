#version 300 es
precision highp float;
layout(location=0) in vec4 point;
layout(location=1) in vec4 tint;
layout(location=2) in vec4 surface;
layout(std140) uniform Scene {
  mat4 vp,shadow;
  vec4 eye,sun,right,vertical,dir,player,options,summitA,summitB,summitC,environment,fireSource,fireTarget,spellLight,impactLight;
} s;
#ifdef ACTOR_PASS
const bool dynamicMesh=true;
#else
const bool dynamicMesh=false;
#endif
out vec3 world;
out vec4 pigment;
out vec4 normal;
out float visibility;
float saturate(float v){return clamp(v,0.,1.);}
// TERRAIN
void main(){
 bool body=dynamicMesh && float(gl_VertexID)<s.environment.z;
 world=dynamicMesh ? raised(point.xyz,body) : wind(point.xyz,surface.w);
 vec3 p=world;
 float localY=dynamicMesh ? point.y : point.w;
 bool gallery=!dynamicMesh && surface.w==10.;
 float clip=1.;
 // OCCLUSION
 visibility=clip;
 gl_Position=s.vp*vec4(p,1.);
 gl_Position.z=2.*gl_Position.z-gl_Position.w;
 normal=surface;
 pigment=tint;
}
