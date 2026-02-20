Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Image]::FromFile('f:\Work\2026\songkouqi\songkouqi\new_songkouqi\songkouqi\android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png')
$bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::Transparent)
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddArc(0, 0, $img.Width, $img.Height, 0, 360)
$g.SetClip($path)
$g.DrawImage($img, 0, 0)
$bmp.Save('f:\Work\2026\songkouqi\songkouqi\new_songkouqi\songkouqi\new_icon.png', [System.Drawing.Imaging.ImageFormat]::Png)
$img.Dispose()
$bmp.Dispose()
$g.Dispose()