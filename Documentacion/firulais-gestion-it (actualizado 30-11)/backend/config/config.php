<?php
// config/config.php
// Configuración general. Cada valor se puede sobrescribir con una variable de entorno
// (en NGINX: fastcgi_param en /etc/nginx/sites-available/firulais).

// Hosting compartido (sin NGINX ni variables de entorno): los datos van en config/config.local.php,
// que devuelve un array ['DB_HOST' => '...', ...]. Ese archivo no se sube a Git y tiene prioridad.
$GLOBALS['CONFIG_LOCAL'] = is_file(__DIR__ . '/config.local.php') ? require __DIR__ . '/config.local.php' : [];

function env(string $clave, string $porDefecto): string
{
    if (isset($GLOBALS['CONFIG_LOCAL'][$clave])) {
        return (string) $GLOBALS['CONFIG_LOCAL'][$clave];
    }
    $valor = getenv($clave);
    return $valor === false ? $porDefecto : $valor;
}

// Conexión a la base de datos: MariaDB en el servidor de base de datos SRV-DB (192.168.20.17, puerto 3306).
// La aplicación corre en SRV-WEB (192.168.20.18); la base NO está en el servidor web.
// La contraseña no va en el código: la pasa NGINX con fastcgi_param DB_PASS.
define('DB_HOST', env('DB_HOST', '192.168.20.17'));   // SRV-DB
define('DB_PORT', env('DB_PORT', '3306'));
define('DB_NAME', env('DB_NAME', 'firulais'));
define('DB_USER', env('DB_USER', 'firulais'));        // usuario que SRV-DB solo acepta desde 192.168.20.18
define('DB_PASS', env('DB_PASS', ''));

define('APP_DEBUG', env('APP_DEBUG', '0') === '1'); // muestra el detalle de los errores (solo desarrollo)
define('APP_TIMEZONE', 'America/Argentina/Rio_Gallegos');
define('LOGIN_MAX_INTENTOS', 5);                   // intentos fallidos antes de bloquear
define('LOGIN_BLOQUEO_MINUTOS', 10);

date_default_timezone_set(APP_TIMEZONE);
