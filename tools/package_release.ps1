param(
    [Parameter(Mandatory = $true)]
    [string]$FirmwareDirectory,

    [string]$Version = "v0.1.0-rc1",

    [string]$OutputRoot = (Join-Path $PSScriptRoot "..\out\releases")
)

$ErrorActionPreference = "Stop"

$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
$firmwareRoot = [IO.Path]::GetFullPath($FirmwareDirectory)
$outputRootFull = [IO.Path]::GetFullPath($OutputRoot)
$stageName = "rk-zynq7100-fmcomms2-plutosdr-$Version"
$stageDirectory = Join-Path $outputRootFull $stageName
$archivePath = Join-Path $outputRootFull "$stageName.zip"

$requiredFiles = @("BOOT.BIN", "boot.scr", "image.ub", "system.dtb")
foreach ($name in $requiredFiles) {
    $path = Join-Path $firmwareRoot $name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Missing required firmware file: $path"
    }
}

if ((Test-Path -LiteralPath $stageDirectory) -or
    (Test-Path -LiteralPath $archivePath)) {
    throw "Release output already exists: $stageDirectory or $archivePath"
}

New-Item -ItemType Directory -Force -Path $stageDirectory | Out-Null

foreach ($name in $requiredFiles) {
    Copy-Item -LiteralPath (Join-Path $firmwareRoot $name) `
        -Destination (Join-Path $stageDirectory $name)
}

Copy-Item -LiteralPath (Join-Path $repositoryRoot "release-notes\README.md") `
    -Destination (Join-Path $stageDirectory "README.md")
Copy-Item -LiteralPath (Join-Path $repositoryRoot "release-notes\README_zh.md") `
    -Destination (Join-Path $stageDirectory "README_zh.md")
Copy-Item -LiteralPath (Join-Path $repositoryRoot "release-notes\$Version.md") `
    -Destination (Join-Path $stageDirectory "$Version.md")
Copy-Item -LiteralPath (Join-Path $repositoryRoot "release-notes\${Version}_zh.md") `
    -Destination (Join-Path $stageDirectory "${Version}_zh.md")

$checksumLines = foreach ($name in $requiredFiles) {
    $hash = (Get-FileHash -Algorithm SHA256 `
        -LiteralPath (Join-Path $stageDirectory $name)).Hash.ToLowerInvariant()
    "$hash  $name"
}

[IO.File]::WriteAllText(
    (Join-Path $stageDirectory "SHA256SUMS.txt"),
    ([string]::Join("`n", $checksumLines) + "`n"),
    [Text.UTF8Encoding]::new($false)
)

Compress-Archive -LiteralPath $stageDirectory -DestinationPath $archivePath `
    -CompressionLevel Optimal

$archiveHash = (Get-FileHash -Algorithm SHA256 `
    -LiteralPath $archivePath).Hash.ToLowerInvariant()
[IO.File]::WriteAllText(
    "$archivePath.sha256",
    "$archiveHash  $([IO.Path]::GetFileName($archivePath))`n",
    [Text.UTF8Encoding]::new($false)
)

Write-Output "Release directory: $stageDirectory"
Write-Output "Release archive:   $archivePath"
Write-Output "Archive SHA-256:   $archiveHash"
