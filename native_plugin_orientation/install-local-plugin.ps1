param(
	[string]$PublisherId = "com.testrotationauto",
	[string]$PackageFile = (Join-Path $PSScriptRoot "android\build\android.tgz")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $PackageFile)) {
	throw "Plugin package not found: $PackageFile"
}

$appDataRoot = if ($env:APPDATA) { $env:APPDATA } else { Join-Path $env:USERPROFILE "AppData\Roaming" }
$targetDir = Join-Path $appDataRoot ("Solar2DPlugins\" + $PublisherId + "\plugin.orientation\android")
$targetFile = Join-Path $targetDir "data.tgz"

# Solar2D checks this local repository first, which makes it convenient for
# testing a self-hosted plugin without publishing it anywhere.
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
Copy-Item -LiteralPath $PackageFile -Destination $targetFile -Force

Write-Host "Installed plugin package: $targetFile"
