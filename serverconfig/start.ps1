<#
.SYNOPSIS
Starts the server on Windows, installing NeoForge on the first run.
.DESCRIPTION
Needs Java 21+. Extra arguments are passed on to the server.
.EXAMPLE
.\start.ps1 --port 25570
#>
#Requires -Version 5.1

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Invoke-WebRequest is very slow in Windows PowerShell while it draws a progress bar
$ProgressPreference = 'SilentlyContinue'
Set-Location -LiteralPath $PSScriptRoot

$NeoForgeVersion = '21.1.268'
$NeoForgeInstallerSha256 = '6e9da1f350ab34b303ebdec2d446389bd176632d84b61f7ba52eb5a80086c8ff'
$Installer = "neoforge-$NeoForgeVersion-installer.jar"
$InstallerUrl = "https://maven.neoforged.net/releases/net/neoforged/neoforge/$NeoForgeVersion/$Installer"
$NeoForgeDir = "libraries/net/neoforged/neoforge/$NeoForgeVersion"
# The installer writes win_args.txt early, so only this file proves it finished.
$InstalledMarker = "$NeoForgeDir/.installed"

function Exit-WithError([string]$Message) {
    [Console]::Error.WriteLine("[ERROR] $Message")
    exit 1
}

if (-not (Get-Command -Name java -CommandType Application -ErrorAction SilentlyContinue)) {
    Exit-WithError 'Java is not installed, please install Java 21+ to run the server.'
}

# Windows PowerShell turns redirected stderr into errors, which 'Stop' would make fatal
$ErrorActionPreference = 'Continue'
$javaVersion = (& java -version 2>&1 | Out-String)
$ErrorActionPreference = 'Stop'
if ($javaVersion -notmatch 'version "(?:1\.)?(\d+)' -or [int]$Matches[1] -lt 21) {
    Exit-WithError "Java 21+ is required, found: $($javaVersion.Trim())"
}

if (-not (Test-Path -LiteralPath $InstalledMarker)) {
    if (-not (Test-Path -LiteralPath $Installer)) {
        Write-Output '[INFO] Missing neoforge installer, downloading...'
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        try {
            Invoke-WebRequest -Uri $InstallerUrl -OutFile "$Installer.part" -UseBasicParsing -TimeoutSec 60
        } catch {
            Remove-Item -LiteralPath "$Installer.part" -ErrorAction SilentlyContinue
            Exit-WithError "Failed to download neoforge installer: $_"
        }
        Move-Item -LiteralPath "$Installer.part" -Destination $Installer -Force
    }

    if ((Get-FileHash -LiteralPath $Installer -Algorithm SHA256).Hash -ne $NeoForgeInstallerSha256) {
        Remove-Item -LiteralPath $Installer
        Exit-WithError "Checksum mismatch for $Installer, deleted it."
    }

    Write-Output "[INFO] Installing neoforge $NeoForgeVersion..."
    $ErrorActionPreference = 'Continue'
    & java -jar $Installer --installServer *> installer.log
    $installerExitCode = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($installerExitCode -ne 0) {
        Get-Content -LiteralPath installer.log -Tail 20
        Exit-WithError 'Failed to install neoforge, see the installer.log lines above.'
    }

    Remove-Item -Path run.sh, run.bat -ErrorAction SilentlyContinue
    New-Item -ItemType File -Path $InstalledMarker -Force | Out-Null
}

if (-not (Test-Path -LiteralPath eula.txt)) {
    Set-Content -LiteralPath eula.txt -Value 'eula=false'
}
if (-not (Select-String -LiteralPath eula.txt -Pattern '^eula=true\s*$' -Quiet)) {
    Exit-WithError 'Read https://aka.ms/MinecraftEULA and set eula=true in eula.txt to start the server.'
}

& java '@user_jvm_args.txt' "@$NeoForgeDir/win_args.txt" nogui @args
exit $LASTEXITCODE
