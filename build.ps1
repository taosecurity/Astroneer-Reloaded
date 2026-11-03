# Builds the Astroneer Reloaded release with the Creation Kit's own tools:
# compiles src\ with PapyrusCompiler, packs the scripts and Aria's voice into
# "Astroneer Reloaded - Main.ba2" with Archive2, and zips it with the plugin,
# README and license.
#
# Needs the Starfield Creation Kit (Steam), which installs Tools\Archive2,
# Tools\Papyrus Compiler and Tools\ContentResources.zip (the game's script
# sources). Everything is written under out\, which git ignores. Don't commit
# or share out\papyrus-source: those are Bethesda's scripts.
#
# Usage (PowerShell 7): .\build.ps1 [-Version <x.y.z>] [-GameDir <Starfield folder>]
# Output: out\AstroneerReloaded-<version>.zip

param(
    [string]$Version = '1.0.0',
    [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Starfield'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$Name = 'Astroneer Reloaded'
$Root = $PSScriptRoot
$Out = Join-Path $Root 'out'
$Tools = Join-Path $GameDir 'Tools'
$Compiler = Join-Path $Tools 'Papyrus Compiler\PapyrusCompiler.exe'
$Archive2 = Join-Path $Tools 'Archive2\Archive2.exe'
$Resources = Join-Path $Tools 'ContentResources.zip'

foreach ($tool in $Compiler, $Archive2, $Resources) {
    if (-not (Test-Path $tool)) { throw "Not found: $tool (is the Creation Kit installed?)" }
}

$VanillaSrc = Join-Path $Out 'papyrus-source'
$Stage = Join-Path $Out 'stage'
$Dist = Join-Path $Out 'dist'
foreach ($dir in $Stage, $Dist) {
    if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    New-Item -ItemType Directory $dir | Out-Null
}

# The game's script sources, extracted once and reused.
if (-not (Test-Path (Join-Path $VanillaSrc 'Starfield_Papyrus_Flags.flg'))) {
    Write-Host 'Extracting the game script sources from ContentResources.zip'
    New-Item -ItemType Directory $VanillaSrc -Force | Out-Null
    $zip = [IO.Compression.ZipFile]::OpenRead($Resources)
    try {
        foreach ($entry in $zip.Entries) {
            if ($entry.FullName -like 'Scripts/Source/*' -and $entry.Name) {
                $dest = Join-Path $VanillaSrc ($entry.FullName.Substring('Scripts/Source/'.Length))
                New-Item -ItemType Directory (Split-Path $dest) -Force | Out-Null
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dest, $true)
            }
        }
    } finally { $zip.Dispose() }
}

Write-Host 'Compiling scripts'
$Scripts = Join-Path $Stage 'Scripts'
# No -release/-optimize: this matches the build that was tested in game.
& $Compiler (Join-Path $Root 'src') -all -quiet `
    "-import=$(Join-Path $Root 'src');$VanillaSrc" `
    "-flags=$(Join-Path $VanillaSrc 'Starfield_Papyrus_Flags.flg')" `
    "-output=$Scripts"
if ($LASTEXITCODE -ne 0) { throw "PapyrusCompiler failed ($LASTEXITCODE)" }
$expected = (Get-ChildItem (Join-Path $Root 'src') -Recurse -Filter *.psc).Count
$built = (Get-ChildItem $Scripts -Recurse -Filter *.pex).Count
if ($built -ne $expected) { throw "Compiled $built of $expected scripts" }

Write-Host 'Packing the archive'
$Voice = Join-Path $Stage 'Sound\Voice'
New-Item -ItemType Directory $Voice -Force | Out-Null
Copy-Item (Join-Path $Root "sound\voice\$Name.esm") $Voice -Recurse
# Uncompressed, like the game's own voice archives.
$Ba2 = Join-Path $Dist "$Name - Main.ba2"
& $Archive2 "$Scripts,$(Join-Path $Stage 'Sound')" "-create=$Ba2" "-root=$Stage" -format=General -compression=None -quiet
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Ba2)) { throw "Archive2 failed ($LASTEXITCODE)" }

Copy-Item (Join-Path $Root "records\$Name.esm") $Dist
# Root .md files carry the mod name so they don't overwrite other mods' README.md/LICENSE.md in Data.
$Short = $Name -replace ' ', ''
Copy-Item (Join-Path $Root 'README.md') (Join-Path $Dist "README-$Short.md")
Copy-Item (Join-Path $Root 'LICENSE.md') (Join-Path $Dist "LICENSE-$Short.md")
Copy-Item (Join-Path $Root "FEATURES-$Short.md") (Join-Path $Dist "FEATURES-$Short.md")

$Zip = Join-Path $Out "$($Name -replace ' ', '')-$Version.zip"
if (Test-Path $Zip) { Remove-Item $Zip }
[IO.Compression.ZipFile]::CreateFromDirectory($Dist, $Zip)

Write-Host "Built $built scripts and $((Get-ChildItem $Voice -Recurse -Filter *.wem).Count) voice files"
Write-Host "Release: $Zip"
