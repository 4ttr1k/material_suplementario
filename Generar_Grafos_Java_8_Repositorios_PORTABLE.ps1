param(
    [string]$Repos = (Join-Path $PSScriptRoot 'repositorios_fuente'),
    [string]$Salida = (Join-Path $PSScriptRoot 'resultados\reproducibilidad_java')
)

$ErrorActionPreference = 'Stop'
$Proyecto = $PSScriptRoot
$Src = Join-Path $Proyecto 'src'
$BatchExport = Join-Path $Src 'pe\utp\dependencias\BatchExport.java'
$Bin = Join-Path $Proyecto 'bin'

if (!(Test-Path $BatchExport)) { throw "No encuentro BatchExport.java: $BatchExport" }
if (!(Test-Path $Src)) { throw "No encuentro el código fuente Java: $Src" }
if (!(Test-Path $Repos)) { throw "No encuentro los repositorios fuente: $Repos" }

$Expected = @('express','axios','redux','zustand','core','execa','eslint','webpack')
foreach ($name in $Expected) {
    if (!(Test-Path (Join-Path $Repos $name))) {
        throw "Falta el repositorio '$name' dentro de: $Repos"
    }
}

New-Item -ItemType Directory -Path $Bin -Force | Out-Null
New-Item -ItemType Directory -Path $Salida -Force | Out-Null

$Sources = Get-ChildItem -LiteralPath $Src -Recurse -Filter '*.java' |
    ForEach-Object { '"' + ($_.FullName.Substring($Proyecto.Length + 1).Replace('\','/')) + '"' }

$ListFile = Join-Path $Proyecto 'sources_batch.args'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($ListFile, $Sources, $Utf8NoBom)

Push-Location $Proyecto
try {
    Write-Host 'Compilando el proyecto Java...' -ForegroundColor Cyan
    & javac -encoding UTF-8 -d 'bin' '@sources_batch.args'
    if ($LASTEXITCODE -ne 0) { throw 'Falló la compilación Java.' }

    Write-Host 'Generando los ocho grafos...' -ForegroundColor Cyan
    & java -cp 'bin' pe.utp.dependencias.BatchExport $Repos $Salida
    if ($LASTEXITCODE -ne 0) { throw 'Falló BatchExport.' }
}
finally {
    Pop-Location
    Remove-Item $ListFile -ErrorAction SilentlyContinue
}

Write-Host "`nResultados guardados en: $Salida" -ForegroundColor Green
Write-Host 'Revise resumen_validacion_grafos.csv antes de considerar la reproducción satisfactoria.' -ForegroundColor Yellow
