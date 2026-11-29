# Informe: Servidor de Base de Datos (SRV-DB) y su conexión con el Servidor Web (SRV-WEB)

**Trabajo Final 2026 — FIRULAIS SRL** · 5º año Informática · Lic. Hugo Omar Arias
Puntos de la consigna: **10** (servidor de base de datos), **15** (servidor web) y **17** (sistema informático web).
Fecha: 4 de noviembre de 2026

---

## 1. Objetivo

En la primera etapa instalamos el servidor web (SRV-WEB) con la aplicación y, como el servidor de base de datos
todavía no estaba listo, la base de datos MariaDB quedó funcionando **dentro del mismo servidor web**.

En esta etapa:

1. Instalamos y configuramos el **servidor de base de datos SRV-DB** sobre Ubuntu Server.
2. **Pasamos la base de datos** de SRV-WEB a SRV-DB sin perder ningún dato.
3. **Conectamos** el servidor web con el servidor de base de datos a través de la red.
4. **Apagamos** la base de datos que estaba en el servidor web, para que la aplicación use solo la de SRV-DB.
5. Aclaramos en el **código fuente** dónde está la base de datos.

---

## 2. Arquitectura

| Servidor | IP | Sistema operativo | Software | Función |
|---|---|---|---|---|
| **SRV-WEB** | 192.168.20.18 | Ubuntu Server 26.04.1 LTS | NGINX 1.28.3 + PHP 8.5.4 (PHP-FPM) | Publica la página y la API |
| **SRV-DB** | 192.168.20.17 | Ubuntu Server 26.04.1 LTS | MariaDB 11.8.6 | Guarda los datos del sistema |

Los dos servidores están en la misma red local (`192.168.20.0/24`, puerta de enlace `192.168.20.1`) y son
máquinas virtuales de **VirtualBox 7.2**, con el adaptador de red en **modo puente** (bridge) para que tengan
una IP propia en la red, como si fueran equipos físicos.

```mermaid
flowchart LR
    U["Usuario<br/>(navegador)"] -- "HTTP · puerto 80" --> W
    subgraph W["SRV-WEB · 192.168.20.18"]
        N["NGINX"] --> P["PHP-FPM<br/>API en PHP (MVC)"]
    end
    P -- "TCP/IP · puerto 3306<br/>protocolo MySQL (PDO)" --> D
    subgraph D["SRV-DB · 192.168.20.17"]
        M[("MariaDB<br/>base firulais")]
    end
```

El usuario **nunca se conecta directamente a la base de datos**: solo habla con el servidor web, y el servidor
web es el único que consulta a SRV-DB.

---

## 3. Instalación del servidor de base de datos (SRV-DB)

### 3.1 Máquina virtual

| Parámetro | Valor |
|---|---|
| Nombre de la VM | SRV-DATABASE |
| Nombre del equipo (hostname) | `srv-db` |
| Memoria RAM | 1024 MB |
| Procesadores | 2 |
| Disco | 25 GB (VDI dinámico) |
| Red | Adaptador 1 en **modo puente** sobre la placa Wi‑Fi |
| Usuario | `firulais` |

Al principio la VM tenía 2 GB de RAM y la red en modo NAT. La cambiamos a **modo puente**, porque con NAT el
servidor queda "escondido" detrás de la PC y SRV-WEB no lo puede alcanzar. También bajamos la RAM a 1 GB (ver
el punto 8, "Problemas encontrados").

### 3.2 IP fija

El instalador de Ubuntu dejó la red por DHCP (le había dado la IP `192.168.20.200`). Un servidor necesita una
IP **fija**, para que los demás equipos lo encuentren siempre en el mismo lugar, así que creamos el archivo
`/etc/netplan/60-firulais.yaml`:

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      dhcp6: false
      addresses: [192.168.20.17/24]
      routes:
        - to: default
          via: 192.168.20.1
      nameservers:
        addresses: [192.168.20.1, 1.1.1.1]
```

Guardamos una copia del archivo del instalador (`00-installer-config.yaml`) en `/root` y aplicamos el cambio con
`sudo netplan apply`.

### 3.3 Instalación de SSH y MariaDB

```bash
sudo apt update
sudo apt install -y openssh-server mariadb-server
sudo systemctl enable --now ssh
```

- **OpenSSH** permite administrar el servidor de forma remota (con PuTTY desde Windows o `ssh` desde Linux).
  Configuramos el acceso con **clave pública** (`~/.ssh/authorized_keys`), que es más seguro que la contraseña.
- **MariaDB** es el motor de base de datos (compatible con MySQL).

### 3.4 Configuración de MariaDB para que escuche en la red

Por defecto MariaDB solo acepta conexiones de la misma máquina (`127.0.0.1`). Para que SRV-WEB se pueda conectar,
en `/etc/mysql/mariadb.conf.d/50-server.cnf` cambiamos:

```ini
bind-address = 192.168.20.17
```

y reiniciamos el servicio con `sudo systemctl restart mariadb`.

También hicimos lo mismo que `mysql_secure_installation`: borramos los usuarios anónimos y la base de prueba
`test`. El usuario `root` de MariaDB solo puede entrar **desde el propio servidor** con `sudo mysql`.

### 3.5 Firewall (UFW)

```bash
sudo ufw allow OpenSSH
sudo ufw allow from 192.168.20.18 to any port 3306 proto tcp
sudo ufw --force enable
```

El puerto 3306 de MariaDB queda abierto **solamente para SRV-WEB (192.168.20.18)**. Desde cualquier otra PC de la
red está bloqueado. Lo comprobamos desde otra PC (192.168.20.210) y el puerto no respondió.

![Estado de SRV-DB: IP fija, servicios SSH y MariaDB activos, bind-address y puertos en escucha](img-servidores/01-srv-db-estado.png)

*Figura 1. SRV-DB: nombre del equipo, versión de Ubuntu, IP 192.168.20.17, servicios `ssh` y `mariadb` activos,
`bind-address` y puertos en escucha (22 para SSH, 3306 para MariaDB).*

---

## 4. Migración de la base de datos de SRV-WEB a SRV-DB

### 4.1 Copia de seguridad (volcado) en SRV-WEB

Con `mysqldump` sacamos una copia completa de la base `firulais` que estaba en el servidor web, con todos los
datos cargados hasta ese momento:

```bash
mysqldump -u firulais -p --single-transaction --no-tablespaces firulais > firulais.sql
```

- `--single-transaction` hace la copia sin bloquear las tablas, así la aplicación puede seguir funcionando.
- `--no-tablespaces` evita un permiso que el usuario de la aplicación no tiene (y no necesita).

El archivo resultante pesó 77 KB, con las 10 tablas del sistema.

### 4.2 Importación en SRV-DB

Copiamos el archivo a SRV-DB con `scp` (copia por SSH) y lo importamos:

```bash
sudo mysql -e "CREATE DATABASE firulais CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci;"
sudo mysql firulais < firulais.sql
```

Usamos `utf8mb4_spanish_ci` para que los acentos, la ñ y el orden alfabético funcionen bien en español.

### 4.3 Usuario de la aplicación

```sql
CREATE USER 'firulais'@'192.168.20.18' IDENTIFIED BY '********';
GRANT SELECT, INSERT, UPDATE, DELETE ON firulais.* TO 'firulais'@'192.168.20.18';
```

- El usuario es `firulais`**@192.168.20.18**: MariaDB solo lo acepta si la conexión viene **desde la IP del
  servidor web**.
- Tiene solo los permisos que necesita la aplicación (consultar, agregar, modificar y borrar registros).
  **No** puede borrar tablas, crear bases ni crear otros usuarios. Esto se llama *principio de mínimo privilegio*.
- Usamos la misma contraseña que ya tenía configurada el servidor web, para no tener que cambiarla en dos lugares.

Al terminar borramos de SRV-DB el archivo del volcado, porque tiene datos personales de los usuarios.

### 4.4 Verificación: ¿se copió todo?

Desde SRV-WEB contamos los registros de cada tabla en las dos bases (la vieja, local, y la nueva, en SRV-DB):

| Tabla | SRV-WEB (vieja) | SRV-DB (nueva) |
|---|---:|---:|
| usuarios | 78 | 78 |
| equipos | 112 | 112 |
| incidencias | 12 | 12 |
| incidencia_eventos | 37 | 37 |
| incidencia_repuestos | 3 | 3 |
| mantenimientos | 112 | 112 |
| prestamos | 8 | 8 |
| repuestos | 17 | 17 |
| sectores | 33 | 33 |
| actividad | 45 | 45 |

**Las 10 tablas coincidieron**: no se perdió ningún dato.

---

## 5. Cómo se conecta el servidor web con el servidor de base de datos

### 5.1 Explicación sencilla

Funciona como **un local y un depósito**: el local (SRV-WEB) atiende a los clientes pero no tiene la mercadería;
el depósito (SRV-DB) tiene todo guardado. Cuando un cliente pide algo, el local llama al depósito; el depósito
verifica que sea el local de siempre (IP + usuario + contraseña) y le manda lo que pidió. El cliente nunca entra
al depósito.

### 5.2 Paso a paso de un pedido

Ejemplo: un usuario abre la sección **Equipos**.

1. El navegador le pide a SRV-WEB `GET /api/equipos` (HTTP, puerto 80).
2. **NGINX** recibe el pedido y, como es de la API, se lo pasa a **PHP-FPM**, junto con los datos de conexión a
   la base (`DB_HOST`, `DB_USER`, `DB_PASS`).
3. El código PHP abre una conexión **TCP/IP** a `192.168.20.17`, **puerto 3306**, usando **PDO** (PHP Data Objects).
4. SRV-DB revisa: ¿la conexión viene de 192.168.20.18? (firewall) ¿Existe el usuario `firulais@192.168.20.18` y la
   contraseña es correcta? (MariaDB). Si todo está bien, la acepta.
5. PHP manda la consulta SQL (`SELECT ... FROM equipos`) y MariaDB devuelve las filas.
6. PHP arma la respuesta en formato **JSON** y la página (React) la muestra en pantalla.

> **NGINX no se conecta a la base de datos.** NGINX recibe los pedidos y le dice a PHP dónde está la base.
> El que abre la conexión y hace las consultas es el **código PHP** de la API.

### 5.3 Dónde está cada cosa

**a) Configuración de NGINX en SRV-WEB** — `/etc/nginx/sites-available/firulais`

```nginx
location ~ ^/api/index\.php$ {
    include snippets/fastcgi-php.conf;
    fastcgi_pass unix:/run/php/php8.5-fpm.sock;   # le pasa el pedido a PHP-FPM
    fastcgi_param DB_HOST 192.168.20.17;          # IP de SRV-DB
    fastcgi_param DB_PORT 3306;
    fastcgi_param DB_NAME firulais;
    fastcgi_param DB_USER firulais;
    fastcgi_param DB_PASS ********;               # la contraseña no está en el código
}
```

`fastcgi_param` significa: *"cuando le pases un pedido a PHP, mandale también esta variable"*.
Para pasar la base a SRV-DB solo cambiamos `DB_HOST 127.0.0.1` por `DB_HOST 192.168.20.17` y recargamos NGINX:

```bash
sudo nginx -t                  # revisa que la configuración no tenga errores
sudo systemctl reload nginx    # aplica el cambio sin cortar el servicio
```

**b) Lectura de la configuración** — `backend/config/config.php`

```php
function env(string $clave, string $porDefecto): string
{
    $valor = getenv($clave);                      // lee la variable que pasó NGINX
    return $valor === false ? $porDefecto : $valor;
}

// Conexión a la base de datos: MariaDB en el servidor de base de datos SRV-DB (192.168.20.17, puerto 3306).
// La aplicación corre en SRV-WEB (192.168.20.18); la base NO está en el servidor web.
define('DB_HOST', env('DB_HOST', '192.168.20.17'));   // SRV-DB
define('DB_PORT', env('DB_PORT', '3306'));
define('DB_NAME', env('DB_NAME', 'firulais'));
define('DB_USER', env('DB_USER', 'firulais'));        // usuario que SRV-DB solo acepta desde 192.168.20.18
define('DB_PASS', env('DB_PASS', ''));
```

**c) La conexión** — `backend/core/Database.php` (líneas 14 y 15)

```php
$dsn = 'mysql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME . ';charset=utf8mb4';
$this->conexion = new PDO($dsn, DB_USER, DB_PASS, [...]);
```

Esta es la línea que **conecta SRV-WEB con SRV-DB**. La clase usa el patrón **Singleton**: se abre una sola
conexión por pedido y la comparten todos los modelos.

**d) Uso de la conexión** — `backend/core/Model.php` y los modelos (`backend/models/`)

```php
$this->db = Database::getInstance()->getConnection();
```

Todos los modelos (`EquipoModel`, `IncidenciaModel`, `UsuarioModel`, etc.) heredan de `Model` y hacen sus
consultas SQL con esa conexión. Usamos **consultas preparadas**, que separan los datos que escribe el usuario
del código SQL y así evitan la **inyección SQL**.

### 5.4 Estructura del código PHP (MVC)

```
backend/
├── config/config.php        datos de conexión (DB_HOST, usuario…)
├── core/                    base del sistema
│   ├── Database.php         ⭐ abre la conexión con SRV-DB (PDO)
│   ├── Model.php            comparte la conexión con los modelos
│   ├── Router.php           decide qué controlador atiende cada ruta
│   ├── Auth.php             inicio de sesión y roles
│   ├── Validator.php        valida los datos de los formularios
│   └── Http.php             pedidos y respuestas JSON
├── controllers/             C de MVC: reciben el pedido (9 controladores)
├── models/                  M de MVC: consultas SQL (9 modelos)
└── public/
    ├── index.html, assets/  V de MVC: la página (React compilado)
    └── api/index.php        entrada de la API (lista de rutas)
```

En SRV-WEB estos archivos están en `/var/www/firulais/backend/`.

---

## 6. Cambio en el código fuente: `localhost` → IP de SRV-DB

Antes, en `config.php` el valor por defecto de `DB_HOST` era `localhost`. Ese valor solo se usaba cuando el
servidor no indicaba otro (en XAMPP), pero se prestaba a confusión: parecía que la base estaba en el mismo
servidor web.

Lo cambiamos para que el código muestre claramente dónde está la base:

| | Antes | Ahora |
|---|---|---|
| `DB_HOST` por defecto | `localhost` | `192.168.20.17` (SRV-DB) |
| `DB_USER` por defecto | `root` | `firulais` |
| Comentarios | "en XAMPP quedan los valores por defecto" | Explican que la base está en SRV-DB y la app en SRV-WEB |

**¿Y XAMPP?** La consigna (punto 17.f) pide instalar y documentar XAMPP para **desarrollar y probar** la
aplicación en una PC. En XAMPP la base está en la misma PC, así que le indicamos sus datos en su propio archivo,
`backend/public/api/.htaccess`, que solo lee Apache (XAMPP) y que NGINX ignora:

```apache
# Datos de conexión SOLO para XAMPP (pruebas en una PC, punto 17.f): la base está en la misma PC.
# En el servidor Ubuntu no se usa este archivo: NGINX pasa DB_HOST 192.168.20.17 (SRV-DB).
SetEnv DB_HOST localhost
SetEnv DB_USER root
```

Así el mismo código funciona en las dos etapas:

| Etapa | Dónde | Base de datos |
|---|---|---|
| Desarrollo y pruebas (punto 17.f) | PC con XAMPP (Apache + MariaDB + PHP) | `localhost` |
| Producción (puntos 10 y 15) | SRV-WEB (NGINX + PHP) → SRV-DB (MariaDB) | `192.168.20.17` |

Los archivos actualizados se copiaron a SRV-WEB (`/var/www/firulais/backend/`) y se recargó PHP-FPM.

---

## 7. Pruebas

### 7.1 La base de SRV-WEB está apagada

```bash
firulais@srv-web:~$ systemctl is-active nginx mariadb
active
inactive
firulais@srv-web:~$ systemctl is-enabled mariadb
disabled
```

Desactivamos MariaDB en el servidor web (`sudo systemctl disable --now mariadb`). Los datos viejos quedaron
guardados como respaldo, pero el servicio no arranca. **Si la aplicación funciona, tiene que estar usando SRV-DB.**

### 7.2 Conexión desde SRV-WEB a SRV-DB

Desde SRV-WEB le preguntamos a la base **en qué máquina está corriendo** y **con qué usuario nos conectamos**:

```bash
firulais@srv-web:~$ mariadb -h 192.168.20.17 -u firulais -p firulais \
    -e "SELECT @@hostname AS servidor_bd, VERSION() AS version, CURRENT_USER() AS usuario; SHOW GRANTS;"
```

```
servidor_bd   version                                  usuario
srv-db        11.8.6-MariaDB-5ubuntu0.1 from Ubuntu    firulais@192.168.20.18

Grants for firulais@192.168.20.18
GRANT USAGE ON *.* TO `firulais`@`192.168.20.18` IDENTIFIED BY PASSWORD '*****'
GRANT SELECT, INSERT, UPDATE, DELETE ON `firulais`.* TO `firulais`@`192.168.20.18`
```

La base responde que se llama **srv-db**, que nos conectamos como `firulais@192.168.20.18` y que solo tenemos
permisos de SELECT, INSERT, UPDATE y DELETE.

### 7.3 La aplicación funcionando

Iniciamos sesión como administrador y recorrimos todas las secciones. Todas respondieron correctamente (código
HTTP 200) y mostraron los mismos datos que antes de la migración. Sin iniciar sesión, la API rechaza los pedidos
(código 401), así que los datos están protegidos.

![Pantalla de inicio de sesión](img-servidores/03-app-login.png)

*Figura 2. Pantalla de inicio de sesión en http://192.168.20.18/.*

![Panel de Sistemas con los datos traídos desde SRV-DB](img-servidores/04-app-panel.png)

*Figura 3. Panel de Sistemas. Todos los datos (equipos, incidencias, mantenimientos y préstamos) vienen de SRV-DB.*

![Listado de equipos](img-servidores/05-app-equipos.png)

*Figura 4. Inventario de equipos (112 registros) leído desde SRV-DB.*

### 7.4 Consultas en vivo (demostración)

Para ver en tiempo real cómo el servidor web consulta la base, en SRV-DB activamos el registro de consultas:

```bash
sudo mysql -e "SET GLOBAL general_log_file='/var/log/mysql/consultas.log'; SET GLOBAL general_log=ON;"
sudo tail -f /var/log/mysql/consultas.log
```

Al navegar por la página aparecen líneas como:

```
Connect   firulais@192.168.20.18 on firulais using TCP/IP
Query     SELECT ... FROM equipos ...
Quit
```

Cada conexión viene **desde la IP del servidor web**. Al terminar se apaga el registro con
`sudo mysql -e "SET GLOBAL general_log=OFF;"`, porque guarda todas las consultas y ocupa espacio.

---

## 8. Problemas encontrados y soluciones

| Problema | Causa | Solución |
|---|---|---|
| SRV-DB no era accesible desde SRV-WEB | La VM tenía la red en modo **NAT** | Cambiamos el adaptador a **modo puente** sobre la placa Wi‑Fi |
| SRV-DB tenía IP por DHCP (192.168.20.200) | Configuración por defecto del instalador | IP fija 192.168.20.17 con netplan |
| VirtualBox se cerró solo y se apagaron las dos VMs en medio de la instalación | La PC anfitriona (8 GB de RAM) se quedó sin memoria y el sistema (`systemd-oomd`) cerró VirtualBox | Bajamos cada VM a 1 GB de RAM, instalamos de a un servidor y cerramos las ventanas de VirtualBox que no usábamos. Después reparamos la instalación cortada con `sudo dpkg --configure -a` |
| El servidor no podía descargar el script de instalación desde la PC | El firewall de la PC anfitriona bloquea conexiones entrantes | Pasamos el script codificado en *base64* por la consola y verificamos que llegara entero con `sha256sum` |
| La consola de la VM se veía en negro | Problema de la ventana de VirtualBox, no del servidor | Administramos el servidor por **SSH**, que es la forma habitual de trabajar con servidores |
| Los símbolos salían cambiados en la consola | La consola estaba con teclado en español | `sudo loadkeys us` (o `sudo loadkeys es` para volver) |

---

## 9. Comandos útiles

**Entrar a los servidores:**
```bash
ssh firulais@192.168.20.17     # SRV-DB
ssh firulais@192.168.20.18     # SRV-WEB
```

**En SRV-DB:**
```bash
systemctl status mariadb                          # estado del servicio
sudo ss -ltnp | grep 3306                         # MariaDB escuchando en la red
sudo ufw status                                   # reglas del firewall
sudo mysql -e "SHOW DATABASES;"                   # bases de datos
sudo mysql firulais -e "SHOW TABLES;"             # tablas
sudo mysql firulais -e "DESCRIBE equipos;"        # columnas de una tabla
sudo mysql firulais -e "SELECT * FROM equipos LIMIT 10;"
sudo mysql -e "SELECT user, host FROM mysql.user;"
```

**En SRV-WEB:**
```bash
sudo grep DB_ /etc/nginx/sites-available/firulais     # a dónde se conecta la app
sudo nginx -t && sudo systemctl reload nginx          # aplicar cambios de NGINX
systemctl is-active nginx php8.5-fpm                  # estado de los servicios
```

**Copia de seguridad de la base (en SRV-DB):**
```bash
sudo mysqldump firulais > firulais-$(date +%F).sql
```

---

## 10. Conclusión

Separamos la aplicación en dos servidores: **SRV-WEB** publica la página y ejecuta la API en PHP, y **SRV-DB**
guarda los datos en MariaDB. Se comunican por la red local mediante **TCP/IP al puerto 3306**, con el protocolo
de MySQL, usando **PDO** desde PHP.

La base de datos solo acepta la conexión del servidor web: lo garantizan el firewall, el usuario limitado a la IP
192.168.20.18 y los permisos mínimos. Pasamos todos los datos sin pérdidas (verificamos las 10 tablas) y
comprobamos que la aplicación funciona con la base del servidor web apagada.

Esta separación mejora la **seguridad** (la base no está expuesta), el **rendimiento** (cada servidor se dedica a
una sola tarea) y el **mantenimiento** (podemos actualizar o reiniciar uno sin tocar el otro).

---

## Glosario

- **Base de datos (BD):** conjunto organizado de datos guardados en tablas.
- **MariaDB:** motor de base de datos libre, compatible con MySQL.
- **Servidor web:** programa que recibe pedidos HTTP y devuelve páginas o datos. Usamos **NGINX**.
- **PHP-FPM:** el programa que ejecuta el código PHP cuando NGINX se lo pide.
- **API:** conjunto de direcciones (`/api/equipos`, `/api/usuarios`…) por las que la página pide y envía datos.
- **MVC (Modelo–Vista–Controlador):** forma de organizar el código: el *modelo* accede a los datos, el
  *controlador* recibe el pedido y la *vista* muestra la información.
- **PDO (PHP Data Objects):** extensión de PHP para conectarse a bases de datos y ejecutar consultas.
- **Consulta preparada:** consulta SQL en la que los datos van separados del código; evita la inyección SQL.
- **Inyección SQL:** ataque que consiste en escribir código SQL en un formulario para leer o borrar datos.
- **Singleton:** patrón de diseño que asegura que exista una sola instancia de una clase (en nuestro caso, una
  sola conexión a la base por pedido).
- **JSON:** formato de texto para intercambiar datos entre la API y la página.
- **TCP/IP:** conjunto de protocolos con los que se comunican los equipos de una red.
- **Puerto:** número que identifica a un servicio dentro de un equipo (80 = web, 22 = SSH, 3306 = MariaDB).
- **IP fija:** dirección de red que no cambia; necesaria en los servidores.
- **Netplan:** herramienta de Ubuntu para configurar la red con archivos YAML.
- **bind-address:** opción de MariaDB que indica en qué dirección de red escucha conexiones.
- **SSH:** protocolo para administrar un equipo de forma remota y segura. **PuTTY** es un cliente SSH para Windows.
- **Firewall (UFW):** filtro que permite o bloquea conexiones según su origen y puerto.
- **Principio de mínimo privilegio:** dar a cada usuario solo los permisos que necesita.
- **mysqldump:** herramienta que exporta una base de datos a un archivo SQL (copia de seguridad).
- **Variable de entorno:** valor que el sistema o el servidor le pasa a un programa (por ejemplo `DB_HOST`).
- **fastcgi_param:** directiva de NGINX que le pasa una variable de entorno a PHP.
- **XAMPP:** paquete para Windows con Apache, MariaDB y PHP; lo usamos para desarrollar y probar.
- **Máquina virtual (VM):** computadora simulada por software (VirtualBox) dentro de una PC real.
- **Modo puente (bridge):** modo de red de VirtualBox en el que la VM obtiene su propia IP en la red real.
