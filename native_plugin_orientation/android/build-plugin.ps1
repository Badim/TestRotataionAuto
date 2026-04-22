param(
	[Parameter(Mandatory = $true)]
	[string]$Solar2DAndroidDir,

	[string]$OutputDir,

	[string]$JavaHome,

	[string]$AndroidSdkRoot,

	[switch]$CreateTgz
)

$ErrorActionPreference = "Stop"

function Assert-PathExists {
	param(
		[Parameter(Mandatory = $true)]
		[string]$PathValue,

		[Parameter(Mandatory = $true)]
		[string]$Label
	)

	if (-not (Test-Path -LiteralPath $PathValue)) {
		throw "$Label not found: $PathValue"
	}
}

function Set-FileText {
	param(
		[Parameter(Mandatory = $true)]
		[string]$PathValue,

		[Parameter(Mandatory = $true)]
		[string]$Content
	)

	$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	[System.IO.File]::WriteAllText($PathValue, $Content, $utf8NoBom)
}

# This script builds plugin.orientation.jar using the official Solar2D Native
# Android template. We create a temporary copy of the template, replace the
# sample plugin with our orientation loader, run the template's Gradle task,
# and then copy the resulting JAR back into this repo.

if ([string]::IsNullOrWhiteSpace($OutputDir)) {
	$OutputDir = Join-Path $PSScriptRoot "build"
}

if ([string]::IsNullOrWhiteSpace($JavaHome)) {
	$nativeRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $Solar2DAndroidDir)))
	$JavaHome = Join-Path $nativeRoot "jre"
}

if ([string]::IsNullOrWhiteSpace($AndroidSdkRoot)) {
	$AndroidSdkRoot = Join-Path $env:LOCALAPPDATA "Android\Sdk"
}

$sourceFile = Join-Path $PSScriptRoot "plugin\src\main\java\plugin\orientation\LuaLoader.java"
$metadataFile = Join-Path $PSScriptRoot "metadata.lua"
$stagingDir = Join-Path $OutputDir "template-project"
$stagingPluginDir = Join-Path $stagingDir "plugin"
$stagingJavaRoot = Join-Path $stagingPluginDir "src\main\java"
$stagingSourceDir = Join-Path $stagingJavaRoot "plugin\orientation"
$stagingSourceFile = Join-Path $stagingSourceDir "LuaLoader.java"
$stagingBuildGradle = Join-Path $stagingPluginDir "build.gradle"

Assert-PathExists -PathValue $Solar2DAndroidDir -Label "Solar2D Android directory"
Assert-PathExists -PathValue $sourceFile -Label "Plugin Java source"
Assert-PathExists -PathValue $metadataFile -Label "Plugin metadata"
Assert-PathExists -PathValue $JavaHome -Label "Java home"
Assert-PathExists -PathValue $AndroidSdkRoot -Label "Android SDK root"

$packageDir = Join-Path $OutputDir "android"
$pluginJar = Join-Path $OutputDir "plugin.orientation.jar"
$tgzFile = Join-Path $OutputDir "android.tgz"
$stagingJar = Join-Path $stagingPluginDir "build\outputs\plugin.orientation.jar"
$gradleUserHome = Join-Path $OutputDir ".gradle"
$localPropertiesFile = Join-Path $stagingDir "local.properties"
$androidUserHome = Join-Path $OutputDir ".android"

if (Test-Path -LiteralPath $stagingDir) {
	Remove-Item -LiteralPath $stagingDir -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
New-Item -ItemType Directory -Force -Path $androidUserHome | Out-Null

# Create an isolated project copy so the original Solar2D template is untouched.
Copy-Item -LiteralPath $Solar2DAndroidDir -Destination $stagingDir -Recurse -Force

if (Test-Path -LiteralPath $stagingJavaRoot) {
	Remove-Item -LiteralPath $stagingJavaRoot -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $stagingSourceDir | Out-Null
Copy-Item -LiteralPath $sourceFile -Destination $stagingSourceFile -Force

$buildGradleContent = Get-Content -LiteralPath $stagingBuildGradle -Raw
$buildGradleContent = $buildGradleContent -replace 'namespace "plugin\.library"', 'namespace "plugin.orientation"'
Set-FileText -PathValue $stagingBuildGradle -Content $buildGradleContent

# Point the temporary Gradle project at the local Android SDK.
Set-FileText -PathValue $localPropertiesFile -Content ("sdk.dir=" + ($AndroidSdkRoot -replace '\\', '\\'))

# Build the official plugin JAR through the Solar2D Gradle task.
Push-Location $stagingDir
try {
	$env:GRADLE_USER_HOME = $gradleUserHome
	$env:JAVA_HOME = $JavaHome
	$env:ANDROID_HOME = $AndroidSdkRoot
	$env:ANDROID_SDK_ROOT = $AndroidSdkRoot
	$env:ANDROID_USER_HOME = $androidUserHome
	$env:PATH = (Join-Path $JavaHome "bin") + ";" + $env:PATH
	& .\gradlew.bat :plugin:extractPluginJar --no-daemon
	if ($LASTEXITCODE -ne 0) {
		throw "Gradle plugin build failed with exit code $LASTEXITCODE"
	}
}
finally {
	Pop-Location
}

if (Test-Path -LiteralPath $pluginJar) {
	Remove-Item -LiteralPath $pluginJar -Force
}

Assert-PathExists -PathValue $stagingJar -Label "Built plugin JAR"
Copy-Item -LiteralPath $stagingJar -Destination $pluginJar -Force

# Keep a copy of metadata beside the built JAR for packaging or manual installs.
Copy-Item -LiteralPath $metadataFile -Destination (Join-Path $OutputDir "metadata.lua") -Force

if ($CreateTgz) {
	if (Test-Path -LiteralPath $packageDir) {
		Remove-Item -LiteralPath $packageDir -Recurse -Force
	}

	New-Item -ItemType Directory -Force -Path $packageDir | Out-Null
	Copy-Item -LiteralPath $pluginJar -Destination (Join-Path $packageDir "plugin.orientation.jar") -Force
	Copy-Item -LiteralPath $metadataFile -Destination (Join-Path $packageDir "metadata.lua") -Force

	if (Test-Path -LiteralPath $tgzFile) {
		Remove-Item -LiteralPath $tgzFile -Force
	}

	# Solar2D self-hosted plugin packages expect a flat archive for the platform.
	& tar -czf $tgzFile -C $packageDir .
	if ($LASTEXITCODE -ne 0) {
		throw "tar failed with exit code $LASTEXITCODE"
	}
}

Write-Host "Built plugin JAR: $pluginJar"
if ($CreateTgz) {
	Write-Host "Built self-hosted package: $tgzFile"
}
