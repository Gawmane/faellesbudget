# Laver det lille ikon til notifikationslinjen (Android "badge").
# Det skal være hvidt på gennemsigtig baggrund: telefonen bruger kun formen.
# Motiv: et bundt pengesedler med en banderole om midten. Kør: powershell -File tools\make-badge.ps1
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

# Bølget strimmel: øverste kant er en S-kurve fra venstre til højre, $h høj, flyttet $dy ned
function Wave($dy, $h) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddBezier(4, 30+$dy, 34, 14+$dy, 62, 40+$dy, 92, 24+$dy)
  $p.AddLine(92, 24+$dy, 92, 24+$dy+$h)
  $p.AddBezier(92, 24+$dy+$h, 62, 40+$dy+$h, 34, 14+$dy+$h, 4, 30+$dy+$h)
  $p.CloseFigure(); return $p
}
# Øverste seddel og bunkens kant nedenunder
$g.FillPath($white, (Wave 0 38))
$g.FillPath($white, (Wave 42 8))
# Mønstret på sedlen skåret ud: en cirkel i hver side
$g.CompositingMode = 'SourceCopy'
$g.FillEllipse($clear, 13, 39, 13, 13)
$g.FillEllipse($clear, 70, 34, 13, 13)
# Smal spalte på hver side af banderolen, så den skiller sig ud
$g.FillRectangle($clear, 36, 10, 24, 80)
$g.CompositingMode = 'SourceOver'
# Banderolen
$g.FillRectangle($white, 38, 23, 20, 58)

$out = Join-Path $root 'icons\badge.png'
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"Gemt: $out"
