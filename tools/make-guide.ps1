# Laver PDF-guiden ud fra guide\guide-rikke-lasse.html med Edge (eller Chrome) uden vindue.
# Kør:  powershell -ExecutionPolicy Bypass -File tools\make-guide.ps1
$root = Split-Path $PSScriptRoot -Parent
$src  = Join-Path $root 'guide\guide-rikke-lasse.html'
$out  = Join-Path $root 'guide\Faellesbudget-guide-Rikke-og-Lasse.pdf'
$browser = @(
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw 'Fandt hverken Edge eller Chrome' }
$url = 'file:///' + ($src -replace '\\','/')
$tmp = Join-Path $env:TEMP ('guide-profile-' + [guid]::NewGuid())
& $browser --headless=new --disable-gpu --no-pdf-header-footer --user-data-dir="$tmp" --virtual-time-budget=8000 --print-to-pdf="$out" $url | Out-Null
Start-Sleep -Seconds 1
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
if (Test-Path $out) { "PDF: $out ($([math]::Round((Get-Item $out).Length/1KB)) KB)" } else { throw 'PDF blev ikke lavet' }
