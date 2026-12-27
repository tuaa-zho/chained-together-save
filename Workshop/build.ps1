$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $env:TEMP ("TeamReturn-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $dest | Out-Null
Copy-Item "$repo\Win64" $dest -Recurse
Copy-Item "$repo\README*.md" $dest
Copy-Item "$PSScriptRoot\Loader.txt" $dest
& "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /optimize+ /codepage:65001 /out:"$dest\Install.exe" "$PSScriptRoot\Setup.cs"
if ($LASTEXITCODE) { throw "Compilation failed" }
Copy-Item "$dest\Install.exe" "$dest\Uninstall.exe"
& "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /optimize+ /codepage:65001 /out:"$dest\Keybinds.exe" "$PSScriptRoot\Keybinds.cs"
if ($LASTEXITCODE) { throw "Keybinds compilation failed" }
Write-Output $dest
