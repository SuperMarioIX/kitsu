"""Make a standalone Windows source distribution from Kitsu's Swift sources on macOS."""
from pathlib import Path
import shutil, subprocess, sys, os, zipfile
os.chdir(Path(__file__).resolve().parent.parent)
out = Path('.build/pc/Kitsu-Windows')
game = out/'Game'
game.mkdir(exist_ok=True,parents=True)
for p in game.glob('*.swift'):
    p.unlink()
for p in Path('Sources').glob('*.swift'):
    name=p.stem
    if name in ('main','Audio','LandscapeBuffer','Verify'): continue
    s=p.read_text()
    # Remove only platform adapters. Keep gameplay, procedural art, camera, HUD and hit tests.
    if name=='Renderer':
        s='import Foundation\n'+s[s.index('func look('):s.index('func resource(')]
    if name=='HUD':
        s=s.replace('final class Overlay: NSView {','final class Overlay {\n  var bounds = Rect.zero')
        s=s[:s.index('  override func hitTest')] + s[s.index('  func action('):]
    if name=='Canvas':
        s='import Foundation\n'+s[s.index('let ink ='):s.index('func ns(')]+'extension Canvas {\n'+s[s.index('  func star('):]
    if name=='Cartography':
        s=s[:s.index('extension Canvas {')]+s[s.index('extension HUD'): ]
    if name=='Pages':
        size='(s as NSString).size(withAttributes: [.font: NSFont(name: medium, size: size)!]).width'
        assert size in s
        s=s.replace(size,'Canvas.label(s, size, col, medium).1.width')
    s=s.replace('import AppKit','import Foundation').replace('import simd','import Foundation')
    s=s.replace('import Foundation\nimport Foundation','import Foundation')
    (game/p.name).write_text(s.replace('CGSize','PanelSize').replace('CGFloat(','D('))
host_files = []
for p in Path('PC').iterdir():
    if p.suffix in ['.h','.cpp','.swift','.hlsl','.modulemap','.cmd','.ps1','.sha256','.md'] and p.name!='Assets.swift':
        host_files.append(out/p.name)
        shutil.copy2(p,out/p.name)
if '--assets' in sys.argv:
    assets=out/'Data'
    assets.mkdir(exist_ok=True)
    shutil.copy2('Resources/Kitsu.wav',assets)
    cmd=['xcrun','swiftc','-swift-version','5','-parse-as-library']
    cmd+=list(map(str,sorted(p for p in Path('Sources').glob('*.swift') if p.stem not in ('main','Verify'))))
    subprocess.run(cmd+['PC/Assets.swift','-o','.build/pc/assets'],check=True)
    subprocess.run(['.build/pc/assets',assets],check=True)
if '--zip' in sys.argv:
    # Only package sources and the exported assets, never local progress or SDK caches.
    data = out/'Data'
    payload = host_files + list(game.glob('*.swift')) + [data/'Kitsu.wav']
    payload += [data/f'fx{i}.wav' for i in range(14)]
    payload += [data/f'map{i}.bgra' for i in range(4)]
    path = Path('Kitsu-Windows.zip')
    with zipfile.ZipFile(path.with_suffix('.tmp'), 'w', zipfile.ZIP_DEFLATED) as archive:
        for p in sorted(payload):
            archive.write(p, p.relative_to(out.parent))
    path.with_suffix('.tmp').replace(path)
    print(path.resolve())
