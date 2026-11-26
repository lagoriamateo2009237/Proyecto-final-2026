# n6-cluster.ps1 - Fase 7 / punto 9 (5a pasada): gateway via netsh + clúster + CSV
# Correr SOLO en SRV-DC01.

$ErrorActionPreference = "Continue"
Start-Transcript -Path "C:\n6-log.txt" -Force | Out-Null

Write-Host "=== 1. Gateway 192.168.10.1 via netsh (alias detectado por IP) ===" -ForegroundColor Cyan

# DC01
$ipLocal = Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -eq "192.168.10.10" } | Select-Object -First 1
if ($ipLocal) {
    $ifName = $ipLocal.InterfaceAlias
    Write-Host "DC01: alias de la interna = $ifName"
    cmd /c "netsh interface ipv4 set address name=""$ifName"" static 192.168.10.10 255.255.255.0 192.168.10.1"
} else { Write-Host "DC01: no encontre 192.168.10.10" -ForegroundColor Red }

# DC02 por WinRM
try {
    Invoke-Command -ComputerName SRV-DC02 -ScriptBlock {
        $ip = Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object { $_.IPAddress -eq "192.168.10.11" } | Select-Object -First 1
        if ($ip) {
            cmd /c "netsh interface ipv4 set address name=""$($ip.InterfaceAlias)"" static 192.168.10.11 255.255.255.0 192.168.10.1"
        }
        netsh interface ipv4 show addresses
    } -ErrorAction Stop
    Write-Host "DC02: gateway configurado por WinRM." -ForegroundColor Green
} catch { Write-Host "WinRM a DC02 fallo: $_" -ForegroundColor Yellow }

Write-Host "=== 2. Clúster CLUS-FIRULAIS (IP 192.168.10.55) ===" -ForegroundColor Cyan
New-Cluster -Name CLUS-FIRULAIS -Node SRV-DC01,SRV-DC02 -StaticAddress 192.168.10.55 -ErrorAction Continue

Write-Host "=== 3. Disco + CSV (solo si el cluster existe) ===" -ForegroundColor Cyan
try {
    Get-ClusterAvailableDisk | Add-ClusterDisk -ErrorAction Stop
    Add-ClusterSharedVolume -Name "Cluster Disk 1" -ErrorAction Stop
    "Failover test $(Get-Date)" | Out-File C:\ClusterStorage\Volume1\prueba-cluster.txt -ErrorAction SilentlyContinue
} catch { Write-Host "Seccion 3 fallo: $_" -ForegroundColor Yellow }

Write-Host "=== 4. Copiando informes de validacion a D:\ (evidencia) ===" -ForegroundColor Cyan
Get-ChildItem "$env:USERPROFILE\AppData\Local\Temp\Informe de validacion*.htm" -ErrorAction SilentlyContinue |
    Copy-Item -Destination "D:\" -ErrorAction SilentlyContinue
Get-ChildItem "D:\Informe*" | Format-Table Name,LastWriteTime -AutoSize

Stop-Transcript | Out-Null

Write-Host ""
Write-Host "############################################################" -ForegroundColor Green
Write-Host "###                 RESUMEN FINAL (capturar esto)        ###" -ForegroundColor Green
Write-Host "############################################################" -ForegroundColor Green

Write-Host "--- Gateways por nodo ---" -ForegroundColor Yellow
netsh interface ipv4 show addresses | Select-String -Context 0,4 | Select-String "192.168.10" -Context 4,2
Invoke-Command -ComputerName SRV-DC02 -ScriptBlock { netsh interface ipv4 show addresses } -ErrorAction SilentlyContinue |
    Select-String "192.168.10" -Context 0,0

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
    Get-Content C:\n6-log.txt | Select-String -Pattern "error" -SimpleMatch | Select-Object -Last 12
}
