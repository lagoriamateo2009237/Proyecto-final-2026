# m-evidencias-ad.ps1 - Evidencias del punto 8: OUs, grupos y permisos
# Ejecutar en PowerShell como administrador (funciona en DC Core o cliente con RSAT)
# Resultado: imprime en pantalla todo lo que hay que capturar para el informe.

if (-not (Get-Module ActiveDirectory -ErrorAction SilentlyContinue)) {
    try { Import-Module ActiveDirectory -ErrorAction Stop }
    catch {
        Write-Host "El modulo ActiveDirectory no esta instalado en este equipo." -ForegroundColor Yellow
        Write-Host " - Si es el DC:  Install-WindowsFeature RSAT-AD-PowerShell"
        Write-Host " - Si es cliente: Add-WindowsCapability -Online -Name 'Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0.0'"
        exit 1
    }
}

Write-Host "=== 1. ESTRUCTURA DE OUs ===" -ForegroundColor Cyan
Get-ADOrganizationalUnit -Filter * |
    Sort DistinguishedName |
    Format-Table Name,DistinguishedName -Wrap |
    Out-String -Width 200

Write-Host "=== 2. GRUPOS DEL DOMINIO ===" -ForegroundColor Cyan
Get-ADGroup -Filter * -SearchBase "OU=FIRULAIS,DC=firulais,DC=local" |
    Sort Name |
    Format-Table Name,GroupScope -AutoSize |
    Out-String -Width 200

Write-Host "=== 3. MIEMBROS DE GG_Ventas_Escritura ===" -ForegroundColor Cyan
Get-ADGroupMember "GG_Ventas_Escritura" | Format-Table Name,SamAccountName -AutoSize

Write-Host "=== 4. MIEMBROS DE GG_Ventas_Lectura ===" -ForegroundColor Cyan
Get-ADGroupMember "GG_Ventas_Lectura" | Format-Table Name,SamAccountName -AutoSize

Write-Host "=== 5. USUARIOS DEL DOMINIO ===" -ForegroundColor Cyan
Get-ADUser -Filter * -SearchBase "OU=FIRULAIS,DC=firulais,DC=local" |
    Format-Table Name,SamAccountName,DistinguishedName -Wrap |
    Out-String -Width 200

Write-Host "=== 6. PERMISOS NTFS (texto) ===" -ForegroundColor Cyan
Write-Host "--- D:\Publicos\Ventas ---" -ForegroundColor Yellow
icacls "D:\Publicos\Ventas"
Write-Host "--- D:\Privados\jperez ---" -ForegroundColor Yellow
icacls "D:\Privados\jperez"

Write-Host ""
Write-Host "Capturar cada seccion de arriba (o usar: .\m-evidencias-ad.ps1 *> C:\evidencias-ad.txt)" -ForegroundColor Green
