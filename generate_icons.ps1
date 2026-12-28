Add-Type -AssemblyName System.Drawing

$srcPath = "C:\Users\keita_suzuki\.gemini\antigravity-ide\brain\68ecc5d2-b508-4587-a9ca-1a76e2592187\digroot_app_icon_1793882213110.jpg"
$baseDir = "E:\kyouno1kyokuapp"

if (-not (Test-Path $srcPath)) {
    Write-Error "Source image not found: $srcPath"
    exit 1
}

$srcImage = [System.Drawing.Bitmap]::FromFile($srcPath)

function Resize-And-Save($targetPath, $width, $height) {
    $parentDir = Split-Path $targetPath -Parent
    if (-not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    $destBmp = New-Object System.Drawing.Bitmap($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($destBmp)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

    $destRect = New-Object System.Drawing.Rectangle(0, 0, $width, $height)
    $graphics.DrawImage($srcImage, $destRect)
    $graphics.Dispose()

    # If file exists, remove it first
    if (Test-Path $targetPath) {
        Remove-Item $targetPath -Force
    }

    $destBmp.Save($targetPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $destBmp.Dispose()
    Write-Host "Created: $targetPath ($($width)x$($height))"
}

# 1. Master PNG
Resize-And-Save "$baseDir\app_icon.png" 1024 1024
Resize-And-Save "$baseDir\assets\icon\app_icon.png" 1024 1024

# 2. Android Mipmaps
Resize-And-Save "$baseDir\android\app\src\main\res\mipmap-mdpi\ic_launcher.png" 48 48
Resize-And-Save "$baseDir\android\app\src\main\res\mipmap-hdpi\ic_launcher.png" 72 72
Resize-And-Save "$baseDir\android\app\src\main\res\mipmap-xhdpi\ic_launcher.png" 96 96
Resize-And-Save "$baseDir\android\app\src\main\res\mipmap-xxhdpi\ic_launcher.png" 144 144
Resize-And-Save "$baseDir\android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png" 192 192

# 3. iOS AppIcon
$iosDir = "$baseDir\ios\Runner\Assets.xcassets\AppIcon.appiconset"
Resize-And-Save "$iosDir\Icon-App-20x20@1x.png" 20 20
Resize-And-Save "$iosDir\Icon-App-20x20@2x.png" 40 40
Resize-And-Save "$iosDir\Icon-App-20x20@3x.png" 60 60
Resize-And-Save "$iosDir\Icon-App-29x29@1x.png" 29 29
Resize-And-Save "$iosDir\Icon-App-29x29@2x.png" 58 58
Resize-And-Save "$iosDir\Icon-App-29x29@3x.png" 87 87
Resize-And-Save "$iosDir\Icon-App-40x40@1x.png" 40 40
Resize-And-Save "$iosDir\Icon-App-40x40@2x.png" 80 80
Resize-And-Save "$iosDir\Icon-App-40x40@3x.png" 120 120
Resize-And-Save "$iosDir\Icon-App-60x60@2x.png" 120 120
Resize-And-Save "$iosDir\Icon-App-60x60@3x.png" 180 180
Resize-And-Save "$iosDir\Icon-App-76x76@1x.png" 76 76
Resize-And-Save "$iosDir\Icon-App-76x76@2x.png" 152 152
Resize-And-Save "$iosDir\Icon-App-83.5x83.5@2x.png" 167 167
Resize-And-Save "$iosDir\Icon-App-1024x1024@1x.png" 1024 1024

# 4. Web Icons
Resize-And-Save "$baseDir\web\icons\Icon-192.png" 192 192
Resize-And-Save "$baseDir\web\icons\Icon-512.png" 512 512
Resize-And-Save "$baseDir\web\icons\Icon-maskable-192.png" 192 192
Resize-And-Save "$baseDir\web\icons\Icon-maskable-512.png" 512 512
Resize-And-Save "$baseDir\web\favicon.png" 32 32

$srcImage.Dispose()
Write-Host "All icons generated successfully!"
