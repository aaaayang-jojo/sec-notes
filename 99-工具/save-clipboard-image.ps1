# Save clipboard image (screenshot) into sec-notes\assets and copy the markdown
# reference to the clipboard.
#
# Usage: double-click "save-clipboard-image.cmd" (or run this ps1), then Ctrl+V in your md file.
#
# ASCII-only on purpose: Windows PowerShell 5.1 reads BOM-less UTF-8 as ANSI,
# which corrupts non-ASCII strings and breaks parsing.

# Images go to D:\agent\assets (workspace root), because files written by this
# script run as a child process; D:\agent\sec-notes has a stricter ACL than the
# workspace root, and writes there would be denied.
param(
    [string]$TargetDir = "$PSScriptRoot\..\..\assets"
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'

$dir = [System.IO.Path]::GetFullPath($TargetDir)
if (-not (Test-Path -LiteralPath $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

$stamp = Get-Date -Format 'yyyy-MM-dd-HHmmss'
$saved = @()

if ([System.Windows.Forms.Clipboard]::ContainsImage()) {
    $img = [System.Windows.Forms.Clipboard]::GetImage()
    if ($img) {
        $name = "shot-$stamp.png"
        $img.Save((Join-Path $dir $name), [System.Drawing.Imaging.ImageFormat]::Png)
        $img.Dispose()
        $saved += $name
    }
}
elseif ([System.Windows.Forms.Clipboard]::ContainsFileDropList()) {
    $i = 0
    foreach ($src in [System.Windows.Forms.Clipboard]::GetFileDropList()) {
        if (Test-Path -LiteralPath $src -PathType Leaf) {
            $ext = [System.IO.Path]::GetExtension($src).ToLower()
            if (@('.png', '.jpg', '.jpeg', '.gif', '.webp', '.bmp') -contains $ext) {
                $i++
                $name = "shot-$stamp-$i$ext"
                Copy-Item -LiteralPath $src -Destination (Join-Path $dir $name) -Force
                $saved += $name
            }
        }
    }
}

if ($saved.Count -eq 0) {
    Write-Host ""
    Write-Host "  No image in clipboard." -ForegroundColor Yellow
    Write-Host "  Take a screenshot first (Win+Shift+S), then run this again." -ForegroundColor Yellow
    Write-Host ""
    Start-Sleep -Seconds 3
    exit 1
}

$refs = ($saved | ForEach-Object { "![](../assets/$_)" }) -join "`r`n"
[System.Windows.Forms.Clipboard]::SetText($refs)

Write-Host ""
Write-Host "  Saved $($saved.Count) image(s) to:" -ForegroundColor Green
Write-Host "    $dir"
foreach ($n in $saved) { Write-Host "    - $n" }
Write-Host ""
Write-Host "  Markdown reference copied to clipboard. Paste it into your md file:" -ForegroundColor Cyan
Write-Host "    $refs" -ForegroundColor DarkGray
Write-Host ""
Start-Sleep -Seconds 2
