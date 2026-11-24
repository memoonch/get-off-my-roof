Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies @('System.Drawing.Common','System.Drawing.Primitives','System.Private.Windows.GdiPlus','System.Private.Windows.Core') -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
public static class HudSpritePreparation {
 public static void Fit(string input,string output,int size) {
  using(var source=new Bitmap(input)) {
   var rect=new Rectangle(0,0,source.Width,source.Height);
   var bits=source.LockBits(rect,ImageLockMode.ReadOnly,PixelFormat.Format32bppArgb);
   byte[] pixels=new byte[Math.Abs(bits.Stride)*source.Height];Marshal.Copy(bits.Scan0,pixels,0,pixels.Length);
   int left=source.Width,top=source.Height,right=0,bottom=0;
   for(int y=0;y<source.Height;y++)for(int x=0;x<source.Width;x++)if(pixels[y*bits.Stride+x*4+3]>10){left=Math.Min(left,x);top=Math.Min(top,y);right=Math.Max(right,x);bottom=Math.Max(bottom,y);}
   source.UnlockBits(bits);
   if(right<left)throw new Exception("Empty generated sprite: "+input);
   using(var target=new Bitmap(size,size))using(var g=Graphics.FromImage(target)) {
    g.Clear(Color.Transparent);g.InterpolationMode=InterpolationMode.HighQualityBicubic;
    int w=right-left+1,h=bottom-top+1;float scale=Math.Min((size-4f)/w,(size-4f)/h);
    var dest=new Rectangle((int)((size-w*scale)/2),(int)((size-h*scale)/2),(int)(w*scale),(int)(h*scale));
    g.DrawImage(source,dest,left,top,w,h,GraphicsUnit.Pixel);target.Save(output,ImageFormat.Png);
   }
  }
 }
}
'@
$assetRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../remaster/assets/hud/icons'))
$names = @('wave-flag','time-clock','points-star','combo-flame','mute-speaker','tutorial-book')
$frames = @()
foreach ($name in $names) {
    foreach ($size in @(128,32)) {
        [HudSpritePreparation]::Fit((Join-Path $assetRoot "$name-source-v1.png"),(Join-Path $assetRoot "$name-$size-v1.png"),$size)
    }
}
foreach ($size in @(128,32)) {
    $atlas = [Drawing.Bitmap]::new($size*3,$size*2)
    $g = [Drawing.Graphics]::FromImage($atlas)
    $g.Clear([Drawing.Color]::Transparent)
    for ($i=0;$i -lt $names.Length;$i++) {
        $icon=[Drawing.Bitmap]::new((Join-Path $assetRoot "$($names[$i])-$size-v1.png"))
        $x=($i%3)*$size;$y=[Math]::Floor($i/3)*$size
        $g.DrawImageUnscaled($icon,[int]$x,[int]$y);$icon.Dispose()
        if($size -eq 128){$frames+=@{name=$names[$i];x=[int]$x;y=[int]$y;width=128;height=128}}
    }
    $atlas.Save((Join-Path $assetRoot "hud-icons-$size-v1.png"),[Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose();$atlas.Dispose()
}
@{atlas='hud-icons-128-v1.png';smallAtlas='hud-icons-32-v1.png';columns=3;rows=2;frames=$frames} | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $assetRoot 'sprites.json')
$preview=[Drawing.Bitmap]::new(780,460);$g=[Drawing.Graphics]::FromImage($preview)
$g.Clear([Drawing.ColorTranslator]::FromHtml('#fff0d1'))
$font=[Drawing.Font]::new('Arial',16,[Drawing.FontStyle]::Bold)
$brush=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#653713'))
for($i=0;$i -lt $names.Length;$i++){
    $x=($i%3)*260;$y=[int][Math]::Floor($i/3)*230
    $icon=[Drawing.Bitmap]::new((Join-Path $assetRoot "$($names[$i])-128-v1.png"));$g.DrawImageUnscaled($icon,$x+66,$y+18);$icon.Dispose()
    $g.DrawString($names[$i].Replace('-',' '),$font,$brush,[single]($x+35),[single]($y+155))
    $small=[Drawing.Bitmap]::new((Join-Path $assetRoot "$($names[$i])-32-v1.png"));$g.DrawImageUnscaled($small,$x+114,$y+190);$small.Dispose()
}
$preview.Save((Join-Path $assetRoot 'hud-icons-preview-v1.png'),[Drawing.Imaging.ImageFormat]::Png)
$font.Dispose();$brush.Dispose();$g.Dispose();$preview.Dispose()
