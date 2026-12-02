
$ErrorActionPreference = "Continue"

$folder = "$PSScriptRoot\assets\images"
New-Item -ItemType Directory -Force -Path $folder | Out-Null

# نام فایل و شناسه بازی در Steam
$games = @{
    "gta6"          = "271590"
    "silksong"      = "1030300"
    "warframe"      = "230410"
    "arc-raiders"   = "1808500"
    "division2"     = "2221490"
    "playstation"   = "2215430"
    "minecraft"     = "105600"
    "rainbow6"      = "359550"
    "rayman"        = "242550"
    "nioh"          = "485510"
    "mariokart"     = "2486820"
    "steam"         = "620"
    "eldenring"     = "1245620"
    "fortnite"      = "1172470"
    "cs2"           = "730"
    "fc"            = "2669320"
    "godofwar"      = "1593500"
    "spiderman"     = "1817070"
    "cyberpunk"     = "1091500"
    "resident"      = "2050650"
    "forza"         = "1551360"
    "assassins"     = "3035570"
    "pubg"          = "578080"
    "valorant"      = "730"
    "apex"          = "1172470"
    "overwatch"     = "2357570"
    "diablo"        = "2344520"
    "baldurs"       = "1086940"
    "reddead"       = "1174180"
    "lastofus"      = "1888930"
    "ghost"         = "2215430"
    "horizon"       = "2420110"
    "uncharted"     = "1659420"
    "tombraider"    = "203160"
    "indie"         = "413150"
}

$headers = @{
    "User-Agent" = "Mozilla/5.0"
}

$total = $games.Count
$number = 0

foreach ($game in $games.GetEnumerator()) {
    $number++
    $name = $game.Key
    $appId = $game.Value
    $output = Join-Path $folder "$name.webp"

    Write-Host "[$number/$total] Downloading $name ..." -ForegroundColor Cyan

    try {
        $api = "https://store.steampowered.com/api/appdetails?appids=$appId&l=english"
        $data = Invoke-RestMethod -Uri $api -Headers $headers -TimeoutSec 20

        $app = $data.$appId.data

        if ($app -and $app.header_image) {
            $url = $app.header_image
            $temp = Join-Path $folder "$name.jpg"

            Invoke-WebRequest -Uri $url -OutFile $temp -Headers $headers -TimeoutSec 30

            if ((Get-Item $temp).Length -gt 5000) {
                Move-Item $temp $output -Force
                Write-Host "OK: $name" -ForegroundColor Green
            } else {
                Remove-Item $temp -Force -ErrorAction SilentlyContinue
                Write-Host "Image too small: $name" -ForegroundColor Yellow
            }
        } else {
            Write-Host "No Steam artwork found: $name" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "Failed: $name" -ForegroundColor Red
    }
}

# تصاویر عمومی برای موضوعاتی که بازی مشخصی ندارند
$copyMap = @{
    "pc" = "cs2"
    "controller" = "fc"
    "gamingmonitor" = "cs2"
    "headset" = "warframe"
    "horror" = "resident"
    "rpg" = "baldurs"
}

foreach ($item in $copyMap.GetEnumerator()) {
    $source = Join-Path $folder "$($item.Value).webp"
    $target = Join-Path $folder "$($item.Key).webp"

    if ((Test-Path $source) -and !(Test-Path $target)) {
        Copy-Item $source $target
    }
}

# تصویر بنر اصلی سایت
$heroSource = Join-Path $folder "gta6.webp"
$heroTarget = Join-Path $folder "hero.webp"

if ((Test-Path $heroSource) -and !(Test-Path $heroTarget)) {
    Copy-Item $heroSource $heroTarget
}

Write-Host ""
Write-Host "Download process finished!" -ForegroundColor Green
Write-Host "Images folder: $folder"
Write-Host "Check missing images before uploading."
Read-Host "Press Enter to close"
