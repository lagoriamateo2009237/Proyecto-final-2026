# Avance del Trabajo Final 2026 (FIRULAIS SRL)

Lic. Hugo Omar Arias · 5º Informática · Redes, Programación e Instalación de componentes.
Entrega: **13 al 20/12/2026**, en un solo PDF con anexos, glosario, bibliografía APA 7 y conclusión.
Estado inicial: **11/11/2026** · actualizado **26/11/2026** (correo + Hermes, presupuesto con 3 proveedores, root en FTP, AP en Packet Tracer). Consigna completa: [[Trabajo Final 2026]].

> Esta nota se edita directo en Obsidian (no tiene original fuera de la bóveda). Tildá las casillas a medida que avances.

---

## Punto 1 · Red corporativa (física y lógica)
- [x] Plano en AutoCAD con las 4 plantas cableadas (`plano de redes - trabajo.dwg`)
- [x] Medidas de Planta Baja: 22 cables, 280,25 m ([[Medidas cableado planta baja]])
- [x] Medidas de 3ra Planta: 15 cables, 196,99 m ([[Medidas cableado 3ra planta]])
- [x] Cableado de 1ra y 2da Planta (actualización del 26/10 en el informe)
- [x] Informe de cableado ([[Informe cableado PB y 3ra planta]])
- [x] Planilla `cableado_red_edificio.xlsx`: 86 cables, unos 1.095 m
- [x] Presupuesto `presupuesto_firulais.xlsx` y `presupuesto_pcs_firulais.xlsx`
- [x] VLANs por departamento en Planta Baja (hechas en Packet Tracer)
- [ ] Tabla de requerimientos por área (Piso | Oficina | Equipos | Puntos | Notas) y simbología TIA-606-B
- [ ] Políticas de compartición
- [ ] Definir la troncal entre switches
- [ ] Definir la reserva de cable en el rack y en las bocas
- [ ] Definir la altura de las bocas
- [x] Confirmar qué impresoras van a la red (las 13 bocas del plano)
- [ ] Justificar que el plano tiene 73 PCs y la consigna 300 (o escalar el presupuesto)
- [x] 3 cotizaciones, licencias, mano de obra y logística (hojas «Cotizaciones» y «Otros costos»; total $254.731.002 con IVA; `presupuesto_firulais.pdf` para firmar)
- [x] Corregido: 1.ª Planta con 2 switches/patcheras (28 bocas), 13 bocas de impresión = 7 impresoras + 4 multifunción + 2 plotters, routers núcleo + respaldo

## Punto 2 · Planificación (OpenProject o MS Project)
- [ ] Nombre del proyecto y metas SMART
- [ ] Metodología de trabajo
- [ ] Actividades con fechas para el mejor y el peor caso
- [ ] Recursos: humano, hardware, software y costo
- [ ] Gantt exportado a PDF

## Punto 3 · Simulación en Packet Tracer
- [x] Planta Baja simulada (`Planta baja conexiones .pkt`), con router, switch, SRV-WEB, 18 PCs y 4 impresoras
- [x] DHCP por VLAN y DNS `firulais.local`
- [x] Documentación ([[FIRULAIS - Packet Tracer Planta Baja]])
- [ ] AP Wi-Fi (VLAN 28, Fa0/23): correr `agregar_ap.js` en el .pkt y guardar; después capturas

## Punto 4 · Mantenimiento preventivo
- [ ] Plan: objetivo, metas y metodología
- [ ] `.xlsx` de PCs: año de fabricación, último mantenimiento, observaciones y próximo mantenimiento

## Punto 5 · Copias de seguridad
- [ ] Plan: objetivo, metas y metodología
- [ ] `.xlsx` de tipos de backup por equipo, piso y oficina
- [ ] Herramienta automática para los clientes (instalada y documentada)
- [ ] Herramienta para los servidores

## Punto 6 · Mantenimiento correctivo
- [ ] Plan: objetivo, metas y metodología
- [ ] `.xlsx` de repuestos según la placa madre
- [ ] Manual de reparación y cambio (6 componentes)
- [ ] Manual de diagnóstico (10 fallas)

## Punto 7 · Aplicaciones por operario
- [ ] Instalar y documentar los 12 programas, con capturas

## Punto 8 · Windows Server + Active Directory
- [ ] VM Windows Server
- [ ] Particiones C y D, IP estática
- [ ] OUs, grupos y usuarios
- [ ] Carpetas públicas y privadas con permisos NTFS
- [ ] Clientes unidos al dominio y unidades mapeadas
- [ ] Capturas

## Punto 9 · Clúster entre servidores
- [ ] Failover Cluster y Storage Replica o DFS, con 2 nodos
- [ ] Validación, prueba de failover, diagrama y PowerShell

## Punto 10 · Servidor de base de datos (SRV-DB 192.168.20.17)
- [x] Ubuntu 26.04.1 instalado, IP fija
- [x] MariaDB 11.8 y base de FIRULAIS migrada
- [x] ufw: puerto 3306 abierto solo para SRV-WEB
- [x] Informe ([[Informe servidor BD y web]]) con capturas
- [ ] Capturas de PuTTY desde Windows
- [ ] 10.d Clúster de base de datos y balanceador web

## Punto 11 · VoIP
- [x] SRV-VOIP 10.0.0.20: Asterisk 22 con internos 101-103, buzón, eco; 5 pruebas automáticas OK ([[Informe VoIP]], 24/11)
- [ ] Capturas con Linphone (PC + celular) y PuTTY

## Punto 12 · Firewall
- [x] SRV-FW pfSense 2.7.2: WAN DHCP, LAN 192.168.30.1, NAT, bloqueo, port forward; 11 pruebas ([[Informe firewall]], 24/11)
- [ ] Cambiar la contraseña de fábrica de `admin` y sacar capturas del panel web

## Punto 13 · Servidor de correo (CentOS Stream)
- [x] SRV-MAIL 10.0.0.21, CentOS Stream 10 (kickstart): Postfix + Dovecot, TLS, firewalld, fail2ban, root por consola; 8 pruebas OK ([[Informe correo y Hermes]], 26/11)
- [ ] Capturas de PuTTY desde Windows

## Punto 14 · Servidor Samba (CentOS Stream)
- [ ] Samba con carpetas compartidas, con root y PuTTY

## Punto 15 · Servidor web (SRV-WEB 192.168.20.18)
- [x] Ubuntu 26.04.1, NGINX 1.28.3 y PHP 8.5-FPM
- [x] App FIRULAIS desplegada y conectada a SRV-DB
- [x] Capturas de la app en `img-servidores/`
- [ ] Capturas de PuTTY desde Windows

## Punto 16 · Servidor FTP (SRV-FTP 192.168.20.19)
- [x] VM creada
- [x] Ubuntu con IP fija 10.0.0.19
- [x] vsftpd FTPS obligatorio, chroot, pasivo 40000-40100, UFW, fail2ban; 10 pruebas OK ([[Informe servidor FTP]], 24/11)
- [x] `sudo passwd root` (16.d), con captura (26/11)
- [ ] Capturas de PuTTY desde Windows
- [ ] FileZilla: subir y bajar un archivo (capturas)

## Punto 17 · Sistema web
- [x] App FIRULAIS · Gestión IT (PHP MVC + React + MariaDB) en `~/app-dai`
- [x] Tests: API, end-to-end y accesibilidad
- [x] En GitHub: https://github.com/nievesthiago24108/firulais-gestion-it
- [x] Docs: [[FIRULAIS - README]], [[FIRULAIS - Arquitectura]], [[FIRULAIS - Manual]], [[FIRULAIS - Guía de despliegue]]
- [x] Parte teórica en el informe LaTeX: definiciones, oración del producto y metodología (prototipado + incremental)
- [x] Tiempos, actores y DER (en el informe LaTeX)
- [x] Instalación de XAMPP y versión de PHP (texto) — [ ] capturas de XAMPP

## Punto 18 · Agente de IA con Hermes
- [x] Bridge funcionando (correo → Make.com → ngrok → Flask → Hermes → Discord)
- [x] Respuesta escrita: arquitectura, pasos, seguridad y rendimiento, con diagrama (informe LaTeX, cap. 12)
- [x] 26/11: agente movido adentro de SRV-MAIL (IMAPS → Hermes → Discord, respaldo por correo); prueba de punta a punta OK
- [ ] Token nuevo del bot de Discord (el guardado está revocado) y captura del mensaje

## Puntos 19 y 20 · Cierre del documento
- [x] Glosario
- [x] Bibliografía APA 7 (biblatex-apa)
- [x] Conclusión
- [x] Portada con logo, índice e introducción (faltan nombres de integrantes, empresa, escuela y fecha en `preambulo.tex`)
- [ ] Compilar en Overleaf (`Informe_Final_FIRULAIS_Overleaf.zip`) y armar el PDF final

## Organización del grupo
- [ ] Planilla de actividades con responsables y predecesoras
- [ ] Matriz de habilidades
- [ ] Actas de reunión
- [ ] Contrato entre integrantes
- [ ] Repositorio compartido

---

## Archivos del proyecto
Carpeta: `~/Documentos/5ºInformatica/Proyecto Final Hugo/`
- Consigna: `Trabajo Final 2026.pdf` / `.md`
- Planos: `plano de redes - trabajo.dwg` (el de trabajo), `plano de redes.dwg`, `Copia de Redes 2010.dwg`
- Planillas: `cableado_red_edificio.xlsx`, `presupuesto_firulais.xlsx`, `presupuesto_pcs_firulais.xlsx`
- Packet Tracer: `Planta baja conexiones .pkt`, `packet-tracer/`
- Informes: `informe_cableado_PB_y_3ra_planta.md`, `informe_servidor_bd_y_web.md`, `img-servidores/`
- Referencia del profe: [[CRUD PHP]]
- Sistema web: `~/app-dai`
