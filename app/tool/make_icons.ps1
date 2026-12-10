# Builds the phone app icons from the client logo (plan 4.4: the logo's "MR" + drop mark on a yellow field).
# Only the "MR" letters and the drop are lifted out of assets/brand/logo.png (by connected colour regions), so the
# icon carries no product wording (plan 14). Writes the iOS AppIcon set and the Android launcher icons.
#
#   powershell -ExecutionPolicy Bypass -File app\tool\make_icons.ps1
#
# Needs only Windows PowerShell (System.Drawing); no packages.
param([string]$Logo = "$PSScriptRoot\..\assets\brand\logo.png")

$ErrorActionPreference = 'Stop'
$app = Resolve-Path "$PSScriptRoot\.."

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class MrjMark {
  // BrandTokens.yellow and BrandTokens.ink (plan 4.1).
  static readonly Color Yellow = Color.FromArgb(255, 0xFF, 0xF1, 0x00);
  const int Ink = unchecked((int)0xFF231F20);
  const int Ring = 28; // ink outline kept around the lifted letters, in logo pixels

  static int[] Pixels(Bitmap b) {
    BitmapData d = b.LockBits(new Rectangle(0, 0, b.Width, b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    int[] px = new int[b.Width * b.Height];
    Marshal.Copy(d.Scan0, px, 0, px.Length);
    b.UnlockBits(d);
    return px;
  }

  static Bitmap FromPixels(int[] px, int w, int h) {
    Bitmap b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    BitmapData d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    Marshal.Copy(px, 0, d.Scan0, px.Length);
    b.UnlockBits(d);
    return b;
  }

  static bool IsLight(int c) {
    int a = (c >> 24) & 255, r = (c >> 16) & 255, g = (c >> 8) & 255, bl = c & 255;
    return a >= 128 && (0.299 * r + 0.587 * g + 0.114 * bl) >= 110;
  }

  // Lifts the light (white/yellow/orange) regions whose bounds lie inside [x0,x1]x[y0,y1], plus the logo's own ink
  // outline around them (up to Ring px). Anything else of the logo inside that outline is painted ink.
  static Bitmap Lift(int[] src, int w, int h, int x0, int x1, int y0, int y1) {
    bool[] light = new bool[src.Length];
    for (int i = 0; i < src.Length; i++) light[i] = IsLight(src[i]);
    bool[] mask = new bool[src.Length];
    int[] seen = new int[src.Length];
    List<int> comp = new List<int>();
    Queue<int> q = new Queue<int>();
    for (int s = 0; s < src.Length; s++) {
      if (!light[s] || seen[s] != 0) continue;
      comp.Clear(); seen[s] = 1; q.Enqueue(s);
      int minX = w, minY = h, maxX = 0, maxY = 0;
      while (q.Count > 0) {
        int p = q.Dequeue(); int x = p % w, y = p / w; comp.Add(p);
        if (x < minX) minX = x; if (x > maxX) maxX = x; if (y < minY) minY = y; if (y > maxY) maxY = y;
        if (x > 0 && light[p - 1] && seen[p - 1] == 0) { seen[p - 1] = 1; q.Enqueue(p - 1); }
        if (x < w - 1 && light[p + 1] && seen[p + 1] == 0) { seen[p + 1] = 1; q.Enqueue(p + 1); }
        if (y > 0 && light[p - w] && seen[p - w] == 0) { seen[p - w] = 1; q.Enqueue(p - w); }
        if (y < h - 1 && light[p + w] && seen[p + w] == 0) { seen[p + w] = 1; q.Enqueue(p + w); }
      }
      if (minX >= x0 && maxX <= x1 && minY >= y0 && maxY <= y1) foreach (int p in comp) mask[p] = true;
    }
    int bx0 = w, by0 = h, bx1 = 0, by1 = 0;
    for (int p = 0; p < src.Length; p++) {
      if (!mask[p]) continue;
      int x = p % w, y = p / w;
      if (x < bx0) bx0 = x; if (x > bx1) bx1 = x; if (y < by0) by0 = y; if (y > by1) by1 = y;
    }
    int pad = Ring + 2;
    int ox = bx0 - pad, oy = by0 - pad, ow = bx1 - bx0 + 1 + 2 * pad, oh = by1 - by0 + 1 + 2 * pad;
    float[] dist = new float[ow * oh];
    for (int i = 0; i < dist.Length; i++) dist[i] = float.MaxValue;
    for (int y = by0; y <= by1; y++) {
      for (int x = bx0; x <= bx1; x++) {
        int p = y * w + x;
        if (!mask[p]) continue;
        bool edge = x == 0 || y == 0 || x == w - 1 || y == h - 1 || !mask[p - 1] || !mask[p + 1] || !mask[p - w] || !mask[p + w];
        if (!edge) continue;
        for (int dy = -pad; dy <= pad; dy++) {
          for (int dx = -pad; dx <= pad; dx++) {
            int tx = x + dx - ox, ty = y + dy - oy;
            float dd = (float)Math.Sqrt(dx * dx + dy * dy);
            int t = ty * ow + tx;
            if (dd < dist[t]) dist[t] = dd;
          }
        }
      }
    }
    int[] outPx = new int[ow * oh];
    for (int ty = 0; ty < oh; ty++) {
      for (int tx = 0; tx < ow; tx++) {
        int x = tx + ox, y = ty + oy;
        if (x < 0 || y < 0 || x >= w || y >= h) continue;
        int p = y * w + x, c = src[p];
        if (mask[p]) { outPx[ty * ow + tx] = c; continue; }
        float d = dist[ty * ow + tx];
        int a = (c >> 24) & 255;
        if (d > Ring + 1 || a == 0) continue;
        double cover = Math.Max(0, Math.Min(1, Ring + 0.5 - d));
        int na = (int)Math.Round(a * cover);
        if (na == 0) continue;
        int rgb = light[p] ? (Ink & 0xFFFFFF) : (c & 0xFFFFFF);
        outPx[ty * ow + tx] = (na << 24) | rgb;
      }
    }
    return FromPixels(outPx, ow, oh);
  }

  // The mark: "MR" with the drop over the R, on a transparent canvas trimmed to its bounds.
  public static Bitmap Mark(string logoPath) {
    Bitmap logo = new Bitmap(logoPath);
    int w = logo.Width, h = logo.Height;
    int[] px = Pixels(logo);
    logo.Dispose();
    // Regions in the 2638x946 logo: "MR" sits left of xâ‰ˆ1000 above the "SINCE" line; the drop is the small shape
    // above the "i". Bounds are relative so a re-export at another size still works.
    Bitmap mr = Lift(px, w, h, 0, (int)(w * 0.378), 0, h - 1);
    Bitmap drop = Lift(px, w, h, (int)(w * 0.60), (int)(w * 0.70), 0, (int)(h * 0.21));
    // Drop above the R's upper right, with a small gap, as the drop sits over the "i" in the logo.
    int dropX = mr.Width - drop.Width - (int)(mr.Width * 0.06);
    int gap = (int)(drop.Height * 0.08);
    int cw = mr.Width, ch = mr.Height + drop.Height + gap;
    Bitmap canvas = new Bitmap(cw, ch, PixelFormat.Format32bppArgb);
    using (Graphics g = Graphics.FromImage(canvas)) {
      g.Clear(Color.Transparent);
      g.DrawImageUnscaled(drop, dropX, 0);
      g.DrawImageUnscaled(mr, 0, drop.Height + gap);
    }
    mr.Dispose(); drop.Dispose();
    return canvas;
  }

  // Renders the mark centred on a size x size canvas, its longer side `fill` of the canvas (or its diagonal, when
  // `byDiagonal`, for Android's round safe zone). `field` paints the yellow background; otherwise transparent.
  public static void Render(Bitmap mark, int size, double fill, bool byDiagonal, bool field, string path) {
    double extent = byDiagonal ? Math.Sqrt(mark.Width * (double)mark.Width + mark.Height * (double)mark.Height) : Math.Max(mark.Width, mark.Height);
    double scale = size * fill / extent;
    float dw = (float)(mark.Width * scale), dh = (float)(mark.Height * scale);
    using (Bitmap b = new Bitmap(size, size, PixelFormat.Format32bppArgb)) {
      using (Graphics g = Graphics.FromImage(b)) {
        g.Clear(field ? Yellow : Color.Transparent);
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.CompositingQuality = CompositingQuality.HighQuality;
        g.SmoothingMode = SmoothingMode.HighQuality;
        using (ImageAttributes ia = new ImageAttributes()) {
          ia.SetWrapMode(WrapMode.TileFlipXY); // no dark fringe at the scaled edges
          g.DrawImage(mark, new Rectangle((int)Math.Round((size - dw) / 2), (int)Math.Round((size - dh) / 2), (int)Math.Round(dw), (int)Math.Round(dh)),
            0, 0, mark.Width, mark.Height, GraphicsUnit.Pixel, ia);
        }
      }
      if (field) {
        // Opaque RGB: App Store icons may not carry an alpha channel.
        using (Bitmap rgb = b.Clone(new Rectangle(0, 0, size, size), PixelFormat.Format24bppRgb)) rgb.Save(path, ImageFormat.Png);
      } else {
        b.Save(path, ImageFormat.Png);
      }
    }
  }
}
'@

$mark = [MrjMark]::Mark((Resolve-Path $Logo).Path)

# iOS: every file in the AppIcon set, sized from its name (Icon-App-20x20@3x.png -> 60 px).
$ios = Join-Path $app 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
Get-ChildItem $ios -Filter 'Icon-App-*.png' | ForEach-Object {
  if ($_.Name -notmatch 'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png') { throw "Unexpected icon name $($_.Name)" }
  $px = [int][math]::Round([double]$Matches[1] * [int]$Matches[2])
  [MrjMark]::Render($mark, $px, 0.74, $false, $true, $_.FullName)
}

# Android: legacy square icon (yellow field) and the adaptive foreground (transparent; the background is
# @color/brand_yellow). The foreground keeps the mark inside the 66dp safe circle of the 108dp canvas.
$res = Join-Path $app 'android\app\src\main\res'
@{ mdpi = 1; hdpi = 1.5; xhdpi = 2; xxhdpi = 3; xxxhdpi = 4 }.GetEnumerator() | ForEach-Object {
  $dir = Join-Path $res "mipmap-$($_.Key)"
  [MrjMark]::Render($mark, [int](48 * $_.Value), 0.72, $false, $true, (Join-Path $dir 'ic_launcher.png'))
  [MrjMark]::Render($mark, [int](108 * $_.Value), 0.62, $true, $false, (Join-Path $dir 'ic_launcher_foreground.png'))
}

$mark.Dispose()
Write-Host 'Icons written (iOS AppIcon set, Android mipmaps).'
