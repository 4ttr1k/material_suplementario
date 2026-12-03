param(
    [string]$Repos = (Join-Path $env:USERPROFILE 'Downloads\repos\repos'),
    [string]$Salida = (Join-Path $env:USERPROFILE 'Desktop\Resultados_Java_8_Repositorios_AJUSTADOS')
)
$ErrorActionPreference = 'Stop'
$Proyecto = Split-Path -Parent $PSScriptRoot
$Src = Join-Path $Proyecto 'src'
$BatchExport = Join-Path $Src 'pe\utp\dependencias\BatchExport.java'
$Bin = Join-Path $Proyecto 'bin'

if (!(Test-Path $Src)) { throw "No se encuentra src en: $Proyecto" }
if (!(Test-Path $BatchExport)) { throw "No se encuentra BatchExport.java: $BatchExport" }
if (!(Test-Path $Repos)) { throw "No se encuentra la carpeta de repositorios: $Repos" }

$Required = @('express','axios','redux','zustand','core','execa','eslint','webpack')
$Missing = @($Required | Where-Object { !(Test-Path (Join-Path $Repos $_)) })
if ($Missing.Count -gt 0) { throw "Faltan repositorios: $($Missing -join ', ')" }

New-Item -ItemType Directory -Path $Bin -Force | Out-Null
New-Item -ItemType Directory -Path $Salida -Force | Out-Null
$Sources = Get-ChildItem $Src -Recurse -Filter '*.java' | ForEach-Object { '"' + $_.FullName + '"' }
$ListFile = Join-Path $env:TEMP 'dependencias_criticas_sources.args'
[System.IO.File]::WriteAllLines($ListFile, $Sources, (New-Object System.Text.UTF8Encoding($false)))

Push-Location $Proyecto
try {
    Write-Host 'Compilando Java...' -ForegroundColor Cyan
    & javac -encoding UTF-8 -d $Bin "@$ListFile"
    if ($LASTEXITCODE -ne 0) { throw 'Fallo la compilacion Java.' }

    Write-Host 'Generando grafos...' -ForegroundColor Cyan
    & java -cp $Bin 'pe.utp.dependencias.BatchExport' $Repos $Salida
    if ($LASTEXITCODE -ne 0) { throw 'Fallo BatchExport.' }
}
finally {
    Pop-Location
    Remove-Item $ListFile -ErrorAction SilentlyContinue
}
$Zip = Join-Path (Split-Path -Parent $Salida) 'Resultados_Java_8_Repositorios_AJUSTADOS.zip'
if (Test-Path $Zip) { Remove-Item $Zip -Force }
Compress-Archive -Path (Join-Path $Salida '*') -DestinationPath $Zip -Force
Write-Host "ZIP generado: $Zip" -ForegroundColor Green
