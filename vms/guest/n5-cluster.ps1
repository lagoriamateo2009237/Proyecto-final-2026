# n5-cluster.ps1 - Fase 7 / punto 9 (4a pasada): gateway al alias CORRECTO + clúster + CSV
# Correr SOLO en SRV-DC01.

$ErrorActionPreference = "Continue"
Start-Transcript -Path "C:\n5-log.txt" -Force | Out-Null

Write-Host "=== 0. Gateway 192.168.10.1 en el alias que tiene la IP 192.168.10.x ===" -ForegroundColor Cyan

# DC01: encontrar alias por IP
$ipLocal = Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -eq "192.168.10.10" } | Select-Object -First 1
if ($ipLocal) {
    Set-NetIPAddress -InterfaceAlias $ipLocal.InterfaceAlias -DefaultGateway 192.168.10.1
    Write-Host ("DC01: gateway puesto en {0} (IP 192.168.10.10)" -f $ipLocal.InterfaceAlias) -ForegroundColor Green
} else {
    Write-Host "DC01: no encontre la IP 192.168.10.10!" -ForegroundColor Red
    Get-NetIPAddress -AddressFamily IPv4 | Format-Table InterfaceAlias,IPAddress -AutoSize
}

# DC02: alias por IP, via WinRM
try {
    Invoke-Command -ComputerName SRV-DC02 -ScriptBlock {
        $ip = Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object { $_.IPAddress -eq "192.168.10.11" } | Select-Object -First 1
        if ($ip) { Set-NetIPAddress -InterfaceAlias $ip.InterfaceAlias -DefaultGateway 192.168.10.1 }
        Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object { $_.IPAddress -like "192.168.10.*" } |
            Format-Table InterfaceAlias,IPAddress,PrefixLength -AutoSize
    } -ErrorAction Stop
    Write-Host "DC02: gateway configurado por WinRM." -ForegroundColor Green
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

Write-Host "--- Gateway por nodo ---" -ForegroundColor Yellow
Get-NetIPInterface -InterfaceAlias * -AddressFamily IPv4 |
    Where-Object DefaultGateway | Format-Table InterfaceAlias,InterfaceMetric,DefaultGateway -AutoSize
Invoke-Command -ComputerName SRV-DC02 -ScriptBlock {
    Get-NetIPInterface -InterfaceAlias * -AddressFamily IPv4 |
        Where-Object DefaultGateway |
        Format-Table InterfaceAlias,InterfaceMetric,DefaultGateway -AutoSize
} -ErrorAction SilentlyContinue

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
    Write-Host "Ultimas lineas del log con error:" -ForegroundColor Yellow
    Get-Content C:\n5-log.txt | Select-String -Pattern "error" -SimpleMatch | Select-Object -Last 12
}
