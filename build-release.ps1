# RetroBar Windows 7 Aero Theme - Release Build Script
# Run this script on Windows to build and package the release

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("net6.0-windows", "netcoreapp3.1", "net480")]
    [string]$Framework = "net6.0-windows",

    [Parameter(Mandatory=$false)]
    [switch]$SelfContained = $false,

    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "publish"
)

$ErrorActionPreference = "Stop"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "RetroBar Windows 7 Aero - Release Builder" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Get version from csproj
$csprojPath = "RetroBar/RetroBar.csproj"
[xml]$csproj = Get-Content $csprojPath
$version = $csproj.Project.PropertyGroup.AssemblyVersion
Write-Host "Version: $version" -ForegroundColor Green
Write-Host "Framework: $Framework" -ForegroundColor Green
Write-Host "Self-Contained: $SelfContained" -ForegroundColor Green
Write-Host ""

# Clean previous builds
Write-Host "Cleaning previous builds..." -ForegroundColor Yellow
if (Test-Path $OutputDir) {
    Remove-Item -Recurse -Force $OutputDir
}
dotnet clean --configuration Release | Out-Null

# Restore packages
Write-Host "Restoring NuGet packages..." -ForegroundColor Yellow
dotnet restore
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to restore packages" -ForegroundColor Red
    exit 1
}

# Build
Write-Host "Building RetroBar..." -ForegroundColor Yellow
$buildOutput = "$OutputDir/RetroBar-Windows7-$version"

$publishArgs = @(
    "publish",
    "-c", "Release",
    "-f", $Framework,
    "-o", $buildOutput
)

if ($Framework -eq "net6.0-windows" -or $Framework -eq "netcoreapp3.1") {
    $publishArgs += @("-r", "win-x64")
    $publishArgs += @("--self-contained", $SelfContained.ToString().ToLower())
}

Write-Host "Running: dotnet $($publishArgs -join ' ')" -ForegroundColor Gray
& dotnet $publishArgs

if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed" -ForegroundColor Red
    exit 1
}

Write-Host "Build successful!" -ForegroundColor Green
Write-Host ""

# Verify Windows 7 Aero theme is included
$themeFile = Join-Path $buildOutput "Themes/Windows 7 Aero.xaml"
if (Test-Path $themeFile) {
    Write-Host "✓ Windows 7 Aero theme included" -ForegroundColor Green
} else {
    Write-Host "✗ WARNING: Windows 7 Aero theme not found!" -ForegroundColor Red
    Write-Host "  Expected at: $themeFile" -ForegroundColor Red
}

# Create ZIP archive
Write-Host ""
Write-Host "Creating release archive..." -ForegroundColor Yellow
$zipName = "RetroBar-Windows7-v$version-preview"
if ($SelfContained) {
    $zipName += "-standalone"
}
$zipPath = "$OutputDir/$zipName.zip"

Compress-Archive -Path "$buildOutput/*" -DestinationPath $zipPath -Force
Write-Host "✓ Created: $zipPath" -ForegroundColor Green

# Show summary
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Build Complete!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Output directory: $buildOutput" -ForegroundColor White
Write-Host "ZIP archive: $zipPath" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Run RetroBar.exe from: $buildOutput" -ForegroundColor White
Write-Host "2. Open Settings → Theme → Select 'Windows 7 Aero'" -ForegroundColor White
Write-Host "3. Test the new theme!" -ForegroundColor White
Write-Host ""
Write-Host "Size: $((Get-Item $zipPath).Length / 1MB) MB" -ForegroundColor Gray

# List contents
Write-Host ""
Write-Host "Archive contents:" -ForegroundColor Gray
Get-ChildItem $buildOutput -Recurse -File |
    Select-Object @{Name="Size";Expression={"{0:N2} KB" -f ($_.Length/1KB)}}, FullName |
    Format-Table -AutoSize |
    Out-String |
    Write-Host -ForegroundColor DarkGray
