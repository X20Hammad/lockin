# Generate Android and iOS app icons from the original Lockin brand artwork.
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Drawing

$imageHelpers = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

public static class LauncherIconImage
{
    public static Rectangle FindForegroundBounds(Bitmap image, Color background)
    {
        int left = image.Width;
        int top = image.Height;
        int right = -1;
        int bottom = -1;

        for (int y = 0; y < image.Height; y++)
        {
            for (int x = 0; x < image.Width; x++)
            {
                Color pixel = image.GetPixel(x, y);
                int difference = Math.Max(
                    Math.Abs(pixel.R - background.R),
                    Math.Max(
                        Math.Abs(pixel.G - background.G),
                        Math.Abs(pixel.B - background.B)));

                if (difference > 48)
                {
                    left = Math.Min(left, x);
                    top = Math.Min(top, y);
                    right = Math.Max(right, x);
                    bottom = Math.Max(bottom, y);
                }
            }
        }

        if (right < left || bottom < top)
        {
            throw new InvalidOperationException("No foreground artwork was found.");
        }

        return Rectangle.FromLTRB(left, top, right + 1, bottom + 1);
    }

    public static Bitmap CreateAdaptiveForeground(
        Bitmap source,
        Rectangle bounds,
        Color background,
        int canvasSize,
        int safeZoneSize)
    {
        double scale = Math.Min(
            (double)safeZoneSize / bounds.Width,
            (double)safeZoneSize / bounds.Height);
        int width = (int)Math.Round(bounds.Width * scale);
        int height = (int)Math.Round(bounds.Height * scale);
        Rectangle destination = new Rectangle(
            (canvasSize - width) / 2,
            (canvasSize - height) / 2,
            width,
            height);

        Bitmap result = new Bitmap(
            canvasSize,
            canvasSize,
            PixelFormat.Format32bppArgb);

        using (Graphics graphics = Graphics.FromImage(result))
        {
            graphics.Clear(background);
            graphics.CompositingQuality = CompositingQuality.HighQuality;
            graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
            graphics.PixelOffsetMode = PixelOffsetMode.HighQuality;
            graphics.DrawImage(
                source,
                destination,
                bounds,
                GraphicsUnit.Pixel);
        }

        for (int y = 0; y < canvasSize; y++)
        {
            for (int x = 0; x < canvasSize; x++)
            {
                Color pixel = result.GetPixel(x, y);
                int difference = Math.Max(
                    Math.Abs(pixel.R - background.R),
                    Math.Max(
                        Math.Abs(pixel.G - background.G),
                        Math.Abs(pixel.B - background.B)));

                if (difference <= 5)
                {
                    result.SetPixel(x, y, Color.Transparent);
                    continue;
                }

                double alpha = Math.Min(1.0, (difference - 5) / 35.0);
                int alphaByte = (int)Math.Round(alpha * 255);
                int red = Unblend(pixel.R, background.R, alpha);
                int green = Unblend(pixel.G, background.G, alpha);
                int blue = Unblend(pixel.B, background.B, alpha);

                result.SetPixel(
                    x,
                    y,
                    Color.FromArgb(alphaByte, red, green, blue));
            }
        }

        return result;
    }

    public static Bitmap Resize(Bitmap source, int width, int height)
    {
        Bitmap result = new Bitmap(
            width,
            height,
            PixelFormat.Format32bppArgb);

        using (Graphics graphics = Graphics.FromImage(result))
        {
            graphics.CompositingMode = CompositingMode.SourceCopy;
            graphics.CompositingQuality = CompositingQuality.HighQuality;
            graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
            graphics.PixelOffsetMode = PixelOffsetMode.HighQuality;
            graphics.DrawImage(source, new Rectangle(0, 0, width, height));
        }

        return result;
    }

    public static Bitmap ResizeOpaque(
        Bitmap source,
        int width,
        int height,
        Color background)
    {
        Bitmap result = new Bitmap(
            width,
            height,
            PixelFormat.Format24bppRgb);

        using (Graphics graphics = Graphics.FromImage(result))
        {
            graphics.Clear(background);
            graphics.CompositingQuality = CompositingQuality.HighQuality;
            graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
            graphics.PixelOffsetMode = PixelOffsetMode.HighQuality;
            graphics.DrawImage(source, new Rectangle(0, 0, width, height));
        }

        return result;
    }

    private static int Unblend(int pixel, int background, double alpha)
    {
        return Math.Max(
            0,
            Math.Min(
                255,
                (int)Math.Round((pixel - (1.0 - alpha) * background) / alpha)));
    }
}
'@

Add-Type -TypeDefinition $imageHelpers -ReferencedAssemblies System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$sourcePath = Join-Path $projectRoot 'assets\branding\lockin_logo.webp.jpeg'
$androidRes = Join-Path $projectRoot 'android\app\src\main\res'
$iosAppIcons = Join-Path $projectRoot 'ios\Runner\Assets.xcassets\AppIcon.appiconset'

if (-not (Test-Path -LiteralPath $sourcePath)) {
    throw "Brand source image was not found: $sourcePath"
}

$source = [System.Drawing.Bitmap]::new($sourcePath)
try {
    if ($source.Width -ne 2048 -or $source.Height -ne 2048) {
        throw "Expected a 2048x2048 source image, got $($source.Width)x$($source.Height)."
    }

    $background = $source.GetPixel(20, 20)
    $bounds = [LauncherIconImage]::FindForegroundBounds($source, $background)
    Write-Output ("Source: {0}x{1}; detected mark: {2}x{3}; background: #{4:X2}{5:X2}{6:X2}" -f `
        $source.Width, $source.Height, $bounds.Width, $bounds.Height, `
        $background.R, $background.G, $background.B)

    $densitySizes = @(
        @{ Name = 'mdpi'; Size = 48; ForegroundSize = 108 },
        @{ Name = 'hdpi'; Size = 72; ForegroundSize = 162 },
        @{ Name = 'xhdpi'; Size = 96; ForegroundSize = 216 },
        @{ Name = 'xxhdpi'; Size = 144; ForegroundSize = 324 },
        @{ Name = 'xxxhdpi'; Size = 192; ForegroundSize = 432 }
    )

    foreach ($density in $densitySizes) {
        $mipmapDirectory = Join-Path $androidRes "mipmap-$($density.Name)"
        $drawableDirectory = Join-Path $androidRes "drawable-$($density.Name)"
        New-Item -ItemType Directory -Force -Path $mipmapDirectory, $drawableDirectory | Out-Null

        $square = [LauncherIconImage]::ResizeOpaque(
            $source,
            $density.Size,
            $density.Size,
            $background)
        try {
            foreach ($iconName in @('ic_launcher.png', 'ic_launcher_round.png')) {
                $stream = [System.IO.File]::Open(
                    (Join-Path $mipmapDirectory $iconName),
                    [System.IO.FileMode]::Create)
                try {
                    $square.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
                }
                finally {
                    $stream.Dispose()
                }
            }
        }
        finally {
            $square.Dispose()
        }
    }

    $adaptiveForeground = [LauncherIconImage]::CreateAdaptiveForeground(
        $source,
        $bounds,
        $background,
        432,
        264)
    try {
        foreach ($density in $densitySizes) {
            $drawableDirectory = Join-Path $androidRes "drawable-$($density.Name)"
            $foreground = [LauncherIconImage]::Resize(
                $adaptiveForeground,
                $density.ForegroundSize,
                $density.ForegroundSize)
            try {
                $stream = [System.IO.File]::Open(
                    (Join-Path $drawableDirectory 'ic_launcher_foreground.png'),
                    [System.IO.FileMode]::Create)
                try {
                    $foreground.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
                }
                finally {
                    $stream.Dispose()
                }
            }
            finally {
                $foreground.Dispose()
            }
        }
    }
    finally {
        $adaptiveForeground.Dispose()
    }

    $adaptiveDirectory = Join-Path $androidRes 'mipmap-anydpi-v26'
    $valuesDirectory = Join-Path $androidRes 'values'
    New-Item -ItemType Directory -Force -Path $adaptiveDirectory, $valuesDirectory | Out-Null

    $backgroundColor = '#{0:X2}{1:X2}{2:X2}' -f $background.R, $background.G, $background.B
    $colorXml = @"
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">$backgroundColor</color>
</resources>
"@
    [System.IO.File]::WriteAllText(
        (Join-Path $valuesDirectory 'ic_launcher_background.xml'),
        $colorXml,
        [System.Text.UTF8Encoding]::new($false))

    $adaptiveXml = @"
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
"@
    foreach ($iconName in @('ic_launcher.xml', 'ic_launcher_round.xml')) {
        [System.IO.File]::WriteAllText(
            (Join-Path $adaptiveDirectory $iconName),
            $adaptiveXml,
            [System.Text.UTF8Encoding]::new($false))
    }

    $catalog = Get-Content -LiteralPath (Join-Path $iosAppIcons 'Contents.json') -Raw |
        ConvertFrom-Json
    foreach ($entry in $catalog.images) {
        if (-not $entry.filename) {
            continue
        }

        $sizeMatch = [regex]::Match($entry.size, '^([\d.]+)x')
        if (-not $sizeMatch.Success) {
            throw "Could not read the iOS icon size '$($entry.size)'."
        }

        $logicalSize = [double]::Parse(
            $sizeMatch.Groups[1].Value,
            [System.Globalization.CultureInfo]::InvariantCulture)
        $scaleMatch = [regex]::Match($entry.scale, '^([\d.]+)x$')
        if (-not $scaleMatch.Success) {
            throw "Could not read the iOS icon scale '$($entry.scale)'."
        }

        $scale = [double]::Parse(
            $scaleMatch.Groups[1].Value,
            [System.Globalization.CultureInfo]::InvariantCulture)
        $pixelSize = [int][Math]::Round($logicalSize * $scale)
        $icon = [LauncherIconImage]::ResizeOpaque(
            $source,
            $pixelSize,
            $pixelSize,
            $background)
        try {
            $stream = [System.IO.File]::Open(
                (Join-Path $iosAppIcons $entry.filename),
                [System.IO.FileMode]::Create)
            try {
                $icon.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
            }
            finally {
                $stream.Dispose()
            }
        }
        finally {
            $icon.Dispose()
        }
    }
}
finally {
    $source.Dispose()
}

if (-not (Test-Path -LiteralPath (Join-Path $iosAppIcons 'Icon-App-1024x1024@1x.png'))) {
    throw 'The iOS 1024x1024 marketing icon was not generated.'
}

Write-Output 'Generated Android legacy/adaptive and iOS app icons.'
