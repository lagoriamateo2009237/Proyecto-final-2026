#!/usr/bin/env bash
# Arma el paquete para un hosting compartido PHP + MySQL (InfinityFree o similar).
# Resultado en hosting/:
#   htdocs/            → todo esto va dentro de la carpeta htdocs del hosting
#   base-de-datos.sql  → se importa con phpMyAdmin en la base que da el hosting
#   firulais-htdocs.zip
# La app compilada se toma de backend/public (correr `npm run build` antes si cambió el frontend).
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=hosting
rm -rf "$OUT"
mkdir -p "$OUT/htdocs"

# Código del backend (sin la base de datos)
cp -r backend/config backend/core backend/models backend/controllers backend/public "$OUT/htdocs/"
rm -f "$OUT/htdocs/config/config.local.php"

# En la raíz de htdocs todo se redirige a public/: config/, core/, etc. quedan inaccesibles.
cat > "$OUT/htdocs/.htaccess" <<'EOF'
Options -Indexes
RewriteEngine On
RewriteRule ^(?!public/)(.*)$ public/$1 [L]
EOF

# El .htaccess de la API sin los SetEnv de XAMPP (localhost/root)
grep -v '^SetEnv\|^# Datos de conexión\|^# En el servidor Ubuntu\|^# DB_PASS' \
  backend/public/api/.htaccess > "$OUT/htdocs/public/api/.htaccess"

# Plantilla con los datos de la base (completar con los del panel del hosting)
cat > "$OUT/htdocs/config/config.local.php" <<'EOF'
<?php
// Datos de la base de datos del hosting (panel → MySQL Databases).
return [
    'DB_HOST' => 'COMPLETAR',   // p. ej. sql123.infinityfree.com
    'DB_PORT' => '3306',
    'DB_NAME' => 'COMPLETAR',   // p. ej. if0_12345678_firulais
    'DB_USER' => 'COMPLETAR',   // p. ej. if0_12345678
    'DB_PASS' => 'COMPLETAR',   // la contraseña de la cuenta de hosting (vPanel)
];
EOF

# SQL sin CREATE DATABASE / USE: el hosting ya crea la base y no deja crear otras
{
  grep -v '^CREATE DATABASE\|^DROP DATABASE\|^USE ' backend/database/schema.sql
  echo
  cat backend/database/seed.sql
} > "$OUT/base-de-datos.sql"

(cd "$OUT/htdocs" && zip -qr ../firulais-htdocs.zip .)
echo "Listo: $OUT/htdocs, $OUT/base-de-datos.sql y $OUT/firulais-htdocs.zip"
