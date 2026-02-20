Add-Type -AssemblyName System.Drawing

# Set image path
$imgPath = 'f:\Work\2026\songkouqi\songkouqi\new_songkouqi\app_icon_source.png'

if (-not (Test-Path $imgPath)) {
    Write-Host "Cannot find image file: $imgPath"
    exit
}

Write-Host "Processing image: $imgPath"

# Read original image
$img = [System.Drawing.Image]::FromFile($imgPath)
Write-Host "Original size: $($img.Width) x $($img.Height)"

# Create bitmap to analyze
$bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::Transparent)
$g.DrawImage($img, 0, 0)

# Find image bounds (remove white background)
Write-Host "Analyzing image bounds..."
$minX = $bmp.Width
$minY = $bmp.Height
$maxX = 0
$maxY = 0

for ($y = 0; $y -lt $bmp.Height; $y++) {
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        $pixel = $bmp.GetPixel($x, $y)
        # Check if pixel is not white and not transparent
        $isWhite = ($pixel.R -gt 250 -and $pixel.G -gt 250 -and $pixel.B -gt 250)
        if (-not $isWhite -or $pixel.A -lt 255) {
            if ($x -lt $minX) { $minX = $x }
            if ($y -lt $minY) { $minY = $y }
            if ($x -gt $maxX) { $maxX = $x }
            if ($y -gt $maxY) { $maxY = $y }
        }
    }
}

# Add margin
$margin = 50
$minX = [Math]::Max(0, $minX - $margin)
$minY = [Math]::Max(0, $minY - $margin)
$maxX = [Math]::Min($bmp.Width - 1, $maxX + $margin)
$maxY = [Math]::Min($bmp.Height - 1, $maxY + $margin)

$cropWidth = $maxX - $minX + 1
$cropHeight = $maxY - $minY + 1

Write-Host "Crop area: X=$minX, Y=$minY, Width=$cropWidth, Height=$cropHeight"

# Create cropped image
$croppedBmp = New-Object System.Drawing.Bitmap($cropWidth, $cropHeight)
$croppedG = [System.Drawing.Graphics]::FromImage($croppedBmp)
$croppedG.Clear([System.Drawing.Color]::Transparent)
$destRect = New-Object System.Drawing.Rectangle(0, 0, $cropWidth, $cropHeight)
$srcRect = New-Object System.Drawing.Rectangle($minX, $minY, $cropWidth, $cropHeight)
$croppedG.DrawImage($img, $destRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)

# Save cropped image
$croppedPath = 'f:\Work\2026\songkouqi\songkouqi\new_songkouqi\cropped_icon.png'
$croppedBmp.Save($croppedPath, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Host "Cropped image saved: $croppedPath"

# Create icons
$sizes = @(48, 72, 96, 144, 192)
$sizeNames = @('mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi')

Write-Host "Generating different sizes..."

for ($i = 0; $i -lt $sizes.Count; $i++) {
    $size = $sizes[$i]
    $sizeName = $sizeNames[$i]
    
    # Make square
    $maxDim = [Math]::Max($cropWidth, $cropHeight)
    $scale = $size / $maxDim
    $targetWidth = [int]($cropWidth * $scale)
    $targetHeight = [int]($cropHeight * $scale)
    
    $iconBmp = New-Object System.Drawing.Bitmap($size, $size)
    $iconG = [System.Drawing.Graphics]::FromImage($iconBmp)
    $iconG.Clear([System.Drawing.Color]::Transparent)
    $iconG.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    
    $offsetX = ($size - $targetWidth) / 2
    $offsetY = ($size - $targetHeight) / 2
    
    $iconRect = New-Object System.Drawing.Rectangle([int]$offsetX, [int]$offsetY, $targetWidth, $targetHeight)
    $iconG.DrawImage($croppedBmp, $iconRect)
    
    $androidPath = "f:\Work\2026\songkouqi\songkouqi\new_songkouqi\android\app\src\main\res\mipmap-$sizeName\ic_launcher.png"
    $iconBmp.Save($androidPath, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Host "Generated: $sizeName ($size x $size)"
}

# Cleanup
$img.Dispose()
$bmp.Dispose()
$g.Dispose()
$croppedBmp.Dispose()
$croppedG.Dispose()

Write-Host "Done! Now build and install the app."
