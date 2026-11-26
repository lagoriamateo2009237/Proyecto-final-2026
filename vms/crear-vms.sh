#!/usr/bin/env bash
# Crea las VMs del Trabajo Final FIRULAIS en VirtualBox.
# Uso:
#   ./crear-vms.sh                 -> crea todas las VMs
#   ./crear-vms.sh iso SRV-DC01 ~/isos/Win2022.iso
#   ./crear-vms.sh disco SRV-DC01  -> arranca desde el disco (post instalación)
#   ./crear-vms.sh listar
set -euo pipefail

BASE="${BASE:-$HOME/VirtualBox VMs/FIRULAIS}"
LAN="firulais-lan"
SATA="SATA"
IDE="IDE"

crear_vm() {
  local nombre="$1" so="$2" ram="$3" cpus="$4" discos="$5"

  if VBoxManage showvminfo "$nombre" >/dev/null 2>&1; then
    echo "== $nombre ya existe, se omite"
    return 0
  fi

  case "$so" in
    Windows*) local graf="vboxsvga" vram=64 nic="82540EM" ;;
    *)        local graf="vmsvga"   vram=32 nic="virtio"   ;;
  esac

  echo "== Creando $nombre ($so)"
  VBoxManage createvm --name "$nombre" --ostype "$so" --basefolder "$BASE" --register >/dev/null

  VBoxManage modifyvm "$nombre" \
    --memory "$ram" --cpus "$cpus" --vram "$vram" --ioapic on \
    --graphicscontroller "$graf" \
    --clipboard-mode bidirectional --draganddrop hosttoguest \
    --boot1 dvd --boot2 disk --boot3 none --boot4 none \
    --audio-enabled off --usb off \
    --nic1 intnet --intnet1 "$LAN" --nictype1 "$nic" \
    --nic2 nat --nictype2 "$nic" --natdnshostresolver2 on

  VBoxManage storagectl "$nombre" --name "$SATA" --add sata --controller IntelAhci --portcount 6 --bootable on
  VBoxManage storagectl "$nombre" --name "$IDE" --add ide

  local i=0
  for gb in $discos; do
    local file="$BASE/$nombre/$nombre-d$i.vdi"
    VBoxManage createmedium disk --filename "$file" --size $((gb * 1024)) --variant Standard >/dev/null
    VBoxManage storageattach "$nombre" --storagectl "$SATA" --port $i --device 0 --type hdd --medium "$file"
    echo "   disco $i: ${gb}GB"
    i=$((i + 1))
  done

  VBoxManage storageattach "$nombre" --storagectl "$IDE" --port 0 --device 0 --type dvddrive --medium emptydrive

  # pfSense: placa 1 = WAN (NAT), placa 2 = LAN (red interna)
  if [ "$nombre" = "SRV-FW" ]; then
    VBoxManage modifyvm "$nombre" --nic1 nat --nic2 intnet --intnet2 "$LAN"
    echo "   red: nic1=NAT(WAN) nic2=intnet:$LAN(LAN)"
  else
    echo "   red: nic1=intnet:$LAN nic2=NAT"
  fi
}

case "${1:-crear}" in
  crear)
    mkdir -p "$BASE"
    #      nombre        ostype             RAM   vCPU  discos(GB)
    crear_vm "SRV-DC01"  "Windows2022_64"   3072  2  "40 20"
    crear_vm "SRV-DC02"  "Windows2022_64"   3072  2  "40 20"
    crear_vm "CLI-W10"   "Windows10_64"     3072  2  "40"
    crear_vm "SRV-STG"   "Ubuntu24_LTS_64"  1024  1  "20 40"
    crear_vm "SRV-DB01"  "Ubuntu24_LTS_64"  2048  2  "25"
    crear_vm "SRV-DB02"  "Ubuntu24_LTS_64"  2048  2  "25"
    crear_vm "SRV-WEB"   "Ubuntu24_LTS_64"  1536  2  "25"
    crear_vm "SRV-FTP"   "Ubuntu24_LTS_64"  1024  1  "20"
    crear_vm "SRV-SMB"   "RedHat9_64"       2048  2  "25"
    crear_vm "SRV-MAIL"  "RedHat9_64"       2048  2  "25"
    crear_vm "SRV-VOIP"  "Debian12_64"      2048  2  "20"
    crear_vm "SRV-AI"    "Ubuntu24_LTS_64"  6144  4  "40"
    crear_vm "SRV-FW"    "FreeBSD_64"       1024  2  "10"
    echo
    echo "Listo. Siguiente paso: montar la ISO de cada VM con:"
    echo "  $0 iso SRV-DC01 /ruta/a/la/iso"
    ;;
  iso)
    [ $# -eq 3 ] || { echo "Uso: $0 iso NOMBRE /ruta/iso"; exit 1; }
    VBoxManage storageattach "$2" --storagectl "$IDE" --port 0 --device 0 \
      --type dvddrive --medium "$3"
    echo "ISO montada en $2"
    ;;
  disco)
    [ $# -eq 2 ] || { echo "Uso: $0 disco NOMBRE"; exit 1; }
    VBoxManage modifyvm "$2" --boot1 disk --boot2 dvd --boot3 none --boot4 none
    echo "$2 ahora arranca del disco"
    ;;
  listar)
    VBoxManage list vms | grep -E "SRV-|CLI-" || true
    ;;
  *)
    echo "Uso: $0 [crear|iso|disco|listar]"; exit 1
    ;;
esac
