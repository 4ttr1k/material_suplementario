$ErrorActionPreference = 'Stop'

$Proyecto = "$env:USERPROFILE\Downloads\DependenciasCriticas_Java_AST_Integrado\material_suplementario-main"
$Repos = "$env:USERPROFILE\Downloads\repos\repos"
$Salida = "$env:USERPROFILE\Desktop\Resultados_Java_8_Repositorios_AJUSTADOS"

$Src = Join-Path $Proyecto 'src'
$BatchDestino = Join-Path $Src 'pe\utp\dependencias\BatchExport.java'
$BatchOrigen = Join-Path $PSScriptRoot 'src\pe\utp\dependencias\BatchExport.java'
if (!(Test-Path $Src)) { throw "No encuentro el proyecto Java: $Src" }
if (!(Test-Path $Repos)) { throw "No encuentro los repositorios: $Repos" }
if (!(Test-Path $BatchOrigen)) { throw "No encuentro BatchExport.java junto al script: $BatchOrigen" }

# Se reemplaza únicamente la clase auxiliar BatchExport; no se modifica GraphIO ni GraphAnalyzer.
Copy-Item $BatchOrigen $BatchDestino -Force
$Bin = Join-Path $Proyecto 'bin'
New-Item -ItemType Directory -Path $Bin -Force | Out-Null
New-Item -ItemType Directory -Path $Salida -Force | Out-Null

# javac argfile: rutas relativas con / y UTF-8 sin BOM para evitar escapes en Windows.
$Sources = Get-ChildItem $Src -Recurse -Filter '*.java' |
    ForEach-Object { '"' + ($_.FullName.Substring($Proyecto.Length + 1).Replace('\','/')) + '"' }
$ListFile = Join-Path $Proyecto 'sources_batch_ajustado.args'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($ListFile, $Sources, $Utf8NoBom)

Push-Location $Proyecto
try {
    Write-Host 'Compilando el analizador Java...' -ForegroundColor Cyan
    & javac -encoding UTF-8 -d 'bin' '@sources_batch_ajustado.args'
    if ($LASTEXITCODE -ne 0) { throw 'Falló la compilación Java.' }

    Write-Host 'Generando grafos con los directorios delimitados...' -ForegroundColor Cyan
    & java -cp 'bin' pe.utp.dependencias.BatchExport $Repos $Salida
    if ($LASTEXITCODE -ne 0) { throw 'Falló la ejecución del exportador.' }
}
finally {
    Pop-Location
    Remove-Item $ListFile -ErrorAction SilentlyContinue
}

$Zip = "$env:USERPROFILE\Desktop\Resultados_Java_8_Repositorios_AJUSTADOS.zip"
if (Test-Path $Zip) { Remove-Item $Zip -Force }
Compress-Archive -Path (Join-Path $Salida '*') -DestinationPath $Zip -Force
Write-Host "`nZIP generado: $Zip" -ForegroundColor Green
Write-Host 'Abre resumen_validacion_grafos.csv para ver cuáles coinciden con los valores originales.' -ForegroundColor Yellow
