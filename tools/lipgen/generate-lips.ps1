# Generates Aria's lip-sync files (.ffxanim) next to her .wem voice files, the
# way the Creation Kit does it: decode each .wem to .wav, run LipGenerator with
# the line's text to make an .animset, then compile all of them with FaceFX's
# ffxc against the StarfieldHumanFemale actor.
#
# Needs the Creation Kit (Tools\LipGenerator, Tools\FaceFX), the .NET 10 SDK
# (or a later SDK with the .NET 10 runtime) and vgmstream-cli (decodes Wwise .wem). Run it again after adding or changing
# voiced lines, then run build.sh.
#
# Usage (PowerShell 7): .\tools\lipgen\generate-lips.ps1 -Vgmstream <vgmstream-cli.exe> [-GameDir <Starfield folder>] [-Only <wem names>]
# -Only (1.2.5) makes lip files for the named .wem files only (for example -Only 00f0ec3e) and leaves the others as they are.

param(
    [Parameter(Mandatory)] [string]$Vgmstream,
    [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Starfield',
    [string[]]$Only = @()
)

$ErrorActionPreference = 'Stop'

$Name = 'AstroneerReloaded'
$Root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$VoiceDir = Join-Path $Root "sound\voice\$Name.esm\NPCFAria"
$Work = Join-Path $Root 'out\lipgen'
$Tools = Join-Path $GameDir 'Tools'
$LipGenerator = Join-Path $Tools 'LipGenerator\LipGenerator.exe'
$Ffxc = Join-Path $Tools 'FaceFX\ffxc.exe'
$Actor = Join-Path $Tools 'FaceFX\StarfieldHumanFemale.facefx'
$Analysis = Join-Path $Tools 'FaceFX\GenesisDefault.facefx'

foreach ($tool in $Vgmstream, $LipGenerator, $Ffxc, $Actor, $Analysis) {
    if (-not (Test-Path $tool)) { throw "Not found: $tool" }
}
if (Test-Path $Work) { Remove-Item $Work -Recurse -Force }
New-Item -ItemType Directory $Work | Out-Null

# Voiced lines from the plugin: "<wem name><TAB><text>".
$lines = dotnet run --project (Join-Path $PSScriptRoot 'lipgen.csproj') -- (Join-Path $Root "records\$Name.esm") (Join-Path $GameDir 'Data')
if ($LASTEXITCODE -ne 0) { throw "lipgen failed ($LASTEXITCODE)" }

$wems = @{}
Get-ChildItem $VoiceDir -Filter *.wem | ForEach-Object { $wems[$_.BaseName.ToLower()] = $_.BaseName }

$animsets = @()
$missing = @()
$onlyKeys = @($Only | ForEach-Object { $_.ToLower() })
foreach ($line in $lines) {
    $key, $text = $line -split "`t", 2
    if ($onlyKeys.Count -gt 0 -and $onlyKeys -notcontains $key) { continue }
    if (-not $wems.ContainsKey($key)) { $missing += $key; continue }
    $base = $wems[$key]
    $wav = Join-Path $Work "$base.wav"
    $txt = Join-Path $Work "$base.txt"
    $animset = Join-Path $Work "$base.animset"
    & $Vgmstream -o $wav (Join-Path $VoiceDir "$base.wem") | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "vgmstream failed on $base.wem" }
    Set-Content $txt $text -NoNewline -Encoding utf8NoBOM
    & $LipGenerator $wav $txt $Actor $Analysis "-OutputFileName:$animset" | Out-Null
    if (-not (Test-Path $animset)) { throw "LipGenerator made no animset for $base ($text)" }
    $animsets += "$base.animset"
}

# One FaceFX project compiles every animset for the female actor.
$project = Join-Path $Work 'Aria.ffxcproj'
$yaml = @('version: 1', 'items:', '  - facefx_file: StarfieldHumanFemale.facefx', '    mount_files:')
$yaml += $animsets | ForEach-Object { "      - $_" }
Set-Content $project $yaml -Encoding utf8NoBOM
Copy-Item $Actor $Work
$compiled = Join-Path $Work 'compiled'
New-Item -ItemType Directory $compiled | Out-Null
# ffxc resolves the project's file names from the current folder.
Push-Location $Work
try {
    & $Ffxc --nologo -p=x86 -Wno-empty-bone-pose -Wno-unused-track -Wno-snap "-o=$compiled" $project | Select-Object -Last 1
    if ($LASTEXITCODE -ne 0) { throw "ffxc failed ($LASTEXITCODE)" }
} finally { Pop-Location }

$count = 0
foreach ($file in $animsets) {
    $base = [IO.Path]::GetFileNameWithoutExtension($file)
    $anim = Join-Path $compiled "StarfieldHumanFemale\x86\$($base)_group\$base.ffxanim"
    if (-not (Test-Path $anim)) { throw "ffxc made no .ffxanim for $base" }
    Copy-Item $anim (Join-Path $VoiceDir "$base.ffxanim") -Force
    $count++
}

Write-Host "Wrote $count lip files to $VoiceDir"
if ($missing) { Write-Host "Voiced lines with no .wem file (silent in game, no lip file): $($missing -join ', ')" }
