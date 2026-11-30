# Laver det lille ikon til notifikationslinjen (Android "badge").
# Det skal være hvidt på gennemsigtig baggrund: telefonen bruger kun formen.
# Motiv: en mønt med "kr" skåret ud. Kør: powershell -File tools\make-badge.ps1
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$S = 96
$bmp = New-Object System.Drawing.Bitmap $S, $S, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
$g.Clear([System.Drawing.Color]::Transparent)
$white = [System.Drawing.Brushes]::White

# Mønt
$g.FillEllipse($white, 4, 4, $S - 8, $S - 8)
# Tynd ring skåret ud inde i mønten
$g.CompositingMode = 'SourceCopy'
# "kr" skåret ud
$fmt = New-Object System.Drawing.StringFormat
$fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddString('kr', (New-Object System.Drawing.FontFamily 'Segoe UI'), [int][System.Drawing.FontStyle]::Bold, 50,
  (New-Object System.Drawing.RectangleF 0, -5, $S, $S), $fmt)
$tb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::Transparent)
$g.FillPath($tb, $path)

$out = Join-Path $root 'icons\badge.png'
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"Gemt: $out"
