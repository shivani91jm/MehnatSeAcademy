param(
    [Parameter(Mandatory = $true)]
    [string]$ApiBaseUrl,

    [int]$WebPort = 8080
)

$ErrorActionPreference = "Stop"

try {
    $apiUri = [System.Uri]::new($ApiBaseUrl)
} catch {
    throw "ApiBaseUrl must be an absolute URL, for example http://192.168.1.10/mhnatse/api"
}

if ($apiUri.Scheme -ne "http" -or [string]::IsNullOrWhiteSpace($apiUri.Host)) {
    throw "For this HTTP testing runner, ApiBaseUrl must be a valid http:// URL."
}

if ($WebPort -lt 1 -or $WebPort -gt 65535) {
    throw "WebPort must be between 1 and 65535."
}

Write-Host "Starting Mehnat Se Flutter Web in development mode..." -ForegroundColor Cyan
Write-Host "Web:     http://localhost:$WebPort" -ForegroundColor Green
Write-Host "API:     $ApiBaseUrl" -ForegroundColor Green
Write-Host "Note:    This is for testing only. GitHub Pages remains HTTPS." -ForegroundColor Yellow

flutter pub get
if ($LASTEXITCODE -ne 0) {
    throw "flutter pub get failed."
}

flutter run -d chrome `
    --web-hostname 0.0.0.0 `
    --web-port $WebPort `
    --dart-define=APP_ENV=dev `
    --dart-define=API_BASE_URL="$ApiBaseUrl"

if ($LASTEXITCODE -ne 0) {
    throw "Flutter Web exited with an error."
}
