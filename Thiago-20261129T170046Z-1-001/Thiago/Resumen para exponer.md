# Trabajo Final 2026 · FIRULAIS SRL — Resumen de lo que hicimos

Lic. Hugo Omar Arias · 5º Informática · Redes de Comunicación, Programación e Instalación y Reemplazo de Componentes Internos.

Este documento explica, parte por parte, todo lo que ya tenemos hecho del Trabajo Final: qué es cada cosa, cómo la
hicimos, cómo funciona y los números importantes. Al final de cada parte hay preguntas que nos pueden hacer, con su
respuesta corta.

---

## 0. El encargo y cómo encaja todo

FIRULAIS SRL se muda a un edificio nuevo de **4 plantas** (Planta Baja, 1ra, 2da y 3ra) y va a comprar servidores y
computadoras nuevas. Nosotros hacemos de **empresa de servicios informáticos** contratada para planificar la red,
presupuestarla, simularla, montar los servidores y desarrollar un sistema web propio para la empresa.

Todo lo que hicimos sale de un mismo punto de partida, el **plano en AutoCAD**, y cada parte usa los datos de la
anterior:

```mermaid
flowchart LR
  A["Plano AutoCAD<br/>4 plantas"] --> B["Cableado<br/>86 bocas · 1.095 m"]
  B --> C["Presupuesto<br/>$254.731.002"]
  B --> D["Packet Tracer<br/>Planta Baja con VLANs"]
  B --> G["Datos del sistema web<br/>73 PCs + 13 impresoras"]
  E["SRV-DB<br/>MariaDB"] <--> F["SRV-WEB<br/>NGINX + PHP"]
  G --> F
  H["Agente IA Hermes<br/>correo → resumen → Discord"]
```

| Punto de la consigna | Qué hicimos |
|---|---|
| 1 | Plano con las 4 plantas cableadas, medición de cada cable, planilla de cableado y presupuesto |
| 3 | Simulación de la Planta Baja en Cisco Packet Tracer, con una VLAN por departamento |
| 10 | Servidor de base de datos **SRV-DB** (Ubuntu Server + MariaDB) |
| 15 | Servidor web **SRV-WEB** (Ubuntu Server + NGINX + PHP) con nuestro sistema publicado |
| 17 | Sistema web **FIRULAIS · Gestión IT** (PHP con MVC + React + MariaDB) |
| 18 | Agente de IA con **Hermes** que resume documentos recibidos por correo |

---

## 1. Plano y cableado estructurado (punto 1)

### Qué es
El **cableado estructurado** es la forma ordenada de llevar la red a cada puesto: cada computadora o impresora tiene
su propia **boca** (un conector RJ45 en la pared) y desde ahí un cable **UTP Cat6** va hasta el **switch** de la
planta. *UTP* es el cable de pares trenzados sin blindaje que se usa en redes; *Cat6* es la categoría, que soporta
hasta 1 Gbps (y 10 Gbps en tramos cortos).

### Qué hicimos
Trabajamos sobre el plano del edificio en **AutoCAD** (`plano de redes - trabajo.dwg`). Primero verificamos la
escala: medimos una cota del plano que dice «6,5» y la distancia entre sus flechas da exactamente 6,500 unidades, así
que **1 unidad del dibujo = 1 metro**. Después dibujamos en cada planta el switch y el recorrido de los cables hasta
cada equipo.

**Criterios que usamos:**
1. **Un switch por planta, en la escalera**, siempre en la misma posición. Así los cables entre plantas bajan en
   línea recta por el mismo lugar.
2. **Un cable por equipo**: cada computadora o impresora tiene su propio cable hasta el switch; no se encadenan de
   PC en PC.
3. **Mazos por las paredes y recorridos ortogonales**: los cables viajan juntos por dentro de las paredes, solo con
   tramos horizontales y verticales, y se separan con una bajada corta hacia cada escritorio.
4. **Medimos el recorrido completo** de cada cable, desde el switch hasta su equipo. Si 10 cables comparten un tramo
   de pared, ese tramo cuenta 10 veces.
5. **Control cruzado**: sumamos «largo de cada tramo × cables que pasan por él» y nos tiene que dar el mismo total
   que sumar cable por cable, y coincidió.

### Resultados

| Planta | Bocas (cables) | Metros de cable | Metros de canalización |
|---|:---:|---:|---:|
| Planta Baja | 22 | 280,25 m | 72,05 m |
| 1ra Planta | 28 | 340,76 m | 78,83 m |
| 2da Planta | 21 | 277,11 m | 83,58 m |
| 3ra Planta | 15 | 196,99 m | 69,78 m |
| **Total** | **86** | **1.095,11 m** | **304,24 m** |

- **Metros de cable** = cuánto UTP hay que comprar (cada equipo tiene su cable).
- **Metros de canalización** = el largo del recorrido por donde pasa el mazo de cables (el cable canal a instalar).
- Las 86 bocas son **73 computadoras y 13 impresoras/fotocopiadoras**.

Todo el detalle, boca por boca, está en la planilla **`cableado_red_edificio.xlsx`**, y en el plano cada cable está
dibujado.

> **Si nos preguntan…**
> - *¿Por qué el switch en la escalera?* Porque es un punto central de cada planta y las cuatro quedan alineadas,
>   lo que facilita bajar la troncal entre pisos.
> - *¿Por qué medir cable por cable y no usar una fórmula?* Porque la fórmula de la consigna (puntos × 15 m + 20 %)
>   es una estimación; nosotros tenemos el plano real y podemos medir lo que de verdad hace falta.
> - *¿Qué pasa con los metros que no se ven en el plano?* En el presupuesto le sumamos a cada cable 2,5 m de bajada
>   por la pared y 0,5 m de reserva.

---

## 2. Presupuesto de infraestructura (punto 1.b)

Hicimos dos planillas: **`presupuesto_firulais.xlsx`** (presupuesto general) y **`presupuesto_pcs_firulais.xlsx`**
(detalle de las computadoras). Los valores están en pesos argentinos, con IVA incluido (precios de 3 proveedores consultados el 26/11/2026).

### Resumen general

| Rubro | Total |
|---|---:|
| Computadoras (73 equipos) | $99.300.000 |
| Servidores (9) | $65.000.000 |
| Materiales de red y periféricos | $10.829.275 |
| Licencias de software | $69.727.849 |
| Mano de obra | $4.620.000 |
| Logística (flete y almacenamiento) | $5.253.878 |
| **Total general** | **$254.731.002** |

### Computadoras: 5 niveles según el uso
No todos los puestos necesitan la misma máquina, así que definimos niveles y a cada sector le asignamos el que
corresponde según su trabajo:

| Nivel | Uso | Configuración sugerida | Precio |
|---|---|---|---:|
| A · Básica | Atención, registro, vigilancia | Core i3 / Ryzen 3 · 8 GB · SSD 256 GB | $850.000 |
| B · Estándar | Oficina administrativa | Core i5 / Ryzen 5 · 16 GB · SSD 512 GB | $1.150.000 |
| C · Ejecutiva | Direcciones, presidencia | Core i7 / Ryzen 7 · 16 GB · SSD 512 GB | $1.550.000 |
| D · Avanzada/CAD | Informática, ingeniería, obras | Core i9 / Ryzen 9 · 32-64 GB · NVMe 1 TB · GPU | $2.500.000 |
| E · Multimedia | Prensa y difusión | Core i7 / Ryzen 7 · 32 GB · NVMe 1 TB · GPU | $1.750.000 |

La cantidad de PCs por sector sale de los puestos dibujados en el plano (73 en total).

### Servidores (9)
Un servidor de virtualización (host principal), Active Directory, Samba, correo, FTP, firewall, VoIP, base de datos y
web. Los de base de datos y web se presupuestaron de gama alta porque la consigna pide que funcionen en clúster.

### Materiales de red (los más importantes)

| Material | Cantidad |
|---|---:|
| Cable UTP Cat6 | 1.354 m (los 1.095 m medidos + bajada y reserva por cable) |
| Jacks RJ45 (uno por boca) | 86 |
| Fichas RJ45 / patch cords | 344 |
| Patcheras de 24 puertos | 5 |
| Racks (uno por planta + sala de servidores) | 5 |
| Switches administrables de 24 puertos | 5 |
| Cable canal | 305 m |
| Puntos de acceso WiFi | 8 |

También incluye routers, repetidores, 25 impresoras, 4 fotocopiadoras multifunción y 2 plotters en red.

> **Si nos preguntan…**
> - *¿De dónde salen los 1.354 m si medimos 1.095?* De sumarle a cada uno de los 86 cables 3 m más (bajada por la
>   pared y reserva para hacer la conexión), y redondear.
> - *¿Qué es una patchera?* Un panel en el rack donde terminan todos los cables de las bocas; desde ahí se conectan
>   al switch con cables cortos (patch cords). Ordena el rack y permite cambiar conexiones sin tocar el cableado.

---

## 3. Simulación de la red en Cisco Packet Tracer (punto 3 + VLANs del punto 1)

### Qué simulamos
La **Planta Baja** completa, con los mismos equipos y bocas que el plano: **18 computadoras y 4 impresoras** (las 22
bocas). Archivo: `Planta baja conexiones .pkt`.

| Equipo | Modelo en Packet Tracer | Qué hace |
|---|---|---|
| R-NUCLEO | Router Cisco ISR 2911 | Núcleo de la red: puerta de enlace de cada VLAN y servidor DHCP |
| SW-PB | Switch Cisco Catalyst 2960 | Switch de la planta, en la escalera: 22 bocas, 2 de reserva y una troncal |
| SRV-WEB | Server-PT | Servidor web y DNS (`firulais.local`) en la sala de servidores |
| PC-PB-… (18) | PC-PT | Puestos de trabajo, toman IP automática |
| IMP-PB-… (4) | Printer-PT | Impresoras en red, con IP fija |

### VLANs: una por departamento
Una **VLAN** (red local virtual) divide un mismo switch en varias redes separadas. Las PCs de una VLAN no ven
directamente a las de otra: el tráfico entre departamentos tiene que pasar por el router. Esto da **seguridad** (cada
sector queda aislado) y **orden** (menos tráfico de difusión).

| VLAN | Departamento | Red | Equipos |
|---|---|---|---|
| 21 | Administración | 192.168.21.0/24 | 4 PC + 1 impresora |
| 22 | Mesa de Entrada | 192.168.22.0/24 | 2 PC + 1 impresora |
| 23 | Seguridad y Entrada | 192.168.23.0/24 | 2 PC |
| 24 | Archivo | 192.168.24.0/24 | 1 PC |
| 25 | Medicina Laboral | 192.168.25.0/24 | 2 PC + 1 impresora |
| 26 | Despacho | 192.168.26.0/24 | 1 PC + 1 impresora |
| 27 | Asuntos Laborales | 192.168.27.0/24 | 6 PC |
| 99 | Gestión del switch | 192.168.99.0/24 | SW-PB (192.168.99.2) |
| — | Sala de servidores | 192.168.10.0/24 | SRV-WEB (192.168.10.10) |

En cada VLAN la puerta de enlace es la `.1` y la impresora tiene la `.250`.

### Cómo funciona
- **Troncal 802.1Q**: el switch y el router están unidos por un solo cable que lleva todas las VLANs a la vez; cada
  paquete va «etiquetado» con el número de su VLAN.
- **Router-on-a-stick**: el router tiene una sola interfaz física dividida en subinterfaces, una por VLAN. Así hace
  de puerta de enlace de todas y pasa el tráfico de un departamento a otro.
- **DHCP**: el router reparte las IP automáticamente. Cada VLAN tiene su propio grupo de direcciones; excluimos de
  la entrega automática de `.1` a `.9` (router y equipos de red) y de `.250` a `.254` (impresoras). Cada PC recibe
  IP, máscara, puerta de enlace y el DNS 192.168.10.10.
- **DNS**: el servidor traduce el nombre `firulais.local` a su dirección IP.

### Pruebas que hicimos

| Prueba | Resultado |
|---|---|
| La PC pide IP por DHCP | Recibe la de su VLAN (por ejemplo, PC-PB-ADM-01 → 192.168.21.10) |
| `ping` a la impresora de la misma VLAN | Responde |
| `ping` a una PC de otro departamento | Responde pasando por el router (ruteo entre VLANs) |
| `show vlan brief` en el switch | Aparecen las VLANs 21 a 27 y 99 con sus puertos |
| `show interfaces trunk` | El puerto Gi0/1 está en modo troncal con todas las VLANs |

> **Si nos preguntan…**
> - *¿Por qué VLANs y no todo en una red?* Para separar los departamentos: si una PC de un sector tiene un virus o
>   genera mucho tráfico, no afecta directamente a los demás, y se pueden aplicar reglas por sector.
> - *¿Por qué las impresoras tienen IP fija?* Porque las PCs las buscan siempre en la misma dirección; si cambiara
>   con DHCP dejarían de encontrarlas.
> - *¿Qué es la VLAN 99?* La VLAN de gestión: se usa solo para administrar el switch, separada de los usuarios.

---

## 4. Servidor de base de datos SRV-DB (punto 10)

### Qué es
El servidor que **guarda los datos** del sistema web. Lo armamos como máquina virtual.

| Dato | Valor |
|---|---|
| Nombre | SRV-DB |
| IP | **192.168.20.17** /24, puerta de enlace 192.168.20.1 |
| Sistema operativo | Ubuntu Server 26.04.1 LTS |
| Motor de base de datos | **MariaDB 11.8** |
| Virtualización | VirtualBox 7.2, 1 GB de RAM, 2 CPU, 15 GB de disco |

### Qué hicimos, paso a paso
1. **Creamos la máquina virtual** en VirtualBox con la red en **modo puente**: así la VM tiene su propia IP en la red,
   como si fuera una computadora física más.
2. **Instalamos Ubuntu Server** (sin entorno gráfico, como se usa en servidores).
3. **IP fija con netplan**: el instalador le había dado una IP por DHCP; la cambiamos a 192.168.20.17 editando la
   configuración de red de Ubuntu (netplan), para que el servidor siempre esté en la misma dirección.
4. **Instalamos SSH**, que permite administrar el servidor de forma remota desde otra computadora con una consola
   cifrada.
5. **Instalamos MariaDB** y la configuramos para que **escuche en la red** (`bind-address = 192.168.20.17`); por
   defecto solo acepta conexiones desde el propio servidor.
6. **Firewall UFW**: dejamos abierto SSH y el puerto **3306** (el de MariaDB) **solo para SRV-WEB** (192.168.20.18).
   Ninguna otra computadora puede conectarse a la base.
7. **Migramos la base**: al principio la base estaba dentro del servidor web. Hicimos un **volcado** (`mysqldump`, una
   copia de toda la base en un archivo SQL), lo importamos en SRV-DB y verificamos tabla por tabla que estuvieran
   todos los registros.
8. **Usuario de la aplicación**: creamos en MariaDB el usuario `firulais` que solo puede conectarse desde
   192.168.20.18, con permisos solamente sobre la base `firulais`.
9. **Apagamos la base vieja** del servidor web, así la aplicación usa únicamente la de SRV-DB.

![Estado de SRV-DB: IP fija, servicios SSH y MariaDB activos y puertos en escucha](img-servidores/01-srv-db-estado.png)

> **Si nos preguntan…**
> - *¿Por qué la base en un servidor aparte?* Por seguridad y rendimiento: el servidor web es el que está expuesto
>   a los usuarios; si la base está en otra máquina y solo acepta al servidor web, un usuario nunca llega a los datos
>   directamente. Además cada servidor usa sus recursos para una sola tarea.
> - *¿Por qué MariaDB?* Es libre, compatible con MySQL (lo que usamos en XAMPP) y viene en los repositorios de Ubuntu.
> - *¿Cómo sabemos que la migración no perdió datos?* Contamos los registros de cada tabla en los dos servidores y
>   las 10 tablas coincidieron.

---

## 5. Servidor web SRV-WEB (punto 15)

### Qué es
El servidor que **publica nuestro sistema web**: recibe los pedidos del navegador y responde con las páginas y los
datos.

| Dato | Valor |
|---|---|
| Nombre | SRV-WEB |
| IP | **192.168.20.18** /24 |
| Sistema operativo | Ubuntu Server 26.04.1 LTS |
| Servidor web | **NGINX 1.28.3** |
| Lenguaje | **PHP 8.5** con PHP-FPM |

### Qué hicimos
1. Máquina virtual, Ubuntu Server, IP fija y SSH, igual que en SRV-DB.
2. Instalamos **NGINX** (el servidor web) y **PHP-FPM** (el programa que ejecuta el código PHP; NGINX le pasa los
   pedidos de la API).
3. Copiamos el sistema web al servidor y configuramos NGINX para servirlo.
4. Lo conectamos con SRV-DB: en la configuración pusimos `DB_HOST = 192.168.20.17`. En el código fuente dejamos esa
   IP como valor por defecto, y para las pruebas en XAMPP (todo en una PC) se usa `localhost` mediante un archivo
   `.htaccess` que NGINX ignora.

### Cómo viaja un pedido entre los dos servidores
Ejemplo: un usuario abre la sección **Equipos**.

```mermaid
flowchart LR
  U["Navegador"] -- "HTTP · puerto 80" --> N
  subgraph W["SRV-WEB · 192.168.20.18"]
    N["NGINX"] --> P["PHP-FPM<br/>API en PHP (MVC)"]
  end
  P -- "TCP · puerto 3306" --> M
  subgraph D["SRV-DB · 192.168.20.17"]
    M[("MariaDB")]
  end
```

1. El navegador pide `GET /api/equipos` a SRV-WEB.
2. NGINX recibe el pedido y se lo pasa a PHP-FPM.
3. El código PHP se conecta a 192.168.20.17, puerto 3306, usando **PDO** (la forma de PHP de hablar con bases de
   datos).
4. SRV-DB controla que el pedido venga de 192.168.20.18 (firewall) y que el usuario y la contraseña sean correctos
   (MariaDB).
5. PHP hace la consulta SQL, recibe las filas y responde en **JSON**.
6. La página muestra los equipos.

Una forma simple de explicarlo: **SRV-WEB es el local y SRV-DB es el depósito**. El cliente solo entra al local; el
local le pide la mercadería al depósito, y el depósito solo le abre al local.

![Inicio de sesión del sistema publicado en SRV-WEB](img-servidores/03-app-login.png)

![Panel de Sistemas con los datos traídos desde SRV-DB](img-servidores/04-app-panel.png)

### Problemas que tuvimos y cómo los resolvimos

| Problema | Causa | Solución |
|---|---|---|
| SRV-WEB no llegaba a SRV-DB | La VM tenía la red en modo NAT | Cambiamos el adaptador a modo puente |
| VirtualBox se cerró solo en medio de la instalación | La PC anfitriona (8 GB de RAM) se quedó sin memoria y el sistema cerró VirtualBox | Bajamos cada VM a 1 GB de RAM, instalamos de a un servidor y reparamos la instalación cortada con `sudo dpkg --configure -a` |
| El servidor no podía descargar archivos de nuestra PC | El firewall de la PC bloquea conexiones entrantes | Pasamos el script por la consola codificado en base64 y verificamos que llegara entero con `sha256sum` |
| Los símbolos salían cambiados en la consola | La consola estaba con distribución de teclado en español | `sudo loadkeys us` |

> **Si nos preguntan…**
> - *¿Por qué NGINX y no Apache?* Lo pide la consigna, y además consume poca memoria y maneja muchas conexiones a la
>   vez, algo importante con VMs de 1 GB de RAM.
> - *¿NGINX se conecta a la base?* No. NGINX solo recibe los pedidos y se los pasa a PHP; el que se conecta a la base
>   es el código PHP.
> - *¿Qué es PHP-FPM?* Un servicio que mantiene procesos de PHP listos para ejecutar el código cada vez que NGINX se
>   lo pide.

---

## 6. Sistema web FIRULAIS · Gestión IT (punto 17)

### Qué es (el producto)
> **FIRULAIS · Gestión IT** es un sistema web para el área de Sistemas de FIRULAIS SRL que lleva el inventario de
> los equipos del edificio por planta y oficina, registra las fallas que reportan los empleados y su reparación,
> organiza el mantenimiento preventivo, controla los préstamos de equipos y el stock de repuestos.

Los datos de ejemplo salen de nuestro propio proyecto: los **33 sectores** y las **86 bocas** del plano (73 PCs y
13 impresoras en 4 plantas) y los **9 servidores** del presupuesto. Así el sistema web está conectado con el resto
del trabajo.

![Pantalla de equipos con el inventario por planta y sector](img-servidores/05-app-equipos.png)

### Qué puede hacer cada usuario

| Rol | Puede |
|---|---|
| **Empleado** | Ver sus equipos, reportar fallas y seguir su estado, comentar, pedir préstamos |
| **Técnico** | Lo anterior + inventario completo, tomar y resolver incidencias, usar repuestos, registrar mantenimientos, entregar y recibir préstamos, ajustar stock, exportar planillas Excel |
| **Administrador** | Lo anterior + alta, edición y bloqueo de usuarios |

### Conceptos que usamos
- **HTML**: el lenguaje que define la estructura y el contenido de una página (títulos, formularios, tablas).
- **CSS**: el lenguaje que define el aspecto (colores, tamaños, distribución). El sistema tiene tema claro y oscuro.
- **JavaScript**: el lenguaje que se ejecuta en el navegador y hace la página interactiva. Usamos **React**, una
  biblioteca de JavaScript para armar la interfaz con componentes.
- **PHP**: el lenguaje que se ejecuta en el servidor; recibe los pedidos, aplica las reglas y consulta la base.
- **Sistema en despliegue**: el sistema instalado y funcionando en un servidor real, al que acceden los usuarios
  (en nuestro caso, publicado en SRV-WEB), a diferencia del entorno de desarrollo en nuestra PC.
- **MVC (Modelo–Vista–Controlador)**: un patrón que separa el programa en tres partes:
  - **Modelo**: los datos y las reglas (las consultas SQL).
  - **Vista**: lo que ve el usuario (las pantallas en React).
  - **Controlador**: recibe el pedido, valida los datos, controla permisos y llama al modelo.

### Cómo está organizado

```
backend/                PHP sin frameworks, con la misma estructura que el CRUD MVC de la cátedra
├── public/             Única carpeta accesible desde la web (la página compilada + api/index.php)
│   └── api/index.php   Front Controller: punto de entrada único de la API
├── config/             Datos de conexión a la base
├── core/               Conexión PDO, Router, sesión y roles, validación
├── models/             Modelo: consultas SQL y reglas de negocio
├── controllers/        Controlador: valida y controla permisos
└── database/           schema.sql (estructura) y seed.sql (datos de FIRULAIS)
src/                    Vista: React
```

**Ejemplo de un pedido**: un empleado reporta que su PC no enciende → React envía `POST /api/incidencias` →
`api/index.php` lo recibe → el **Router** verifica sesión, rol y token de seguridad → `IncidenciasController` valida
los campos → `IncidenciaModel` guarda la incidencia en MariaDB → responde JSON → la pantalla muestra «Falla
reportada» con su número de seguimiento.

### Base de datos (diagrama entidad-relación)

```mermaid
erDiagram
  sectores ||--o{ equipos : "ubica"
  sectores ||--o{ usuarios : "trabaja en"
  usuarios ||--o{ equipos : "tiene asignado"
  equipos ||--o{ incidencias : "tiene"
  usuarios ||--o{ incidencias : "reporta / atiende"
  incidencias ||--o{ incidencia_eventos : "historial"
  incidencias ||--o{ incidencia_repuestos : "usa"
  repuestos ||--o{ incidencia_repuestos : "se consume en"
  equipos ||--o{ mantenimientos : "recibe"
  equipos ||--o{ prestamos : "se presta en"
  usuarios ||--o{ prestamos : "solicita / aprueba"
  usuarios ||--o{ actividad : "realiza"
```

### Reglas que controla el servidor
- Una incidencia pasa por los estados *Abierta → En reparación / Esperando repuesto → Resuelta → Cerrada*. Mientras
  está en reparación, el equipo figura «en reparación»; al resolverse vuelve a «operativo».
- Al usar un repuesto se descuenta del stock; el stock **nunca puede quedar negativo**.
- Un equipo **no se puede prestar dos veces** a la vez.
- Al registrar un mantenimiento se calcula el próximo: **6 meses** para PCs e impresoras, **3 meses** para servidores
  y equipos de red.
- Un empleado solo ve sus propios equipos e incidencias.

### Seguridad
- Contraseñas guardadas con `password_hash` (cifradas con bcrypt), nunca en texto plano.
- **Consultas preparadas** con PDO: evita la inyección SQL.
- **Token CSRF** en cada pedido que modifica datos: evita que otra página haga acciones en nombre del usuario.
- Validación de todos los datos en el servidor.
- Bloqueo de 10 minutos después de 5 intentos de inicio de sesión fallidos.

### Pruebas
- **61 pruebas de la API**: permisos por rol, validaciones y reglas de negocio.
- **28 pasos automáticos en un navegador real** con los tres roles (falla → repuesto → resolución, préstamo,
  mantenimiento, exportar Excel).
- **Accesibilidad** (norma WCAG 2.1 AA) en todas las pantallas, en tema claro y oscuro, sin errores.

El código está publicado en GitHub: https://github.com/nievesthiago24108/firulais-gestion-it

> **Si nos preguntan…**
> - *¿Por qué separar en MVC?* Porque cada parte tiene una sola responsabilidad: si cambiamos el diseño de una
>   pantalla no tocamos las consultas, y si cambiamos la base no tocamos las pantallas.
> - *¿Qué es el Front Controller?* Un único archivo (`api/index.php`) por el que entran todos los pedidos; ahí se
>   centralizan la sesión, la seguridad y los errores.
> - *¿Qué es una transacción?* Un grupo de operaciones en la base que se hacen todas juntas o ninguna. Por ejemplo,
>   usar un repuesto y descontar el stock: si algo falla, no queda una cosa hecha y la otra no.
> - *¿Cómo funciona en XAMPP y en el servidor sin cambiar el código?* Los datos de conexión vienen de la
>   configuración: en XAMPP apuntan a `localhost` y en SRV-WEB a la IP de SRV-DB.

---

## 7. Agente de IA con Hermes (punto 18)

### Qué hace
Recibe un **correo con un documento adjunto** (PDF o texto), un modelo de lenguaje lo **resume automáticamente** y el
resumen llega por **mensaje de Discord**, junto con el archivo original.

### El flujo que tenemos funcionando

```mermaid
flowchart LR
  A["Correo con<br/>PDF adjunto"] --> B["Make.com<br/>vigila el buzón"]
  B -- "webhook HTTP" --> C["ngrok<br/>túnel público"]
  C --> D["hermes_bridge.py<br/>Flask, puerto 5000"]
  D --> E["Hermes<br/>agente IA"]
  E -- "resumen" --> F["Discord<br/>mensaje directo"]
```

| Pieza | Qué hace |
|---|---|
| **Make.com** | Plataforma de automatización que vigila la casilla de correo. Cuando llega un mensaje, manda sus datos y el adjunto a nuestro programa mediante un **webhook** (un aviso HTTP automático). |
| **ngrok** | Crea un **túnel** que da una dirección pública de Internet a un programa que corre en nuestra PC. Sin esto, Make.com no podría llegar a nuestra red local. |
| **hermes_bridge.py** | Programa en Python con **Flask** (un framework web liviano) que recibe el webhook, guarda el adjunto y le pide a Hermes el resumen. Corre en un entorno Ubuntu Server. |
| **Hermes** | El framework de agentes de IA. Lee el documento y genera el resumen usando un modelo de lenguaje **externo por API REST** (a través de OpenRouter). |
| **Discord** | Un bot envía el resumen y el archivo por mensaje directo al usuario final. |

> **Si nos preguntan…**
> - *¿Por qué hace falta ngrok?* Porque Make.com está en Internet y nuestro servidor en una red local detrás del
>   router; ngrok abre un túnel seguro sin tener que abrir puertos en el router.
> - *¿Qué es un webhook?* Un aviso automático: cuando pasa algo (llega un correo), un servicio le hace un pedido HTTP
>   a otro para avisarle, en lugar de que el segundo tenga que preguntar todo el tiempo.
> - *¿Dónde corre el modelo de IA?* Usamos un modelo externo por API REST; la consigna permite esa opción o un modelo
>   local con Ollama. El externo no necesita una PC potente.
> - *¿Y la seguridad?* Las claves (token del bot de Discord, credenciales) van en variables de entorno, no escritas en
>   el código.

---

## 8. Glosario rápido

| Término | Qué es |
|---|---|
| **Boca** | Punto de red en la pared (jack RJ45) donde se conecta un equipo |
| **UTP Cat6** | Cable de red de pares trenzados sin blindaje, categoría 6 (hasta 1 Gbps) |
| **Canalización / cable canal** | Conducto por donde pasan los cables por la pared |
| **Switch** | Equipo que conecta los dispositivos de una red local y les reparte el tráfico |
| **Router** | Equipo que conecta redes distintas y decide por dónde va cada paquete |
| **Patchera** | Panel del rack donde terminan los cables de las bocas |
| **VLAN** | Red virtual que separa un mismo switch en varias redes independientes |
| **Troncal (802.1Q)** | Enlace que transporta varias VLANs por un mismo cable, etiquetando cada paquete |
| **DHCP** | Servicio que asigna IP automáticamente a los equipos |
| **DNS** | Servicio que traduce nombres (como `firulais.local`) a direcciones IP |
| **Máquina virtual** | Computadora simulada por software dentro de otra (en nuestro caso, con VirtualBox) |
| **Modo puente** | Configuración de red de la VM que le da una IP propia en la red real |
| **netplan** | Herramienta de Ubuntu para configurar la red (por ejemplo, la IP fija) |
| **SSH** | Protocolo para administrar un servidor de forma remota y cifrada |
| **UFW** | Firewall de Ubuntu: decide qué conexiones se aceptan |
| **MariaDB** | Motor de base de datos relacional, compatible con MySQL |
| **Volcado (dump)** | Copia de toda una base de datos en un archivo SQL |
| **NGINX** | Servidor web que recibe los pedidos HTTP |
| **PHP-FPM** | Servicio que ejecuta el código PHP cuando NGINX se lo pide |
| **PDO** | Forma de PHP para conectarse a bases de datos con consultas preparadas |
| **API / JSON** | La API es la «puerta» por la que la página pide datos al servidor; JSON es el formato de texto de esas respuestas |
| **MVC** | Patrón que separa Modelo (datos), Vista (pantallas) y Controlador (lógica de cada pedido) |
| **Front Controller** | Punto de entrada único por el que pasan todos los pedidos de la API |
| **CSRF** | Ataque en que otra página hace acciones en nombre del usuario; se evita con un token |
| **Inyección SQL** | Ataque que mete código SQL en un formulario; se evita con consultas preparadas |
| **Transacción** | Grupo de operaciones en la base que se hacen todas juntas o ninguna |
| **Webhook** | Aviso HTTP automático que un servicio le manda a otro cuando ocurre algo |
| **Túnel (ngrok)** | Conexión que publica en Internet un servicio de la red local |
| **Agente de IA** | Programa que usa un modelo de lenguaje para hacer una tarea de forma autónoma |
