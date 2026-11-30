# Subir FIRULAIS a un hosting gratis (InfinityFree)

Con esto la app queda en internet, con una dirección propia, y no hace falta tener la PC prendida.
Sirve cualquier hosting compartido con PHP 8.3+, MySQL/MariaDB, phpMyAdmin y `.htaccess`. Acá se usa
InfinityFree porque es gratis.

## 0. Armar el paquete (en la PC)

```bash
npm run build              # solo si cambiaste el frontend
tools/armar-hosting.sh
```

Esto crea la carpeta `hosting/`, que no se sube a Git:

| Archivo | Para qué |
| --- | --- |
| `hosting/firulais-htdocs.zip` | La app entera, va dentro de `htdocs` |
| `hosting/htdocs/` | Lo mismo pero sin comprimir (para subirlo por FTP) |
| `hosting/base-de-datos.sql` | Tablas y datos de ejemplo, se importa con phpMyAdmin |

## 1. Crear la cuenta y el sitio

1. Registrarse en https://www.infinityfree.com y crear una cuenta de hosting.
2. Elegir un subdominio gratis, por ejemplo `firulais-it.infinityfreeapp.com`.
3. En el panel, anotar los datos de **MySQL**: *MySQL Hostname* (algo como `sql123.infinityfree.com`),
   *MySQL Username* (`if0_...`) y la contraseña (es la misma de la cuenta de hosting, en *Account Details*).

## 2. Crear la base y cargar los datos

1. Panel → **MySQL Databases** → crear una base llamada `firulais`. Va a quedar como `if0_XXXXXXXX_firulais`.
2. Botón **phpMyAdmin** al lado de la base → pestaña **Importar** → elegir `hosting/base-de-datos.sql` → **Importar**.
3. Ver que aparezcan las tablas (`equipos`, `usuarios`, `incidencias`...).

## 3. Poner los datos de la base en la app

Abrir `hosting/htdocs/config/config.local.php` y reemplazar cada `COMPLETAR` con los datos del paso 1 y 2:

```php
return [
    'DB_HOST' => 'sql123.infinityfree.com',
    'DB_PORT' => '3306',
    'DB_NAME' => 'if0_12345678_firulais',
    'DB_USER' => 'if0_12345678',
    'DB_PASS' => 'la contraseña de la cuenta de hosting',
];
```

Este archivo tiene la contraseña: **no se sube a GitHub** (ya está en `.gitignore`).

## 4. Subir los archivos

Todo lo que hay **dentro** de `hosting/htdocs/` va **dentro** de la carpeta `htdocs` del hosting
(no la carpeta `htdocs` en sí: en `htdocs` del hosting tienen que quedar `.htaccess`, `config/`, `core/`, `public/`...).

- **Con el administrador de archivos del panel** (*File Manager*): entrar a `htdocs`, borrar el `index2.html`
  que viene de fábrica y subir los archivos. Si permite subir el zip y extraerlo, volver a armar el zip
  después de editar `config.local.php` (correr `cd hosting/htdocs && zip -r ../firulais-htdocs.zip .`) o editar ese
  archivo directamente en el File Manager después de extraer.
- **Con FileZilla** (más cómodo): conectarse con los datos de *FTP Details* del panel y arrastrar el contenido de
  `hosting/htdocs/` a `htdocs`. Ojo con el `.htaccess` (es un archivo oculto: en FileZilla, menú *Servidor →
  Forzar mostrar archivos ocultos*).

## 5. Probar

Entrar a la dirección del sitio (los subdominios nuevos pueden tardar hasta 72 h en andar en todos lados,
normalmente minutos). Ingresar con `admin@firulais.com.ar` / `firulais2026`.

**Primero que nada:** ir a **Usuarios**, editar al administrador y ponerle una contraseña nueva. La de ejemplo
está publicada en el README del repositorio, y ahora la app está en internet. Lo mismo con los otros usuarios
de ejemplo si se van a usar, o desactivarlos.

## Cómo funciona por dentro

- El `.htaccess` de la raíz manda todo a `public/`, así que `config/`, `core/`, `models/` y `controllers/` no se pueden
  abrir desde el navegador aunque estén dentro de `htdocs`.
- `config/config.php` lee primero `config/config.local.php`; si no existe usa las variables de entorno
  (NGINX en el servidor Ubuntu, `SetEnv` en XAMPP). Las otras instalaciones siguen igual.
- El `.htaccess` de la API del paquete no trae los `SetEnv` de XAMPP (localhost/root).
- El SQL del paquete no tiene `CREATE DATABASE` / `DROP DATABASE` / `USE`: el hosting ya crea la base y no deja crear otras.

## Problemas comunes

| Síntoma | Causa probable |
| --- | --- |
| La app carga pero el login dice error de servidor | Datos mal puestos en `config.local.php` (el host no es `localhost` en InfinityFree) |
| Error 404 en todo | Se subió la carpeta `htdocs` adentro de `htdocs`, o falta el `.htaccess` de la raíz |
| Se ve la lista de archivos o el código | Falta el `.htaccess` de la raíz |
| Tablas vacías | No se importó `base-de-datos.sql` o se importó en otra base |

Para actualizar la app más adelante: `npm run build`, `tools/armar-hosting.sh` y volver a subir solo lo que cambió
(normalmente `public/`). **No** volver a subir `config.local.php` con `COMPLETAR` ni reimportar el SQL, que borra los datos cargados.
