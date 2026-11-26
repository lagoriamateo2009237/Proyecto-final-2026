# n4-cluster.ps1 - Fase 7 / punto 9 (3a pasada): con log automatico + resumen de una pantalla
# Correr SOLO en SRV-DC01.

$ErrorActionPreference = "Continue"
Start-Transcript -Path "C:\n4-log.txt" -Force | Out-Null

Write-Host "=== 0. Gateway temporal 192.168.10.1 en ambos nodos ===" -ForegroundColor Cyan
Set-NetIPAddress -InterfaceAlias "Ethernet" -DefaultGateway 192.168.10.1 -ErrorAction SilentlyContinue
try {
    Invoke-Command -ComputerName SRV-DC02 -ScriptBlock {
        Set-NetIPAddress -InterfaceAlias "Ethernet" -DefaultGateway 192.168.10.1 -ErrorAction SilentlyContinue
    } -ErrorAction Stop
    Write-Host "Gateway de DC02 configurado por WinRM." -ForegroundColor Green
} catch { Write-Host "WinRM a DC02 fallo: $_" -ForegroundColor Yellow }

Write-Host "=== 1. Validacion completa (Test-Cluster) ===" -ForegroundColor Cyan
Test-Cluster -Node SRV-DC01,SRV-DC02 -ErrorAction Continue

Write-Host "=== 2. Clúster CLUS-FIRULAIS (IP 192.168.10.55) ===" -ForegroundColor Cyan
New-Cluster -Name CLUS-FIRULAIS -Node SRV-DC01,SRV-DC02 -StaticAddress 192.168.10.55 -ErrorAction Continue

Write-Host "=== 3. Disco + CSV (solo si el cluster existe) ===" -ForegroundColor Cyan
try {
    Get-ClusterAvailableDisk | Add-ClusterDisk -ErrorAction Stop
    Add-ClusterSharedVolume -Name "Cluster Disk 1" -ErrorAction Stop
    "Failover test $(Get-Date)" | Out-File C:\ClusterStorage\Volume1\prueba-cluster.txt -ErrorAction SilentlyContinue
} catch { Write-Host "Seccion 3 fallo: $_" -ForegroundColor Yellow }

Stop-Transcript | Out-Null

Write-Host ""
Write-Host "############################################################" -ForegroundColor Green
Write-Host "###                 RESUMEN FINAL (capturar esto)        ###" -ForegroundColor Green
Write-Host "############################################################" -ForegroundColor Green

Write-Host "--- Gateway de los nodos ---" -ForegroundColor Yellow
Get-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 |
    Format-Table InterfaceAlias,InterfaceMetric,DefaultGateway -AutoSize
Invoke-Command -ComputerName SRV-DC02 -ScriptBlock {
    Get-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4
} | Format-Table InterfaceAlias,InterfaceMetric,DefaultGateway -AutoSize

Write-Host "--- Existe el clúster? ---" -ForegroundColor Yellow
$cl = Get-Cluster -ErrorAction SilentlyContinue
if ($cl) {
    $cl | Format-List Name,Domain
    Write-Host "--- Nodos ---" -ForegroundColor Yellow
    Get-ClusterNode | Format-Table Name,State -AutoSize
    Write-Host "--- Recursos ---" -ForegroundColor Yellow
    Get-ClusterResource | Format-Table Name,ResourceType,State -AutoSize
    Write-Host "--- CSV ---" -ForegroundColor Yellow
    Get-ClusterSharedVolume | Format-Table Name,State,OwnerNode -AutoSize
    if (Test-Path C:\ClusterStorage\Volume1\prueba-cluster.txt) {
        Write-Host "Archivo de prueba en CSV: OK" -ForegroundColor Green
        Get-Content C:\ClusterStorage\Volume1\prueba-cluster.txt
    }
} else {
    Write-Host "El cluster NO existe todavia." -ForegroundColor Red
    Write-Host "Log completo en C:\n4-log.txt - buscar los errores ahi." -ForegroundColor Yellow
    Get-Content C:\n4-log.txt | Select-String -Pattern "error|Error|ERROR" | Select -Last 10
}
