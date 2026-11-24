Add-Type -AssemblyName System.Drawing
$assetRoot = Join-Path $PSScriptRoot '../remaster/assets/hud'
foreach ($entry in @(@('heart',24),@('wetnap',32))) {
    $name = $entry[0]
    $extent = [int]$entry[1]
    $source = [Drawing.Bitmap]::new((Join-Path $assetRoot "$name-v1.png"))
    $target = [Drawing.Bitmap]::new($extent,$extent)
    $graphics = [Drawing.Graphics]::FromImage($target)
    try {
        $graphics.Clear([Drawing.Color]::Transparent)
        $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.DrawImage($source,[Drawing.Rectangle]::new(0,0,$extent,$extent),0,0,$source.Width,$source.Height,[Drawing.GraphicsUnit]::Pixel)
        $target.Save((Join-Path $assetRoot "$name-small-v1.png"),[Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $graphics.Dispose()
        $target.Dispose()
        $source.Dispose()
    }
}
