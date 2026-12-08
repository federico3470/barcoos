# Genera los recursos PNG de BarcoOS con System.Drawing (Windows PowerShell).
# Uso: powershell -ExecutionPolicy Bypass -File scripts/generate-assets.ps1
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$script:N = [char]0x00F1
$script:O = [char]0x00F3
$script:E = [char]0x00E9
$script:I = [char]0x00ED

function Col([string]$hex) {
    return [System.Drawing.ColorTranslator]::FromHtml($hex)
}

function Alpha([System.Drawing.Color]$color, [int]$alpha) {
    return [System.Drawing.Color]::FromArgb($alpha, $color.R, $color.G, $color.B)
}

function F([double]$value) {
    return [float]$value
}

function New-Canvas([int]$width, [int]$height, [bool]$transparent = $false) {
    $bmp = New-Object System.Drawing.Bitmap -ArgumentList @(
        $width,
        $height,
        [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
    )
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    if ($transparent) {
        $g.Clear([System.Drawing.Color]::Transparent)
    } else {
        $g.Clear([System.Drawing.Color]::White)
    }
    return [pscustomobject]@{ Bitmap = $bmp; Graphics = $g }
}

function Save-Canvas($canvas, [string]$path) {
    $dir = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $canvas.Graphics.Dispose()
    $canvas.Bitmap.Dispose()
    Write-Host "  -> $path"
}

function New-RoundedPath([double]$x, [double]$y, [double]$w, [double]$h, [double]$r) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc((F $x), (F $y), (F $d), (F $d), 180, 90)
    $path.AddArc((F ($x + $w - $d)), (F $y), (F $d), (F $d), 270, 90)
    $path.AddArc((F ($x + $w - $d)), (F ($y + $h - $d)), (F $d), (F $d), 0, 90)
    $path.AddArc((F $x), (F ($y + $h - $d)), (F $d), (F $d), 90, 90)
    $path.CloseFigure()
    return $path
}

function Fill-Rounded($g, [double]$x, [double]$y, [double]$w, [double]$h, [double]$r, $brush) {
    $path = New-RoundedPath $x $y $w $h $r
    $g.FillPath($brush, $path)
    $path.Dispose()
}

function Draw-Text($g, [string]$text, [string]$fontName, [double]$size, $color, [double]$x, [double]$y, [string]$style = "Regular") {
    $fontStyle = switch ($style) {
        "Bold" { [System.Drawing.FontStyle]::Bold }
        "Italic" { [System.Drawing.FontStyle]::Italic }
        "BoldItalic" { [System.Drawing.FontStyle]::Bold -bor [System.Drawing.FontStyle]::Italic }
        default { [System.Drawing.FontStyle]::Regular }
    }
    $font = New-Object System.Drawing.Font -ArgumentList @(
        $fontName,
        (F $size),
        $fontStyle,
        [System.Drawing.GraphicsUnit]::Pixel
    )
    $brush = New-Object System.Drawing.SolidBrush -ArgumentList $color
    $g.DrawString($text, $font, $brush, (F $x), (F $y))
    $brush.Dispose()
    $font.Dispose()
}

function Draw-TextCentered($g, [string]$text, [string]$fontName, [double]$size, $color, [double]$x, [double]$y, [double]$w, [double]$h, [string]$style = "Regular") {
    $fontStyle = switch ($style) {
        "Bold" { [System.Drawing.FontStyle]::Bold }
        "Italic" { [System.Drawing.FontStyle]::Italic }
        "BoldItalic" { [System.Drawing.FontStyle]::Bold -bor [System.Drawing.FontStyle]::Italic }
        default { [System.Drawing.FontStyle]::Regular }
    }
    $font = New-Object System.Drawing.Font -ArgumentList @(
        $fontName,
        (F $size),
        $fontStyle,
        [System.Drawing.GraphicsUnit]::Pixel
    )
    $brush = New-Object System.Drawing.SolidBrush -ArgumentList $color
    $format = New-Object System.Drawing.StringFormat
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rect = New-Object System.Drawing.RectangleF -ArgumentList @((F $x), (F $y), (F $w), (F $h))
    $g.DrawString($text, $font, $brush, $rect, $format)
    $format.Dispose()
    $brush.Dispose()
    $font.Dispose()
}

function Draw-Waves($g, [double]$x, [double]$y, [double]$s, $color, [double]$width) {
    $pen = New-Object System.Drawing.Pen -ArgumentList $color, (F ($width * $s))
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

    $g.DrawBezier($pen,
        (F ($x + 58 * $s)), (F ($y + 197 * $s)),
        (F ($x + 79 * $s)), (F ($y + 187 * $s)),
        (F ($x + 99 * $s)), (F ($y + 187 * $s)),
        (F ($x + 120 * $s)), (F ($y + 197 * $s)))
    $g.DrawBezier($pen,
        (F ($x + 120 * $s)), (F ($y + 197 * $s)),
        (F ($x + 141 * $s)), (F ($y + 207 * $s)),
        (F ($x + 161 * $s)), (F ($y + 207 * $s)),
        (F ($x + 182 * $s)), (F ($y + 197 * $s)))
    $g.DrawBezier($pen,
        (F ($x + 182 * $s)), (F ($y + 197 * $s)),
        (F ($x + 203 * $s)), (F ($y + 187 * $s)),
        (F ($x + 223 * $s)), (F ($y + 187 * $s)),
        (F ($x + 244 * $s)), (F ($y + 197 * $s)))
    $pen.Dispose()
}

function Draw-Boat($g, [double]$x, [double]$y, [double]$size, [switch]$NoBackground) {
    $s = $size / 256.0
    $white = Col "#f5fafc"
    $cream = Col "#b8e3e3"
    $gold = Col "#f4b942"
    $aqua = Col "#7fd4cf"
    $teal = Col "#16a6a1"

    $bgPath = $null
    if (-not $NoBackground) {
        $bgPath = New-RoundedPath $x $y $size $size (58 * $s)
        $rect = New-Object System.Drawing.RectangleF -ArgumentList @((F $x), (F $y), (F $size), (F $size))
        $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList @(
            $rect,
            (Col "#0a283c"),
            (Col "#0a3e4d"),
            [float]45
        )
        $g.FillPath($bgBrush, $bgPath)
        $bgBrush.Dispose()
        $state = $g.Save()
        $g.SetClip($bgPath)
    }

    # Sol y su anillo.
    $sunBrush = New-Object System.Drawing.SolidBrush -ArgumentList $gold
    $g.FillEllipse($sunBrush, (F ($x + 156 * $s)), (F ($y + 44 * $s)), (F (58 * $s)), (F (58 * $s)))
    $sunBrush.Dispose()
    if ($NoBackground) {
        $ring = New-Object System.Drawing.Pen -ArgumentList (Alpha $gold 45), (F (2 * $s))
        $g.DrawEllipse($ring, (F ($x + 139 * $s)), (F ($y + 27 * $s)), (F (92 * $s)), (F (92 * $s)))
        $ring.Dispose()
    }

    # Mástil.
    $whiteBrush = New-Object System.Drawing.SolidBrush -ArgumentList $white
    $g.FillRectangle($whiteBrush, (F ($x + 118 * $s)), (F ($y + 52 * $s)), (F (6 * $s)), (F (94 * $s)))

    # Vela mayor.
    $mainSail = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 127 * $s)), (F ($y + 62 * $s)))),
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 173 * $s)), (F ($y + 129 * $s)))),
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 127 * $s)), (F ($y + 129 * $s))))
    )
    $g.FillPolygon($whiteBrush, $mainSail)

    # Vela de proa.
    $frontBrush = New-Object System.Drawing.SolidBrush -ArgumentList $cream
    $frontSail = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 115 * $s)), (F ($y + 76 * $s)))),
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 79 * $s)), (F ($y + 136 * $s)))),
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 115 * $s)), (F ($y + 136 * $s))))
    )
    $g.FillPolygon($frontBrush, $frontSail)
    $frontBrush.Dispose()

    # Casco.
    $hull = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 69 * $s)), (F ($y + 151 * $s)))),
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 189 * $s)), (F ($y + 151 * $s)))),
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 173 * $s)), (F ($y + 175 * $s)))),
        (New-Object System.Drawing.PointF -ArgumentList @((F ($x + 85 * $s)), (F ($y + 175 * $s))))
    )
    $g.FillPolygon($whiteBrush, $hull)
    $whiteBrush.Dispose()

    # Olas.
    Draw-Waves $g $x $y $s $aqua 6
    Draw-Waves $g $x ($y + 22 * $s) $s (Alpha $teal 150) 5

    if (-not $NoBackground) {
        $g.Restore($state)
        $bgPath.Dispose()
    }
}

function Draw-LogoMark($g, [double]$x, [double]$y, [double]$size, [double]$radius = 58) {
    Draw-Boat $g $x $y $size
}

function New-ChooserShot([string]$path, [string]$title, [string]$subtitle, [string[]]$bullets, [string]$accentHex, [string]$iconType) {
    $canvas = New-Canvas 640 360
    $g = $canvas.Graphics
    $rect = New-Object System.Drawing.RectangleF -ArgumentList @(0, 0, 640, 360)
    $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList @(
        $rect,
        (Col "#071a2b"),
        (Col "#0a3e4d"),
        [float]35
    )
    $g.FillRectangle($bg, $rect)
    $bg.Dispose()

    $accent = Col $accentHex
    $ringPen = New-Object System.Drawing.Pen -ArgumentList (Alpha $accent 45), 2
    $g.DrawEllipse($ringPen, 408, -50, 310, 310)
    $g.DrawEllipse($ringPen, 452, 84, 250, 250)
    $ringPen.Dispose()

    $glow = New-Object System.Drawing.SolidBrush -ArgumentList (Alpha $accent 30)
    $g.FillEllipse($glow, 470, 68, 150, 150)
    $glow.Dispose()

    Draw-Text $g "SOFTWARE OPCIONAL" "Segoe UI" 12 (Alpha $accent 230) 46 38 "Bold"
    Draw-Text $g $title "Segoe UI" 34 (Col "#f5fafc") 46 64 "Bold"
    Draw-Text $g $subtitle "Segoe UI" 16 (Col "#b8d8e4") 46 112

    $linePen = New-Object System.Drawing.Pen -ArgumentList (Alpha $accent 180), 3
    $g.DrawLine($linePen, 46, 146, 120, 146)
    $linePen.Dispose()

    $y = 170
    foreach ($bullet in $bullets) {
        $dot = New-Object System.Drawing.SolidBrush -ArgumentList $accent
        $g.FillEllipse($dot, 48, $y + 7, 7, 7)
        $dot.Dispose()
        Draw-Text $g $bullet "Segoe UI" 14 (Col "#d9edf1") 66 $y
        $y += 30
    }

    Draw-Text $g "BarcoOS  ·  Instalador" "Segoe UI" 11 (Alpha (Col "#7fd4cf") 170) 46 322

    $cx = 545
    $cy = 180
    $iconPen = New-Object System.Drawing.Pen -ArgumentList (Col "#f5fafc"), 6
    $iconPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $iconPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $iconPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $iconBrush = New-Object System.Drawing.SolidBrush -ArgumentList (Alpha (Col "#f5fafc") 235)
    $goldBrush = New-Object System.Drawing.SolidBrush -ArgumentList (Col "#f4b942")

    switch ($iconType) {
        "oficina" {
            $g.DrawRectangle($iconPen, (F ($cx - 58)), (F ($cy - 20)), 116, 78)
            $g.DrawArc($iconPen, (F ($cx - 22)), (F ($cy - 52)), 44, 44, 180, 180)
            $g.DrawLine($iconPen, (F ($cx - 58)), (F ($cy + 12)), (F ($cx + 58)), (F ($cy + 12)))
        }
        "multimedia" {
            $g.DrawEllipse($iconPen, (F ($cx - 60)), (F ($cy - 60)), 120, 120)
            $play = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx - 16)), (F ($cy - 32)))),
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx + 36)), (F ($cy)))),
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx - 16)), (F ($cy + 32))))
            )
            $g.FillPolygon($goldBrush, $play)
        }
        "diseno" {
            $g.DrawEllipse($iconPen, (F ($cx - 62)), (F ($cy - 54)), 124, 108)
            $g.FillEllipse($goldBrush, (F ($cx - 31)), (F ($cy - 27)), 12, 12)
            $g.FillEllipse($goldBrush, (F ($cx - 2)), (F ($cy - 39)), 12, 12)
            $g.FillEllipse($goldBrush, (F ($cx + 24)), (F ($cy - 15)), 12, 12)
            $g.FillEllipse($iconBrush, (F ($cx + 6)), (F ($cy + 17)), 12, 12)
        }
        "desarrollo" {
            $leftBracket = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx - 44)), (F ($cy - 34)))),
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx - 72)), (F ($cy)))),
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx - 44)), (F ($cy + 34))))
            )
            $rightBracket = [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx + 44)), (F ($cy - 34)))),
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx + 72)), (F ($cy)))),
                (New-Object System.Drawing.PointF -ArgumentList @((F ($cx + 44)), (F ($cy + 34))))
            )
            $g.DrawLines($iconPen, $leftBracket)
            $g.DrawLines($iconPen, $rightBracket)
            $g.DrawLine($iconPen, (F ($cx + 12)), (F ($cy - 46)), (F ($cx - 12)), (F ($cy + 46)))
        }
        "educacion" {
            $g.DrawRectangle($iconPen, (F ($cx - 64)), (F ($cy - 38)), 56, 76)
            $g.DrawRectangle($iconPen, (F ($cx + 8)), (F ($cy - 38)), 56, 76)
            $g.DrawLine($iconPen, (F ($cx)), (F ($cy - 38)), (F ($cx)), (F ($cy + 38)))
        }
        "impresion" {
            $g.DrawRectangle($iconPen, (F ($cx - 54)), (F ($cy - 4)), 108, 54)
            $g.DrawRectangle($iconPen, (F ($cx - 28)), (F ($cy - 52)), 56, 48)
            $g.DrawRectangle($iconPen, (F ($cx - 32)), (F ($cy + 50)), 64, 22)
            $g.FillEllipse($goldBrush, (F ($cx + 36)), (F ($cy + 10)), 9, 9)
        }
    }

    $iconBrush.Dispose()
    $goldBrush.Dispose()
    $iconPen.Dispose()
    Save-Canvas $canvas $path
}

$brandingDir = Join-Path $Root "branding"
$calamaresBranding = Join-Path $Root "installer/calamares/usr/share/calamares/branding/barcoos"
$storeDir = Join-Path $Root "store"

Write-Host "Generando identidad de BarcoOS..."

# Logotipo transparente.
$logo = New-Canvas 512 512 $true
Draw-LogoMark $logo.Graphics 0 0 512
Save-Canvas $logo (Join-Path $brandingDir "logo.png")

# Icono cuadrado.
$icon = New-Canvas 256 256 $true
Draw-LogoMark $icon.Graphics 0 0 256
Save-Canvas $icon (Join-Path $brandingDir "icon.png")

# Icono de la tienda (mismo lenguaje visual).
$storeIcon = New-Canvas 256 256 $true
Draw-LogoMark $storeIcon.Graphics 0 0 256
Save-Canvas $storeIcon (Join-Path $storeDir "barco-store.png")

# Copias para Calamares.
Copy-Item (Join-Path $brandingDir "logo.png") (Join-Path $calamaresBranding "logo.png") -Force
Copy-Item (Join-Path $brandingDir "icon.png") (Join-Path $calamaresBranding "icon.png") -Force

# Fondo de escritorio.
$wall = New-Canvas 1920 1080
$wg = $wall.Graphics
$wallRect = New-Object System.Drawing.RectangleF -ArgumentList @(0, 0, 1920, 1080)
$wallBg = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList @(
    $wallRect,
    (Col "#071a2b"),
    (Col "#0a3d4c"),
    [float]35
)
$wg.FillRectangle($wallBg, $wallRect)
$wallBg.Dispose()

$teal = Col "#16a6a1"
$aqua = Col "#7fd4cf"
$gold = Col "#f4b942"
$white = Col "#f5fafc"

$ring1 = New-Object System.Drawing.Pen -ArgumentList (Alpha $aqua 22), 2
$wg.DrawEllipse($ring1, 1145, -150, 900, 900)
$wg.DrawEllipse($ring1, 1265, -30, 660, 660)
$wg.DrawEllipse($ring1, 1385, 90, 420, 420)
$ring1.Dispose()

$glow1 = New-Object System.Drawing.SolidBrush -ArgumentList (Alpha $gold 18)
$wg.FillEllipse($glow1, 1450, 165, 310, 310)
$glow1.Dispose()

Draw-Boat $wg 1090 110 680 -NoBackground

# Olas del fondo.
$wavePen1 = New-Object System.Drawing.Pen -ArgumentList (Alpha $aqua 120), 7
$wavePen1.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$wavePen1.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$wg.DrawBezier($wavePen1, 0, 960, 220, 920, 420, 1000, 640, 960)
$wg.DrawBezier($wavePen1, 640, 960, 860, 920, 1060, 1000, 1280, 960)
$wg.DrawBezier($wavePen1, 1280, 960, 1500, 920, 1700, 1000, 1920, 960)
$wavePen1.Dispose()

$wavePen2 = New-Object System.Drawing.Pen -ArgumentList (Alpha $teal 190), 10
$wavePen2.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$wavePen2.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$wg.DrawBezier($wavePen2, 0, 1025, 260, 985, 480, 1065, 720, 1025)
$wg.DrawBezier($wavePen2, 720, 1025, 960, 985, 1180, 1065, 1420, 1025)
$wg.DrawBezier($wavePen2, 1420, 1025, 1640, 985, 1800, 1065, 1920, 1025)
$wavePen2.Dispose()

Draw-Text $wg "BarcoOS" "Segoe UI" 112 (Col "#f5fafc") 118 670 "Bold"
Draw-Text $wg "Navega libre" "Segoe UI" 38 $gold 126 822
$linePen = New-Object System.Drawing.Pen -ArgumentList (Alpha $aqua 180), 3
$wg.DrawLine($linePen, 126, 888, 448, 888)
$linePen.Dispose()
Draw-Text $wg "BarcoOS  ·  1.0  ·  Navega libre" "Segoe UI" 21 (Col "#a9cbd5") 126 916
Save-Canvas $wall (Join-Path $brandingDir "wallpaper.png")

# Banner del instalador.
$banner = New-Canvas 900 260
$bg = $banner.Graphics
$bannerRect = New-Object System.Drawing.RectangleF -ArgumentList @(0, 0, 900, 260)
$bannerBg = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList @(
    $bannerRect,
    (Col "#071a2b"),
    (Col "#0a3e4d"),
    [float]30
)
$bg.FillRectangle($bannerBg, $bannerRect)
$bannerBg.Dispose()
$bannerRing = New-Object System.Drawing.Pen -ArgumentList (Alpha $aqua 25), 2
$bg.DrawEllipse($bannerRing, 700, -120, 300, 300)
$bg.DrawEllipse($bannerRing, 760, -60, 180, 180)
$bannerRing.Dispose()
Draw-LogoMark $bg 42 38 184
Draw-Text $bg "BARCOOS  ·  NAVEGA LIBRE" "Segoe UI" 13 (Alpha $gold 235) 258 46 "Bold"
Draw-Text $bg "Bienvenido a BarcoOS" "Segoe UI" 42 (Col "#f5fafc") 256 70 "Bold"
Draw-Text $bg "Un barco listo para tu propio rumbo." "Segoe UI" 17 (Col "#b8d8e4") 258 132
Draw-Text $bg "Instalador gráfico  ·  Calamares  ·  Software opcional" "Segoe UI" 13 (Alpha $aqua 210) 258 174
Save-Canvas $banner (Join-Path $calamaresBranding "banner.png")

# Bienvenida del instalador.
$welcome = New-Canvas 700 430
$bg = $welcome.Graphics
$bg.Clear((Col "#f5f9fc"))
$welcomeRect = New-Object System.Drawing.RectangleF -ArgumentList @(0, 0, 700, 430)
$welcomeBg = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList @(
    $welcomeRect,
    (Col "#f7fbfd"),
    (Col "#e7f2f6"),
    [float]90
)
$bg.FillRectangle($welcomeBg, $welcomeRect)
$welcomeBg.Dispose()

$decor = New-Object System.Drawing.SolidBrush -ArgumentList (Alpha $teal 18)
$bg.FillEllipse($decor, 510, -70, 260, 260)
$bg.FillEllipse($decor, -80, 310, 220, 220)
$decor.Dispose()

$wavePen = New-Object System.Drawing.Pen -ArgumentList (Alpha $teal 90), 3
$bg.DrawBezier($wavePen, 0, 382, 120, 362, 180, 402, 300, 382)
$bg.DrawBezier($wavePen, 300, 382, 420, 362, 520, 402, 700, 372)
$wavePen.Dispose()

Draw-LogoMark $bg 52 66 174
Draw-Text $bg "Bienvenido a" "Segoe UI" 23 (Col "#36576a") 258 78
Draw-Text $bg "BarcoOS" "Segoe UI" 58 (Col "#071a2b") 256 104 "Bold"
$goldLine = New-Object System.Drawing.Pen -ArgumentList $gold, 4
$bg.DrawLine($goldLine, 260, 184, 424, 184)
$goldLine.Dispose()
Draw-Text $bg "Tu barco," "Segoe UI" 20 (Col "#496576") 260 208
Draw-Text $bg "listo para navegar." "Segoe UI" 20 (Col "#496576") 260 236
Draw-Text $bg "Calamares  ·  Flatpak  ·  Barco Store" "Segoe UI" 13 (Col "#0e7c86") 260 294 "Bold"
Save-Canvas $welcome (Join-Path $calamaresBranding "welcome.png")

# Capturas para el selector de software.
New-ChooserShot (Join-Path $calamaresBranding "software-oficina.png") `
    "Oficina" `
    "Trabaja con documentos, hojas de cálculo y presentaciones." `
    @("LibreOffice completo", "Corrección en español", "Formatos de Microsoft Office") `
    "#f4b942" "oficina"

New-ChooserShot (Join-Path $calamaresBranding "software-multimedia.png") `
    "Multimedia" `
    "Reproduce, edita y comparte audio y vídeo." `
    @("VLC para todos los formatos", "FFmpeg y códecs", "Descargas con yt-dlp") `
    "#16a6a1" "multimedia"

New-ChooserShot (Join-Path $calamaresBranding "software-diseno.png") `
    ("Dise" + $N + "o y creatividad") `
    "Herramientas para imágenes, vectores y pintura digital." `
    @("GIMP para fotografía", "Inkscape para vectores", "Krita para ilustración") `
    "#e58f65" "diseno"

New-ChooserShot (Join-Path $calamaresBranding "software-desarrollo.png") `
    "Desarrollo" `
    "Un entorno listo para programar y compilar." `
    @("Git y base-devel", "Visual Studio Code", "Herramientas de terminal") `
    "#7fd4cf" "desarrollo"

New-ChooserShot (Join-Path $calamaresBranding "software-educacion.png") `
    ("Educaci" + $O + "n") `
    "Aprende jugando con actividades para todas las edades." `
    @("GCompris y sus actividades", "Matemáticas, ciencias e idiomas", "Pensado para niños") `
    "#f4b942" "educacion"

New-ChooserShot (Join-Path $calamaresBranding "software-impresion.png") `
    ("Impresi" + $O + "n") `
    "Configura impresoras y genera documentos PDF." `
    @("CUPS y controladores", "Impresión a PDF", "Utilidades de configuración") `
    "#b8e3e3" "impresion"

# Fondo del menú Syslinux.
$splash = New-Canvas 640 480
$bg = $splash.Graphics
$splashRect = New-Object System.Drawing.RectangleF -ArgumentList @(0, 0, 640, 480)
$splashBg = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList @(
    $splashRect,
    (Col "#071a2b"),
    (Col "#0a3e4d"),
    [float]30
)
$bg.FillRectangle($splashBg, $splashRect)
$splashBg.Dispose()
$splashRing = New-Object System.Drawing.Pen -ArgumentList (Alpha $aqua 20), 2
$bg.DrawEllipse($splashRing, 360, -130, 400, 400)
$bg.DrawEllipse($splashRing, 430, -60, 260, 260)
$splashRing.Dispose()
Draw-Boat $bg 330 150 300 -NoBackground
Draw-Text $bg "BarcoOS" "Segoe UI" 28 (Alpha $white 85) 34 420 "Bold"
Draw-Text $bg "Instalador" "Segoe UI" 14 (Alpha $aqua 90) 164 430
Save-Canvas $splash (Join-Path $Root "iso/syslinux/splash.png")

Write-Host "Recursos generados."
