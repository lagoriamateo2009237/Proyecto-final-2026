# Informe: Firewall perimetral (SRV-FW) con pfSense

**Trabajo Final 2026 — FIRULAIS SRL** · 5º año Informática · Lic. Hugo Omar Arias
Punto de la consigna: **12** (servidor Mikrotik, IPCop, Coyote o pfSense).
Fecha: 24 de noviembre de 2026

---

## 1. Objetivo

Poner en el borde de la red un **firewall perimetral** que separe la red interna de FIRULAIS de Internet, filtre lo
que entra y sale y haga **NAT** para que todas las PCs salgan con una sola IP. Elegimos **pfSense CE 2.7.2** (libre,
basado en FreeBSD, con panel web y mucha documentación).

```mermaid
flowchart LR
    I["Internet<br/>(router de la red)"] -- "WAN em0 · DHCP<br/>(prueba: 192.168.20.238)" --> F["SRV-FW<br/>pfSense"]
    F -- "LAN em1 · 192.168.30.1/24" --> C["Clientes LAN<br/>DHCP .100–.199"]
```

| Parámetro | Valor |
|---|---|
| VM | SRV-FW · 1 GB RAM · 1 CPU · 8 GB (UFS) |
| WAN (`em0`) | Modo puente sobre la placa Wi-Fi · IP por **DHCP** del router |
| LAN (`em1`) | Red interna de VirtualBox `firulais-lan` · **192.168.30.1/24** · DHCP 192.168.30.100–199 |

> La PC cambió de red Wi-Fi a mitad del trabajo (10.0.0.0/24 → 192.168.20.0/24): por eso la WAN quedó por DHCP.

## 2. Instalación

1. ISO oficial `pfSense-CE-2.7.2-RELEASE-amd64.iso.gz`, SHA-256 verificado (`883fb7bc…b7cd9e4`).
2. Instalador: *Install* → **Auto (UFS)** (menos RAM que ZFS) → *Entire Disk* → MBR → *Finish* → *Commit*.
3. Quitar la ISO y reiniciar. pfSense asigna `em0` = WAN (DHCP) y `em1` = LAN.
4. Consola, opción **2**: LAN 192.168.30.1/24, sin IPv6, servidor DHCP .100–.199.
5. Consola, opción **14**: activar SSH (con clave pública; en la WAN solo desde la PC de administración).

## 3. Reglas y NAT (script `firulais-fw.php`)

| Interfaz | Acción | Qué | Para qué |
|---|---|---|---|
| WAN | Bloquear | Todo lo entrante (por defecto) | Nadie de afuera entra sin una regla |
| WAN | Permitir | TCP 443 desde la red WAN | Panel web (solo laboratorio) |
| WAN | Permitir | TCP 22 desde la PC de administración | SSH al firewall |
| WAN | Reenviar | TCP 2222 → 192.168.30.100:22 | *Port forward* de prueba |
| LAN | Bloquear + registro | Ping de la LAN a 1.1.1.1 | Demostrar un bloqueo |
| LAN | Permitir | Todo desde la LAN | Salida a Internet |
| WAN | NAT de salida | 192.168.30.0/24 → IP WAN | Una sola IP pública |

**DNS:** Unbound en **modo reenvío** al DNS del router. En modo resolvedor fallaba porque intentaba la raíz por IPv6
(la red no tiene) y porque pfSense 2.7.2 trae la clave raíz DNSSEC de 2017 (la raíz pasó a la KSK-2024 en octubre de
2026). En el laboratorio desactivamos DNSSEC; en producción, actualizar pfSense.

![Consola: interfaces](img-servidores/fw-02-consola-interfaces.png)
![Reglas](img-servidores/fw-03-reglas.png)

## 4. Pruebas (punto 12.b)

Cliente LAN: **SRV-FTP** con una segunda placa en `firulais-lan` (DHCP, `/etc/netplan/61-lan-prueba.yaml`).

| # | Prueba | Resultado |
|---|---|---|
| 1 | DHCP en la LAN | ✅ 192.168.30.100, concesión con nombre `srv-ftp` |
| 2 | Ping a 192.168.30.1 | ✅ 3/3 |
| 3 | Ping a 8.8.8.8 por NAT | ✅ 10/10, ~44 ms |
| 4 | Traza | ✅ 192.168.30.1 → 192.168.20.1 → … |
| 5 | DNS por el firewall | ✅ `www.google.com` resuelto por 192.168.30.1 |
| 6 | HTTPS desde el cliente | ✅ `HTTP 200` (ver nota) |
| 7 | Ping a 1.1.1.1 (regla de bloqueo) | ✅ 100 % perdido y registrado; HTTPS a 1.1.1.1 sí (`301`) |
| 8 | Ping desde afuera al firewall | ✅ Bloqueado |
| 9 | HTTP 80 desde afuera | ✅ Bloqueado y registrado |
| 10 | Panel HTTPS desde la red WAN | ✅ `HTTP 200` |
| 11 | SSH al puerto 2222 del firewall | ✅ Llega al cliente interno (`192.168.20.228 … 192.168.30.100 22`) |

![Cliente con IP de la LAN](img-servidores/fw-01-cliente-dhcp.png)
![NAT y DHCP](img-servidores/fw-04-nat-y-dhcp.png)
![Registro de bloqueos](img-servidores/fw-05-registro-bloqueos.png)

> **Nota de la red Wi-Fi:** en 10 intentos de HTTPS, la PC directa logró 9 y el cliente detrás del firewall 5 (el
> ping, 10/10). La propia PC no podía abrir algunos sitios: el rechazo venía de un equipo del proveedor
> (*ICMP host unreachable* desde 10.18.18.44). Sumado al doble NAT sobre un puente Wi-Fi de VirtualBox. En red
> cableada no debería pasar.

## 5. Problemas y soluciones

| Problema | Causa | Solución |
|---|---|---|
| Instalador congelado al reiniciar | Se quitó la ISO con el sistema en vivo usándola | Reiniciar la VM (la instalación ya había terminado) |
| No se podía administrar por la WAN | *Block private networks* en la WAN (la WAN del laboratorio es privada) | Destildarlo y permitir SSH solo desde la PC de administración |
| DNS con SERVFAIL | IPv6 hacia la raíz + clave DNSSEC vieja | Modo reenvío; DNSSEC desactivado en el laboratorio |
| TCP fallaba a través del firewall | *Checksum offload* en las placas virtuales | Desactivarlo en pfSense y en el cliente (`ethtool -K enp0s8 tx off rx off`) |

## 6. Pendiente (lo hace el equipo)

- **Cambiar la contraseña del usuario `admin`** del panel web (la de fábrica es pública).
- Capturas del panel web: *Dashboard*, *Firewall → Rules* (WAN y LAN), *Firewall → NAT → Port Forward*,
  *Status → System Logs → Firewall*.
- En producción: panel y SSH solo desde la LAN; borrar las reglas de laboratorio de la WAN.

## 7. Comandos útiles (consola, opción 8)

```sh
pfctl -sr        # reglas
pfctl -sn        # NAT
pfctl -ss        # conexiones activas
tail -f /var/log/filter.log
cat /var/dhcpd/var/db/dhcpd.leases
```
