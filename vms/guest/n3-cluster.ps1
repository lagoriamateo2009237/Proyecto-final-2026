# n3-cluster.ps1 - Fase 7 / punto 9 (2a pasada): gateway + validacion completa + clúster + CSV
# Correr SOLO en SRV-DC01. Administra DC02 por WinRM (es Server Core, lo tiene habilitado).

$ErrorActionPreference = "Continue"

Write-Host "=== 0. Gateway temporal 192.168.10.1 en ambos nodos (pfSense futuro) ===" -ForegroundColor Cyan
Set-NetIPAddress -InterfaceAlias "Ethernet" -DefaultGateway 192.168.10.1 -ErrorAction SilentlyContinue
Invoke-Command -ComputerName SRV-DC02 -ScriptBlock {
    Set-NetIPAddress -InterfaceAlias "Ethernet" -DefaultGateway 192.168.10.1 -ErrorAction SilentlyContinue
}
Get-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 |
    Format-Table InterfaceAlias,InterfaceMetric,DefaultGateway -AutoSize

Write-Host "=== 1. Validacion completa (Test-Cluster) ===" -ForegroundColor Cyan
Test-Cluster -Node SRV-DC01,SRV-DC02
Get-ChildItem "$env:SystemRoot\Cluster\Reports" | Sort LastWriteTime -Descending |
    Select -First 3 | Format-Table Name,LastWriteTime -AutoSize

Write-Host "=== 2. Creando el cluster CLUS-FIRULAIS (IP 192.168.10.55) ===" -ForegroundColor Cyan
New-Cluster -Name CLUS-FIRULAIS -Node SRV-DC01,SRV-DC02 -StaticAddress 192.168.10.55

Write-Host "=== 3. Verificacion del cluster ===" -ForegroundColor Cyan
Get-Cluster | Format-List Name,Domain
Get-ClusterNode | Format-Table Name,State,NodeWeight -AutoSize
Get-ClusterNetwork | Format-Table Name,State,Address,Role -AutoSize
Get-ClusterResource | Format-Table Name,ResourceType,State -AutoSize

Write-Host "=== 4. Disco disponible y CSV ===" -ForegroundColor Cyan
Get-ClusterAvailableDisk | Add-ClusterDisk
Add-ClusterSharedVolume -Name "Cluster Disk 1"
Get-ClusterSharedVolume | Format-Table Name,State,OwnerNode -AutoSize

Write-Host "=== 5. Prueba de escritura en el CSV ===" -ForegroundColor Cyan
"Failover test $(Get-Date)" | Out-File C:\ClusterStorage\Volume1\prueba-cluster.txt
Get-Content C:\ClusterStorage\Volume1\prueba-cluster.txt

Write-Host ""
Write-Host "Si todo salio OK: capturar secciones 1, 2, 3, 4 y 5." -ForegroundColor Green
