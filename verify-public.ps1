$ErrorActionPreference = 'Stop'

$RepoRoot = $PSScriptRoot
$PublicManifest = Join-Path $RepoRoot 'manifest.public.json'
$PrivateShaFile = Join-Path $RepoRoot 'manifest.private.sha256'
$OtsProof = Join-Path $RepoRoot 'manifest.private.json.ots'
$OtsShaFile = Join-Path $RepoRoot 'manifest.private.json.ots.sha256'

function Get-Sha256Hex {
    param([Parameter(Mandatory = $true)][string]$Path)
    (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}

function Assert-Equal {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Expected,
        [Parameter(Mandatory = $true)][string]$Actual
    )

    if ($Expected -ne $Actual) {
        throw "$Name mismatch.`nExpected: $Expected`nActual:   $Actual"
    }

    Write-Host "[OK] $Name" -ForegroundColor Green
}

foreach ($Path in @($PublicManifest, $PrivateShaFile, $OtsProof, $OtsShaFile)) {
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Missing required file: $Path"
    }
}

$Public = Get-Content -LiteralPath $PublicManifest -Raw -Encoding UTF8 | ConvertFrom-Json
$CommittedPrivateManifestHash = $Public.private_manifest_sha256.ToLowerInvariant()
$RecordedPrivateManifestHash = ((Get-Content -LiteralPath $PrivateShaFile -Raw -Encoding UTF8) -split '\s+')[0].ToLowerInvariant()
Assert-Equal -Name 'public manifest commitment matches private sha256 file' -Expected $CommittedPrivateManifestHash -Actual $RecordedPrivateManifestHash

$RecordedOtsHash = ((Get-Content -LiteralPath $OtsShaFile -Raw -Encoding UTF8) -split '\s+')[0].ToLowerInvariant()
$ActualOtsHash = Get-Sha256Hex -Path $OtsProof
Assert-Equal -Name 'ots proof sha256 file' -Expected $RecordedOtsHash -Actual $ActualOtsHash

$OtsCommand = Get-Command ots -ErrorAction SilentlyContinue
if ($null -eq $OtsCommand) {
    Write-Warning 'The ots command is not installed or not in PATH. Install opentimestamps-client for full OpenTimestamps verification.'
    Write-Host "Digest to verify with OpenTimestamps: $CommittedPrivateManifestHash" -ForegroundColor Cyan
    Write-Host 'Command: ots verify -d <digest> manifest.private.json.ots'
} else {
    & ots verify -d $CommittedPrivateManifestHash $OtsProof
}

Write-Host '[DONE] Public commitment verification completed.' -ForegroundColor Green
