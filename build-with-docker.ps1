# Uruchom w PowerShell na Windows z dzialajacym Docker Desktop
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
docker build -t n210-hybrid-builder $Root
docker run --rm --privileged -v "${Root}:/work" n210-hybrid-builder
