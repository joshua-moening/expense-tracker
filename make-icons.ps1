Add-Type -AssemblyName System.Drawing

function New-AppIcon([int]$size, [string]$path) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

  $corner = [Math]::Max(8, [int]($size * 0.2))
  $d = $corner * 2
  $pathObj = New-Object System.Drawing.Drawing2D.GraphicsPath
  $pathObj.AddArc(0, 0, $d, $d, 180, 90)
  $pathObj.AddArc($size - $d, 0, $d, $d, 270, 90)
  $pathObj.AddArc($size - $d, $size - $d, $d, $d, 0, 90)
  $pathObj.AddArc(0, $size - $d, $d, $d, 90, 90)
  $pathObj.CloseFigure()

  $blue = [System.Drawing.Color]::FromArgb(37, 99, 235)
  $brush = New-Object System.Drawing.SolidBrush($blue)
  $g.FillPath($brush, $pathObj)

  $font = New-Object System.Drawing.Font(
    "Arial",
    ($size * 0.55),
    [System.Drawing.FontStyle]::Bold,
    [System.Drawing.GraphicsUnit]::Pixel
  )
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = [System.Drawing.StringAlignment]::Center
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Center

  $white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
  $textRect = New-Object System.Drawing.RectangleF(0, (-$size * 0.03), $size, $size)
  $g.DrawString("$", $font, $white, $textRect, $sf)

  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Host "Created $path"
}

New-AppIcon 512 "icon-512.png"
New-AppIcon 192 "icon-192.png"
New-AppIcon 180 "apple-touch-icon.png"
