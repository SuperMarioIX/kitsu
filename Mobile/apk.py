"""Make a sideloadable ARM64 development APK, signed with a private local test key."""
from pathlib import Path
import os, re, subprocess, shutil, zipfile
from os import environ as env
os.chdir(Path(__file__).resolve().parents[1])
work=Path('.build/mobile/apk')
if work.exists():shutil.rmtree(work)
work.mkdir(parents=True)
tools=Path(env['buildtools'])
jar=env['androidjar']
src=Path('Mobile/Android')
ndk=Path(env['ndkbin'])
sdk=Path(env['sdkroot'])/'swift-resources/usr/lib/swift-aarch64/android'
def run(*args):subprocess.run(list(map(str,args)),check=True)
res=work/'res/drawable-nodpi'
res.mkdir(parents=True)
run('../Kitsu.app/Contents/MacOS/Kitsu','--icon',res/'kitsu.png')
run('sips','-Z','256',res/'kitsu.png','--out',res/'kitsu.png')
run(tools/'aapt2','compile','--dir',work/'res','-o',work/'res.zip')
run(tools/'aapt2','link','-I',jar,'--manifest',src/'AndroidManifest.xml','-o',work/'base.apk',work/'res.zip')
classes=work/'class'
run('javac','--release','11','-classpath',jar,'-d',classes,src/'Game.java')
run(tools/'d8','--min-api','26','--lib',jar,'--output',work,*sorted(classes.rglob('*.class')))
lib=work/'lib/arm64-v8a'
lib.mkdir(parents=True)
package=Path('.build/mobile/android/.build')
engine=next(package.rglob('libKitsu.so'))
system=set((ndk.parent/'sysroot/usr/lib/aarch64-linux-android/26').glob('*.so'))
system={p.name for p in system}
def copy(p):
    dest=lib/p.name
    if dest.exists(): return
    run(ndk/'llvm-strip','--strip-unneeded',p,'-o',dest)
    deps=subprocess.check_output([ndk/'llvm-readelf','--dynamic',dest],text=True)
    for name in re.findall(r'NEEDED.*?\[(.*?)\]',deps):
        if name in system: continue
        if name=='libc++_shared.so':copy(ndk.parent/'sysroot/usr/lib/aarch64-linux-android'/name)
        elif (sdk/name).is_file():copy(sdk/name)
        else:raise RuntimeError('Missing Android library '+name)
copy(engine)
symbols=subprocess.check_output([ndk/'llvm-nm','-D',lib/'libKitsu.so'],text=True)
for method in ['start','insets','resize','frame','touch','suspend','goBack']:
    assert 'Java_ro_kitsu_arena_mobile_Game_'+method in symbols
assets=Path('.build/pc/Kitsu-Windows/Data')
with zipfile.ZipFile(work/'base.apk','a',compression=zipfile.ZIP_DEFLATED) as z:
    z.write(work/'classes.dex','classes.dex')
    for so in sorted(lib.glob('*.so')): z.write(so,so.relative_to(work))
    for f in ['Kitsu.wav']+[f'fx{i}.wav' for i in range(14)]:z.write(assets/f,'assets/'+f,zipfile.ZIP_STORED)
    for i in range(4):z.write(assets/f'map{i}.bgra',f'assets/map{i}.bgra')
run(tools/'zipalign','-p','-f','4',work/'base.apk',work/'unsigned.apk')
key=Path('.build/mobile/kitsu-debug.jks')
if not key.exists():
    run('keytool','-genkeypair','-noprompt','-keystore',key,'-alias','kitsu','-keyalg','RSA','-keysize','3072',
        '-validity','10000','-dname','CN=Kitsu Local Android','-storepass','android','-keypass','android')
    key.chmod(0o600)
run(tools/'apksigner','sign','--ks',key,'--ks-pass','pass:android','--v4-signing-enabled','false',
    '--out',work/'Kitsu.apk',work/'unsigned.apk')
run(tools/'apksigner','verify','--verbose',work/'Kitsu.apk')
(work/'Kitsu.apk').replace('Kitsu-Android.apk')
