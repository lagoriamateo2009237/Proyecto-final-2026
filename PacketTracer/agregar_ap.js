// FIRULAIS SRL - Trabajo Final 2026 - Punto 3: agrega el punto de acceso Wi-Fi a la Planta Baja.
// Se corre sobre el .pkt que ya tiene la red armada por planta_baja.js (no rehace nada de lo anterior).
// Uso: abrir "Planta baja conexiones .pkt" > Extensions > Scripting > Edit File Script Module >
//      (General: marcar los privilegios) > Script Engine > pegar este archivo en main.js > Run File.
// Es idempotente: si ya existe AP-PB-01, no hace nada.
// ES5 porque el motor de scripts de Packet Tracer (Qt Script) no acepta ES6.

var DNS = '192.168.10.10';
var MASCARA = '255.255.255.0';
var VLAN_WIFI = 28, NOMBRE_WIFI = 'WIFI', RED_WIFI = '192.168.28.';
var SSID = 'FIRULAIS-PB', CLAVE_WIFI = 'Firulais2026';

// Tipos de dispositivo de la API (LogicalWorkspace.addDevice) y cable directo.
var T_ACCESS_POINT = 7, T_TABLET = 18;
var CABLE_DIRECTO = 8100;

var lw, red, avisos = [];

function log(msg) { try { dprint(msg); } catch (e) { /* sin consola de debug */ } }
function existe(nombre) { try { return !!red.getDevice(nombre); } catch (e) { return false; } }

function agregar(tipo, modelo, nombre, x, y) {
  var interno = lw.addDevice(tipo, modelo, x, y);
  var d = red.getDevice(interno);
  d.setName(nombre);
  return d;
}

function nota(x, y, texto) { lw.addNote(x, y, lw.getIncNoteZOrder(), texto); }

// Igual que en planta_baja.js: líneas sin sangría en modo global, indentadas en el modo actual.
function ios(dispositivo, texto) {
  var lineas = texto.split('\n'), errores = 0, enviadas = 0;
  for (var i = 0; i < lineas.length; i++) {
    var l = lineas[i];
    if (!l.replace(/\s/g, '')) continue;
    enviadas++;
    var r = dispositivo.enterCommand(l.replace(/^\s+/, ''), /^\s/.test(l) ? '' : 'global');
    var estado = (r && r.length !== undefined) ? r[0] : (r && r.first);
    if (estado !== undefined && estado !== 0) { errores++; log(dispositivo.getName() + ' rechazó: "' + l + '"'); }
  }
  dispositivo.enterCommand('end', '');
  dispositivo.enterCommand('write memory', 'enable');
  log(dispositivo.getName() + ': ' + enviadas + ' comandos, ' + errores + ' con error');
  return errores;
}

// Prueba varios nombres de método porque la API de Wi-Fi cambia entre versiones de Packet Tracer.
function intentar(obj, metodos, args) {
  for (var i = 0; i < metodos.length; i++) {
    try { if (typeof obj[metodos[i]] === 'function') { obj[metodos[i]].apply(obj, args); return true; } } catch (e) { /* sigue */ }
  }
  return false;
}

function configWifi(ap, tablet) {
  var okAp = false, okTab = false;
  try {
    var pAp = ap.getPort('Port 1');
    okAp = intentar(pAp, ['setSsid', 'setSSID'], [SSID]);
    if (okAp) intentar(pAp, ['setWpa2PskKey', 'setWpaPskKey', 'setWpa2Key'], [CLAVE_WIFI]);
  } catch (e) { okAp = false; }
  try {
    var pTab = tablet.getPort('Wireless0');
    okTab = intentar(pTab, ['setSsid', 'setSSID'], [SSID]);
    if (okTab) intentar(pTab, ['setWpa2PskKey', 'setWpaPskKey', 'setWpa2Key'], [CLAVE_WIFI]);
    pTab.setDhcpClientFlag(true);
  } catch (e) { okTab = false; }
  if (!okAp) avisos.push('AP-PB-01 > Config > Port 1: SSID ' + SSID + ', WPA2-PSK, clave ' + CLAVE_WIFI);
  if (!okTab) avisos.push('TAB-PB-01 > Config > Wireless0: SSID ' + SSID + ', WPA2-PSK, clave ' + CLAVE_WIFI + ' y Desktop > IP Configuration > DHCP');
}

function construir() {
  lw = ipc.appWindow().getActiveWorkspace().getLogicalWorkspace();
  red = ipc.network();
  if (!existe('SW-PB') || !existe('R-NUCLEO')) { log('No encuentro SW-PB / R-NUCLEO: primero hay que correr planta_baja.js.'); return; }
  if (existe('AP-PB-01')) { log('El AP ya existe: no se vuelve a agregar.'); return; }

  var router = red.getDevice('R-NUCLEO'), sw = red.getDevice('SW-PB');

  // Router: subinterfaz y pool DHCP de la VLAN Wi-Fi (mismas exclusiones que las demás VLANs).
  ios(router,
    'interface GigabitEthernet0/0.' + VLAN_WIFI + '\n description ' + NOMBRE_WIFI + '\n encapsulation dot1Q ' + VLAN_WIFI +
    '\n ip address ' + RED_WIFI + '1 ' + MASCARA + '\n' +
    'ip dhcp excluded-address ' + RED_WIFI + '1 ' + RED_WIFI + '9\n' +
    'ip dhcp excluded-address ' + RED_WIFI + '250 ' + RED_WIFI + '254\n' +
    'ip dhcp pool VLAN' + VLAN_WIFI + '-' + NOMBRE_WIFI + '\n network ' + RED_WIFI + '0 ' + MASCARA +
    '\n default-router ' + RED_WIFI + '1\n dns-server ' + DNS + '\n');

  // Switch: VLAN 28, el puerto de reserva Fa0/23 para el AP y la troncal con la VLAN nueva.
  ios(sw,
    'vlan ' + VLAN_WIFI + '\n name ' + NOMBRE_WIFI + '\n' +
    'interface FastEthernet0/23\n description AP-PB-01 (Wi-Fi Planta Baja)\n switchport mode access\n switchport access vlan ' + VLAN_WIFI +
    '\n spanning-tree portfast\n no shutdown\n' +
    'interface GigabitEthernet0/1\n switchport trunk allowed vlan 21-28,99\n');

  // AP colgado del switch y una tablet como cliente inalámbrico.
  var ap = agregar(T_ACCESS_POINT, 'AccessPoint-PT', 'AP-PB-01', 760, 230);
  var tablet = agregar(T_TABLET, 'TabletPC-PT', 'TAB-PB-01', 900, 300);
  if (!lw.createLink('AP-PB-01', 'Port 0', 'SW-PB', 'FastEthernet0/23', CABLE_DIRECTO)) log('No se pudo crear el cable AP-PB-01 -> SW-PB Fa0/23');
  configWifi(ap, tablet);

  nota(760, 360, 'Wi-Fi Planta Baja · VLAN ' + VLAN_WIFI + ' (' + RED_WIFI + '0/24)\nAP-PB-01 en SW-PB Fa0/23 · SSID ' + SSID + ' · WPA2-PSK');
  if (avisos.length) nota(760, 420, 'Falta configurar a mano:\n- ' + avisos.join('\n- '));
  log('AP agregado.' + (avisos.length ? ' Pasos manuales: ' + avisos.join(' | ') : ' Wi-Fi configurado por script.'));
}

function main() { }
function cleanUp() { }

construir();
