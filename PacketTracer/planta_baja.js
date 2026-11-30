// FIRULAIS SRL - Trabajo Final 2026 - Punto 3: simulación de la Planta Baja en Cisco Packet Tracer 9
// File Script Module: arma la topología, las VLANs por departamento, el router con DHCP y el servidor web.
// Uso: Extensions > Scripting > Edit File Script Module > (General: marcar los privilegios) >
//      Script Engine > pegar este archivo (o #include "ruta/planta_baja.js") > Run File.
// Es idempotente: si la red ya existe (hay un SW-PB), no hace nada.
// Escrito en ES5 porque el motor de scripts de Packet Tracer (Qt Script) no acepta ES6.

var DNS = '192.168.10.10';
var MASCARA = '255.255.255.0';

// VLAN por departamento. Las impresoras llevan la IP fija .250 de su subred.
var VLANS = [
  { id: 21, nombre: 'ADMINISTRACION', titulo: 'Administración' },
  { id: 22, nombre: 'MESA_ENTRADA', titulo: 'Mesa de Entrada' },
  { id: 23, nombre: 'SEGURIDAD', titulo: 'Seguridad y Entrada' },
  { id: 24, nombre: 'ARCHIVO', titulo: 'Archivo' },
  { id: 25, nombre: 'MEDICINA_LABORAL', titulo: 'Medicina Laboral' },
  { id: 26, nombre: 'DESPACHO', titulo: 'Despacho' },
  { id: 27, nombre: 'ASUNTOS_LABORALES', titulo: 'Asuntos Laborales' },
  { id: 28, nombre: 'WIFI', titulo: 'Wi-Fi Planta Baja' }
];
var SSID = 'FIRULAIS-PB', CLAVE_WIFI = 'Firulais2026';

// Las 22 bocas del informe de cableado, en orden: boca -> puerto Fa0/n del switch.
var BOCAS = [
  { eq: 'PC-PB-ADM-01', tipo: 'pc', vlan: 21, boca: '1 Administración mesa 4' },
  { eq: 'PC-PB-ADM-02', tipo: 'pc', vlan: 21, boca: '1 Administración mesa 4' },
  { eq: 'PC-PB-ADM-03', tipo: 'pc', vlan: 21, boca: '1 Administración mesa 4' },
  { eq: 'PC-PB-ADM-04', tipo: 'pc', vlan: 21, boca: '1 Administración mesa 4' },
  { eq: 'IMP-PB-ADM-01', tipo: 'imp', vlan: 21, boca: '2 Administración impresora' },
  { eq: 'IMP-PB-MES-01', tipo: 'imp', vlan: 22, boca: '3 Mesa Entrada impresora' },
  { eq: 'PC-PB-MES-01', tipo: 'pc', vlan: 22, boca: '4 Mesa Entrada escritorio izq' },
  { eq: 'PC-PB-MES-02', tipo: 'pc', vlan: 22, boca: '5 Mesa Entrada escritorio der' },
  { eq: 'PC-PB-SEG-01', tipo: 'pc', vlan: 23, boca: '6 Seguridad y Entrada izq' },
  { eq: 'PC-PB-ARC-01', tipo: 'pc', vlan: 24, boca: '7 Archivo escritorio' },
  { eq: 'PC-PB-MED-01', tipo: 'pc', vlan: 25, boca: '8 Medicina Laboral escritorio der' },
  { eq: 'PC-PB-MED-02', tipo: 'pc', vlan: 25, boca: '9 Medicina Laboral escritorio izq' },
  { eq: 'IMP-PB-MED-01', tipo: 'imp', vlan: 25, boca: '10 Medicina Laboral impresora' },
  { eq: 'IMP-PB-DES-01', tipo: 'imp', vlan: 26, boca: '11 Despacho impresora' },
  { eq: 'PC-PB-DES-01', tipo: 'pc', vlan: 26, boca: '12 Despacho escritorio' },
  { eq: 'PC-PB-ASU-01', tipo: 'pc', vlan: 27, boca: '13 Asuntos Laborales mesa 4' },
  { eq: 'PC-PB-ASU-02', tipo: 'pc', vlan: 27, boca: '13 Asuntos Laborales mesa 4' },
  { eq: 'PC-PB-ASU-03', tipo: 'pc', vlan: 27, boca: '13 Asuntos Laborales mesa 4' },
  { eq: 'PC-PB-ASU-04', tipo: 'pc', vlan: 27, boca: '13 Asuntos Laborales mesa 4' },
  { eq: 'PC-PB-ASU-05', tipo: 'pc', vlan: 27, boca: '14 Asuntos Laborales mesa 2' },
  { eq: 'PC-PB-ASU-06', tipo: 'pc', vlan: 27, boca: '14 Asuntos Laborales mesa 2' },
  { eq: 'PC-PB-SED-01', tipo: 'pc', vlan: 23, boca: '15 Seguridad y Entrada der' }
];

// Tipos de dispositivo y de cable de la API (LogicalWorkspace.addDevice / createLink).
var T_ROUTER = 0, T_SWITCH = 1, T_ACCESS_POINT = 7, T_PC = 8, T_SERVER = 9, T_PRINTER = 10, T_TABLET = 18;
var CABLE_DIRECTO = 8100;

// Ubicación en el lienzo: dos filas de departamentos debajo del switch.
var FILAS = [[21, 22, 23, 24], [25, 26, 27]];
var Y_FILA = [400, 590];
var PASO = 78, HUECO = 55, X0 = 40;

var lw, red;

function subred(vlan) { return '192.168.' + vlan + '.'; }
function vlanDe(id) { for (var i = 0; i < VLANS.length; i++) if (VLANS[i].id === id) return VLANS[i]; return null; }
function log(msg) { try { dprint(msg); } catch (e) { /* sin consola de debug */ } }

function existe(nombre) {
  try { return !!red.getDevice(nombre); } catch (e) { return false; }
}

function agregar(tipo, modelo, nombre, x, y) {
  var interno = lw.addDevice(tipo, modelo, x, y);
  var d = red.getDevice(interno);
  d.setName(nombre);
  return d;
}

function cable(a, pa, b, pb) {
  if (!lw.createLink(a, pa, b, pb, CABLE_DIRECTO)) log('No se pudo crear el cable ' + a + ' ' + pa + ' -> ' + b + ' ' + pb);
}

function nota(x, y, texto) { lw.addNote(x, y, lw.getIncNoteZOrder(), texto); }

// Configuración IOS escrita como en "show running-config": las líneas sin sangría
// se mandan en modo global y las indentadas en el modo actual (interfaz, vlan, pool).
function ios(dispositivo, texto, intentos) {
  intentos = intentos || 0;
  if (dispositivo.isBooting()) {
    dispositivo.skipBoot();
    if (intentos < 40) { setTimeout(function () { ios(dispositivo, texto, intentos + 1); }, 250); return; }
  }
  var lineas = texto.split('\n');
  var errores = 0, enviadas = 0;
  for (var i = 0; i < lineas.length; i++) {
    var l = lineas[i];
    if (!l.replace(/\s/g, '')) continue;
    enviadas++;
    var sub = /^\s/.test(l);
    var r = dispositivo.enterCommand(l.replace(/^\s+/, ''), sub ? '' : 'global');
    var estado = (r && r.length !== undefined) ? r[0] : (r && r.first);
    if (estado !== undefined && estado !== 0) { errores++; log(dispositivo.getName() + ' rechazó: "' + l + '" (estado ' + estado + ')'); }
  }
  dispositivo.enterCommand('end', '');
  dispositivo.enterCommand('write memory', 'enable');
  log(dispositivo.getName() + ': ' + enviadas + ' comandos de configuración, ' + errores + ' con error');
}

function configRouter() {
  var c = 'hostname R-NUCLEO\nno ip domain-lookup\n' +
    'interface GigabitEthernet0/0\n description Troncal a SW-PB (Planta Baja)\n no shutdown\n';
  var dhcp = '';
  for (var i = 0; i < VLANS.length; i++) {
    var v = VLANS[i], s = subred(v.id);
    c += 'interface GigabitEthernet0/0.' + v.id + '\n description ' + v.nombre + '\n encapsulation dot1Q ' + v.id +
      '\n ip address ' + s + '1 ' + MASCARA + '\n';
    dhcp += 'ip dhcp excluded-address ' + s + '1 ' + s + '9\n' +
      'ip dhcp excluded-address ' + s + '250 ' + s + '254\n' +
      'ip dhcp pool VLAN' + v.id + '-' + v.nombre + '\n network ' + s + '0 ' + MASCARA +
      '\n default-router ' + s + '1\n dns-server ' + DNS + '\n';
  }
  c += 'interface GigabitEthernet0/0.99\n description GESTION\n encapsulation dot1Q 99\n ip address 192.168.99.1 ' + MASCARA + '\n' +
    'interface GigabitEthernet0/1\n description Sala de servidores (VLAN 10)\n ip address 192.168.10.1 ' + MASCARA + '\n no shutdown\n';
  return c + dhcp;
}

function configSwitch() {
  var c = 'hostname SW-PB\nno ip domain-lookup\n';
  for (var i = 0; i < VLANS.length; i++) c += 'vlan ' + VLANS[i].id + '\n name ' + VLANS[i].nombre + '\n';
  c += 'vlan 99\n name GESTION\n';
  for (var p = 0; p < BOCAS.length; p++) {
    var b = BOCAS[p];
    c += 'interface FastEthernet0/' + (p + 1) + '\n description Boca ' + b.boca + ' - ' + b.eq +
      '\n switchport mode access\n switchport access vlan ' + b.vlan + '\n spanning-tree portfast\n';
  }
  c += 'interface FastEthernet0/23\n description AP-PB-01 (Wi-Fi Planta Baja)\n switchport mode access\n switchport access vlan 28\n spanning-tree portfast\n' +
    'interface FastEthernet0/24\n description Reserva\n shutdown\n' +
    'interface GigabitEthernet0/1\n description Troncal a R-NUCLEO\n switchport mode trunk\n switchport trunk allowed vlan 21-28,99\n' +
    'interface Vlan1\n shutdown\n' +
    'interface Vlan99\n ip address 192.168.99.2 ' + MASCARA + '\n no shutdown\n' +
    'ip default-gateway 192.168.99.1\n';
  return c;
}

function paginaWeb() {
  return '<html><head><title>FIRULAIS SRL</title></head><body style="font-family:sans-serif">' +
    '<h1>FIRULAIS SRL - Gestion IT</h1><p>Servidor SRV-WEB (192.168.10.10) en la sala de servidores.</p>' +
    '<p>Si ves esta pagina desde una PC de la Planta Baja, el ruteo entre VLANs, el DHCP y el DNS funcionan.</p>' +
    '<p>Sistema web del Trabajo Final 2026: http://firulais.local</p></body></html>';
}

// Revisa que cada PC haya recibido IP por DHCP; a las que no, les vuelve a pedir una.
function autochequeo(vuelta) {
  var ok = 0, faltan = [], detalle = [];
  for (var i = 0; i < BOCAS.length; i++) {
    var b = BOCAS[i];
    if (b.tipo !== 'pc') continue;
    var puerto = red.getDevice(b.eq).getPort('FastEthernet0');
    var ip = String(puerto.getIpAddress());
    if (ip.indexOf(subred(b.vlan)) === 0) { ok++; detalle.push(b.eq + ' ' + ip); }
    else { faltan.push(b.eq); if (vuelta === 1) { puerto.setDhcpClientFlag(false); puerto.setDhcpClientFlag(true); } }
  }
  log('Autochequeo DHCP (vuelta ' + vuelta + '): ' + ok + ' de 18 PCs con IP. ' + detalle.join(' | '));
  if (faltan.length && vuelta === 1) { setTimeout(function () { autochequeo(2); }, 20000); return; }
  nota(40, 720, 'Autochequeo DHCP: ' + ok + ' de 18 PCs con IP' + (faltan.length ? '\nSin IP: ' + faltan.join(', ') : ' (todas OK)'));
}

function construir() {
  lw = ipc.appWindow().getActiveWorkspace().getLogicalWorkspace();
  red = ipc.network();
  if (existe('SW-PB')) { log('La red de la Planta Baja ya existe: no se vuelve a crear.'); return; }

  // Núcleo (sala de servidores, 2da planta) y switch de la planta.
  var router = agregar(T_ROUTER, '2911', 'R-NUCLEO', 470, 70);
  var srv = agregar(T_SERVER, 'Server-PT', 'SRV-WEB', 760, 70);
  var sw = agregar(T_SWITCH, '2960-24TT', 'SW-PB', 470, 230);
  cable('R-NUCLEO', 'GigabitEthernet0/0', 'SW-PB', 'GigabitEthernet0/1');
  cable('R-NUCLEO', 'GigabitEthernet0/1', 'SRV-WEB', 'FastEthernet0');

  // Equipos agrupados por departamento.
  for (var f = 0; f < FILAS.length; f++) {
    var x = X0;
    for (var g = 0; g < FILAS[f].length; g++) {
      var v = vlanDe(FILAS[f][g]), xg = x;
      for (var p = 0; p < BOCAS.length; p++) {
        var b = BOCAS[p];
        if (b.vlan !== v.id) continue;
        var d = agregar(b.tipo === 'pc' ? T_PC : T_PRINTER, b.tipo === 'pc' ? 'PC-PT' : 'Printer-PT', b.eq, x, Y_FILA[f]);
        cable(b.eq, 'FastEthernet0', 'SW-PB', 'FastEthernet0/' + (p + 1));
        var puerto = d.getPort('FastEthernet0');
        if (b.tipo === 'pc') puerto.setDhcpClientFlag(true);
        else { puerto.setIpSubnetMask(subred(v.id) + '250', MASCARA); puerto.setDefaultGateway(subred(v.id) + '1'); puerto.setDnsServerIp(DNS); }
        x += PASO;
      }
      nota(xg, Y_FILA[f] - 60, v.titulo + '\nVLAN ' + v.id + ' · ' + subred(v.id) + '0/24');
      x += HUECO;
    }
  }

  // Servidor web y DNS.
  var ps = srv.getPort('FastEthernet0');
  ps.setIpSubnetMask(DNS, MASCARA); ps.setDefaultGateway('192.168.10.1'); ps.setDnsServerIp(DNS);
  try {
    var http = srv.getProcess('HttpServer'); http.setEnable(true); http.setPageContents('index.html', paginaWeb());
    var dns = srv.getProcess('DnsServer'); dns.setEnable(true);
    dns.addARecordToNameServerDb('firulais.local', DNS); dns.addARecordToNameServerDb('srv-web.firulais.local', DNS);
  } catch (e) { log('Servicios del servidor: ' + e); }

  // Configuración IOS.
  ios(router, configRouter());
  ios(sw, configSwitch());

  // Punto de acceso Wi-Fi (VLAN 28) en el puerto Fa0/23 y una tablet como cliente.
  var ap = agregar(T_ACCESS_POINT, 'AccessPoint-PT', 'AP-PB-01', 760, 230);
  var tab = agregar(T_TABLET, 'TabletPC-PT', 'TAB-PB-01', 900, 300);
  cable('AP-PB-01', 'Port 0', 'SW-PB', 'FastEthernet0/23');
  try { ap.getPort('Port 1').setSsid(SSID); tab.getPort('Wireless0').setSsid(SSID); } catch (e) { log('SSID a mano: ' + SSID + ' / WPA2-PSK ' + CLAVE_WIFI); }
  try { tab.getPort('Wireless0').setDhcpClientFlag(true); } catch (e) { /* se marca DHCP a mano */ }
  try { sw.setBannerMotd('#Acceso solo para personal de Sistemas - FIRULAIS SRL#'); router.setBannerMotd('#Acceso solo para personal de Sistemas - FIRULAIS SRL#'); } catch (e) { /* opcional */ }

  nota(40, 20, 'FIRULAIS SRL - Planta Baja (Trabajo Final 2026, punto 3)\n' +
    '22 bocas: 18 PC + 4 impresoras · switch en la escalera junto al baño de hombres\n' +
    'Una VLAN por departamento · R-NUCLEO: gateway .1 y DHCP · SRV-WEB 192.168.10.10 (HTTP y DNS)');
  nota(640, 230, 'SW-PB 2960-24TT · Gestión VLAN 99: 192.168.99.2\nFa0/1-22 bocas · Fa0/23 AP Wi-Fi (VLAN 28) · Fa0/24 reserva · Gi0/1 troncal');
  nota(760, 140, 'Sala de servidores · VLAN 10\n192.168.10.0/24 · firulais.local');

  log('Red creada. Esperando el DHCP para el autochequeo...');
  setTimeout(function () { autochequeo(1); }, 25000);
}

function main() { }
function cleanUp() { }

construir();
