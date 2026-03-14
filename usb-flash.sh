#!/bin/bash

CACHE_FILE="$HOME/.cache/usb-flash-versions.sh"
CACHE_FAST=172800
CACHE_SLOW=604800

declare -A ISO_URLS

fetch_latest_versions() {
  echo "Checking for latest versions..."

  local ubuntu_ver fedora_ver debian_ver kali_ver mint_ver rocky_ver alma_ver manjaro_ver popos_ver

  ubuntu_ver=$(/usr/bin/curl -sf "https://endoflife.date/api/ubuntu.json"      | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  fedora_ver=$(/usr/bin/curl -sf "https://endoflife.date/api/fedora.json"      | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  debian_ver=$(/usr/bin/curl -sf "https://endoflife.date/api/debian.json"      | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  kali_ver=$(/usr/bin/curl   -sf "https://endoflife.date/api/kali-linux.json"  | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  mint_ver=$(/usr/bin/curl   -sf "https://endoflife.date/api/linuxmint.json"   | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  rocky_ver=$(/usr/bin/curl  -sf "https://endoflife.date/api/rocky-linux.json" | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  alma_ver=$(/usr/bin/curl   -sf "https://endoflife.date/api/almalinux.json"   | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  manjaro_ver=$(/usr/bin/curl -sf "https://manjaro.org/download/" | /bin/grep -o 'manjaro-kde-[0-9.]*' | /usr/bin/head -1 | /bin/grep -o '[0-9.]*')
  popos_ver=$(/usr/bin/curl  -sf "https://pop.system76.com/release/current.json" | /bin/grep -o '"version":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)

  ubuntu_ver="${ubuntu_ver:-25.10}"
  fedora_ver="${fedora_ver:-43}"
  debian_ver="${debian_ver:-13}"
  kali_ver="${kali_ver:-2025.4}"
  mint_ver="${mint_ver:-22}"
  rocky_ver="${rocky_ver:-9.5}"
  alma_ver="${alma_ver:-9.5}"
  manjaro_ver="${manjaro_ver:-26.0}"
  popos_ver="${popos_ver:-22.04}"

  local fedora_major="${fedora_ver%%.*}"

  /bin/mkdir -p "$(/usr/bin/dirname "$CACHE_FILE")"
  cat > "$CACHE_FILE" <<EOF
CACHED_UBUNTU_VER="$ubuntu_ver"
CACHED_UBUNTU_URL="https://releases.ubuntu.com/${ubuntu_ver}/ubuntu-${ubuntu_ver}-desktop-amd64.iso"
CACHED_FEDORA_VER="$fedora_ver"
CACHED_FEDORA_URL="https://download.fedoraproject.org/pub/fedora/linux/releases/${fedora_major}/Workstation/x86_64/iso/Fedora-Workstation-Live-${fedora_major}-1.6.x86_64.iso"
CACHED_DEBIAN_VER="$debian_ver"
CACHED_DEBIAN_URL="https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-${debian_ver}.0-amd64-netinst.iso"
CACHED_KALI_VER="$kali_ver"
CACHED_KALI_URL="https://cdimage.kali.org/kali-${kali_ver}/kali-linux-${kali_ver}-installer-amd64.iso"
CACHED_MINT_VER="$mint_ver"
CACHED_MINT_URL="https://mirrors.edge.kernel.org/linuxmint/stable/${mint_ver}/linuxmint-${mint_ver}-cinnamon-64bit.iso"
CACHED_MANJARO_VER="$manjaro_ver"
CACHED_MANJARO_URL="https://download.manjaro.org/kde/${manjaro_ver}/manjaro-kde-${manjaro_ver}-linux618.iso"
CACHED_ROCKY_VER="$rocky_ver"
CACHED_ROCKY_URL="https://download.rockylinux.org/pub/rocky/${rocky_ver%%.*}/isos/x86_64/Rocky-${rocky_ver}-x86_64-dvd.iso"
CACHED_ALMA_VER="$alma_ver"
CACHED_ALMA_URL="https://repo.almalinux.org/almalinux/${alma_ver%%.*}/isos/x86_64/AlmaLinux-${alma_ver}-x86_64-dvd.iso"
CACHED_POPOS_VER="$popos_ver"
CACHED_POPOS_URL="https://iso.pop-os.org/${popos_ver}/amd64/intel/22/pop-os_${popos_ver}_amd64_intel_22.iso"
CACHED_FAST_AT="$(/bin/date +%s)"
CACHED_SLOW_AT="$(/bin/date +%s)"
EOF

  echo "Versions updated: Ubuntu $ubuntu_ver | Fedora $fedora_ver | Debian $debian_ver | Kali $kali_ver | Mint $mint_ver | Manjaro $manjaro_ver | Rocky $rocky_ver | Alma $alma_ver | Pop OS $popos_ver"
  echo ""
}

fetch_slow_versions() {
  if [ ! -f "$CACHE_FILE" ]; then
    fetch_latest_versions
    return
  fi

  source "$CACHE_FILE"

  local rocky_ver alma_ver popos_ver

  rocky_ver=$(/usr/bin/curl -sf "https://endoflife.date/api/rocky-linux.json"    | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  alma_ver=$(/usr/bin/curl  -sf "https://endoflife.date/api/almalinux.json"      | /bin/grep -o '"cycle":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)
  popos_ver=$(/usr/bin/curl -sf "https://pop.system76.com/release/current.json"  | /bin/grep -o '"version":"[^"]*"' | /usr/bin/head -1 | /usr/bin/cut -d'"' -f4)

  rocky_ver="${rocky_ver:-$CACHED_ROCKY_VER}"
  alma_ver="${alma_ver:-$CACHED_ALMA_VER}"
  popos_ver="${popos_ver:-$CACHED_POPOS_VER}"

  /bin/sed -i "s|CACHED_ROCKY_VER=.*|CACHED_ROCKY_VER=\"$rocky_ver\"|" "$CACHE_FILE"
  /bin/sed -i "s|CACHED_ROCKY_URL=.*|CACHED_ROCKY_URL=\"https://download.rockylinux.org/pub/rocky/${rocky_ver%%.*}/isos/x86_64/Rocky-${rocky_ver}-x86_64-dvd.iso\"|" "$CACHE_FILE"
  /bin/sed -i "s|CACHED_ALMA_VER=.*|CACHED_ALMA_VER=\"$alma_ver\"|" "$CACHE_FILE"
  /bin/sed -i "s|CACHED_ALMA_URL=.*|CACHED_ALMA_URL=\"https://repo.almalinux.org/almalinux/${alma_ver%%.*}/isos/x86_64/AlmaLinux-${alma_ver}-x86_64-dvd.iso\"|" "$CACHE_FILE"
  /bin/sed -i "s|CACHED_POPOS_VER=.*|CACHED_POPOS_VER=\"$popos_ver\"|" "$CACHE_FILE"
  /bin/sed -i "s|CACHED_POPOS_URL=.*|CACHED_POPOS_URL=\"https://iso.pop-os.org/${popos_ver}/amd64/intel/22/pop-os_${popos_ver}_amd64_intel_22.iso\"|" "$CACHE_FILE"
  /bin/sed -i "s|CACHED_SLOW_AT=.*|CACHED_SLOW_AT=\"$(/bin/date +%s)\"|" "$CACHE_FILE"
}

load_versions() {
  local now
  now=$(/bin/date +%s)

  if [ ! -f "$CACHE_FILE" ]; then
    fetch_latest_versions
    source "$CACHE_FILE"
    return
  fi

  source "$CACHE_FILE"

  local fast_age=$(( now - CACHED_FAST_AT ))
  local slow_age=$(( now - CACHED_SLOW_AT ))

  if [ "$fast_age" -ge "$CACHE_FAST" ]; then
    fetch_latest_versions
    source "$CACHE_FILE"
    return
  fi

  if [ "$slow_age" -ge "$CACHE_SLOW" ]; then
    echo "Checking for updates (Rocky, Alma, Pop OS)..."
    fetch_slow_versions
    source "$CACHE_FILE"
  fi
}

build_url_map() {
  ISO_URLS=(
    ["ubuntu"]="$CACHED_UBUNTU_URL"
    ["ubuntu ${CACHED_UBUNTU_VER}"]="$CACHED_UBUNTU_URL"
    ["debian"]="$CACHED_DEBIAN_URL"
    ["debian ${CACHED_DEBIAN_VER}"]="$CACHED_DEBIAN_URL"
    ["fedora"]="$CACHED_FEDORA_URL"
    ["fedora ${CACHED_FEDORA_VER}"]="$CACHED_FEDORA_URL"
    ["arch"]="https://geo.mirror.pkgbuild.com/iso/latest/archlinux-x86_64.iso"
    ["arch linux"]="https://geo.mirror.pkgbuild.com/iso/latest/archlinux-x86_64.iso"
    ["linux mint"]="$CACHED_MINT_URL"
    ["linux mint ${CACHED_MINT_VER}"]="$CACHED_MINT_URL"
    ["kali"]="$CACHED_KALI_URL"
    ["kali linux"]="$CACHED_KALI_URL"
    ["pop os"]="$CACHED_POPOS_URL"
    ["manjaro"]="$CACHED_MANJARO_URL"
    ["opensuse"]="https://download.opensuse.org/tumbleweed/iso/openSUSE-Tumbleweed-DVD-x86_64-Current.iso"
    ["opensuse tumbleweed"]="https://download.opensuse.org/tumbleweed/iso/openSUSE-Tumbleweed-DVD-x86_64-Current.iso"
    ["rocky linux"]="$CACHED_ROCKY_URL"
    ["almalinux"]="$CACHED_ALMA_URL"
    ["windows 11"]="https://www.microsoft.com/en-us/software-download/windows11"
    ["windows 10"]="https://www.microsoft.com/en-us/software-download/windows10ISO"
  )
}

list_available() {
  echo "Supported systems:"
  echo "  ubuntu        ($CACHED_UBUNTU_VER)"
  echo "  debian        ($CACHED_DEBIAN_VER)"
  echo "  fedora        ($CACHED_FEDORA_VER)"
  echo "  arch linux    (rolling)"
  echo "  linux mint    ($CACHED_MINT_VER)"
  echo "  kali linux    ($CACHED_KALI_VER)"
  echo "  pop os        ($CACHED_POPOS_VER)"
  echo "  manjaro       ($CACHED_MANJARO_VER)"
  echo "  opensuse      (Tumbleweed rolling)"
  echo "  rocky linux   ($CACHED_ROCKY_VER)"
  echo "  almalinux     ($CACHED_ALMA_VER)"
  echo "  windows 10 / windows 11  (* manual download required)"
  echo ""
}

check_deps() {
  local missing=()
  for cmd in /bin/lsblk /bin/dd /usr/bin/wget /usr/bin/curl; do
    if [ ! -x "$cmd" ]; then
      missing+=("$cmd")
    fi
  done
  if [ ${#missing[@]} -ne 0 ]; then
    echo "ERROR: Missing required tools: ${missing[*]}"
    echo "Install them with: sudo apt install lsblk wget curl"
    exit 1
  fi
}

pick_usb() {
  echo "Connected block devices:"
  echo ""
  /bin/lsblk -o NAME,SIZE,TYPE,TRAN,VENDOR,MODEL | /bin/grep -v "^loop"
  echo ""
  echo "Enter the USB device name (e.g. sdb, sdc) -- without /dev/:"
  read -r -p "> " USB_DEV
  USB_DEV="/dev/${USB_DEV}"

  if [ ! -b "$USB_DEV" ]; then
    echo "ERROR: Device $USB_DEV does not exist."
    exit 1
  fi

  ROOT_DEV=$(/bin/df / | /usr/bin/tail -1 | /usr/bin/awk '{print $1}' | /bin/sed 's/[0-9]*$//')
  if [ "$USB_DEV" = "$ROOT_DEV" ]; then
    echo "ERROR: $USB_DEV is your system drive. Aborting."
    exit 1
  fi

  USB_SIZE=$(/bin/lsblk -dn -o SIZE "$USB_DEV")
  echo "Selected: $USB_DEV ($USB_SIZE)"
  echo ""
  echo "WARNING: All data on $USB_DEV will be permanently erased."
  read -r -p "Type 'yes' to continue: " CONFIRM
  if [ "$CONFIRM" != "yes" ]; then
    echo "Aborted."
    exit 0
  fi
}

find_or_download_iso() {
  echo ""
  list_available
  echo "Enter the system name (e.g. 'ubuntu', 'fedora', 'kali'):"
  read -r -p "> " USER_INPUT

  INPUT_LOWER=$(echo "$USER_INPUT" | tr '[:upper:]' '[:lower:]')
  URL="${ISO_URLS[$INPUT_LOWER]}"

  if [ -z "$URL" ]; then
    echo "'$USER_INPUT' was not found in the list."
    echo "Enter a direct URL to the ISO file (or press Enter to exit):"
    read -r -p "> " URL
    if [ -z "$URL" ]; then
      echo "Aborted."
      exit 0
    fi
  fi

  if [[ "$INPUT_LOWER" == windows* ]]; then
    echo "Windows ISOs must be downloaded manually from Microsoft:"
    echo "$URL"
    echo ""
    echo "Once downloaded, enter the full path to the ISO file:"
    read -r -p "> " ISO_PATH
    if [ ! -f "$ISO_PATH" ]; then
      echo "ERROR: File not found: $ISO_PATH"
      exit 1
    fi
    return
  fi

  ISO_NAME=$(basename "$URL")
  DOWNLOAD_DIR="$HOME/Downloads"
  /bin/mkdir -p "$DOWNLOAD_DIR"
  ISO_PATH="$DOWNLOAD_DIR/$ISO_NAME"

  if [ -f "$ISO_PATH" ]; then
    echo "Found existing file: $ISO_PATH"
    read -r -p "Use this file? (yes/no): " USE_LOCAL
    if [ "$USE_LOCAL" = "yes" ]; then
      return
    fi
  fi

  echo ""
  echo "Downloading: $ISO_NAME"
  echo "Source: $URL"
  echo ""
  /usr/bin/wget --show-progress -O "$ISO_PATH" "$URL"

  if [ $? -ne 0 ]; then
    echo "ERROR: Download failed."
    /bin/rm -f "$ISO_PATH"
    exit 1
  fi

  echo "Download complete: $ISO_PATH"
}

flash_usb() {
  echo ""
  echo "Writing $ISO_PATH to $USB_DEV ..."
  echo "This may take several minutes. Do not remove the drive."
  echo ""

  for part in "${USB_DEV}"*[0-9]; do
    if /bin/grep -q "$part" /proc/mounts 2>/dev/null; then
      echo "Unmounting $part ..."
      sudo /bin/umount "$part" 2>/dev/null
    fi
  done

  sudo /bin/dd if="$ISO_PATH" of="$USB_DEV" bs=4M status=progress conv=fsync

  if [ $? -eq 0 ]; then
    echo ""
    echo "Done. The drive is bootable."
  else
    echo "ERROR: Write failed."
    exit 1
  fi
}

check_deps
load_versions
build_url_map

if [ "$EUID" -ne 0 ]; then
  echo "Note: dd requires sudo. You will be prompted for your password."
  echo ""
fi

pick_usb
find_or_download_iso
flash_usb
