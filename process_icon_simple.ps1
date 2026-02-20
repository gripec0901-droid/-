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

# Create icons
$sizes = @(48, 72, 96, 144, 192)
$sizeNames = @('mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi')

Write-Host "Generating different sizes..."

for ($i = 0; $i -lt $sizes.Count; $i++) {
    $size = $sizes[$i]
    $sizeName = $sizeNames[$i]
    
    # Create square canvas
    $iconBmp = New-Object System.Drawing.Bitmap($size, $size)
    $iconG = [System.Drawing.Graphics]::FromImage($iconBmp)
    $iconG.Clear([System.Drawing.Color]::Transparent)
    $iconG.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    
    # Draw image (full size, centered)
    $maxDim = [Math]::Max($img.Width, $img.Height)
    $scale = $size / $maxDim
    $targetWidth = [int]($img.Width * $scale)
    $targetHeight = [int]($img.Height * $scale)
    $offsetX = ($size - $targetWidth) / 2
    $offsetY = ($size - $targetHeight) / 2
    
    $iconRect = New-Object System.Drawing.Rectangle([int]$offsetX, [int]$offsetY, $targetWidth, $targetHeight)
    $iconG.DrawImage($img, $iconRect)
    
    # Save to Android resource directory
    $androidPath = "f:\Work\2026\songkouqi\songkouqi\new_songkouqi\android\app\src\main\res\mipmap-$sizeName\ic_launcher.png"
    $iconBmp.Save($androidPath, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Host "Generated: $sizeName ($size x $size)"
}

# Cleanup
$img.Dispose()

Write-Host "Done! Now run flutter run to install to phone."
