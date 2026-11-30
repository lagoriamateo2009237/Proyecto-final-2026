// FIRULAIS SRL - Trabajo Final 2026 - Punto 3: completa la Planta Baja en Packet Tracer 9.
// Retoma desde cualquier estado (se puede correr varias veces):
//  - AP-PB-01 (Wi-Fi, VLAN 28) cableado a SW-PB Fa0/23, con SSID FIRULAIS-PB y WPA2-PSK.
//  - TAB-PB-01 (tablet) asociada al AP, con IP por DHCP.
//  - Las 18 PCs piden IP por DHCP (en PT 9 hay que forzar el pedido con DhcpClient.dhcpRun).
//  - Actualiza las notas del switch y del autochequeo.
// Uso: Extensions > Scripting > Edit File Script Module > General: marcar los privilegios >
//      Script Engine: pegar en main.js > Run File. Al terminar, borrar main.js y guardar el .pkt.
// ES5: el motor de scripts de Packet Tracer (Qt Script) no acepta ES6.

var DNS = '192.168.10.10', MASCARA = '255.255.255.0';
var VLAN_WIFI = 28, NOMBRE_WIFI = 'WIFI', RED_WIFI = '192.168.28.';
var SSID = 'FIRULAIS-PB', CLAVE_WIFI = 'Firulais2026';
var T_ACCESS_POINT = 7, T_TABLET = 18, CABLE_DIRECTO = 8100;
var WPA2_PSK = 4, AES = 4;            // WirelessAuthenType.eAuthenWPA2_PSK, WirelessEncryptType.eEncryptAES

var lw, red;

function log(msg) { try { dprint(msg); } catch (e) { /* sin consola de debug */ } }

function dispositivos() {
  var lista = [];
  for (var i = 0; i < red.getDeviceCount(); i++) lista.push(red.getDeviceAt(i));
  return lista;
}
function buscar(nombre) {
  var l = dispositivos();
  for (var i = 0; i < l.length; i++) if (String(l[i].getName()) === nombre) return l[i];
  return null;
}

// Devuelve el equipo con ese nombre; si no está, reutiliza uno del mismo modelo que haya quedado sin
// nombrar (un intento anterior a medias) o crea uno nuevo, buscándolo por diferencia de la lista.
function asegurar(tipo, modelo, nombre, x, y) {
  var d = buscar(nombre);
  if (d) { log(nombre + ': ya existe'); return d; }
  var l = dispositivos(), i;
  for (i = 0; i < l.length; i++) {
    if (String(l[i].getModel()) === modelo && String(l[i].getName()).indexOf('-PB-') === -1) {
      l[i].setName(nombre); log(nombre + ': renombrado (' + modelo + ' que estaba sin nombre)'); return l[i];
    }
  }
  var antes = {};
  for (i = 0; i < l.length; i++) antes[String(l[i].getName())] = true;
  lw.addDevice(tipo, modelo, x, y);
  var ahora = dispositivos();
  for (i = 0; i < ahora.length; i++) {
    if (!antes[String(ahora[i].getName())]) { ahora[i].setName(nombre); log(nombre + ': creado'); return ahora[i]; }
  }
  log(nombre + ': NO se pudo crear (' + modelo + ')');
  return null;
}

function ios(dispositivo, texto) {
  var lineas = texto.split('\n'), errores = 0;
  for (var i = 0; i < lineas.length; i++) {
    var l = lineas[i];
    if (!l.replace(/\s/g, '')) continue;
    var r = dispositivo.enterCommand(l.replace(/^\s+/, ''), /^\s/.test(l) ? '' : 'global');
    var estado = (r && r.length !== undefined) ? r[0] : (r && r.first);
    if (estado !== undefined && estado !== 0) { errores++; log(dispositivo.getName() + ' rechazó: "' + l + '"'); }
  }
  dispositivo.enterCommand('end', '');
  dispositivo.enterCommand('write memory', 'enable');
  log(dispositivo.getName() + ': configuración aplicada (' + errores + ' líneas con error)');
}

function wifi(dispositivo, proceso) {
  var p = dispositivo.getProcess(proceso);
  p.setSsid(SSID);
  p.setAuthenType(WPA2_PSK);
  p.setEncryptType(AES);
  p.getWpaProcess().setKey(CLAVE_WIFI);
  log(dispositivo.getName() + ': SSID ' + SSID + ', WPA2-PSK/AES');
}

function pedirDhcp(dispositivo, puerto) {
  dispositivo.getPort(puerto).setDhcpClientFlag(true);
  try { dispositivo.getProcess('DhcpClient').dhcpRun(puerto); } catch (e) { log(dispositivo.getName() + ': dhcpRun ' + e); }
}

// Deja una sola nota que empiece con ese texto, en (x, y) del espacio lógico (borra las copias que haya).
function ubicarNota(empieza, x, y, texto) {
  var ids = lw.getCanvasNoteIds(), previo = null;
  for (var i = 0; i < ids.length; i++) {
    var t = String(lw.getCanvasNoteText(ids[i]));
    if (t.indexOf(empieza) === 0) { if (previo === null) previo = t; lw.removeCanvasItem(ids[i]); }
  }
  lw.addNote(x, y, lw.getIncNoteZOrder(), texto || previo || empieza);
}

function autochequeo(vuelta) {
  var l = dispositivos(), ok = 0, total = 0, faltan = [];
  for (var i = 0; i < l.length; i++) {
    var n = String(l[i].getName());
    if (n.indexOf('PC-PB-') !== 0) continue;
    total++;
    var ip = String(l[i].getPort('FastEthernet0').getIpAddress());
    if (ip !== '0.0.0.0' && ip.indexOf('169.254.') !== 0) ok++;
    else { faltan.push(n); if (vuelta === 1) pedirDhcp(l[i], 'FastEthernet0'); }
  }
  var tab = buscar('TAB-PB-01'), ipTab = tab ? String(tab.getPort('Wireless0').getIpAddress()) : '-';
  if (tab && vuelta === 1 && (ipTab === '0.0.0.0' || ipTab.indexOf('169.254.') === 0)) pedirDhcp(tab, 'Wireless0');
  log('Autochequeo (vuelta ' + vuelta + '): ' + ok + ' de ' + total + ' PCs con IP; TAB-PB-01: ' + ipTab);
  if ((faltan.length || ipTab.indexOf('192.168.28.') !== 0) && vuelta === 1) { setTimeout(function () { autochequeo(2); }, 20000); return; }
  var texto = 'Autochequeo DHCP: ' + ok + ' de ' + total + ' PCs con IP' + (faltan.length ? '\nSin IP: ' + faltan.join(', ') : ' (todas OK)') +
    '\nTAB-PB-01 por Wi-Fi: ' + ipTab;
  ubicarNota('Autochequeo DHCP', 1500, 60, texto);
  log('Listo. Borrar el código de main.js y guardar el .pkt.');
}

function construir() {
  lw = ipc.appWindow().getActiveWorkspace().getLogicalWorkspace();
  red = ipc.network();
  var router = buscar('R-NUCLEO'), sw = buscar('SW-PB');
  if (!router || !sw) { log('No encuentro R-NUCLEO / SW-PB: este .pkt no tiene la red de planta_baja.js.'); return; }

  // VLAN 28 en el router (subinterfaz + DHCP) y en el switch (Fa0/23 + troncal). Repetirlo no rompe nada.
  ios(router,
    'interface GigabitEthernet0/0.' + VLAN_WIFI + '\n description ' + NOMBRE_WIFI + '\n encapsulation dot1Q ' + VLAN_WIFI +
    '\n ip address ' + RED_WIFI + '1 ' + MASCARA + '\n' +
    'ip dhcp excluded-address ' + RED_WIFI + '1 ' + RED_WIFI + '9\n' +
    'ip dhcp excluded-address ' + RED_WIFI + '250 ' + RED_WIFI + '254\n' +
    'ip dhcp pool VLAN' + VLAN_WIFI + '-' + NOMBRE_WIFI + '\n network ' + RED_WIFI + '0 ' + MASCARA +
    '\n default-router ' + RED_WIFI + '1\n dns-server ' + DNS + '\n');
  ios(sw,
    'vlan ' + VLAN_WIFI + '\n name ' + NOMBRE_WIFI + '\n' +
    'interface FastEthernet0/23\n description AP-PB-01 (Wi-Fi Planta Baja)\n switchport mode access\n switchport access vlan ' + VLAN_WIFI +
    '\n spanning-tree portfast\n no shutdown\n' +
    'interface GigabitEthernet0/1\n switchport trunk allowed vlan 21-28,99\n');

  var ap = asegurar(T_ACCESS_POINT, 'AccessPoint-PT', 'AP-PB-01', 760, 230);
  if (!ap) return;
  var tab = asegurar(T_TABLET, 'TabletPC-PT', 'TAB-PB-01', ap.getXCoordinate() + 150, ap.getYCoordinate() + 70);
  if (!lw.createLink('AP-PB-01', 'Port 0', 'SW-PB', 'FastEthernet0/23', CABLE_DIRECTO)) log('Cable AP-PB-01 -> SW-PB Fa0/23: no se creó (¿ya estaba?)');
  else log('Cable AP-PB-01 Port 0 -> SW-PB Fa0/23 creado');

  try { wifi(ap, 'WirelessServer'); } catch (e) { log('AP: Wi-Fi a mano (Config > Port 1): ' + e); }
  if (tab) {
    try { wifi(tab, 'WirelessClient'); } catch (e) { log('Tablet: Wi-Fi a mano (Config > Wireless0): ' + e); }
    pedirDhcp(tab, 'Wireless0');
  }

  // Las 18 PCs piden IP (en Packet Tracer 9 quedan en 0.0.0.0 si no se fuerza el pedido).
  var l = dispositivos();
  for (var i = 0; i < l.length; i++) if (String(l[i].getName()).indexOf('PC-PB-') === 0) pedirDhcp(l[i], 'FastEthernet0');


  // Ubicación prolija: AP y tablet a la derecha del servidor, con su nota debajo (sin pisar otras notas).
  ap.moveToLocation(1000, 110);
  if (tab) tab.moveToLocation(1200, 110);
  ubicarNota('SW-PB 2960', 640, 230, 'SW-PB 2960-24TT · Gestión VLAN 99: 192.168.99.2\nFa0/1-22 bocas · Fa0/23 AP Wi-Fi (VLAN 28) · Fa0/24 reserva · Gi0/1 troncal');
  ubicarNota('Wi-Fi Planta Baja', 990, 185, 'Wi-Fi Planta Baja · VLAN 28 (192.168.28.0/24)\nAP-PB-01 en SW-PB Fa0/23 · SSID ' + SSID + ' · WPA2-PSK');

  log('Esperando las respuestas de DHCP...');
  setTimeout(function () { autochequeo(1); }, 15000);
}

function main() { }
function cleanUp() { }

construir();
