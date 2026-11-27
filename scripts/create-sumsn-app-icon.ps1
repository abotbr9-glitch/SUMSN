param(
  [string]$OutputPath = "ios/App/App/Assets.xcassets/AppIcon.appiconset/AppIcon-512@2x.png"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $root "public/icons/icon-512.png"
$targetPath = Join-Path $root $OutputPath
$source = [System.Drawing.Image]::FromFile($sourcePath)
$bitmap = [System.Drawing.Bitmap]::new(1024, 1024, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$band = [System.Drawing.Drawing2D.GraphicsPath]::new()
$bandBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(236, 7, 55, 154))
$letterBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
$textShadow = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(65, 0, 20, 80))
$format = [System.Drawing.StringFormat]::new()
$font = $null

try {
  $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
  $graphics.DrawImage($source, 0, 0, 1024, 1024)

  $x = 104; $y = 409; $width = 816; $height = 206; $radius = 54
  $band.AddArc($x, $y, $radius, $radius, 180, 90)
  $band.AddArc($x + $width - $radius, $y, $radius, $radius, 270, 90)
  $band.AddArc($x + $width - $radius, $y + $height - $radius, $radius, $radius, 0, 90)
  $band.AddArc($x, $y + $height - $radius, $radius, $radius, 90, 90)
  $band.CloseFigure()
  $graphics.FillPath($bandBrush, $band)

  $font = [System.Drawing.Font]::new("Segoe UI", 166, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $format.Alignment = [System.Drawing.StringAlignment]::Center
  $format.LineAlignment = [System.Drawing.StringAlignment]::Center
  $textArea = [System.Drawing.RectangleF]::new(114, 411, 796, 202)
  $shadowArea = [System.Drawing.RectangleF]::new(117, 416, 796, 202)
  $graphics.DrawString("SUMSN", $font, $textShadow, $shadowArea, $format)
  $graphics.DrawString("SUMSN", $font, $letterBrush, $textArea, $format)

  $bitmap.Save($targetPath, [System.Drawing.Imaging.ImageFormat]::Png)
  Write-Output $targetPath
}
finally {
  if ($font) { $font.Dispose() }
  $format.Dispose()
  $textShadow.Dispose()
  $letterBrush.Dispose()
  $bandBrush.Dispose()
  $band.Dispose()
  $graphics.Dispose()
  $bitmap.Dispose()
  $source.Dispose()
}

