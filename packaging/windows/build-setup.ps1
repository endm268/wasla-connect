param(
    [Parameter(Mandatory)][string]$MakeNsis,
    [Parameter(Mandatory)][string]$RuntimeDirectory,
    [Parameter(Mandatory)][string]$OutputDirectory
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$release = (Resolve-Path (Join-Path $root 'build\windows\x64\runner\Release')).Path
$compiler = (Resolve-Path -LiteralPath $MakeNsis).Path
$runtime = (Resolve-Path -LiteralPath $RuntimeDirectory).Path
$versionLine = Select-String -LiteralPath (Join-Path $root 'pubspec.yaml') -Pattern '^version:\s*(\d+\.\d+\.\d+)' | Select-Object -First 1
if (!$versionLine) { throw 'A three-part application version is required in pubspec.yaml.' }
$version = $versionLine.Matches[0].Groups[1].Value
$builtExe = Join-Path $release 'wasla_connect.exe'
if (!(Test-Path -LiteralPath $builtExe -PathType Leaf)) { throw 'Build the Windows x64 release first.' }
if (!(Test-Path -LiteralPath (Join-Path $runtime 'vcruntime140_1.dll'))) { throw 'Select the x64 VC redistributable CRT directory.' }

$stage = New-Item -ItemType Directory -Force -Path (Join-Path $root 'build\installer')
$output = New-Item -ItemType Directory -Force -Path $OutputDirectory
$installer = Join-Path $output.FullName "WaslaConnect-Setup-$version-x64.exe"
$files = [ordered]@{}
foreach ($file in (Get-ChildItem -LiteralPath $release -File -Recurse)) {
    if ($file.Extension -notin @('.pdb', '.exp', '.lib', '.ilk')) {
        $files[$file.FullName.Substring($release.Length + 1)] = $file.FullName
    }
}
foreach ($dll in (Get-ChildItem -LiteralPath $runtime -Filter '*.dll' -File)) {
    $files[$dll.Name] = $dll.FullName
}
$install = [Collections.Generic.List[string]]::new()
$remove = [Collections.Generic.List[string]]::new()
$dirs = [Collections.Generic.HashSet[string]]::new()
$previous = $null
foreach ($relative in ($files.Keys | Sort-Object)) {
    $directory = [IO.Path]::GetDirectoryName($relative)
    if ($directory -ne $previous) {
        $out = '$INSTDIR'
        if ($directory) { $out += '\' + $directory.Replace('$','$$') }
        $install.Add('SetOutPath "' + $out + '"')
        $previous = $directory
    }
    $install.Add('File "' + $files[$relative].Replace('$','$$') + '"')
    $remove.Add('Delete "$INSTDIR\' + $relative.Replace('$','$$') + '"')
    while ($directory) {
        [void]$dirs.Add($directory)
        $directory = [IO.Path]::GetDirectoryName($directory)
    }
}
foreach ($directory in ($dirs | Sort-Object Length -Descending)) {
    $remove.Add('RMDir "$INSTDIR\' + $directory.Replace('$','$$') + '"')
}
$utf8 = [Text.UTF8Encoding]::new($true)
[IO.File]::WriteAllLines((Join-Path $stage.FullName 'install.nsh'), $install, $utf8)
[IO.File]::WriteAllLines((Join-Path $stage.FullName 'uninstall.nsh'), $remove, $utf8)
$icon = Join-Path $root 'windows\runner\resources\app_icon.ico'
& $compiler /V2 /INPUTCHARSET UTF8 "/DVERSION=$version" "/DSTAGE=$($stage.FullName)" "/DSETUP_PATH=$installer" "/DICON_PATH=$icon" (Join-Path $PSScriptRoot 'setup.nsi')
if ($LASTEXITCODE -ne 0) { throw "NSIS failed with code $LASTEXITCODE" }
Get-Item -LiteralPath $installer | Select-Object FullName, Length
