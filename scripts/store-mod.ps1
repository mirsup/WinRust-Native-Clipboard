# Build the installer with an embedded copy of this exact helper. Emit one .txt
# file with both hashes pinned, so it can be reviewed without trusting latest.
[CmdletBinding()]
param([string]$Version = $(if ($env:GITHUB_REF_TYPE -eq 'tag') { $env:GITHUB_REF_NAME } else { 'v1.2.0' }))
$ErrorActionPreference = 'Stop'
if ($Version -notmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw 'Expected a vX.Y.Z release tag' }
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
$helper = Join-Path $dist 'NativeWinV.exe'
$setup = Join-Path $dist 'NativeWinVSetup.exe'
$entry = Join-Path $dist 'native-win-v.txt'
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
Push-Location $root
try {
    & $compiler /nologo /optimize+ /warnaserror+ /target:winexe /platform:x64 /r:System.Windows.Forms.dll /r:Microsoft.CSharp.dll /resource:dist\NativeWinV.exe,helper.exe /out:dist\NativeWinVSetup.exe src\HotkeySetup.cs
    if ($LASTEXITCODE) { throw 'Installer build failed' }
} finally { Pop-Location }
$setupHash = (Get-FileHash -LiteralPath $setup).Hash.ToLowerInvariant()
$exeHash = (Get-FileHash -LiteralPath $helper).Hash.ToLowerInvariant()
$lines = Get-Content -LiteralPath (Join-Path $root 'store\bootstrap.ps1') -Encoding UTF8
$code = ($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ -and !$_.StartsWith('#') }) -join ' '
$code = $code.Replace('__VERSION__', $Version).Replace('__SETUP_SHA256__', $setupHash).Replace('__EXE_SHA256__', $exeHash)
if ($code -match '["%\r\n]' -or $code.Length -gt 7500) { throw 'Unexpected quoting, environment expansion or command length' }
$null = [scriptblock]::Create($code)
$text = @(
    '# WinRust Native Clipboard. Save this one file under APPDATA\WinRust\mods.'
    '# Enable Windows Settings > System > Clipboard > Clipboard history.'
    '# First launch asks before downloading the GitHub installer. The Win+V listener needs administrator rights.'
    '# Removing this mod stops future launches. To uninstall, run NativeWinVSetup.exe as administrator.'
    '# Review: https://github.com/mirsup/WinRust-Native-Clipboard/tree/' + $Version
    ('startup NativeWinV = "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -Command "' + $code + '"')
) -join "`n"
[IO.File]::WriteAllText($entry, $text + "`n", [Text.UTF8Encoding]::new($false))
$checks = foreach ($item in Get-ChildItem -LiteralPath $dist -File | Where-Object { $_.Name -in 'WinRust-Native-Clipboard-windows-x64.zip','NativeWinV.exe','NativeWinVSetup.exe','native-win-v.txt' } | Sort-Object Name) {
    (Get-FileHash -LiteralPath $item.FullName).Hash.ToLowerInvariant() + '  ' + $item.Name
}
if ($checks.Count -ne 4) { throw 'Missing release files' }
[IO.File]::WriteAllText((Join-Path $dist 'SHA256SUMS.txt'), ($checks -join "`n") + "`n", [Text.Encoding]::ASCII)
