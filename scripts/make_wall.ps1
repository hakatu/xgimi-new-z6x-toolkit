param([string]$In, [string]$Out, [double]$Brightness = 0.45)

Add-Type -AssemblyName System.Drawing
$src = [System.Drawing.Image]::FromFile($In)
$W = 1920; $H = 1080

$bmp = New-Object System.Drawing.Bitmap($W, $H)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality

$scale = [Math]::Max($W / $src.Width, $H / $src.Height)
$dw = [int]($src.Width * $scale); $dh = [int]($src.Height * $scale)
$dx = [int](($W - $dw) / 2); $dy = [int](($H - $dh) / 2)
$g.DrawImage($src, $dx, $dy, $dw, $dh)

$b = New-Object System.Drawing.Bitmap($W, $H)
$g2 = [System.Drawing.Graphics]::FromImage($b)
$cm = New-Object System.Drawing.Imaging.ColorMatrix
$cm.Matrix00 = [single]$Brightness
$cm.Matrix11 = [single]$Brightness
$cm.Matrix22 = [single]($Brightness * 0.97)
$cm.Matrix33 = [single]1
$cm.Matrix44 = [single]1
$ia = New-Object System.Drawing.Imaging.ImageAttributes
$ia.SetColorMatrix($cm)
$rect = New-Object System.Drawing.Rectangle(0, 0, $W, $H)
$g2.DrawImage($bmp, $rect, 0, 0, $W, $H, [System.Drawing.GraphicsUnit]::Pixel, $ia)
$g2.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality

$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddEllipse([int](-$W * 0.25), [int](-$H * 0.35), [int]($W * 1.5), [int]($H * 1.7))
$pgb = New-Object System.Drawing.Drawing2D.PathGradientBrush($path)
$pgb.CenterColor = [System.Drawing.Color]::FromArgb(0, 0, 0, 0)
$pgb.SurroundColors = @([System.Drawing.Color]::FromArgb(165, 0, 0, 0))
$g2.FillPath($pgb, $path)

$rectTop = New-Object System.Drawing.Rectangle -ArgumentList 0,0,$W,300
$top = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList $rectTop,([System.Drawing.Color]::FromArgb(175,0,0,0)),([System.Drawing.Color]::FromArgb(0,0,0,0)),([System.Drawing.Drawing2D.LinearGradientMode]::Vertical)
$g2.FillRectangle($top, 0, 0, $W, 300)

$rectBot = New-Object System.Drawing.Rectangle -ArgumentList 0,($H-340),$W,340
$bot = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList $rectBot,([System.Drawing.Color]::FromArgb(0,0,0,0)),([System.Drawing.Color]::FromArgb(190,0,0,0)),([System.Drawing.Drawing2D.LinearGradientMode]::Vertical)
$g2.FillRectangle($bot, 0, $H - 340, $W, 340)

$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]82)
$b.Save($Out, $codec, $ep)

$g.Dispose(); $g2.Dispose(); $bmp.Dispose(); $b.Dispose(); $src.Dispose()
Write-Output "$Out $((Get-Item $Out).Length) bytes"
