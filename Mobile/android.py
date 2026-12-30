"""Reuse the portable PC game and Canvas. Translate only the shared terrain shader math."""
from pathlib import Path
import os,subprocess,shutil,sys
os.chdir(Path(__file__).resolve().parents[1])
base=Path('.build/mobile/android')
src=Path('Mobile/Android')
pc=Path('.build/pc/Kitsu-Windows')
game=base/'Game'
host=base/'Host'
inc=host/'include'
inc.mkdir(exist_ok=True,parents=True)
game.mkdir(exist_ok=True,parents=True)
subprocess.run([sys.executable,'PC/export.py']+([] if (pc/'Data/fx13.wav').exists() else ['--assets']),check=True)
def write(p,s):
    if not p.exists() or p.read_text()!=s: p.write_text(s)
files=list((pc/'Game').glob('*.swift'))+[pc/'DirectCanvas.swift',pc/'Math.swift',Path('Mobile/Touch.swift'),src/'Engine.swift',src/'SaveImport.swift']
for old in game.glob('*.swift'):
    if old.name not in (f.name for f in files): old.unlink()
for f in files: write(game/f.name,'import Android\n'+f.read_text())
for f in ['Native.h','module.modulemap']:write(inc/f,(pc/f).read_text())
write(base/'Package.swift',(src/'Package.swift').read_text())
write(host/'Host.cpp',(src/'Host.cpp').read_text())
metal=Path('Resources/Kitsu.metal').read_text()
terrain=metal[metal.index('float peak('):metal.index('float hash21(')]+metal[metal.index('float3 wind('):metal.index('float3 flashLight(')]
clip=metal[metal.index(' if(!body'):metal.index(' return {s.vp*')]
def glsl(s):
    return (s.replace('float2','vec2').replace('float3','vec3').replace('float4','vec4')
        .replace(', constant Scene& s','').replace(',constant Scene& s','').replace(',s)',')').replace('atan2(','atan(')
        .replace('(d-20)/34','(d-20.)/34.').replace('layer==0','!dynamicMesh'))
code=''
for n in ['ground.vert','ground.frag','sky.frag']:
    shader=(src/n).read_text().replace('// TERRAIN',glsl(terrain)).replace('// OCCLUSION',glsl(clip))
    if n=='ground.vert':
        # Specialize the terrain shader so static vertices need no elevation calculation.
        actors=shader.replace('#version 300 es', '#version 300 es\n#define ACTOR_PASS')
        code+='static const char* actor_vert=R"glsl('+actors+')glsl";\n'
    code+='static const char* '+n.replace('.','_')+'=R"glsl('+shader+')glsl";\n'
write(host/'Shaders.h',code)
