#!/bin/bash
# stg-setup.sh - SRV-STG: red definitiva + SSH + iSCSI target (punto 9)
# Ejecutar como: sudo bash /mnt/stg-setup.sh

set -e
INT_IF="enp0s3"   # NIC1 = red interna firulais-lan
NAT_IF="enp0s8"   # NIC2 = NAT (internet)

echo "=== 1. Netplan: 192.168.10.12/24 en $INT_IF, DHCP en $NAT_IF ==="
cat > /etc/netplan/50-cloud-init.yaml <<EOF
network:
  version: 2
  ethernets:
    $INT_IF:
      dhcp4: false
      addresses: [192.168.10.12/24]
      nameservers:
        addresses: [192.168.10.10, 8.8.8.8]
    $NAT_IF:
      dhcp4: true
      dhcp4-overrides:
        route-metric: 100
      dhcp6: true
      dhcp6-overrides:
        route-metric: 100
EOF
chmod 600 /etc/netplan/50-cloud-init.yaml
cat /etc/netplan/50-cloud-init.yaml
netplan apply

echo "=== 2. Verificacion de red ==="
ip -4 a show "$INT_IF"
ping -c 2 192.168.10.10

echo "=== 3. SSH + targetcli ==="
apt-get update -qq
if ! apt-cache show targetcli-fb >/dev/null 2>&1; then
    echo "Activando repositorio universe..."
    sed -i 's/^Components: .*/Components: main restricted universe multiverse/' \
        /etc/apt/sources.list.d/ubuntu.sources 2>/dev/null \
        || sed -i 's/^deb .*universe//; s/^deb /\n&/' /etc/apt/sources.list 2>/dev/null \
        || add-apt-repository -y universe
    apt-get update -qq
fi
apt-get install -y openssh-server targetcli-fb lsscsi
systemctl enable --now ssh

echo "=== 4. iSCSI target sobre el disco de 40 GB ==="
DISK=$(lsblk -dn -o NAME,SIZE -b | awk '$2 >= 40000000000 && $1 ~ /sd|vd/ {print "/dev/"$1; exit}')
echo "Disco de datos: $DISK"
systemctl enable --now targetclid
targetcli /backstores/block create disk1 "$DISK" || true
targetcli /iscsi create iqn.2026-11.local.firulais:stg || true
targetcli /iscsi/iqn.2026-11.local.firulais:stg/tpg1/luns create /backstores/block/disk1 || true
targetcli /iscsi/iqn.2026-11.local.firulais:stg/tpg1 set attribute \
  demo_mode_write_protect=0 generate_node_acls=1 cache_dynamic_acls=1

echo "=== 5. Verificacion final ==="
ip -4 a show "$INT_IF"
ss -tlnp | grep 3260 || echo "OJO: puerto 3260 no escuchando"
targetcli ls

echo ""
echo "Listo. IP: 192.168.10.12 - target iqn.2026-11.local.firulais:stg con LUN disk1"
