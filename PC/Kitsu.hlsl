// Kitsu's Living Skies materials and atmosphere, ported to DirectX 12.
// Matrices are column-major. Motion vectors are unjittered previous minus current
// pixel positions, in internal resolution pixels with +Y pointing down.
struct Scene { float4x4 vp,shadow; float4 eye,sun,right,up,dir,player,options,summitA,summitB,summitC,environment,fireSource,fireTarget,spellLight,impactLight; };

cbuffer Frame : register(b0) {
  Scene s;
  Scene past;
  float4 sampleInfo; // subpixel offset (pixels), render dimensions
  float4 encoding; // 1 for DLSS HDR
}
cbuffer Draw : register(b1) { float2 control; }
Texture2D<float> depthMap : register(t0);
Texture2D<float4> source : register(t1);
Texture2D<float4> bloom : register(t2);
#if TRACE
RaytracingAccelerationStructure island : register(t3);
#endif
StructuredBuffer<float4> previousPositions : register(t4);
SamplerComparisonState compareSun : register(s0);
SamplerState linearClamp : register(s1);
float2 unpackUV(float value) {
 float hi=floor(value/4096.);
 return (float2(value-4096.*hi,hi)-2048.)/128.;
}
struct Point {float4 p:POSITION; int4 tint:COLOR0; int4 surface:NORMAL;};
struct V {
 float4 pos:SV_Position; float3 p:TEXCOORD0; float4 tint:COLOR0;
 float actor:TEXCOORD1; float4 surface:TEXCOORD2; float localY:TEXCOORD3;
 float2 uv:TEXCOORD5; float4 oldClip:TEXCOORD4; float cut:SV_ClipDistance0;
};
struct Screen {float4 p:SV_Position;float2 uv:TEXCOORD0;};
struct Sample { float4 color:SV_Target0; float2 velocity:SV_Target1; };
Screen screen(uint i:SV_VertexID) {
 float2 a=float2(i==1?3:-1,i==2?3:-1);
 Screen v={float4(a,1,1),a};
 return v;
}
float2 jitterNdc() { return sampleInfo.xy * float2(2,-2)/sampleInfo.zw; }
Sample encode(float4 color,float4 oldClip,float2 pixel) {
 float2 then = (oldClip.xy/max(0.0001,oldClip.w)*float2(.5,-.5)+.5)*sampleInfo.zw;
 float2 mv = oldClip.w>0 ? clamp(then-pixel+sampleInfo.xy,-sampleInfo.zw,sampleInfo.zw) : 0;
 Sample o;
 o.color=float4(encoding.x>0 ? pow(max(0.,color.rgb),2.2) : color.rgb,1);
 o.velocity=mv;
 return o;
}
float peak(float2 p,float4 data) {
 float2 d=(p-data.xy)/data.z;
 float a=saturate(1.-dot(d,d));
 return data.w*a*a;
}
// Mirror Watershed.swift so skinned actors and their shadows sit on the paths.
float trailHeight(float2 q,float radius,float rise,float h){
 if(q.x < -12. || q.x > radius+12. || abs(q.y) > .44*radius+12.)return h;
 float total=0.,sum=0.,best=0.;
 float2 a=float2(0.,0.);
 for(int j=0;j<16;j++){
   float f=float(j+1)/16.;
   float2 nextPoint=radius*float2(f,.44*sin(9.42477796*f)*sin(3.14159265*f));
   float2 v=nextPoint-a;
   float u=saturate(dot(q-a,v)/dot(v,v));
   float gap=length(q-a-v*u);
   float t=(float(j)+u)/16.;
   float b=1.-smoothstep(3.3,12.,gap);
   float weight=b*b/(2.+gap*gap);
   best=max(best,b);
   total+=weight;
   sum+=weight*(8.+rise*(1.-smoothstep(0.,1.,t+.038*sin(18.84955592*t))));
   a=nextPoint;
 }
 float strength=best*(1.-smoothstep(.875,1.,q.x/radius))*smoothstep(-.09,.095,q.x/radius);
 return lerp(h,sum/max(1e-10,total),strength);
}
float watercourse(float2 q,float2 axis,float phase,float first,float last,float drop,float descent,float h){
 float t=dot(q,axis);
 if(t<=first-8. || t>=last+7.)return h;
 float bend=9.*sin(.047*t+phase)+5.*sin(.081*t);
 float bank=abs(dot(q,float2(-axis.y,axis.x))-bend)-(5.2+1.12*sin(.067*t+phase)+1.8*smoothstep(first,first+130.,t));
 if(bank>=10.)return h;
 float flow=3.4+2.7*saturate((last-t)/(last-first))+drop*(1.-smoothstep(first,first+descent,t));
 float level=flow*smoothstep(0.,51.,last-t)-.17+1.35*smoothstep(-1.5,2.,bank);
 return lerp(h,level,smoothstep(first-8.,first,t)*(1.-smoothstep(last,last+7.,t))*(1.-smoothstep(2.,10.,bank)));
}
float shaped(float2 p,float i,float h){
 if(p.y < -225. && p.x > -136.){
   float2 q=p-float2(44.,-333.);
   float2 axis=i<.5?float2(-.3826834,-.9238795):float2(.7071068,-.7071068);
   return watercourse(q,axis,i<.5?1.2:(i<1.5?4.8:0.),23.,i<.5?326.:347.,58.,61.,trailHeight(float2(q.y,-q.x),82.,69.,h));
 }
 if(p.y > 136. && p.x > 126.){
   float2 q=p-float2(250.,261.);
   return watercourse(q,float2(.9238795,.3826834),i<.5?0.:(i<1.5?3.6:4.8),29.,i<.5?248.:(i<1.5?206.:128.),70.,83.,trailHeight(-q,113.,86.,h));
 }
 if(p.x < -303. && p.y < -82.){
   float2 q=p+float2(290.,278.);
   float t=-q.x;
   if(i<.5)h=lerp(h,46.+6.*smoothstep(22.,49.,t),(1.-smoothstep(8.,20.,abs(q.y)))*smoothstep(21.,29.,t)*(1.-smoothstep(54.,73.,t)));
   return watercourse(q,float2(-.9238795,.3826834),i>.5&&i<1.5?3.6:0.,91.,i<.5?232.:(i<1.5?283.:301.),71.,75.,h);
 }
 return h;
}
float elevation(float2 p,Scene s) {
 if(s.environment.x < -1.5){
   float2 q=p+float2(432.,278.);
   float pond=length(float2(q.x*.53,abs(q.y)-41.));
   float ridge=2.8+.84*sin(q.x*.093)*cos(q.y*.13)+10.*smoothstep(51.,95.,q.x);
   return ridge*smoothstep(16.,25.,pond);
 }
 float d=length(p);
 float base = saturate((d-20)/34)*(2.2*sin(p.x*.068)*cos(p.y*.074)+1.6*sin(d*.106)+.033*d)+peak(p,s.summitA)+peak(p,s.summitB)+peak(p,s.summitC);
 if(d<211. || s.environment.x<0.) return base;
 // Match Domain.highlandHeight for actors, shadows and motion vectors.
 float a=atan2(p.x,-p.y)+s.environment.x*1.27;
 float r=s.environment.x<.5?628.4611:(s.environment.x<1.5?554.3025:607.2491);
 float shore=r*(1.+.128*cos(a*3.+1.3)+.085*sin(a*5.-.5)+.045*cos(a*8.+.7)+.029*sin(a*13.))-d;
 if(shore<=0.) return 0.;
 float2 v=p+float2(290.,278.);
 float radius=length(v);
 float plateau=46.*(1.-smoothstep(32.,170.,radius));
 float gap=(1.-smoothstep(11.,54.,abs(v.y)))*smoothstep(0.,48.,v.x);
 float wall=1.-smoothstep(0.,50.,abs(radius-87.));
 float ridge=wall*(1.-gap)*(61.+13.*sin(.077*v.x)+12.*cos(.119*v.y));
 float roll=8.+4.*sin(p.x*.025)*cos(p.y*.034)+2.*cos(d*.073);
 float h=roll+peak(p,float4(250.,261.,113.,86.))+peak(p,float4(44.,-333.,82.,69.));
 h+=(plateau+ridge-roll)*(1.-smoothstep(144.,177.,radius));
 return shaped(p,s.environment.x,lerp(.17*min(shore,26.),lerp(base,h,smoothstep(211.,261.,d)),smoothstep(15.,79.,shore)));
}
// Keep large characters rigid over slopes, with only the feet conforming to the ground.
float3 raised(float3 p,Scene s,bool dragon){
 float h=elevation(p.xz,s);
 p.y+=dragon ? lerp(h,elevation(s.player.xz,s),smoothstep(.12,1.7,p.y)) : h;
 return p;
}

float hash21(float2 p){
 float3 q=frac(p.xyx*float3(.1031,.103,.0973));
 q+=dot(q,q.yzx+33.33);
 return frac((q.x+q.y)*q.z);
}
float mistNoise(float2 p){
 float2 a=floor(p),b=frac(p);
 b=b*b*(3.-2.*b);
 return lerp(lerp(hash21(a),hash21(a+float2(1,0)),b.x),
            lerp(hash21(a+float2(0,1)),hash21(a+1.),b.x),b.y);
}
float3 wind(float3 p, float tag, Scene s){
 if(tag==1. || tag==2.){
   float a=p.x*.52+p.z*.34+s.options.w*1.31;
   float strength=tag==1.? .13 : .095;
   p.xz+=strength*float2(sin(a)+.44*sin(a*2.36+p.y),.54*cos(a*.85));
 }
 return p;
}
float3 flashLight(float4 source, float3 p, float3 normal){
 float3 dir=source.xyz-p;
 float falloff=1./(1.+.023*dot(dir,dir));
 return float3(1.,.315,.054)*source.w*falloff*(.28+.72*saturate(dot(normal,dir*rsqrt(.1+dot(dir,dir)))));
}


V geom(Point q,uint i:SV_VertexID) {
 bool layer=control.x>0;
 bool body=layer && i<s.environment.z;
 float3 p=layer ? raised(q.p.xyz,s,body) : wind(q.p.xyz,(q.surface.w/2048.),s);
 float3 oldP=layer ? raised(q.p.xyz,past,body) : wind(q.p.xyz,(q.surface.w/2048.),past);
 if(layer && control.y>0) oldP=raised(previousPositions[i].xyz,past,body);
 float localY=layer ? q.p.y : q.p.w;
 // Clip foreground obstructions before rasterization so opaque fragments can
 // use early depth testing even when the camera is between buildings.
 float cut=1.;
 bool gallery=!layer && q.surface.w==20480;
 if(!body && (localY>.1 || gallery)){
   bool scenery=!layer;
   float2 rel=p.xz-s.player.xz;
   float2 facing=normalize(s.dir.xz);
   float front=dot(rel,facing);
   float lateral=abs(dot(rel,float2(-facing.y,facing.x)));
   float dist=distance(p,s.eye.xyz);
   float size=max(s.environment.w,max(.65*s.fireSource.w,min(.72,s.player.y*.16)));
   float eyeLimit=scenery ? 16.5+13.*s.environment.w:10.6;
   cut=max(max(front+(scenery ? .12:.96),lateral-2.3),max(.23-localY,dist-eyeLimit));
   // Interpolate a plane across the whole wall, including its buried
   // vertices. Restrict the cut to the gallery between player and camera.
   if(gallery){
     float side=lateral-6.5+min(0.,front)*.58;
     cut=min(cut,max(max(front+.54,side),dist-37.));
   }
   if(scenery && size>.01) {
     float near=max(max(front-6.*size,-32.-front),lateral-2.3-8.*size);
     cut=min(cut,max(near,max(.47-localY,dist-32.)));
   }
 }

 float4 pos=mul(s.vp,float4(p,1));
 pos.xy+=jitterNdc()*pos.w;
 V o={pos,p,q.tint/2048.,body?2.:float(layer),q.surface/2048.,localY,unpackUV(q.p.w),mul(past.vp,float4(oldP,1)),cut};
 return o;
}
float4 shadow(Point q,uint i:SV_VertexID):SV_Position {
 float3 p=control.x>0 ? raised(q.p.xyz,s,i<s.environment.z) : wind(q.p.xyz,(q.surface.w/2048.),s);
 return mul(s.shadow,float4(p,1));
}
float4 atmosphere(float3 d) {
 if(s.environment.x < -1.5)return float4(.016,.032,.104,1.);
 if(s.player.w>2.5){
  bool storm=s.player.w<3.5,fire=s.player.w>4.5;
  float3 haze=storm ? float3(.35,.84,1.):fire?float3(1.,.38,.15):float3(1.,.65,.82);
  float3 high=storm ? float3(.042,.11,.44):fire?float3(.18,.034,.15):float3(.37,.13,.55);
  if(s.player.w>5.5){
    haze=s.player.w<6.5?float3(1.,.68,.34):s.player.w<7.5?float3(.55,.24,.87):float3(.37,.95,.93);
    high=s.player.w<6.5?float3(.27,.15,.39):s.player.w<7.5?float3(.034,.018,.13):float3(.024,.12,.26);
    fire=s.player.w>6.5&&s.player.w<7.5;
  }
  float3 col=lerp(haze,high,smoothstep(-.18,.27,d.y));
  float r=distance(d,normalize(float3(-.46,.109,-1)));
  col+=haze*.59*exp(-4.*r);
  col+=haze*1.14*exp(-68.*abs(r-.092));
  col=lerp(fire ? high*.32:float3(1.16,1.08,.99),col,smoothstep(.084,.088,r));
  float cloud=sin(d.x*17.+s.options.w*.09)+cos(d.z*26.+d.y*32.)+cos(d.z*11.+d.y*71.);
  if(s.player.w>7.5)col+=float3(.09,.56,.34)*pow(saturate(1.-abs(d.y-.23-.09*sin(d.x*10.+s.options.w*.24))*5.),2.)*(.58+.42*sin(d.x*160.));
  if(s.player.w>5.5&&s.player.w<6.5)col+=float3(1.,.7,.12)*(1.-smoothstep(.05,.06,distance(d,normalize(float3(-.21,.19,-1)))));
  col+=haze*.12*smoothstep(.21,2.5,cloud);
  return float4(float3(col),1);
 }
 if(s.player.w>1.5){
  float3 night=lerp(float3(.43,.12,.39),float3(.055,.026,.16),saturate((d.y+.04)*3.6));
  float r=distance(d,normalize(float3(-.43,.18,-1)));
  night+=float3(1.,.5,.21)*.8*exp(-abs(r-.126)*36.);
  night=lerp(float3(.12,.046,.18),night,smoothstep(.114,.124,r));
  return float4(float3(night),1);
 }
 float t=saturate((d.y+0.035)*2.48);
 float3 color=lerp(float3(1,.867,.663),float3(.21,.693,.90),pow(t,.55));
 if(s.environment.x>.5) {
 bool coral=s.environment.x<1.5;
 color=lerp(coral?float3(1,.76,.91):float3(1.,.71,.35),coral?float3(.11,.49,.91):float3(.49,.12,.44),smoothstep(-.12,.54,d.y));
 float a=distance(d,normalize(coral?float3(.46,.17,-1):float3(-.68,.22,-1)));
 color+=float3(.7,.39,.31)*exp(-4.*a);
 color=lerp(color,coral?float3(.6,1.3,1.3):float3(1.46,.99,.41),1.-smoothstep(.124,.129,a));
 }
 // Slow cloud banks with a warm, bright lower edge.
 float2 plane=d.xz/(max(d.y,0.)+.23);
 float2 windUV=plane*2.15+float2(s.options.w*.026,s.options.w*.009);
 float cloudy=.57*mistNoise(windUV)+.29*mistNoise(windUV*2.27)+.14*mistNoise(windUV*5.63);
 float cloud=smoothstep(.46,.65,cloudy)*smoothstep(-.012,.15,d.y);
 color=lerp(color,float3(1.02,.965,.893),cloud*.76);
 float dl=distance(normalize(float3(-.43,.236,-1)),d);
 color+=float3(1,.68,.26)*(.22*exp(-dl*3)+.4*exp(-dl*10));
 color=lerp(color,float3(1.36,1.26,.94),1-smoothstep(.071,.075,dl));
 float dusk=s.options.y,night=s.options.z;
 float3 sunset=lerp(float3(1.0,.52,.24),float3(.365,.158,.427),smoothstep(-.03,.43,d.y));
 sunset+=float3(.78,.46,.17)*exp(-dl*5.);
 sunset=lerp(sunset,float3(1.38,1.16,.8),1.-smoothstep(.078,.079,dl));
 sunset=lerp(sunset,float3(1.15,.66,.36),cloud*.63);
 color=lerp(color,sunset,dusk);
 float3 midnight=lerp(float3(.326,.303,.547),float3(.028,.048,.149),smoothstep(-.11,.31,d.y));
 float2 st=d.xz/(abs(d.y)+.23)*80.;
 float stars=frac(sin(dot(floor(st),float2(37.1,57.7)))*838.553);
 midnight+=smoothstep(.976,1.,stars)*(1.-smoothstep(.03,.22,length(frac(st)-.5)));
 midnight+=float3(.54,.65,1.)*(.17*exp(-6.*dl)+1.-smoothstep(.058,.06,dl));
 color=lerp(color,midnight,night);
 // The sea and sky share a horizon even at the 400 m flight ceiling.
 float3 horizon=lerp(lerp(float3(.56,.811,.908),float3(1.,.583,.424),dusk),float3(.18,.192,.38),night);
 color=lerp(horizon,color,smoothstep(0.,.095,d.y));
 if(s.environment.y>.5 && s.options.x>.5){
  float w=s.options.w*.20;
  float wave=sin(7.*d.x+2.*d.z+w)+.46*cos(13.*d.z-w);
  float ribbon=abs(d.y-.29-.103*wave);
  float rays=sin(89.*d.x+54.*d.z+2.*w)*.12+.88;
  float3 tint=s.environment.x<.5?float3(.35,.66,.92):s.environment.x<1.5?float3(.19,.94,.61):float3(.98,.49,.18);
  color+=rays*tint*(.65*exp(-ribbon*17.)+.17*exp(-ribbon*6.));
 }
 return float4(float3(color),1);
}

Sample sky(Screen v) {
 float2 uv=v.uv-jitterNdc();
 float3 d=normalize(s.dir.xyz+uv.x*s.right.xyz+uv.y*s.up.xyz);
 return encode(atmosphere(d),mul(past.vp,float4(d,0)),v.p.xy);
}
Sample shade(V v) {
 float3 p=v.p;
 float3 face=cross(ddy(p),ddx(p));
 float3 normal=float3(v.surface.xyz);
 float tag=float(v.surface.w);
 float3 n=dot(normal,normal)>1.e-5 ? normalize(normal) : normalize(face);
 float3 cam=s.eye.xyz-p;
 float dist=length(cam);
 float3 look=cam/dist;
 n*=dot(look,n)<0?-1:1;
 bool scenery=v.actor<.5;
 float3 light=s.sun.xyz;
 float diffuse=dot(n,light);
 float sun=1;
 float3 sh=mul(s.shadow,float4(p+n*.024,1)).xyz;
 float2 uv=sh.xy*float2(.5,-.5)+.5;
 if(all(uv>=0.0)&&all(uv<=1.0)&&sh.z>0.0&&sh.z<1.0){
  sun=0;
  for(int i=0;i<4;i++){
   float2 off=float2((i&1)?1:-1,(i&2)?1:-1)*.00034;
   sun+=depthMap.SampleCmpLevelZero(compareSun,uv+off,sh.z-.00035)*.25;
  }
  sun=lerp(1.,sun,smoothstep(0.,.085,min(min(uv.x,uv.y),min(1.-uv.x,1.-uv.y))));
 }

#if TRACE
 // Static world casts hard sun shadows even outside the orthographic cascade.
 // Moving actors still cast into the shadow map and receive both kinds of shadow.
 if (sun>.001 && diffuse>0. && dist<195.) {
   RayDesc ray;
   ray.Origin=p+n*.026;
   ray.Direction=light;
   ray.TMin=.015;
   ray.TMax=190.;
   RayQuery<RAY_FLAG_ACCEPT_FIRST_HIT_AND_END_SEARCH | RAY_FLAG_FORCE_OPAQUE> hit;
   hit.TraceRayInline(island,RAY_FLAG_NONE,0xff,ray);
   while (hit.Proceed()) {}
   if(hit.CommittedStatus()==COMMITTED_TRIANGLE_HIT) sun=0;
 }
#endif
 float3 base=float3(v.tint.rgb);
 if(scenery && dist<83.){
   float close=1.-smoothstep(34.,83.,dist);
   float2 detail=p.xz+float2(.34,.71)*p.y;
   if(tag==4.){
     float ground=mistNoise(detail*1.25)*.6+mistNoise(detail*5.8)*.4;
     base*=1.+(ground-.5)*.23*close;
   }else if(tag==1.){
     float leaf=mistNoise(detail*4.+float2(.13,.07)*s.options.w);
     base*=1.+(leaf-.5)*.33*close;
   }else if(v.tint.w<.4) {
     float grain=mistNoise(detail*float2(3.,12.));
     base*=1.+(grain-.5)*.086*close;
   }
 }
 if(scenery && s.sun.w>.5 && dist<100.){
   float fade=1.-smoothstep(49.,100.,dist);
   if(tag==4. && v.tint.w>=0.){
     float patchTone=mistNoise(p.xz*.17+mistNoise(p.xz*.4));
     float pebble=mistNoise(p.xz*2.72);
     base*=1.+fade*((patchTone-.5)*.26+(pebble-.5)*.11);
     base+=float3(.055,.04,.012)*smoothstep(.56,.76,patchTone)*fade;
   } else if(tag==1.){
     float2 crown=p.xz+p.y*float2(.52,.91);
     float buds=mistNoise(crown*2.8);
     float eddy=mistNoise(crown*5.25+buds*.53);
     base*=.92+.17*buds;
     base+=float3(.25,.157,.035)*smoothstep(.44,.76,eddy)*fade;
   } else if(tag==8.){
     float along=abs(n.y)>.55 ? p.x : p.y;
     float around=dot(p.xz,float2(.72,.45));
     float knot=mistNoise(float2(around*3.,along*.76));
     float grain=sin(around*55.+knot*14.+sin(along*3.));
     base*=1.+fade*((knot-.5)*.27+.065*grain);
   } else if(tag==9.){
     float bed=mistNoise(p.xz*1.45);
     float seam=abs(mistNoise(p.xz*3.37+bed*.39)-.48);
     base*=.96+.108*bed;
     base+=float3(.083,.064,.05)*(1.-smoothstep(.0,.043,seam))*(1.-smoothstep(12.,30.,dist));
   }
 }
 // Project the grain onto the cliffs in world space. Bending the strata
 // with low-frequency noise keeps the snowline and cracks irregular.
 if(scenery && s.sun.w>.5 && dist<46. && (tag==4. || tag==9. || tag==12.)){
   float2 localUV=p.xz+p.y*float2(.45,.73);
   float grit=mistNoise(localUV*8.9);
   float fleck=mistNoise(localUV*17.4+grit);
   float contrast=(grit-.5)*.28+(fleck-.5)*.16;
   float speck=smoothstep(.68,.85,grit)*smoothstep(.28,.62,fleck);
   float rangeFade=1.-smoothstep(13.,46.,dist);
   base=base*(1.+contrast*rangeFade)+float3(.09,.081,.054)*speck*rangeFade;
 }
 bool underground=s.environment.x < -1.5;
 if(scenery && dist<240. && (tag==12. || (tag==4. && s.environment.x>=0. && p.y>10.))){
   float slope=1.-abs(n.y);
   float strength=(tag==12.?1.:smoothstep(10.,30.,p.y)*smoothstep(.032,.34,slope));
   float2 st=float2(p.x*.77+p.z*.57,p.y+p.z*.17-p.x*.08);
   float fold=mistNoise(st*.075)*3.3+mistNoise(st*.25)*.75;
   float2 vein=float2(st.x*.29,p.y*.57+fold);
   float chips=mistNoise(vein*.71+.67*fold);
   float coarse=mistNoise(vein*float2(1.79,3.)+chips);
   float bands=abs(sin(vein.y*2.2+chips*2.53));
   float crack=abs(chips-.54+.16*(coarse-.5));
   float relief=(coarse-.49)*.33+(chips-.5)*.54;
   relief-=(1.-smoothstep(.008,.052,crack))*.31;
   relief-=(1.-smoothstep(.02,.18,bands))*.175;
   if(s.sun.w>.5 && dist<85.){
     float grit=mistNoise(st*5.2+fold)+.47*mistNoise(st*12.7);
     relief+=(grit-.73)*.26*(1.-smoothstep(36.,85.,dist));
   }
   float3 stone=base*(1.+relief);
   stone+=float3(.11,.092,.064)*smoothstep(.53,.87,coarse)*bands;
   if(!underground){
     float snow=smoothstep(55.,74.,p.y+12.*chips-11.*slope);
     float moss=(1.-smoothstep(26.,53.,p.y))*smoothstep(.41,.73,chips)*(1.-smoothstep(.27,.66,slope));
     stone=lerp(stone,stone*float3(.55,1.09,.76),moss*.79);
     stone=lerp(stone,float3(.85,.925,1.)*(.96+.23*relief),snow*.79);
   }
   base=lerp(base,stone,strength*(1.-smoothstep(145.,240.,dist)));
 }
 float3 ambient=lerp(float3(.39,.325,.46),float3(.665,.739,.858),n.y*.5+.5);
 float3 col=base*(ambient+float3(.54,.462,.284)*max(0.0,diffuse)*sun);
 col+=float3(.037,.035,.076)*(1-sun);
 if(v.actor>.5 && dot(normal,normal)>.001){
   float spec=pow(saturate(dot(n,normalize(look+light))),29.)*sun;
   float edge=pow(1.-saturate(dot(look,n)),3.);
   col+=spec*(float3(.14,.106,.074)+base*.11);
   col+=edge*float3(.12,.14,.22)*(.65+.35*sun);
 }
 if(scenery && dist<36. && v.localY<.35){
   float2 delta=p.xz-s.player.xz;
   float radius=.59+3.6*s.environment.w+.21*s.player.y;
   col*=1.-.34*exp(-dot(delta,delta)/(radius*radius))/(1.+s.player.y*.33);
 }
 col+=pow(1-saturate(dot(n,look)),3.0)*max(0.0,diffuse+.3)*sun*float3(.12,.085,.06);
 if(p.y<.08 && length(p.xz)<11.45)col*=float3(.94,.951,.983);
 // Coordinates are attached to the rest mesh and interpolate across the skin.
 // Filter small features by pixel footprint to avoid flicker during fast turns.
 float2 tex=v.uv;
 float footprint=max(length(ddx(tex)),length(ddy(tex)));
 if(tag==7.){
   float2 st=saturate(tex/12.);
   float fan=sin(3.14159265*st.x);
   float reach=st.y-.074*fan;
   float heat=smoothstep(.43,.96,st.y)*fan;
   float sail=pow(saturate(fan),.43);
   float width=clamp(footprint/12.,.002,.036);
   float vein=abs(frac(st.x*9.+sin(st.y*8.)*.13)-.5);
   float fibers=(1.-smoothstep(.014,.022+8.*width,vein))*(1.-smoothstep(.006,.024,width));
   float diamond=abs(st.x-.5)*.77+abs(reach-.535)*1.95;
   float mark=1.-smoothstep(.007,.014+width*2.,abs(diamond-.135));
   float core=1.-smoothstep(.035,.055+width,diamond);
   float goldBand=1.-smoothstep(.003,.008+width,abs(reach-.738));
   float trim=1.-smoothstep(.009,.021+width,1.-st.y);
   float3 silk=lerp(float3(.12,.029,.18),float3(.91,.094,.148),sail*smoothstep(.05,.68,st.y));
   silk+=float3(.39,.32,.046)*heat+float3(.21,.038,.065)*fibers*st.y;
   silk+=float3(.176,.032,.175)*(1.-st.y)*sail;
   float lightThrough=.64+.21*sun+.27*abs(dot(n,light));
   col=lerp(col,silk*lightThrough,.81)+float3(.96,.48,.055)*(trim*.85+goldBand*.72);
   col+=float3(1.,.64,.18)*(mark*.79+core*1.3)*smoothstep(.28,.42,st.y);
 } else if(tag==5. || tag==6.) {
   float facing=saturate(dot(n,look));
   float rim=pow(1.-facing,3.);
   float spec=saturate(dot(n,normalize(look+light)));
   float metal=smoothstep(.46,.88,base.r)*smoothstep(.23,.56,base.g)*(1.-smoothstep(.28,.7,base.b));
   col+=metal*float3(.61,.43,.13)*(pow(spec,54.)+.3*rim+.07)*(.46+.54*sun);
   if(tag==5. && v.tint.w<.61){
     float2 tile=tex*float2(3.2,3.5);
     tile.x+=.5*floor(tile.y);
     float2 local=frac(tile)-.5;
     float scallop=local.y-.26+local.x*local.x*1.64;
     float valid=1.-smoothstep(.044,.142,footprint);
     float outline=1.-smoothstep(.018,.064+footprint,abs(scallop));
     float glint=1.-smoothstep(.01,.08+footprint,abs(scallop+.086));
     col*=1.+valid*(.092*local.y-.34*outline);
     col+=float3(.21,.056,.028)*glint*valid*(.45+.55*sun);
     col+=rim*float3(.30,.103,.055)+pow(spec,16.)*float3(.12,.034,.037)*sun;
   } else if(tag==6. && v.tint.w<.72) {
     float weave=sin(91.*tex.x+47.*tex.y)*sin(99.*tex.y-36.*tex.x);
     col*=1.+.077*weave*(1.-smoothstep(.012,.037,footprint));
     col+=float3(.19,.16,.13)*rim*(.75+.25*sun);
   }
 }
 float dusk=s.options.y,night=s.options.z,clock=s.options.w;
 col=lerp(col,col*float3(1.14,.72,.61)+float3(.065,.012,.07),dusk);
 float lamp=1.-smoothstep(0.,8.,distance(s.player.xz,p.xz));
 col=lerp(col,col*float3(.28,.37,.62)+float3(.062,.048,.11)+lamp*base*.36,night);
 float k=v.tint.a;
 if (k<-.5){
   float2 p2=p.xz;
   float waves=sin(3.7*p.x+clock*1.6+sin(p.z*2.4))*.55+cos(2.9*p.z-clock*2.3)*.42;
   float ripple=mistNoise(p2*1.72+float2(clock*.56,clock*-.65));
   float detail=mistNoise(p2*4.15+float2(-clock*.52,clock*.68));
   float3 waterN=normalize(float3(.128*waves+.14*(detail-.5),1.,(ripple-.5)*.34));
   float reflection=pow(1.-saturate(dot(waterN,look)),3.);
   float glint=pow(saturate(dot(waterN,normalize(light+look))),83.);
   col=lerp(base*.74,float3(.72,.944,1.),.18+.17*waves+reflection*.62);
   col+=float3(1.,.91,.68)*glint*1.5+smoothstep(.78,.96,ripple)*.27;
   float caustic=abs(ripple+detail*.38-.689);
   col+=float3(.058,.13,.16)*(1.-smoothstep(.016,.067,caustic))*(1.-smoothstep(28.,68.,dist));
   col+=float3(.034,.147,.21)*reflection;
   if(base.r>.87)col=base*(1.03+.28*waves);
   if(tag==11.){
     float depth=1.-saturate(float(v.tint.g));
     float swell=mistNoise(p2*.12+float2(clock*.15,-clock*.09));
     float sheet=smoothstep(.16,.94,depth+.075*(swell-.5));
     float3 sea=lerp(float3(.045,.82,.76),float3(.012,.165,.375),sheet);
     float wake=abs(sin(27.*depth+clock*2.1+swell*3.5));
     float foam=(1.-smoothstep(.06,.38,depth))*(1.-smoothstep(.20,.50,wake));
     float sunpath=pow(saturate(dot(waterN,normalize(look+light))),76.);
     sea+=float3(.128,.31,.38)*reflection+float3(.03,.086,.099)*(swell+ripple-.95);
     float band=1.-smoothstep(49.,265.,dist);
     float swell2=mistNoise(p2*.028+clock*.042);
     float3 wideSea=lerp(float3(.061,.29,.56),float3(.059,.517,.666),swell2);
     sea=lerp(wideSea,sea,max(band,1.-sheet));
     sea+=(float3(.95,.81,.54)*sunpath+.05*waves)*band;
     col=lerp(sea,float3(.88,1.,1.),foam*.88+smoothstep(.85,.98,ripple)*.26*band);
     col=lerp(col,col*float3(.68,.45,.64)+float3(.23,.07,.08),dusk);
     col=lerp(col,col*float3(.22,.35,.58)+float3(.018,.046,.115),night);
   }
 }
 if(s.options.x>.5){
   float rim=pow(1-saturate(dot(n,look)),3.)*max(0.,diffuse+.18)*sun;
   col+=float3(.28,.16,.079)*rim;
   col+=base*float3(.078,.044,.011)*sun;
   col+=float3(.018,.036,.084)*(1.-sun);
   if(k<-.5){col+=float3(.04,.19,.23)*pow(max(0.,1.-abs(dot(n,look))),2.); }
   float skyShade=sin(p.x*.21+.31*clock)+cos(p.z*.22+.24*clock);
   if(k==0. && v.localY<.45)col*=.97+.032*skyShade;
 }
 if(s.player.w<1.5){
   float3 toForge=p-float3(5.78,1.92,-7.25);
   float3 toCrystal=p-float3(-5.8,2.44,-7.05);
   float heat=1.+.12*sin(clock*9.)+.05*cos(clock*15.);
   col+=float3(.98,.29,.028)*heat*max(.25,dot(n,normalize(-toForge)))/(1.+dot(toForge,toForge)*.235);
   col+=float3(.1,.45,.64)*(.92+.2*sin(clock*2.))*max(.29,dot(n,normalize(-toCrystal)))/(1.+dot(toCrystal,toCrystal)*.24);
   float radius=length(p.xz);
   float gallery=smoothstep(19.,25.,radius)*(1.-smoothstep(40.,45.,radius));
   float3 torch=float3(.99,.53,.18);
   col+=gallery*(1.-sun)*torch*(.025+.18*lamp*heat);
 }
 // The geode has its own indirect light, independent of the outdoor sky.
 if(underground){
   float3 q=p+float3(432.,0.,278.);
   float3 core=q-float3(-55.,17.,0.);
   float3 pool=float3(q.x*.58,q.y-1.,abs(q.z)-41.);
   float pulse=.93+.07*sin(clock*1.71);
   float3 fill=float3(.12,.86,.72)*pulse/(1.+dot(core,core)*.0016);
   fill+=float3(.056,.42,.98)/(1.+dot(pool,pool)*.0034);
   fill+=float3(.29,.071,.57)*smoothstep(17.,70.,abs(q.z));
   float facing=.6+.4*abs(dot(n,normalize(float3(.36,.85,.6))));
   float nearLamp=1./(1.+dot(p.xz-s.player.xz,p.xz-s.player.xz)*.014);
   float3 wall=base*(float3(.34,.49,.71)+fill*2.15)*facing+fill*.19;
   wall+=nearLamp*(float3(.026,.043,.065)+base*.53);
   wall+=float3(.035,.16,.155)*pow(1.-abs(dot(n,look)),4.)*saturate(n.y+.14);
   if(scenery)col=wall;
   else col=col*.82+base*fill*.54+float3(.035,.08,.1);
 }
 if(tag==13.){
   // Interpolate local UVs along the stream instead of rotating world
   // coordinates at each bend, which stretches ripples on distant shores.
   float2 q=underground?p.xz:float2((float(v.tint.r)-.5)*16.,float(v.tint.g)*384.);
   float speed=underground?.59:3.1;
   float2 drift=float2(q.x,q.y-clock*speed);
   float wave=mistNoise(drift*float2(.68,.31));
   float foam=mistNoise(drift*float2(1.73,.82)+wave);
   float bubbles=mistNoise(drift*3.82+wave*1.37);
   foam+=.33*(bubbles-.5);
   float silk=sin(q.y*4.36-4.*clock+wave*7.+sin(q.x*2.54));
   float edge=smoothstep(.47,1.,float(v.tint.b));
   float3 aqua=underground?float3(.024,.12,.27):float3(.027,.34,.51);
   float3 lightWater=underground?float3(.021,.81,.72):float3(.058,.84,.81);
   float ripple=saturate(.2+.3*wave+.45*edge+.095*silk);
   float rapids=underground?0.:smoothstep(.03,.4,1.-abs(n.y));
   float white=smoothstep(.55,.83,foam+edge*.15+.09*rapids)*(.16+.73*edge+.26*rapids);
   float3 wn=normalize(n+float3(.13*(wave-.5),0.,.069*silk));
   float fresnel=pow(1.-saturate(dot(wn,look)),3.);
   float shine=pow(saturate(dot(wn,normalize(light+look))),81.);
   col=lerp(aqua,lightWater,ripple)+float3(.27,.48,.67)*fresnel;
   col+=float3(1.,.92,.68)*(shine+.28*smoothstep(.956,1.,silk)*foam);
   if(underground){
     float reflection=abs(sin(.13*p.x+.12*p.z+.28*silk+wave));
     col+=float3(.033,.39,.35)*reflection*reflection;
   }else col*=float3(1.,.98,.93)*(.72+.28*sun)*(1.-.57*night);
   col=lerp(col,float3(.75,.99,1.),white*.89);
 }
 if(tag==15.){
   float streak=mistNoise(float2((p.x+.56*p.z)*2.3,p.y*.074+clock*1.72));
   float spray=mistNoise(float2((p.x-.26*p.z)*.8,p.y*.19+clock*2.6));
   float filament=mistNoise(float2(p.x*8.1+spray,p.y*.65+clock*8.9));
   float veil=smoothstep(.28,.82,streak+.19*(filament-.5));
   float crash=(1.-smoothstep(0.,8.,p.y))*(.28+.38*spray);
   col=lerp(float3(.036,.24,.54),float3(.58,.94,.97),saturate(.09+.5*veil+.39*spray+.22*filament+crash));
 }
 if(tag==14.){
   float2 q=float2(p.x+.61*p.z,p.y-.23*p.z);
   float cut=mistNoise(q*.29)+mistNoise(q*2.7)*.16;
   float seam=1.-smoothstep(.01,.046,abs(cut-.57));
   float rim=pow(1.-saturate(dot(look,n)),2.);
   float shine=pow(saturate(dot(n,normalize(look+float3(.18,.83,-.49)))),18.);
   float band=.5+.5*sin(p.y*.31+clock*.85+.8*cut);
   col=base*(.64+.43*band+.42*cut+.38*abs(n.z));
   col+=float3(.42,.74,.98)*(.36*rim+.16*seam+shine*.67);
 }
 if(s.fireSource.w>0. && k<1.){
   float3 ray=s.fireTarget.xyz-s.fireSource.xyz;
   float along=saturate(dot(p-s.fireSource.xyz,ray)/dot(ray,ray))*s.fireTarget.w;
   float3 toward=s.fireSource.xyz+along*ray-p;
   float lightPower=s.fireSource.w*(1.+.14*sin(32.*clock+along*11.));
   float intensity=lightPower*(.18+.85*saturate(dot(n,toward*rsqrt(.001+dot(toward,toward)))));
   col+=float3(1.5,.33,.06)*intensity/(1.+.085*dot(toward,toward));
 }
 if(s.spellLight.w>.001)col+=flashLight(s.spellLight,p,n);
 if(s.impactLight.w>.001)col+=flashLight(s.impactLight,p,n);
 if(k>0)col=lerp(col,base*(1.+max(k-.6,0.)*.91),min(1.,k));
 float hazeRate=s.environment.x>=0.? (s.options.x>.5?.007:.0085):.014;
 if(s.environment.x>=0.) {
   float aerial=smoothstep(8.,360.,s.player.y);
   hazeRate=lerp(hazeRate*.67,.00089,aerial);
   if(tag==11.) hazeRate=min(hazeRate,.0013);
 }
 float fog=1.-exp(-pow(max(0.,dist-24.)*hazeRate,1.35));
 fog=max(fog,saturate((-p.y-3.)*.061));
 float3 haze=lerp(float3(1,.873,.762),float3(.562,.81,.884),smoothstep(-8.,9.,p.y));
 if(s.environment.x>.5)haze=s.environment.x>1.5?float3(1.,.59,.35):float3(.45,.88,.99);
 haze=lerp(haze,float3(1.,.521,.43),dusk);haze=lerp(haze,float3(.18,.192,.38),night);
 if(s.player.w>2.5){
   haze=s.player.w<3.5 ? float3(.36,.76,.95):s.player.w<4.5 ? float3(.98,.59,.74):float3(.94,.34,.16);
   if(s.player.w>5.5)haze=s.player.w<6.5?float3(1.,.68,.34):s.player.w<7.5?float3(.55,.24,.87):float3(.37,.95,.93);
   col*=.85+.27*haze;
 }else if(s.player.w>1.5)haze=float3(.43,.132,.39);
 if(underground){
   haze=float3(.026,.064,.155)+float3(.04,.119,.127)*smoothstep(0.,75.,p.y);
   fog=1.-exp(-max(0.,dist-27.)*.0057);
 }
 col=lerp(col,haze,fog*.94);
 if(tag==11.){
    float3 horizon=lerp(lerp(float3(.56,.811,.908),float3(1.,.583,.424),dusk),float3(.18,.192,.38),night);
    col=lerp(col,horizon,smoothstep(720.,2100.,dist));
 }

 return encode(float4(col,1),v.oldClip,v.pos.xy);
}
float3 readScene(float2 uv) {
 float3 c=source.Sample(linearClamp,uv).rgb;
 return encoding.x>0 ? pow(max(c,0.),1./2.2) : c;
}
float2 screenUV(Screen v) { return v.uv*float2(.5,-.5)+.5; }
float4 highlights(Screen v):SV_Target {
 float2 uv=screenUV(v);
 float3 result=0;
 for(int i=0;i<4;i++){
   float2 off=float2((i&1)?1:-1,(i&2)?1:-1)*control;
   float3 c=readScene(uv+off);
   float bright=max(c.r,max(c.g,c.b));
   result+=c*smoothstep(.92,1.55,bright)*min(1.5,max(0.,bright-.88));
 }
 return float4(result*.25,1);
}
float4 blur(Screen v):SV_Target {
 float2 uv=screenUV(v);
 float3 c=source.Sample(linearClamp,uv).rgb*.227027;
 for(int i=-1;i<=1;i+=2) {
    c+=source.Sample(linearClamp,uv+control*(i*1.384615)).rgb*.316216;
    c+=source.Sample(linearClamp,uv+control*(i*3.230769)).rgb*.070270;
 }
 return float4(c,1);
}
float4 post(Screen v):SV_Target {
 float2 uv=screenUV(v);
 float3 col=readScene(uv);
 bool vibrant=s.options.x>.5;
 col+=bloom.Sample(linearClamp,uv).rgb*(vibrant ? .55:.30);
 float gray=dot(col,float3(.242,.666,.092));
 float vivid=vibrant ? 1.26 : 1.02;
 col=lerp(gray.xxx,col,vivid);
 col=col*float3(1.044,1.025,1.037)+float3(.004,.006,.019);
 col*=1.-float(dot(v.uv,v.uv))*.066;
 col=(col-.46)*1.072+.472;
 // A soft highlight shoulder preserves color in sunlit cloth, gold and flame.
 float3 hot=max(col-.76,0.);
 col=min(col,.76)+hot/(1.+hot*3.64);
 return float4(col,1);
}
