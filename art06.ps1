$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$img=[Drawing.Bitmap]::new(1024,1024)
$g=[Drawing.Graphics]::FromImage($img)
$g.SmoothingMode='AntiAlias'
$g.TextRenderingHint='AntiAliasGridFit'
$bn=[Drawing.Font]::new('Nirmala UI',84,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
$en=[Drawing.Font]::new('Bahnschrift',43,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
$align=[Drawing.StringFormat]::new()
$align.Alignment='Center'
$align.LineAlignment='Center'
function New-Ink($code){[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#'+$code))}

$rows=@(
'যাদবপুর ৮বি|JADAVPUR   8B   BUS   STAND|123860|FFFFFF|FFC63F',
'কলকাতা পুলিশ|KOLKATA    POLICE|F6F5E9|152E55|2776B6',
'৮বি   •   যাদবপুর|8B      JADAVPUR|FBC543|102949|B03C26',
'যাত্রী প্রতীক্ষালয়|PASSENGER    SHELTER|136563|FFFFFF|FFD276')
for($i=0;$i -lt 4;$i++){
 $b,$e,$bg,$fg,$ac=$rows[$i].Split('|')
 $y=$i*256
 $base=New-Ink $bg
 $letter=New-Ink $fg
 $trim=New-Ink $ac
 $g.FillRectangle($base,0,$y,1024,256)
 foreach($d in @(10,239)){$g.FillRectangle($trim,12,($y+$d),1000,7)}
 foreach($x in @(28,964)){$g.FillEllipse($trim,$x,($y+112),32,32)}
 $g.DrawString($b,$bn,$letter,[Drawing.RectangleF]::new(56,($y+18),912,155),$align)
 $g.DrawString($e,$en,$letter,[Drawing.RectangleF]::new(60,($y+157),904,72),$align)
 $base.Dispose();$letter.Dispose();$trim.Dispose()
}
$g.Dispose()
$img.Save("$PWD\Jadavpur06.png",[Drawing.Imaging.ImageFormat]::Png)
