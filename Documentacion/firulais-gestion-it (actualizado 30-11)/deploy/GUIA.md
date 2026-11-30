# Guía de instalación

La app compilada ya está dentro de `backend/public/`. Lo que se instala en el servidor es la carpeta `backend/`.

## Opción A · XAMPP (Windows, pruebas locales — punto 17.f)

1. Instalar XAMPP con PHP 8.3 o superior. En `php.ini` verificar que esté activa `extension=pdo_mysql`.
2. Iniciar **Apache** y **MySQL** desde el panel de XAMPP.
3. Abrir `http://localhost/phpmyadmin` → pestaña **Importar**:
   1. `backend/database/schema.sql` (crea la base `firulais`)
   2. `backend/database/seed.sql` con la base `firulais` seleccionada (datos de ejemplo)
4. Copiar la carpeta `backend` a `C:\xampp\htdocs\firulais`.
5. Entrar a **http://localhost/firulais/public/** con `admin@firulais.com.ar` / `firulais2026`.

`backend/public/api/.htaccess` le indica a la app que en XAMPP la base está en `localhost` con `root` sin contraseña
(en el servidor Ubuntu, en cambio, NGINX indica `192.168.20.17`, SRV-DB). Los archivos `.htaccess`
ya incluidos hacen que solo `public/` sea accesible y que `/api/...` llegue al front controller
(requiere `mod_rewrite`, activo por defecto en XAMPP).

## Opción B · Ubuntu Server + NGINX + PHP-FPM + MariaDB (punto 15)

Plan de IP del proyecto: servidor web SRV-09 `192.168.20.18`, base de datos SRV-08 `192.168.20.17`.
Los comandos se ejecutan por SSH (PuTTY desde Windows).

### 1. Servidor de base de datos (SRV-08)

```bash
sudo apt update && sudo apt install -y mariadb-server
sudo mysql_secure_installation
# escuchar en la red interna: bind-address = 192.168.20.17
sudo nano /etc/mysql/mariadb.conf.d/50-server.cnf && sudo systemctl restart mariadb

sudo mysql < schema.sql
sudo mysql firulais < seed.sql
sudo mysql -e "CREATE USER 'firulais'@'192.168.20.18' IDENTIFIED BY 'una-clave-segura';
               GRANT SELECT, INSERT, UPDATE, DELETE ON firulais.* TO 'firulais'@'192.168.20.18';"
sudo ufw allow from 192.168.20.18 to any port 3306
```

### 2. Servidor web (SRV-09)

```bash
sudo apt update && sudo apt install -y nginx php8.3-fpm php8.3-mysql php8.3-mbstring
sudo mkdir -p /var/www/firulais
sudo cp -r backend /var/www/firulais/            # queda /var/www/firulais/backend/public
sudo chown -R www-data:www-data /var/www/firulais

sudo cp nginx-firulais.conf /etc/nginx/sites-available/firulais
sudo nano /etc/nginx/sites-available/firulais     # poner la clave real en DB_PASS
sudo ln -s /etc/nginx/sites-available/firulais /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
sudo ufw allow 'Nginx HTTP'
```

Entrar desde un cliente a **http://192.168.20.18/**.

#### Ubuntu Server 26.04 (la versión que usamos en las VMs)

- Ubuntu 26.04 trae PHP 8.5 (no 8.3): se instala `sudo apt install -y nginx php-fpm php-mysql php-mbstring` (sin número de versión; `php-mbstring` hace falta para el login).
  El socket cambia con la versión: verlo con `ls /run/php/` y poner ese nombre en `fastcgi_pass` del conf.
- **Pasar la base de SRV-09 a SRV-08** (al principio la base estuvo en el mismo servidor web, con `DB_HOST 127.0.0.1`):
  1. En SRV-08 se instala como en la sección 1 (`bind-address = 192.168.20.17`; el firewall deja entrar al 3306 **solo** desde `192.168.20.18`).
  2. En SRV-09 se hace el volcado con el usuario de la app (no hace falta root, el esquema no tiene triggers ni vistas):
     `mysqldump -u firulais -p --single-transaction --no-tablespaces firulais > firulais.sql`
  3. Se copia a SRV-08 (`scp`) y ahí: `sudo mysql -e "CREATE DATABASE firulais CHARACTER SET utf8mb4 COLLATE utf8mb4_spanish_ci"`,
     `sudo mysql firulais < firulais.sql` y se crea `'firulais'@'192.168.20.18'` con la **misma clave** que ya usa NGINX.
  4. Se comprueba desde SRV-09 que los conteos coinciden: `mariadb -h 192.168.20.17 -u firulais -p firulais -e "select count(*) from usuarios"`.
  5. En el conf de NGINX: `fastcgi_param DB_HOST 192.168.20.17;`, `sudo nginx -t && sudo systemctl reload nginx`.
  6. `sudo systemctl disable --now mariadb` en SRV-09: si la app sigue andando, está leyendo de SRV-08.
     (La base vieja queda en SRV-09 como respaldo).
- En SRV-08 la interfaz también se llama `enp0s3`; el instalador deja DHCP en `/etc/netplan/00-installer-config.yaml`,
  que se reemplaza por `60-firulais.yaml` con `192.168.20.17/24`.
- VirtualBox: cada VM con **1 GB de RAM**. En una PC de 8 GB, con las dos VMs más el navegador, el host se quedó sin memoria
  y `systemd-oomd` cerró VirtualBox entero. Conviene instalar de a una VM y no dejar ventanas de VirtualBox abiertas de más.
- IP fija en `/etc/netplan/60-firulais.yaml` (interfaz `enp0s3`, `192.168.20.18/24`, gateway `192.168.20.1`)
  y `sudo netplan apply`. En la VM de VirtualBox el adaptador va en modo **puente** sobre la placa Wi‑Fi.
- La consola de la VM puede quedar con teclado español; para pegar comandos con símbolos conviene entrar por SSH.

### 3. Pruebas del servidor web con la aplicación (punto 15.i)

Desde una máquina con el proyecto y Node.js:

```bash
tests/api.test.sh http://192.168.20.18/api        # ⚠️ recarga la base: usar solo en el entorno de prueba
node tests/e2e/flujos.mjs http://192.168.20.18/
```

Estas mismas pruebas se corrieron contra NGINX 1.30 + PHP-FPM con esta configuración: 53/53 y 27/27 correctas.

### Notas de producción

- Para HTTPS (recomendado): `sudo apt install certbot python3-certbot-nginx` y `sudo certbot --nginx`.
  La cookie de sesión se marca como segura automáticamente cuando la conexión es HTTPS.
- Los errores de PHP se registran en el log de PHP-FPM; la API nunca muestra detalles internos al usuario
  (salvo con `APP_DEBUG=1`, solo para desarrollo).
- Copias de seguridad de la base (punto 5): `mysqldump firulais > firulais-$(date +%F).sql` programado con cron.
