# Local, portable setup from the two exact archives in .tools.
# Download only missing archives and verify before extracting anything.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$cache = Join-Path $root '.tools'
$editor = Join-Path $cache 'godot'
$templates = Join-Path $cache 'templates'
$lock = Get-Content (Join-Path $PSScriptRoot 'toolchain.lock.json') -Raw | ConvertFrom-Json
New-Item -ItemType Directory -Path $cache,$editor,$templates -Force | Out-Null
foreach ($name in 'Godot_v4.7.2-stable_win64.exe.zip','Godot_v4.7.2-stable_export_templates.tpz') {
    $path = Join-Path $cache $name
    if (-not (Test-Path -LiteralPath $path)) {
        Invoke-WebRequest -Uri "https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/$name" -OutFile $path
    }
    if ((Get-FileHash $path).Hash -ne $lock.sha256.$name) { throw "Unexpected SHA-256 for $path" }
    $archive = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        foreach ($entry in $archive.Entries) {
            if ($entry.Name -in 'Godot_v4.7.2-stable_win64.exe','Godot_v4.7.2-stable_win64_console.exe') {
                $destination = $editor
            } elseif ($entry.Name -in 'windows_debug_x86_64.exe','windows_release_x86_64.exe','android_debug.apk','android_release.apk','version.txt') {
                $destination = $templates
            } else { continue }
            $target = Join-Path $destination $entry.Name
            if (-not (Test-Path -LiteralPath $target)) {
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$target)
            }
        }
    } finally { $archive.Dispose() }
}
$portable = Join-Path $editor '_sc_'
if (-not (Test-Path $portable)) { New-Item -ItemType File -Path $portable | Out-Null }
& "$PSScriptRoot/check.ps1"
