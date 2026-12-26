$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$img=[Drawing.Bitmap]::new(1024,4096)
$g=[Drawing.Graphics]::FromImage($img)
$g.SmoothingMode='AntiAlias'
$g.TextRenderingHint='AntiAliasGridFit'
$bn=[Drawing.Font]::new('Nirmala UI',95,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
$en=[Drawing.Font]::new('Bahnschrift',43,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
$align=[Drawing.StringFormat]::new()
$align.Alignment='Center'
$align.LineAlignment='Center'
function New-Ink($code){[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#'+$code))}

$rows=@(
'পাড়ার চা|CHA  •  BISCUITS  •  TOAST|9F3525|FFF2CF|F5BB48',
'মিষ্টির দোকান|SWEETS  &  CURD|621733|FFF5CD|FBC47E',
'চপ ও সিঙাড়া|HOT   SNACKS|174A42|FFF1C3|F3B64E',
'সবজি বাজার|FRESH   VEGETABLES|ECCD7A|1D4239|A63E27',
'অটো স্ট্যান্ড|AUTO   STAND|174C39|FFEA86|EAB42E',
'বাস স্টপ|BUS   STOP|194C8A|FFFFFF|F7B434',
'পেট্রোল   ডিজেল|PETROL     •     DIESEL|123655|FFFFFF|F69025',
'ধীরে চলুন|DRIVE   SLOWLY|F0DA98|92281E|204833',
'পুকুর বাঁচান|KEEP  OUR  PONDS  CLEAN|216B69|FFF5CE|E9AE42',
'আমাদের পাড়া|KEEP  OUR  STREETS  CLEAN|F2E2C4|184182|AD402A',
'বইমেলা|BOOK   FAIR|973525|FFF5D3|132C3F',
'সাংস্কৃতিক সন্ধ্যা|MUSIC   &   THEATRE|3B3461|F8ECC3|F5AD37')
for($i=0;$i -lt 12;$i++){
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

foreach($i in 12..15){
 $y=$i*256
 $g.FillRectangle((New-Ink (@('3F7884','9E5541','EBD7A7','192E36')[$i-12])),0,$y,1024,256)
 if($i -lt 14){
  for($k=0;$k -lt 256;$k+=12){
   $g.FillRectangle((New-Ink '303638'),0,($y+$k),1024,2)
   $g.FillRectangle((New-Ink 'A89C8C'),0,($y+$k+2),1024,1)
  }
 }elseif($i -eq 14){
  for($k=0;$k -lt 1024;$k+=64){$g.FillRectangle((New-Ink 'AC422C'),$k,$y,32,256)}
 }else{
  $pen=[Drawing.Pen]::new([Drawing.Color]::FromArgb(210,155,144,114),5)
  for($k=-128;$k -lt 1200;$k+=64){$g.DrawLine($pen,$k,$y,($k+128),($y+256));$g.DrawLine($pen,$k,$y,($k-128),($y+256))}
 }
}
$r=[Random]::new(88)
for($i=0;$i -lt 17000;$i++){
 $c=$r.Next(30,235)
 $p=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb($r.Next(14,65),$c,$c,$c))
 $g.FillRectangle($p,$r.Next(1024),$r.Next(4096),$r.Next(1,9),$r.Next(1,4));$p.Dispose()
}
$g.Dispose()
$img.GetThumbnailImage(256,1024,$null,[IntPtr]::Zero).Save("$PWD\Boards04.png",[Drawing.Imaging.ImageFormat]::Png)
function Write-MipPixels($bitmap,$file) {
 $w=$bitmap.Width; $h=$bitmap.Height
 $out=[IO.File]::Create("$PWD\$file")
 while($true){
  $buf=[Drawing.Bitmap]::new($w,$h)
  $p=[Drawing.Graphics]::FromImage($buf)
  $p.InterpolationMode='HighQualityBicubic'
  $p.DrawImage($bitmap,0,0,$w,$h)
  $p.Dispose()
  $data=$buf.LockBits([Drawing.Rectangle]::new(0,0,$w,$h),'ReadOnly','Format32bppArgb')
  $bytes=[byte[]]::new($w*$h*4)
  [Runtime.InteropServices.Marshal]::Copy($data.Scan0,$bytes,0,$bytes.Length)
  $out.Write($bytes,0,$bytes.Length)
  $buf.UnlockBits($data);$buf.Dispose()
  if($w -eq 1 -and $h -eq 1){break}
  $w=[Math]::Max(1,[int]($w/2));$h=[Math]::Max(1,[int]($h/2))
 }
 $out.Dispose()
}

Write-MipPixels $img 'boards04.bgra'
$pal=[Drawing.Bitmap]::new(512,32)
$g=[Drawing.Graphics]::FromImage($pal)
$i=0
foreach($tone in '23272B','FAE5B7','266D77','AF432C','E5A425','78543D','B4AAA0','305D43','8B9951','C3BB7C','4F5147','2979B9','B77A4F','8AB5AF','F2F1DD','3C4957'){
 $g.FillRectangle((New-Ink $tone),($i*32),0,32,32);$i++
}
$g.Dispose()
Write-MipPixels $pal 'paint04.bgra'
