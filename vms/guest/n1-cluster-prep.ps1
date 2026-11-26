# n1-cluster-prep.ps1 - Fase 7 / punto 9: preparacion de nodo (correr en DC01 y DC02)
# Instala el rol Failover Clustering y conecta el iSCSI del SRV-STG.

$ErrorActionPreference = "Continue"
Write-Host "=== 1. Rol Failover Clustering ===" -ForegroundColor Cyan
Install-WindowsFeature Failover-Clustering -IncludeManagementTools

Write-Host "=== 2. Iniciador iSCSI ===" -ForegroundColor Cyan
Set-Service MSiSCSI -StartupType Automatic
Start-Service MSiSCSI
New-iSCSITargetPortal -TargetPortalAddress 192.168.10.12 -ErrorAction SilentlyContinue
Connect-iSCSITarget -TargetPortalAddress 192.168.10.12 `
    -NodeAddress iqn.2026-11.local.firulais:stg -IsPersistent $true -ErrorAction SilentlyContinue

Write-Host "=== 3. Sesion y discos ===" -ForegroundColor Cyan
Get-iSCSISession | Format-Table -AutoSize
Get-Disk | Format-Table Number,FriendlyName,@{n="GB";e={[math]::Round($_.Size/1GB)}},PartitionStyle,IsOffline,IsClustered -AutoSize

Write-Host ""
Write-Host "Si aparece un disco de 40 GB -> OK. Correr esto SOLO en SRV-DC01:" -ForegroundColor Green
Write-Host "  Initialize-Disk -Number <N> -PartitionStyle GPT   (en el otro nodo NO se inicializa)"
