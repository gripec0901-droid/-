Add-Type -AssemblyName System.Drawing

# 读取原始图标
$imgPath = 'f:\Work\2026\songkouqi\songkouqi\new_songkouqi\songkouqi\android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png'
$img = [System.Drawing.Image]::FromFile($imgPath)

# 创建一个新的透明背景图片
$bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::Transparent)

# 创建圆角路径（只保留中间内容）
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$radius = [Math]::Min($img.Width, $img.Height) * 0.25  # 圆角半径
$path.AddArc(0, 0, $radius * 2, $radius * 2, 180, 90)
$path.AddArc($img.Width - $radius * 2, 0, $radius * 2, $radius * 2, 270, 90)
$path.AddArc($img.Width - $radius * 2, $img.Height - $radius * 2, $radius * 2, $radius * 2, 0, 90)
$path.AddArc(0, $img.Height - $radius * 2, $radius * 2, $radius * 2, 90, 90)
$path.CloseFigure()

# 设置裁剪区域
$g.SetClip($path)

# 绘制图片（只保留中间内容）
$g.DrawImage($img, 0, 0)

# 保存新图标
$newImgPath = 'f:\Work\2026\songkouqi\songkouqi\new_songkouqi\songkouqi\new_icon.png'
$bmp.Save($newImgPath, [System.Drawing.Imaging.ImageFormat]::Png)

# 清理资源
$img.Dispose()
$bmp.Dispose()
$g.Dispose()

Write-Host "图标裁剪完成，保存到：$newImgPath"