$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$img=[Drawing.Bitmap]::new(1024,2048)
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
'মুদিখানা|GENERAL STORES|194637|FFF2CF|FFBA38',
'ওষুধের দোকান|PHARMACY|F4F3DD|006953|CC3932',
'চা ও জলখাবার|TEA & SNACKS|952D20|FFF3CC|F7BC39',
'গাড়ি মেরামত|MOTOR WORKS|172E4C|FFFFFF|F98933',
'টায়ারের দোকান|TYRES|F7C744|202428|AC251D',
'গাড়ি ধোয়া|CAR WASH|18518B|FFFFFF|7FE1E3',
'ব্যাঙ্ক|BANK|F2EBD2|273463|B64325',
'বইপত্র|BOOKS & STATIONERY|552343|FFF0CC|E79C50'
)
for($i=0;$i -lt 8;$i++){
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
$img.Save("$PWD\bengal-signs.png",[Drawing.Imaging.ImageFormat]::Png)
$img.GetThumbnailImage(384,768,$null,[IntPtr]::Zero).Save("$PWD\sign-preview.png",[Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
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
Write-MipPixels $img 'signs.bgra'
$kerb=[Drawing.Bitmap]::new(512,64)
$g=[Drawing.Graphics]::FromImage($kerb)
$r=[Random]::new(88)
$g.FillRectangle((New-Ink '2074B7'),0,0,256,64)
$g.FillRectangle((New-Ink 'E4E3DB'),256,0,256,64)
for($i=0;$i -lt 2400;$i++){
 $paint=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb($r.Next(10,65),80,75,62))
 $g.FillRectangle($paint,$r.Next(512),$r.Next(64),$r.Next(1,7),$r.Next(1,3));$paint.Dispose()
}
$g.Dispose()
Write-MipPixels $kerb 'kerb.bgra'

