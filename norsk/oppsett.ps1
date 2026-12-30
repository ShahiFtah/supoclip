# Gratis lokal SupoClip (Whisper + Ollama) for Windows.
param([string]$Model = "llama3.2")
Set-Location (Join-Path $PSScriptRoot "..")

function Stopp($tekst) { Write-Host "STOPP: $tekst" -ForegroundColor Red; exit 1 }
function Nokkel {
    $b = New-Object byte[] 32
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($b)
    $rng.Dispose()
    return -join ($b | ForEach-Object { $_.ToString("x2") })
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { Stopp "Installer Docker Desktop: https://www.docker.com/products/docker-desktop/" }
docker info *> $null
if ($LASTEXITCODE -ne 0) { Stopp "Start Docker Desktop og kjor skriptet igjen." }
if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) { Stopp "Installer Ollama: https://ollama.com" }

Write-Host "Henter modellen $Model ..."
ollama pull $Model
if ($LASTEXITCODE -ne 0) { Stopp "Kunne ikke hente modellen. Er Ollama startet?" }

$envFil = Join-Path (Get-Location).Path ".env"
if (Test-Path $envFil) {
    Write-Host ".env finnes fra for og blir ikke endret."
} else {
    $mal = Join-Path (Get-Location).Path ".env.example"
    $t = [IO.File]::ReadAllText($mal).Replace("`r`n", "`n")
    $verdier = @{
        BETTER_AUTH_SECRET = (Nokkel)
        BACKEND_AUTH_SECRET = (Nokkel)
        APP_SETTINGS_ENCRYPTION_KEY = (Nokkel)
        TRANSCRIPTION_PROVIDER = "whisper"
        WHISPER_MODEL_SIZE = "small"
        LLM = "ollama:$Model"
        YOUTUBE_PREFLIGHT_TIMEOUT_SECONDS = "60"
    }
    foreach ($k in $verdier.Keys) { $t = $t -replace "(?m)^$k=.*$", "$k=$($verdier[$k])" }
    [IO.File]::WriteAllText($envFil, $t, (New-Object Text.UTF8Encoding $false))
    Write-Host "Laget .env med nye, hemmelige nokler."
}

Write-Host "Bygger og starter SupoClip. Forste gang tar det en stund."
docker compose up -d --build --wait
if ($LASTEXITCODE -ne 0) { Stopp "Oppstart feilet. Kjor: docker compose ps og docker compose logs --tail=80" }
Write-Host "Ferdig! Apne http://localhost:3107" -ForegroundColor Green
