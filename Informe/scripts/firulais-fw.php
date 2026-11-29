<?php
/*
 * SRV-FW (FIRULAIS) - configuración de prueba de pfSense 2.7.2 aplicada por consola/SSH.
 * Uso: php /root/firulais-fw.php
 *  - Nombre del equipo: srv-fw.firulais.local
 *  - Regla de bloqueo en LAN (con registro): ping desde la LAN a 1.1.1.1
 *  - NAT port forward: WAN:2222/tcp -> 192.168.30.100:22 (SSH del cliente LAN), con regla asociada
 *  - Panel web (443/tcp) accesible desde la red WAN (solo laboratorio)
 */
require_once("config.inc");
require_once("filter.inc");
require_once("system.inc");
require_once("util.inc");

$config['system']['hostname'] = 'srv-fw';
$config['system']['domain'] = 'firulais.local';

$t = (int)(microtime(true) * 1000);

$bloqueo = array(
	'type' => 'block',
	'interface' => 'lan',
	'ipprotocol' => 'inet',
	'protocol' => 'icmp',
	'icmptype' => 'any',
	'source' => array('network' => 'lan'),
	'destination' => array('address' => '1.1.1.1'),
	'descr' => 'PRUEBA: bloquear ping de la LAN a 1.1.1.1',
	'log' => '',
	'tracker' => $t + 1,
);

$panel = array(
	'type' => 'pass',
	'interface' => 'wan',
	'ipprotocol' => 'inet',
	'protocol' => 'tcp',
	'source' => array('network' => 'wan'),
	'destination' => array('network' => 'wanip', 'port' => '443'),
	'descr' => 'Panel web desde la red WAN (laboratorio)',
	'tracker' => $t + 2,
);

if (!is_array($config['filter']['rule'])) {
	$config['filter']['rule'] = array();
}
// Quitar versiones anteriores de estas reglas (el script se puede correr de nuevo)
$config['filter']['rule'] = array_values(array_filter($config['filter']['rule'], function ($r) {
	return !in_array($r['descr'] ?? '', array('PRUEBA: bloquear ping de la LAN a 1.1.1.1',
		'Panel web desde la red WAN (laboratorio)'));
}));
// Las reglas se evalúan de arriba hacia abajo: el bloqueo va antes que "permitir LAN a cualquier destino"
array_unshift($config['filter']['rule'], $bloqueo, $panel);

$reenvio = array(
	'interface' => 'wan',
	'ipprotocol' => 'inet',
	'protocol' => 'tcp',
	'source' => array('any' => ''),
	'destination' => array('network' => 'wanip', 'port' => '2222'),
	'target' => '192.168.30.100',
	'local-port' => '22',
	'descr' => 'SSH al cliente LAN 192.168.30.100 (prueba)',
	'associated-rule-id' => 'pass',
);
if (!is_array($config['nat']['rule'])) {
	$config['nat']['rule'] = array();
}
$config['nat']['rule'] = array_values(array_filter($config['nat']['rule'], function ($r) {
	return ($r['descr'] ?? '') !== 'SSH al cliente LAN 192.168.30.100 (prueba)';
}));
$config['nat']['rule'][] = $reenvio;

write_config('FIRULAIS: reglas de prueba (bloqueo ICMP, reenvio SSH, panel WAN)');
system_hostname_configure();
system_hosts_generate();
filter_configure_sync();
echo "FW-CONFIG-OK\n";
