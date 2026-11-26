param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDirectory,
    [Parameter(Mandatory = $true)]
    [string]$OutputDirectory,
    [ValidateSet(1206, 1284)]
    [int]$Width = 1284,
    [ValidateSet(2622, 2778)]
    [int]$Height = 2778
)

if (($Width -eq 1206 -and $Height -ne 2622) -or ($Width -eq 1284 -and $Height -ne 2778)) {
    throw 'Use 1206x2622 or 1284x2778 for an App Store screenshot set.'
}

Add-Type -AssemblyName System.Drawing

$images = @(
    @{ Source = 'سومسن1.jfif'; Output = '01-shipping-quote.png'; Title = 'احسب تكلفة شحنتك'; Subtitle = 'أدخل تفاصيل الطرد وشاهد الأسعار المتاحة' },
    @{ Source = 'سومسن2.jfif'; Output = '02-carrier-offers.png'; Title = 'قارن عروض الشحن'; Subtitle = 'اختر العرض المناسب من الشركات المتاحة' },
    @{ Source = 'سومسن3.jfif'; Output = '03-shipment-details.png'; Title = 'أدخل بيانات الشحنة'; Subtitle = 'أكمل تفاصيل المرسل في خطوات واضحة' }
)

New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
$iconPath = Join-Path $PSScriptRoot '..\public\icons\icon-512.png'

foreach ($item in $images) {
    $sourcePath = Join-Path $SourceDirectory $item.Source
    if (-not (Test-Path -LiteralPath $sourcePath)) {
        throw "Missing source screenshot: $sourcePath"
    }

    $source = [System.Drawing.Image]::FromFile($sourcePath)
    $icon = [System.Drawing.Image]::FromFile($iconPath)
    $canvas = [System.Drawing.Bitmap]::new($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $graphics = [System.Drawing.Graphics]::FromImage($canvas)
    $titleFont = [System.Drawing.Font]::new('Tahoma', 70, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $subtitleFont = [System.Drawing.Font]::new('Tahoma', 38, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
    $brandFont = [System.Drawing.Font]::new('Tahoma', 40, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $navyBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(15, 35, 70))
    $mutedBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(75, 95, 125))
    $blueBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(23, 105, 255))
    $whiteBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    $background = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.Rectangle]::new(0, 0, 1284, 2778),
        [System.Drawing.Color]::FromArgb(243, 248, 255),
        [System.Drawing.Color]::FromArgb(224, 237, 255),
        90.0
    )
    $rightAligned = [System.Drawing.StringFormat]::new()
    $rightAligned.Alignment = [System.Drawing.StringAlignment]::Far
    $rightAligned.FormatFlags = [System.Drawing.StringFormatFlags]::DirectionRightToLeft

    try {
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
        $graphics.ScaleTransform($Width / 1284.0, $Height / 2778.0)
        $graphics.FillRectangle($background, 0, 0, 1284, 2778)
        $graphics.DrawImage($icon, [System.Drawing.Rectangle]::new(1064, 80, 140, 140))
        $graphics.DrawString('سومسن شحن', $brandFont, $blueBrush,
            [System.Drawing.RectangleF]::new(60, 123, 960, 65), $rightAligned)
        $graphics.DrawString($item.Title, $titleFont, $navyBrush,
            [System.Drawing.RectangleF]::new(70, 260, 1135, 115), $rightAligned)
        $graphics.DrawString($item.Subtitle, $subtitleFont, $mutedBrush,
            [System.Drawing.RectangleF]::new(70, 385, 1135, 85), $rightAligned)

        $panel = [System.Drawing.Rectangle]::new(44, 520, 1196, 2090)
        $graphics.FillRectangle($whiteBrush, $panel)
        $margin = 55
        $maxWidth = $panel.Width - 2 * $margin
        $maxHeight = $panel.Height - 2 * $margin
        $scale = [Math]::Min($maxWidth / $source.Width, $maxHeight / $source.Height)
        $scaledWidth = [int][Math]::Round($source.Width * $scale)
        $scaledHeight = [int][Math]::Round($source.Height * $scale)
        $target = [System.Drawing.Rectangle]::new(
            $panel.X + [int](($panel.Width - $scaledWidth) / 2),
            $panel.Y + [int](($panel.Height - $scaledHeight) / 2),
            $scaledWidth,
            $scaledHeight
        )
        $graphics.DrawImage($source, $target)
        $graphics.DrawString('SUMSN', $brandFont, $blueBrush,
            [System.Drawing.RectangleF]::new(65, 2670, 1140, 70), $rightAligned)

        $destination = Join-Path $OutputDirectory $item.Output
        $canvas.Save($destination, [System.Drawing.Imaging.ImageFormat]::Png)
        Write-Output $destination
    } finally {
        $graphics.Dispose()
        $canvas.Dispose()
        $source.Dispose()
        $icon.Dispose()
        $titleFont.Dispose()
        $subtitleFont.Dispose()
        $brandFont.Dispose()
        $navyBrush.Dispose()
        $mutedBrush.Dispose()
        $blueBrush.Dispose()
        $whiteBrush.Dispose()
        $background.Dispose()
        $rightAligned.Dispose()
    }
}

