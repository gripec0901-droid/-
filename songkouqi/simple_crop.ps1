Add-Type -AssemblyName System.Drawing

# 创建一个新的简单图标（只保留中间的音频波形）
$width = 1024
$height = 1024

$bmp = New-Object System.Drawing.Bitmap($width, $height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::Transparent)

# 绘制中间的音频波形
$pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 240, 200), 10)
$centerX = $width / 2
$centerY = $height / 2
$waveHeight = $height * 0.3
$waveWidth = $width * 0.7
$barCount = 30
$barWidth = $waveWidth / $barCount

for ($i = 0; $i -lt $barCount; $i++) {
    $x = $centerX - $waveWidth / 2 + $i * $barWidth
    $barHeight = $waveHeight * (0.3 + 0.7 * [Math]::Sin($i * 0.5))
    $y1 = $centerY - $barHeight / 2
    $y2 = $centerY + $barHeight / 2
    $g.DrawLine($pen, $x, $y1, $x, $y2)
}

# 绘制底部的波浪
$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 250, 220))
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddArc(0, $height * 0.6, $width, $height * 0.4, 0, 180)
$path.CloseFigure()
$g.FillPath($brush, $path)

# 保存新图标
$savePath = 'f:\Work\2026\songkouqi\songkouqi\new_songkouqi\songkouqi\android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png'
$bmp.Save($savePath, [System.Drawing.Imaging.ImageFormat]::Png)

# 清理资源
$pen.Dispose()
$brush.Dispose()
$path.Dispose()
$g.Dispose()
$bmp.Dispose()

Write-Host "新图标创建完成：$savePath"