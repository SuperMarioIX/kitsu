param([switch]$PrepareOnly, [string]$ShaderCompiler)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$ProgressPreference = 'SilentlyContinue'
$cache = Join-Path $PSScriptRoot '.build'
$tag = 'v310.9.16'
$sdk = Join-Path $cache "DLSS-$tag"
New-Item -ItemType Directory -Force -Path $sdk | Out-Null
if (-not $PrepareOnly) {
    if (-not (Get-Command cl.exe -ErrorAction SilentlyContinue)) { throw 'Run Build and play.cmd from the extracted folder.' }
    if (-not (Get-Command swiftc.exe -ErrorAction SilentlyContinue)) { throw 'Install Swift for Windows x64 first. See README.md.' }
    if ((& swiftc.exe -print-target-info | ConvertFrom-Json).target.triple -notmatch '^x86_64-.*windows') {
        throw 'Install the x86_64 Swift toolchain and use an x64 developer shell.'
    }
}
if (-not $ShaderCompiler) {
    $ShaderCompiler = (Get-Command dxc.exe -ErrorAction SilentlyContinue).Source
    if (-not $ShaderCompiler -and $env:WindowsSdkDir) {
        $ShaderCompiler = Get-ChildItem "$env:WindowsSdkDir\bin\*\x64\dxc.exe" | Sort-Object FullName -Descending |
            Select-Object -First 1 -ExpandProperty FullName
    }
}
if (-not $ShaderCompiler) { throw 'Install Windows 11 SDK 22621 or later for dxc.exe.' }

Write-Host 'Preparing NVIDIA DLSS Super Resolution SDK' $tag
Write-Host 'NVIDIA SDK license https://github.com/NVIDIA/DLSS/blob/v310.9.16/LICENSE.txt'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
foreach ($line in (Get-Content -LiteralPath 'ngx.sha256')) {
    if (-not $line) { continue }
    $path, $expected = $line -split ' ', 2
    $target = Join-Path $sdk $path
    if ((Test-Path -LiteralPath $target) -and ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -eq $expected)) { continue }
    New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
    Write-Host '  Downloading' $path
    $url = "https://raw.githubusercontent.com/NVIDIA/DLSS/$tag/$path"
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile "$target.part"
    if ((Get-FileHash -LiteralPath "$target.part" -Algorithm SHA256).Hash -ne $expected) {
        throw "Unexpected SHA256 for $path. Stopping before compilation."
    }
    Move-Item -LiteralPath "$target.part" -Destination $target -Force
}

Write-Host 'Compiling DirectX shaders'
foreach ($name in 'screen','geom','shadow','sky','shade','highlights','blur','post','rayShade') {
    $entry = $name
    $profile = 'ps_6_0'
    $flags = @()
    if ($name -in 'screen','geom','shadow') { $profile = 'vs_6_0' }
    if ($name -eq 'rayShade') { $entry='shade'; $profile='ps_6_5'; $flags=@('-DTRACE=1') }
    & $ShaderCompiler -HV 2021 -Ges -WX -E $entry -T $profile @flags -Fo "Data/$name.dxil" Kitsu.hlsl
    if ($LASTEXITCODE -ne 0) { throw "Could not compile $name" }
}
if ($PrepareOnly) { return }
Write-Host 'Compiling the DirectX 12 host'
& cl.exe /nologo /utf-8 /std:c++17 /EHsc /O2 /MD /c /I "$sdk/include" Windows.cpp /Fo.build/Windows.obj
if ($LASTEXITCODE -ne 0) { throw 'Windows host compilation failed.' }
Write-Host 'Compiling the game and linking Kitsu.exe. This can take a few minutes.'
$files = @(Get-ChildItem -LiteralPath 'Game' -Filter '*.swift' | ForEach-Object { "Game/$($_.Name)" })
$libs = @('user32','gdi32','ole32','shell32','advapi32','uuid','d3d12','dxgi','dxguid','d3d11',
          'd2d1','dwrite','xaudio2','wintrust','crypt32','shlwapi','version')
$link = @('-Xlinker',"$sdk/lib/Windows_x86_64/x64/nvsdk_ngx_d.lib")
foreach ($lib in $libs) { $link += @('-Xlinker',"$lib.lib") }
& swiftc.exe -swift-version 5 -module-name Kitsu -D KITSU_PC -I . -O -whole-module-optimization @files Math.swift DirectCanvas.swift main.swift .build/Windows.obj @link -o Kitsu.exe
if ($LASTEXITCODE -ne 0) { throw 'Kitsu compilation failed.' }
Copy-Item -LiteralPath "$sdk/lib/Windows_x86_64/rel/nvngx_dlss.dll" -Destination . -Force
Write-Host 'Ready. Use Play.cmd for future launches.'
