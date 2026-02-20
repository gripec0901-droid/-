Add-Type -AssemblyName System.Drawing

# 查找图片文件
$imgPath = Get-ChildItem -Path "f:\Work\2026\songkouqi\songkouqi\new_songkouqi" -Filter "*开发打工人*.png" | Select-Object -First 1 -ExpandProperty FullName

if (-not $imgPath) {
    Write-Host "找不到图片文件"
    exit
}

Write-Host "正在处理图片: $imgPath"

# 读取原始图片
$img = [System.Drawing.Image]::FromFile($imgPath)
Write-Host "原始图片尺寸: $($img.Width) x $($img.Height)"

# 创建一个新的位图来处理
$bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::Transparent)

# 绘制原始图片
$g.DrawImage($img, 0, 0)

# 找到图片的边界（去除白色背景）
Write-Host "正在分析图片边界..."
$minX = $bmp.Width
$minY = $bmp.Height
$maxX = 0
$maxY = 0

for ($y = 0; $y -lt $bmp.Height; $y++) {
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        $pixel = $bmp.GetPixel($x, $y)
        # 检查像素是否不是纯白色
        if ($pixel.R -lt 250 -or $pixel.G -lt 250 -or $pixel.B -lt 250) {
            if ($x -lt $minX) { $minX = $x }
            if ($y -lt $minY) { $minY = $y }
            if ($x -gt $maxX) { $maxX = $x }
            if ($y -gt $maxY) { $maxY = $y }
        }
    }
}

# 添加一点边距
$margin = 20
$minX = [Math]::Max(0, $minX - $margin)
$minY = [Math]::Max(0, $minY - $margin)
$maxX = [Math]::Min($bmp.Width - 1, $maxX + $margin)
$maxY = [Math]::Min($bmp.Height - 1, $maxY + $margin)

$cropWidth = $maxX - $minX + 1
$cropHeight = $maxY - $minY + 1

Write-Host "裁剪区域: X=$minX, Y=$minY, Width=$cropWidth, Height=$cropHeight"

# 创建裁剪后的图片
$croppedBmp = New-Object System.Drawing.Bitmap($cropWidth, $cropHeight)
$croppedG = [System.Drawing.Graphics]::FromImage($croppedBmp)
$croppedG.Clear([System.Drawing.Color]::Transparent)

# 绘制裁剪区域
$destRect = New-Object System.Drawing.Rectangle(0, 0, $cropWidth, $cropHeight)
$srcRect = New-Object System.Drawing.Rectangle($minX, $minY, $cropWidth, $cropHeight)
$croppedG.DrawImage($img, $destRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)

# 保存裁剪后的原始图片
$croppedPath = 'f:\Work\2026\songkouqi\songkouqi\new_songkouqi\cropped_icon.png'
$croppedBmp.Save($croppedPath, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Host "裁剪后的图片已保存: $croppedPath"

# 创建不同尺寸的图标
$sizes = @(48, 72, 96, 144, 192)
$sizeNames = @('mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi')

Write-Host "正在生成不同尺寸的图标..."

for ($i = 0; $i -lt $sizes.Count; $i++) {
    $size = $sizes[$i]
    $sizeName = $sizeNames[$i]
    
    # 计算缩放比例，确保图片是正方形
    $maxDim = [Math]::Max($cropWidth, $cropHeight)
    $scale = $size / $maxDim
    
    # 计算目标尺寸（保持比例）
    $targetWidth = [int]($cropWidth * $scale)
    $targetHeight = [int]($cropHeight * $scale)
    
    # 创建正方形画布
    $iconBmp = New-Object System.Drawing.Bitmap($size, $size)
    $iconG = [System.Drawing.Graphics]::FromImage($iconBmp)
    $iconG.Clear([System.Drawing.Color]::Transparent)
    $iconG.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    
    # 计算居中位置
    $offsetX = ($size - $targetWidth) / 2
    $offsetY = ($size - $targetHeight) / 2
    
    # 绘制图标
    $iconRect = New-Object System.Drawing.Rectangle([int]$offsetX, [int]$offsetY, $targetWidth, $targetHeight)
    $iconG.DrawImage($croppedBmp, $iconRect)
    
    # 保存到Android资源目录
    $androidPath = "f:\Work\2026\songkouqi\songkouqi\new_songkouqi\android\app\src\main\res\mipmap-$sizeName\ic_launcher.png"
    $iconBmp.Save($androidPath, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Host "已生成: $sizeName ($size x $size) -> $androidPath"
}

# 清理资源
$img.Dispose()
$bmp.Dispose()
$g.Dispose()
$croppedBmp.Dispose()
$croppedG.Dispose()

Write-Host "`n✅ APP图标处理完成！"
Write-Host "现在可以运行 flutter run 来安装到手机上了。"
