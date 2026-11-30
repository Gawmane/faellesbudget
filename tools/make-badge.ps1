# Laver det lille ikon til notifikationslinjen (Android "badge").
# Det skal være hvidt på gennemsigtig baggrund: telefonen bruger kun formen.
# Motiv: to pengesedler. Kør: powershell -File tools\make-badge.ps1
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$S = 96
$bmp = New-Object System.Drawing.Bitmap $S, $S, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::Transparent)
$white = [System.Drawing.Brushes]::White
$clear = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::Transparent)

function RoundRect($x, $y, $w, $h, $r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddArc($x, $y, 2*$r, 2*$r, 180, 90); $p.AddArc($x+$w-2*$r, $y, 2*$r, 2*$r, 270, 90)
  $p.AddArc($x+$w-2*$r, $y+$h-2*$r, 2*$r, 2*$r, 0, 90); $p.AddArc($x, $y+$h-2*$r, 2*$r, 2*$r, 90, 90)
  $p.CloseFigure(); return $p
}

# Bageste seddel (forskudt op og til højre)
$g.FillPath($white, (RoundRect 18 12 74 46 7))
# Mellemrum rundt om den forreste seddel, så de to sedler kan skelnes
$g.CompositingMode = 'SourceCopy'
$g.FillPath($clear, (RoundRect 0 30 82 56 10))
$g.CompositingMode = 'SourceOver'
# Forreste seddel
$g.FillPath($white, (RoundRect 5 35 72 46 7))
# Mønstret på forreste seddel skåret ud: cirkel i midten og prikker i hjørnerne
$g.CompositingMode = 'SourceCopy'
$g.FillEllipse($clear, 28, 45, 26, 26)
$g.FillEllipse($clear, 12, 54, 8, 8)
$g.FillEllipse($clear, 62, 54, 8, 8)

$out = Join-Path $root 'icons\badge.png'
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"Gemt: $out"
