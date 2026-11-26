# dc02-network.ps1 - Fase 7 / punto 9: configuracion de red de SRV-DC02
# Corrige: la IP estatica quedo en el adaptador NAT (Ethernet 2) y debe ir en el interno (Ethernet).
$ErrorActionPreference = "Continue"

$nic    = "Ethernet"    # adaptador interno firulais-lan
$nicNat = "Ethernet 2"  # adaptador NAT (internet)

Write-Host "=== 1. Devolviendo $nicNat (NAT) a DHCP ===" -ForegroundColor Cyan
Set-NetIPInterface -InterfaceAlias $nicNat -Dhcp Enabled
Remove-NetIPAddress -InterfaceAlias $nicNat -IPAddress 192.168.10.11 -Confirm:$false -ErrorAction SilentlyContinue
Remove-NetRoute -InterfaceAlias $nicNat -DestinationPrefix 0.0.0.0/0 -Confirm:$false -ErrorAction SilentlyContinue

Write-Host "=== 2. Configurando $nic (interno): IP 192.168.10.11 + DNS 192.168.10.10 ===" -ForegroundColor Cyan
New-NetIPAddress -InterfaceAlias $nic -IPAddress 192.168.10.11 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias $nic -ServerAddresses 192.168.10.10
Set-NetConnectionProfile -InterfaceAlias $nic -NetworkCategory Private
New-NetFirewallRule -DisplayName "ICMPv4" -Protocol ICMPv4 -IcmpType 8 -Direction Inbound -Action Allow

Write-Host "=== 3. Verificacion ===" -ForegroundColor Cyan
ipconfig /all
Write-Host "--- ping a DC01 ---" -ForegroundColor Yellow
ping 192.168.10.10
Write-Host "--- DNS del dominio ---" -ForegroundColor Yellow
nslookup firulais.local

Write-Host ""
Write-Host "Si el ping responde y el nslookup muestra srv-dc01 (192.168.10.10):" -ForegroundColor Green
Write-Host "ejecutar SConfig -> opcion 1 -> dominio firulais.local -> FIRULAIS\Administrador"
