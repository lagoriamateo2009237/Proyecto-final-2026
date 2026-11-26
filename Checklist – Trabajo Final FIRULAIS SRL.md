# Checklist – Trabajo Final FIRULAIS SRL

Nov 2, 2026 · @mateo

## Resumen

El trabajo final se entrega en **PDF** entre el **13/12 y el 20/12/2026**, y cada punto exige documentar con capturas de pantalla, así que conviene sacarlas mientras hacés cada tarea.

- Tildá cada casilla a medida que avanzás.
- Los servidores (fases 6 a 14) son lo que más tiempo lleva: conviene arrancarlos pronto.
- Andá armando el documento final mientras trabajás, en lugar de dejarlo todo para el final.

## Fase 0: Organización del equipo y herramientas

- [ ] Definir si trabajás **individual** o en **grupo (3 o 4 integrantes)**
- [ ] Si es grupal: repartir roles según habilidades (matriz de habilidades) y elegir un **Director de Proyecto**
- [ ] Si es grupal: redactar el **contrato entre integrantes** (qué pasa con la documentación y las VMs si alguien se retira)
- [ ] Crear el **repositorio centralizado** (GitHub o Google Drive) con permisos de edición grupal
- [ ] Configurar un **gestor de contraseñas compartido** (Bitwarden o LastPass)
- [ ] Acordar que la documentación se actualiza **todos los días**
- [ ] Definir reuniones semanales y llevar **actas** (objetivos cumplidos, tareas pendientes, decisiones clave)
- [ ] Definir los objetivos con método **SMART**
- [ ] Elegir el **nombre del proyecto** y de tu "empresa de servicios informáticos"
- [ ] Tener preparadas las herramientas: VirtualBox o VMware, Packet Tracer o GNS3, Draw.io o Visio, Microsoft Project u OpenProject, PuTTY, Excel o LibreOffice

## Fase 1: Planificación del proyecto (punto 2 y metodología)

- [ ] Armar el **.xlsx o .ods de actividades** con: Nro, actividad, recursos, tiempo estimado y actividad predecesora
- [ ] Dividir cada actividad grande en subtareas de **responsabilidad única** (ej.: instalar / configurar / poner en funcionamiento)
- [ ] Clasificar las actividades: críticas, dependientes, paralelizables y rutinarias
- [ ] Establecer las **metas** del proyecto
- [ ] Definir la **metodología de trabajo** (individual o grupal)
- [ ] Cargar en **Microsoft Project u OpenProject**:
  - [ ] Todas las actividades ordenadas
  - [ ] Fechas de inicio y fin para el **mejor caso**
  - [ ] Fechas de inicio y fin para el **peor caso**
  - [ ] Recursos humanos, hardware y software
  - [ ] Costo en $
  - [ ] Relaciones de precedencia verificadas
- [ ] Generar el **Diagrama de Gantt** y la **ruta crítica**
- [ ] Exportar a **PDF/A** (300 ppp, con metadatos de autor, fecha y versión) para el **Anexo A**:
  - [ ] A.1 Diagrama de Gantt
  - [ ] A.2 Listado de tareas con recursos
  - [ ] A.3 Rutas críticas

## Fase 2: Red corporativa (punto 1)

### Planificación física

- [ ] Interpretar el **plano AutoCAD** (escalas, distribución, rutas de cableado)
- [ ] Identificar zonas críticas: sala de servidores (racks, UPS, refrigeración), puntos de acceso WiFi y puestos de trabajo
- [ ] Hacer el **mapeo de equipos** por piso y oficina con simbología **ANSI/TIA-606-B** (AutoCAD, Lucidchart o Visio)
- [ ] Armar la **tabla de requerimientos por área** (piso, oficina, equipos, puntos de red, notas como cableado blindado)
- [ ] Hacer el **inventario técnico**: 300 PCs, 9 servidores, nodos de red, cableado y accesorios

### Presupuesto

- [ ] Calcular el cableado UTP con la fórmula `(puntos_red × 15 m) × 1,2` y poner el código o el cálculo
- [ ] Presupuestar cada rubro:
  - [ ] Cableado UTP Cat6
  - [ ] Fichas RJ45
  - [ ] Jacks RJ45
  - [ ] Pacheras
  - [ ] Racks
  - [ ] Cable canal
  - [ ] APs, switches, repetidores y routers
  - [ ] PCs
  - [ ] Servidores
  - [ ] Impresoras en red
  - [ ] Fotocopiadoras en red
  - [ ] Plotters en red
- [ ] Agregar mano de obra, licencias de software y costos logísticos (transporte, almacenamiento)
- [ ] Cotizar con **3 proveedores**
- [ ] Entregar el presupuesto en **Excel editable y PDF firmado**

### Checklist de implementación

- [ ] Fase física: canaletas y racks (norma TIA-568-A, B o D) y certificación de cables (Fluke)
- [ ] Fase lógica: **VLANs por departamento** y políticas de compartición

## Fase 3: Simulación de red (punto 3)

- [ ] Simular **al menos un piso** en Cisco Packet Tracer o GNS3
- [ ] Incluir switches, router, VLANs, PCs, servidores y APs
- [ ] Probar la conectividad y sacar capturas
- [ ] Guardar el archivo `.pkt` o `.gns3` para entregarlo como anexo

## Fase 4: Mantenimiento y backups (puntos 4, 5 y 6)

### Mantenimiento preventivo (punto 4)

- [ ] Redactar objetivo, metas y metodología
- [ ] Armar el **.xlsx** con todas las PCs por piso, departamento u oficina, con año de fabricación, último mantenimiento, observaciones y fecha probable del próximo

### Plan de backups (punto 5)

- [ ] Redactar objetivo general, metas y metodología
- [ ] Armar el **.xlsx** con los tipos de backup por equipo, piso y oficina
- [ ] **Instalar e implementar** una herramienta de backup automática para clientes y documentarla
- [ ] **Instalar e implementar** una herramienta de backup para servidores y documentarla

### Mantenimiento correctivo (punto 6)

- [ ] Redactar objetivo general, metas y metodología
- [ ] Armar el **.xlsx** de piezas y repuestos según fabricante y placa madre (RAM, placas de red, etc.)
- [ ] Manual de procedimientos de **reparación o cambio** de:
  - [ ] Placa madre
  - [ ] Módulos de memoria
  - [ ] Discos SSD o HDD
  - [ ] Placas de red
  - [ ] Placa de video
  - [ ] Fuentes (cambio de capacitores)
- [ ] Manual de procedimientos de **diagnóstico de fallas** en:
  - [ ] Placa madre
  - [ ] Memorias
  - [ ] Discos
  - [ ] Placa de video
  - [ ] Placas de red
  - [ ] Fuentes
  - [ ] Drivers
  - [ ] Pantallazo azul
  - [ ] Reinicios de PC
  - [ ] Pérdida de datos

## Fase 5: Instalación de aplicaciones (punto 7)

Para cada una: **instalación documentada con capturas y una explicación de qué es y para qué sirve**.

- [ ] Microsoft Office
- [ ] OpenOffice
- [ ] Antivirus para clientes
- [ ] GlassWire Network Security
- [ ] Lightshot
- [ ] f.lux
- [ ] AutoCAD
- [ ] Visual Studio Code
- [ ] Visual Studio 2022
- [ ] Photoshop Elements 12
- [ ] pgAdmin
- [ ] MySQL Workbench
- [ ] DB Browser for SQLite/SQLCipher

## Fase 6: Windows Server + Active Directory (punto 8)

- [x] Crear la VM Windows Server con **dos particiones**: C:\\ para el SO y D:\\ para datos
- [x] Asignar **IP estática** (ej. 192.168.1.10/24) y documentar gateway y DNS
- [x] Instalar y configurar **Active Directory** (dominio ej. `firulais.local`)
- [x] Crear **OUs por departamento** (ej. `OU=Ventas,DC=firulais,DC=local`)
- [x] Crear **usuarios y grupos** por sector, piso o departamento
- [x] En D:\\ crear las **carpetas públicas** por departamento (ej. `\\Server\Publicos\Ventas`)
- [x] En D:\\ crear las **carpetas privadas** por usuario (ej. `\\Server\Privados\UsuarioA`)
- [x] Asignar **permisos NTFS y de compartición**
- [x] Configurar la placa de red en los clientes y unirlos al dominio
- [x] Hacer **pruebas de ping** servidor-clientes
- [x] Verificar el acceso a recursos públicos y privados y a las **unidades de red mapeadas**
- [ ] **Evidencias a incluir**:
  - [x] Configuración de IP en servidor y clientes
  - [x] Pings exitosos
  - [ ] Pestaña "Seguridad" de las carpetas
  - [ ] Estructura de OUs y grupos
  - [x] Problemas encontrados y soluciones aplicadas
  - [x] Capturas en `evidencias/punto8/` (`net use`, `P:`/`H:`, NTFS denegado, GPO)

## Fase 7: Clúster de Windows Server (punto 9)

- [x] Tener **2 servidores** Windows Server (Standard o Datacenter) en el mismo dominio AD con IPs estáticas → `SRV-DC02` (.11) y `SRV-CL01` (.21)
- [x] Configurar el **almacenamiento compartido** (iSCSI, SAN o SAS) → LIO/targetcli en `SRV-STG`, LUN de 40 GB
- [x] Instalar el rol **Failover Clustering** en ambos nodos
- [x] Ejecutar el **Asistente de Validación** y capturar el resultado exitoso (`ClusterConditionallyApproved`: solo avisos de red/quórum del lab)
- [x] Crear el clúster `CLUS-FIRULAIS`, VIP `192.168.10.55`, nodos `SRV-DC02` y `SRV-CL01`, y documentar el comando `New-Cluster`
- [x] Habilitar **Cluster Shared Volumes (CSV)** (`C:\ClusterStorage\Volume1`)
- [x] Configurar la réplica con **DFS Replication** (`RG-FIRULAIS`, `C:\ReplicaFIRULAIS\Datos`)
- [x] Hacer la **prueba de failover** (mover el CSV y detener un nodo; el volumen sigue online en el sobreviviente) y redactar el reporte
- [ ] Hacer el **diagrama de arquitectura** del clúster (Draw.io o Visio)
- [ ] Armar la **guía detallada** (PDF) con capturas, comandos PowerShell y explicación del uso del clúster

## Fase 8: Servidor de base de datos (punto 10)

- [ ] Instalar **Ubuntu Server** y documentarlo
- [ ] Instalar y configurar **SSH**
- [ ] Instalar y configurar **MySQL, MariaDB o PostgreSQL**, **todo desde Windows vía PuTTY**, documentando cada paso
- [ ] Configurar el **clúster del servidor de BD** (guía o manual del uso del clúster)
- [ ] Documentar la sincronización del servicio web y el **balanceador de carga** para aplicaciones web

## Fase 9: VoIP (punto 11)

- [ ] Instalar **Asterisk, Elastix** u otra alternativa de software
- [ ] Configurar extensiones y troncales
- [ ] Hacer una **guía detallada** de instalación, configuración y puesta en marcha
- [ ] Hacer **pruebas de funcionamiento** (llamadas entre extensiones) con capturas

## Fase 10: Firewall (punto 12)

- [ ] Elegir e instalar **MikroTik, IPCop, Coyote o pfSense**
- [ ] Configurar interfaces, reglas, NAT, etc.
- [ ] Hacer una **guía detallada** de instalación y configuración
- [ ] Hacer y documentar las **pruebas de funcionamiento**

## Fase 11: Servidor de correo (punto 13)

- [ ] Instalar **CentOS 8, 9 o 10**
- [ ] Configurar la placa de red y documentar la IP
- [ ] Pruebas de conectividad y **trazado de IP** (traceroute)
- [ ] Instalar y configurar SSH
- [ ] Hacer todo **desde Windows con PuTTY**
- [ ] Habilitar el usuario **root** con nueva contraseña (por consola)
- [ ] Instalar, configurar y poner en funcionamiento el **servicio de correo**
- [ ] **Probar el intercambio de correos** entre clientes

## Fase 12: Servidor Samba (punto 14)

- [ ] Instalar **CentOS 8, 9 o 10**
- [ ] Configurar la IP, hacer pruebas de conectividad y trazado
- [ ] Instalar y configurar SSH (desde Windows con PuTTY)
- [ ] Habilitar root con nueva contraseña (por consola)
- [ ] Instalar, configurar y poner en funcionamiento **Samba**
- [ ] **Probar el intercambio de archivos** entre varios clientes

## Fase 13: Servidor web (punto 15)

- [ ] Instalar **Ubuntu Server**
- [ ] Configurar la IP, pruebas de conectividad y trazado
- [ ] Habilitar root con nueva contraseña (por consola)
- [ ] Instalar y configurar SSH (desde Windows con PuTTY)
- [ ] Instalar **NGINX**
- [ ] Instalar **PHP**
- [ ] **Probar el servidor** con la aplicación web del punto 17

## Fase 14: Servidor FTP (punto 16)

- [ ] Instalar **Ubuntu Server**
- [ ] Configurar la IP, pruebas de conectividad y trazado
- [ ] Habilitar root con nueva contraseña (por consola)
- [ ] Instalar y configurar SSH (desde Windows con PuTTY)
- [ ] Instalar, configurar y poner en funcionamiento el **servidor FTP**
- [ ] Instalar y configurar un **cliente FTP en Windows**
- [ ] **Probar la subida y bajada** de archivos

Si ya tenés VMs de Ubuntu con Nginx o FTP de trabajos anteriores, podés reutilizarlas como base, pero rehacé las capturas con los datos de este proyecto.

## Fase 15: Sistema web (punto 17)

- [ ] Definir con tus palabras (con fuentes):
  - [ ] Sistema en despliegue
  - [ ] Sistema MVC
  - [ ] CSS
  - [ ] HTML
  - [ ] JavaScript
  - [ ] PHP
- [ ] Definir el **producto software** con una descripción breve de qué problema resuelve
- [ ] Elegir y justificar la **metodología** (Cascada, Prototipado, Espiral, Incremental o Scrum)
- [ ] Armar la planificación de tiempos según la metodología
- [ ] Identificar los **actores** del sistema
- [ ] Elegir el **motor de base de datos** (será el del servidor del punto 10)
- [ ] Hacer el **diagrama entidad-relación**
- [ ] Instalar y configurar **XAMPP** y especificar la versión de PHP (la misma que en el servidor web)
- [ ] Desarrollar el sistema y **documentar todo el proceso** (tiempos, actividades, recursos)

## Fase 16: Agente de IA con Hermes (punto 18)

- [ ] Desplegar la **VM Ubuntu Server**
- [ ] Instalar el **framework Hermes**
- [ ] Integrar un **modelo de lenguaje** (Ollama local o una API REST externa)
- [ ] Configurar la **recepción de correos** con adjuntos de texto/PDF (IMAP o similar)
- [ ] Hacer que el agente **extraiga el contenido** de los adjuntos
- [ ] Generar el **resumen automático** con el LLM
- [ ] **Enviar el resumen** por la API de WhatsApp o Telegram
- [ ] Documentar los **pasos técnicos y la arquitectura** (diagrama del flujo completo)
- [ ] Documentar las **consideraciones de seguridad** (manejo de API keys, validación de adjuntos, permisos mínimos, firewall, etc.)
- [ ] Documentar las **consideraciones de rendimiento** (tamaño del modelo, recursos de la VM, colas, límites de la API)
- [ ] Probar el flujo completo de punta a punta con capturas

## Fase 17: Armado del documento final y control de calidad

### Estructura obligatoria

- [ ] **Portada**: logo institucional o empresarial, nombre del proyecto, integrantes, fecha de entrega
- [ ] **Índice** con numeración jerárquica (1., 1.1, 1.1.1) y paginación exacta
- [ ] **Introducción técnica**: los criterios técnicos que va a aplicar tu empresa de servicios
- [ ] Desarrollo de los **20 puntos**, cada uno con sus ítems pedidos
- [ ] **Conclusión final** (coherente, clara y con un resumen de los puntos relevantes)
- [ ] **Glosario** de todos los términos técnicos del proyecto (punto 19)
- [ ] **Bibliografía** en **normas APA 7.ª edición** (punto 20)
- [ ] **Anexos**: fotos, datos, croquis, capturas y material complementario, más el **Anexo A** de planificación

### Control de calidad

- [ ] Citas y referencias de todas las fuentes consultadas
- [ ] Redacción clara y comprensible
- [ ] Revisión ortográfica completa
- [ ] Verificar que cada punto tenga **todos** sus ítems
- [ ] Revisar que el formato sea uniforme en todo el documento
- [ ] Exportar a **PDF**
- [ ] Revisar el PDF (paginación del índice, imágenes legibles, links)
- [ ] Entregar el PDF más los archivos adicionales (.xlsx, .pkt, etc.) **antes del 20/12**

## Cronograma sugerido

Quedan unas 6 semanas hasta la entrega; esta es una distribución posible de las fases.

| Semana | Fases |
| --- | --- |
| 2 al 8 nov | 0, 1 y 2 (organización, planificación, red y presupuesto) |
| 9 al 15 nov | 3, 4 y 5 (simulación, mantenimiento, backups y aplicaciones) |
| 16 al 22 nov | 6 y 7 (Active Directory y clúster) |
| 23 al 29 nov | 8, 13 y 14 (BD, web y FTP) |
| 30 nov al 6 dic | 9, 10, 11 y 12 (VoIP, firewall, correo y Samba) |
| 7 al 13 dic | 15 y 16 (sistema web y agente Hermes) |
| 14 al 20 dic | 17 (armado, revisión y entrega) |
