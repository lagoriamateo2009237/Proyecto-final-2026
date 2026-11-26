# n2-cluster-create.ps1 - Fase 7 / punto 9: validacion + New-Cluster + CSV
# Correr SOLO en SRV-DC01 (crea el clúster con los dos nodos).

$ErrorActionPreference = "Continue"

Write-Host "=== 1. Validacion del cluster (Test-Cluster) ===" -ForegroundColor Cyan
# Genera informe HTML en C:\Windows\Cluster\Reports\ - CAPTURA obligatoria
Test-Cluster -Node SRV-DC01,SRV-DC02 -Include "Inventory","System Configuration","Network","Storage" -ReportName "PreCluster FIRULAIS"
Get-ChildItem "$env:SystemRoot\Cluster\Reports" | Sort LastWriteTime -Descending | Select -First 3 | Format-Table Name,LastWriteTime -AutoSize

Write-Host "=== 2. Creando el cluster CLUS-FIRULAIS (IP 192.168.10.55) ===" -ForegroundColor Cyan
New-Cluster -Name CLUS-FIRULAIS -Node SRV-DC01,SRV-DC02 -StaticAddress 192.168.10.55

Write-Host "=== 3. Verificacion del cluster ===" -ForegroundColor Cyan
Get-Cluster | Format-List Name,Domain,DynamicQuorum
Get-ClusterNode | Format-Table Name,State,NodeWeight -AutoSize
Get-ClusterNetwork | Format-Table Name,State,Address,Role -AutoSize
Get-ClusterResource

Write-Host "=== 4. Disco disponible y CSV ===" -ForegroundColor Cyan
Get-ClusterAvailableDisk | Add-ClusterDisk
Add-ClusterSharedVolume -Name "Cluster Disk 1"
Get-ClusterSharedVolume | Format-Table Name,State,OwnerNode -AutoSize

Write-Host "=== 5. Prueba de escritura en el CSV ===" -ForegroundColor Cyan
"Failover test $(Get-Date)" | Out-File C:\ClusterStorage\Volume1\prueba-cluster.txt
Get-Content C:\ClusterStorage\Volume1\prueba-cluster.txt

Write-Host ""
Write-Host "Si todo salio OK: capturar secciones 2, 3, 4 y 5." -ForegroundColor Green
Write-Host "Informe de validacion: C:\Windows\Cluster\Reports\ (copiar a D:\ para conservarlo)" -ForegroundColor Green
