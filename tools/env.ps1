# Dot-source in a PowerShell terminal:  . .\tools\env.ps1
# Puts the portable Node.js (installed by tools\setup.ps1) first in this terminal's PATH.
$slidesNode = Join-Path $env:LOCALAPPDATA 'slides-toolchain\node'
if (-not (Test-Path (Join-Path $slidesNode 'node.exe'))) {
  Write-Warning "No portable Node.js in $slidesNode : run setup.cmd first"
} elseif (($env:Path -split ';') -notcontains $slidesNode) {
  $env:Path = "$slidesNode;$env:Path"
}
Write-Host "node $(node --version) ($((Get-Command node).Source))"
