"""Export a self-contained Xcode project. No account details or provisioned profiles travel with it."""
from pathlib import Path
import os, plistlib, shutil, subprocess, json, zipfile
os.chdir(Path(__file__).resolve().parents[1])
out = Path('.build/mobile/Kitsu-iOS')
src = out/'Game'
src.mkdir(parents=True,exist_ok=True)
for p in src.glob('*.swift'): p.unlink()
for p in sorted(Path('Sources').glob('*.swift')):
    if p.stem in ['main','Verify']: continue
    s=p.read_text().replace('import AppKit','import UIKit')
    if p.stem=='HUD':
        s=s.replace('final class Overlay: NSView {','final class Overlay {\n  var bounds = Rect.zero')
        s=s[:s.index('  override func hitTest')]+s[s.index('  func action('):]
    if p.stem=='Canvas':
        s=s.replace('NSColor','UIColor').replace('srgbRed:', 'red:')
        s=s[:s.index('  NSGraphicsContext.save')]+'  UIGraphicsPushContext(c)\n  f(c)\n  UIGraphicsPopContext()\n  return c.makeImage()!\n}\n'+s[s.index('struct Canvas {'):]
        s=s.replace('      c.scaleBy(x: 1, y: -1)\n      str.draw','      str.draw')
    if p.stem=='Renderer':
        s=s.replace('recent.count > 3','recent.count > 1')
    (src/p.name).write_text(s.replace('NSFont','UIFont'))
for p in ['Mobile/Touch.swift','Mobile/iOS/App.swift']: shutil.copy2(p,src)
for p in Path('Resources').glob('Kitsu.*'): shutil.copy2(p,out)
cfg=dict(CFBundleName='Kitsu',CFBundleExecutable='$(EXECUTABLE_NAME)',CFBundlePackageType='APPL',
    CFBundleIdentifier='$(PRODUCT_BUNDLE_IDENTIFIER)',CFBundleVersion='121',CFBundleShortVersionString='12.1',
    LSRequiresIPhoneOS=True,UILaunchScreen={},UIRequiresFullScreen=True,UIFileSharingEnabled=True,
    LSSupportsOpeningDocumentsInPlace=True,UIRequiredDeviceCapabilities=['metal','arm64'],
    UIApplicationSceneManifest=dict(UIApplicationSupportsMultipleScenes=False),
    UISupportedInterfaceOrientations=['UIInterfaceOrientationLandscapeLeft','UIInterfaceOrientationLandscapeRight'])
(out/'Info.plist').write_bytes(plistlib.dumps(cfg))
icon=out/'Art.xcassets'/'AppIcon.appiconset'
icon.mkdir(parents=True,exist_ok=True)
meta={'info':{'author':'xcode','version':1}}
(icon.parent/'Contents.json').write_text(json.dumps(meta))
meta['images']=[dict(filename='Kitsu.png',idiom='universal',platform='ios',size='1024x1024')]
(icon/'Contents.json').write_text(json.dumps(meta))
subprocess.run(['../Kitsu.app/Contents/MacOS/Kitsu','--icon',str(icon/'Kitsu.png')],check=True)
files=[('Game/'+p.name,'sourcecode.swift') for p in sorted(src.glob('*.swift'))]
n=len(files)
files += [('Kitsu.metal','text'),('Kitsu.wav','audio.wav'),('Art.xcassets','folder.assetcatalog')]
def uid(i):return '%024X'%i
def ids(a):return '('+','.join(uid(i) for i in a)+')'
lines=[]
def obj(i,kind,**kw):
    props=' '.join(f'{k} = {v};' for k,v in kw.items())
    lines.append(f'{uid(i)} = {{isa = {kind}; {props} }};')
for j,(path,t) in enumerate(files):
    obj(100+j,'PBXFileReference',lastKnownFileType=t,path='"'+path+'"',sourceTree='"<group>"')
    obj(300+j,'PBXBuildFile',fileRef=uid(100+j))
obj(1,'PBXProject',buildConfigurationList=uid(10),compatibilityVersion='"Xcode 14.0"',developmentRegion='en',
    knownRegions='(en,Base)',mainGroup=uid(2),projectDirPath='""',projectRoot='""',targets=ids([4]))
obj(2,'PBXGroup',children=ids([3]+list(range(100,100+len(files)))),sourceTree='"<group>"')
obj(3,'PBXFileReference',explicitFileType='wrapper.application',path='Kitsu.app',sourceTree='BUILT_PRODUCTS_DIR')
obj(4,'PBXNativeTarget',buildConfigurationList=uid(11),buildPhases=ids([5,6]),buildRules='()',dependencies='()',name='Kitsu',
    productName='Kitsu',productReference=uid(3),productType='"com.apple.product-type.application"')
for i,kind,first,last in [(5,'Sources',0,n),(6,'Resources',n,len(files))]:
    obj(i,'PBX'+kind+'BuildPhase',buildActionMask='2147483647',files=ids(range(300+first,300+last)),runOnlyForDeploymentPostprocessing=0)
for off in range(2):
    obj(10+off,'XCConfigurationList',buildConfigurations=ids([12+off*2,13+off*2]),defaultConfigurationIsVisible=0,defaultConfigurationName='Release')
    for j,name in enumerate(['Debug','Release']):
        settings='SDKROOT = iphoneos; IPHONEOS_DEPLOYMENT_TARGET = 16.0; SWIFT_VERSION = 5.0; CLANG_ENABLE_MODULES = YES;'
        if off:
            settings='''ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon; CODE_SIGN_STYLE = Automatic;
            PRODUCT_NAME = Kitsu; PRODUCT_BUNDLE_IDENTIFIER = ro.kitsu.arena.mobile; INFOPLIST_FILE = Info.plist;
            TARGETED_DEVICE_FAMILY = "1,2"; SWIFT_ACTIVE_COMPILATION_CONDITIONS = KITSU_TOUCH;
            SWIFT_OPTIMIZATION_LEVEL = "-O"; SWIFT_COMPILATION_MODE = wholemodule; SUPPORTS_MACCATALYST = NO;'''
        obj(12+off*2+j,'XCBuildConfiguration',buildSettings='{ '+settings+' }',name=name)
project=out/'Kitsu.xcodeproj'
project.mkdir(exist_ok=True)
pbx=project/'project.pbxproj'
pbx.write_text('// !$*UTF8*$!\n{archiveVersion = 1; classes = {}; objectVersion = 56; objects = {\n'+'\n'.join(lines)+'\n}; rootObject = '+uid(1)+'; }')
with zipfile.ZipFile('Kitsu-iOS.zip','w',zipfile.ZIP_DEFLATED) as z:
    for f in [pbx,out/'Info.plist']+[out/p for p,t in files if (out/p).is_file()]+list(icon.parent.rglob('*')):
        if f.is_file(): z.write(f,f.relative_to(out.parent))
