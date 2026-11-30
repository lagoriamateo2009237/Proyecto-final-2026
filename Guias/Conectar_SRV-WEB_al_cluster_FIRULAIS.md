# Conectar SRV-WEB al clúster de BD (día de la escuela)

**Para qué:** que la app FIRULAIS (SRV-WEB, `192.168.20.18`, en la PC de Thiago) use el clúster de base de datos
(en la PC de Mateo) por la **VIP**. Si un nodo de la base se cae, la VIP pasa al otro y la app sigue andando. Si la
app apuntara a un servidor fijo, el clúster no serviría de nada. Diseño completo: `Guia_Cluster_BD_y_Balanceador_FIRULAIS.md`.

En SRV-WEB ya quedaron instalados:

| Comando | Qué hace |
|---|---|
| `sudo conectar-cluster [VIP]` | Prueba la VIP y el usuario de la app, cambia `DB_HOST` de NGINX a la VIP, y prueba la API |
| `sudo ARBITRO=si NODOS="IP1 IP2" GRUPO=nombre conectar-cluster` | Lo mismo y además prende el árbitro garbd |
| `sudo volver-a-srv-db` | Vuelve la app a la base propia SRV-DB (`192.168.20.17`) y apaga el garbd |

Los scripts están en `Informe/scripts/conectar-cluster.sh` y `volver-a-srv-db.sh`.

## Antes (en casa)

- [ ] Mateo carga la base `firulais` y el usuario de la app en su clúster (respaldo + `usuarios-firulais-cluster.sql`,
      que le pasa Thiago por privado: **no van al repositorio**).
- [ ] Mateo confirma: IP de la VIP, IPs de los nodos, nombre del clúster y si usa garbd en SRV-WEB.

## En la escuela

1. **Misma red:** las dos PCs en la red `192.168.20.0/24`. Probar `ping` de una PC a la otra. Si la Wi-Fi aísla los
   equipos entre sí (el ping no llega), usar cable a un switch o el hotspot de un celular.
2. **IPs sin choques:** de la PC de Thiago se prende **solo SRV-WEB**. SRV-DATABASE y SRV-DB02 quedan **apagadas** si
   los nodos de Mateo usan `.17` y `.22` (dos equipos con la misma IP se pisan).
3. Mateo prende el clúster y verifica `wsrep_cluster_status = Primary` y la VIP en `ip -br a`.
4. Desde SRV-WEB (PuTTY): `ping 192.168.20.25`.
5. Conectar:
   ```bash
   sudo conectar-cluster                      # sin árbitro
   # o, si el clúster usa garbd en SRV-WEB (cambiar IPs/nombre por los de Mateo):
   sudo ARBITRO=si NODOS="192.168.20.17 192.168.20.22" GRUPO=FIRULAIS_DB conectar-cluster
   ```
   Tiene que terminar con `OK` en los pasos 1, 2, 3 y 5 (y en el 4 si se usa el árbitro).
6. Probar la app en el navegador (`http://192.168.20.18/`): iniciar sesión, cargar una incidencia y verla.
7. **Prueba de falla:** Mateo apaga MariaDB en el nodo que atendió (`sudo systemctl stop mariadb`); la app sigue
   andando. Repetir el paso 2 de `conectar-cluster` a mano para ver que ahora atiende el otro nodo:
   ```bash
   mariadb -h 192.168.20.25 -u firulais -p firulais -e "SELECT @@hostname"
   ```
8. Capturas para el informe: salida de `conectar-cluster`, la app funcionando y la prueba de falla.

## Si algo sale mal

```bash
sudo volver-a-srv-db
```

Y después prender SRV-DATABASE (si un nodo de Mateo usa `.17`, apagarlo antes). La app vuelve a la base propia.

| Mensaje de `conectar-cluster` | Qué revisar |
|---|---|
| `la VIP no responde` | Clúster apagado, PCs en distinta red o Wi-Fi que aísla equipos; Keepalived sin la VIP |
| `no pude entrar` | Falta correr `usuarios-firulais-cluster.sql` en el clúster, o las IPs de los nodos no coinciden |
| `la API respondió 500` | `sudo tail /var/log/nginx/error.log` y `sudo journalctl -u php*-fpm -n 30` |
| `garbd no quedó activo` | Nombre del clúster (`GRUPO`) o IPs (`NODOS`) distintos a los de Mateo; puerto 4567 |
