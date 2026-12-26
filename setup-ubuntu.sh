#!/bin/bash
# Adds Windows program support and low-memory tuning to a normal Ubuntu 26.04 or 26.10.
#   bash setup-ubuntu.sh          Safe to run again.
#   bash setup-ubuntu.sh --undo   Removes what it added (keeps ~/.wine).
set -euo pipefail
MONO=10.4.1 GECKO=2.47.4
say(){ printf '\n\033[1m%s\033[0m\n' "$*"; }
die(){ echo "$*" >&2; exit 1; }
[ "$(id -u)" != 0 ] || die "Run this as your normal user, without sudo."
. /etc/os-release
case "${VERSION_CODENAME:-}" in resolute|stonking) ;; *) die "This script is for Ubuntu 26.04 or 26.10. This is ${PRETTY_NAME:-unknown}.";; esac
[ "$(dpkg --print-architecture)" = amd64 ] || die "This needs a 64-bit Intel or AMD computer."
sudo -v
apt_get(){ sudo env DEBIAN_FRONTEND=noninteractive apt-get "$@"; }
STATE=/var/lib/setup-ubuntu   # what this script added, so --undo removes only that
installed(){ [[ $(dpkg-query -W -f='${Status}' "$1" 2>/dev/null) = *" installed" ]]; }
add(){ # add [apt options] package... : installs, and records the ones that are new
  local a new=(); for a in "$@"; do [[ $a = -* ]] || installed "$a" || new+=("$a"); done
  [ ${#new[@]} = 0 ] || printf '%s\n' "${new[@]}" | sudo tee -a $STATE/packages >/dev/null
  apt_get install -y -q "$@"
}
own(){ # own MODE FILE : like put, but leaves a file alone if someone else made it, and records it for --undo
  if [ -e "$2" ] && ! grep -qxF "$2" $STATE/files 2>/dev/null; then echo "$2 already exists, leaving it alone."; cat >/dev/null; return; fi
  grep -qxF "$2" $STATE/files 2>/dev/null || echo "$2" | sudo tee -a $STATE/files >/dev/null
  put "$1" "$2"
}
put(){ sudo mkdir -p "$(dirname "$2")"; sudo tee "$2" >/dev/null; sudo chmod "$1" "$2"; }

if [ "${1:-}" = --undo ]; then
  # Finish or clear anything a crash or power cut left half-installed, otherwise apt stays broken
  sudo dpkg --configure -a || true
  pk=(); for p in $(sort -u $STATE/packages 2>/dev/null); do
    case "$(dpkg-query -W -f='${Status}' "$p" 2>/dev/null || true)" in
      *" installed") pk+=("$p");;
      ""|*" not-installed"|*" config-files") ;;
      *) sudo dpkg --purge --force-remove-reinstreq --force-depends "$p";;
    esac
  done
  apt_get install -y -q -f
  sudo rm -f /etc/apt/apt.conf.d/91trim-wine
  [ ${#pk[@]} = 0 ] || apt_get purge -y "${pk[@]}"
  sudo rm -rf /etc/apt/sources.list.d/winehq.list /etc/apt/keyrings/winehq.gpg \
    /usr/local/bin/run-windows-program /usr/local/sbin/trim-wine /usr/local/share/applications/run-windows-program.desktop \
    /etc/systemd/journald.conf.d/size.conf /var/lib/wine-trimmed \
    /usr/share/wine/mono/wine-mono-$MONO /usr/share/wine/gecko/wine-gecko-$GECKO-x86 /usr/share/wine/gecko/wine-gecko-$GECKO-x86_64
  grub=
  if [ -e $STATE/files ]; then
    while IFS= read -r f; do case "$f" in /etc/default/grub.d/*) grub=1;; esac; sudo rm -f "$f"; done <$STATE/files
  fi
  if [ -n "$grub" ] && command -v update-grub >/dev/null; then sudo update-grub; fi
  [ ! -e $STATE/crash-tool ] || echo "The crash report tool stays removed. To get it back: sudo apt install kdump-tools"
  [ ! -e $STATE/zram ] || sudo rm -f /etc/systemd/zram-generator.conf /etc/sysctl.d/60-low-memory.conf
  sudo rm -rf $STATE
  gsettings reset org.gnome.desktop.interface enable-animations 2>/dev/null || true
  say "Undone. Restart to finish."; exit 0
fi

say "1/4 Installing Wine (runs Windows programs)"
sudo mkdir -p $STATE
sudo dpkg --configure -a || true   # recovers from an earlier run that was cut off
apt_get update -q
apt_get install -y -q curl gpg xz-utils binutils
sudo mkdir -p /etc/apt/keyrings
key=$(mktemp); curl -fsSL --retry 3 https://dl.winehq.org/wine-builds/winehq.key | gpg --dearmor >"$key"
[[ $(gpg --show-keys --with-colons "$key") = *:D43F640145369C51D786DDEA76F1A20FF987672F:* ]] || die "WineHQ's signing key is not the expected one. Stopping."
sudo install -m 644 "$key" /etc/apt/keyrings/winehq.gpg; rm -f "$key"
echo "deb [signed-by=/etc/apt/keyrings/winehq.gpg arch=amd64] https://dl.winehq.org/wine-builds/ubuntu $VERSION_CODENAME main" | put 644 /etc/apt/sources.list.d/winehq.list
# WineHQ's files carry ~800 MB of debug symbols that would be copied into every home folder
put 755 /usr/local/sbin/trim-wine <<'T'
#!/bin/sh
d=/opt/wine-stable/lib/wine; stamp=/var/lib/wine-trimmed
v=$(dpkg-query -W -f='${Version}' wine-stable 2>/dev/null) || exit 0
[ -n "$v" ] && [ "$(cat "$stamp" 2>/dev/null)" != "$v" ] || exit 0
command -v strip >/dev/null || exit 0
find "$d"/*-windows -type f \( -name '*.dll' -o -name '*.exe' -o -name '*.drv' -o -name '*.sys' -o -name '*.ocx' \
  -o -name '*.cpl' -o -name '*.acm' -o -name '*.ax' -o -name '*.tlb' \) -print0 |
  xargs -0 -P"$(nproc)" -n20 strip --strip-debug -p
rm -f "$d"/*/*.a
echo "$v" >"$stamp"
T
echo 'DPkg::Post-Invoke { "[ ! -x /usr/local/sbin/trim-wine ] || /usr/local/sbin/trim-wine || true"; };' | put 644 /etc/apt/apt.conf.d/91trim-wine
apt_get update -q
# Swapping Ubuntu's own Wine for WineHQ's in one go leaves /usr/bin/wine missing, so remove it in between (keeps ~/.wine)
add --install-recommends wine-stable
had_devel=; if installed wine-devel; then had_devel=1; fi
old=(); for p in wine wine64 wine32 wine-common libwine; do if installed "$p"; then old+=("$p"); fi; done
[ ${#old[@]} = 0 ] || { echo "Replacing Ubuntu's version of Wine."; apt_get remove -y -q "${old[@]}"; }
add --install-recommends winehq-stable
# apt may bring in the development version to stand in for the one just removed
if [ -z "$had_devel" ] && installed wine-devel; then apt_get purge -y -q wine-devel; fi
add --no-install-recommends winetricks cabextract

say "2/4 Adding .NET and web support for Windows programs"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
b=https://dl.winehq.org/wine; pids=()
get(){ curl -fsSL --retry 3 -o "$tmp/${1##*/}" "$b/$1"; }
if [ ! -e $STATE/web-support-$MONO-$GECKO ]; then
  get "wine-mono/$MONO/wine-mono-$MONO-x86.tar.xz" & pids+=($!)
  get "wine-gecko/$GECKO/wine-gecko-$GECKO-x86.tar.xz" & pids+=($!)
  get "wine-gecko/$GECKO/wine-gecko-$GECKO-x86_64.tar.xz" & pids+=($!)
  for p in "${pids[@]}"; do wait "$p"; done
  (cd "$tmp" && sha256sum -c --quiet) <<S
2cfc8d5c948602e21eff8a78613e1826f2d033df9672cace87fed56e8310afb6  wine-gecko-$GECKO-x86.tar.xz
fd88fc7e537d058d7a8abf0c1ebc90c574892a466de86706a26d254710a82814  wine-gecko-$GECKO-x86_64.tar.xz
a16606ef0724202e6a6848ece6e0cbba64d11e2f11aefe744af1d93c6d9f99bb  wine-mono-$MONO-x86.tar.xz
S
  sudo mkdir -p /usr/share/wine/mono /usr/share/wine/gecko
  sudo tar -C /usr/share/wine/mono --no-same-owner -xf "$tmp/wine-mono-$MONO-x86.tar.xz"
  for a in x86 x86_64; do sudo tar -C /usr/share/wine/gecko --no-same-owner -xf "$tmp/wine-gecko-$GECKO-$a.tar.xz"; done
  sudo touch $STATE/web-support-$MONO-$GECKO
fi
put 755 /usr/local/bin/run-windows-program <<'R'
#!/bin/bash
# Opens a Windows program (.exe, .msi, .bat, .lnk) with Wine
export WINEDEBUG="${WINEDEBUG:--all}"
if [ ! -e "${WINEPREFIX:-$HOME/.wine}/system.reg" ]; then
  notify-send -i wine "Setting up Windows support" "This happens once and can take a minute." 2>/dev/null
  wineboot --init >/dev/null 2>&1; wineserver -w
fi
[ $# -gt 0 ] || exec winecfg
file=$(realpath "$1"); shift
[ -e "$file" ] || { echo "Cannot find: $file" >&2; exit 1; }
cd "$(dirname "$file")" || exit 1
case "${file,,}" in
  *.msi) exec wine msiexec /i "$(winepath -w "$file")" "$@";;
  *.exe) exec wine "$file" "$@";;
  *)     exec wine start /wait /unix "$file" "$@";;
esac
R
types="application/x-ms-dos-executable application/x-msdos-program application/x-msdownload application/vnd.microsoft.portable-executable application/x-dosexec application/x-msi application/x-ms-shortcut application/x-bat"
put 644 /usr/local/share/applications/run-windows-program.desktop <<D
[Desktop Entry]
Type=Application
Name=Run Windows Program
Exec=run-windows-program %f
Icon=wine
NoDisplay=true
MimeType=$(echo "$types" | tr ' ' ';');
D
sudo update-desktop-database -q /usr/local/share/applications 2>/dev/null || true
mkdir -p "$HOME/.config"
if command -v xdg-mime >/dev/null; then for t in $types; do xdg-mime default run-windows-program.desktop "$t"; done; fi

say "3/4 Tuning for low memory"
if [ -e /etc/systemd/zram-generator.conf ] || [[ $(swapon --show=NAME --noheadings 2>/dev/null) = *zram* ]]; then
  echo "Compressed swap is already set up, leaving it alone."
else
  add systemd-zram-generator
  sudo touch $STATE/zram
  printf '# Compressed swap in RAM\n[zram0]\nzram-size = min(ram, 8192)\ncompression-algorithm = zstd\nswap-priority = 100\n' | put 644 /etc/systemd/zram-generator.conf
  printf 'vm.swappiness = 150\nvm.page-cluster = 0\n' | put 644 /etc/sysctl.d/60-low-memory.conf
fi
printf '[Journal]\nSystemMaxUse=64M\n' | put 644 /etc/systemd/journald.conf.d/size.conf
gsettings set org.gnome.desktop.interface enable-animations false 2>/dev/null || true
# kdump-tools sets memory aside for crash reports (512 MB on an 8 GB computer). Skip it if anything else would go too.
if installed kdump-tools; then
  others=$(apt-get -s purge kdump-tools | awk '/^(Remv|Purg)/{print $2}' | grep -vxE 'kdump-tools|linux-crashdump|kexec-tools|makedumpfile' || true)
  if [ -z "$others" ]; then apt_get purge -y -q kdump-tools; sudo touch $STATE/crash-tool
  else echo "Keeping kdump-tools, because removing it would also remove: ${others//$'\n'/ }"; fi
fi

say "4/4 Checking for a T2 Mac"
model=$(cat /sys/class/dmi/id/product_name 2>/dev/null || true)
case "$model" in
  MacBookAir8,[12]|MacBookAir9,1|MacBookPro15,[1-4]|MacBookPro16,[1-4])
    if apt-cache show t2-dsp >/dev/null 2>&1; then
      add t2-dsp t2fanrd libpipewire-0.3-modules-extra libspa-0.2-modules-extra
    else echo "The t2linux repository is missing, so speaker tuning was skipped. Install Ubuntu from the T2 image."; fi
    # Lets browsers and players use the Intel graphics chip to decode video
    add intel-media-va-driver
    # Newer T2 kernels renamed the sound driver, so t2-dsp's own rule no longer matches and the tuning never loads.
    # Only this model has been checked. The others need their own id from t2-dsp's 89-t2-dsp.rules.
    if [ "$model" = MacBookAir8,1 ]; then
      echo 'ACTION=="add", SUBSYSTEM=="sound", KERNEL=="card[0-9]*", DRIVERS=="t2bce_audio", ATTR{[dmi/id]product_name}=="MacBookAir8,1", ATTR{id}="t2-8_1"' |
        own 644 /etc/udev/rules.d/89-t2-dsp-t2bce.rules
    fi
    # The keyboard light is recreated on wake, but UPower keeps using the old one until it restarts
    own 755 /usr/lib/systemd/system-sleep/kbd-backlight-upower <<'K'
#!/bin/sh
state=/run/kbd-backlight-upower
led() {
    for d in /sys/class/leds/*kbd_backlight; do
        [ -e "$d" ] && readlink -f "$d" && return
    done
}
case "$1" in
pre) led >"$state" ;;
post)
    [ -s "$state" ] || exit 0
    old=$(cat "$state"); rm -f "$state"
    i=0
    while [ $i -lt 20 ]; do
        new=$(led)
        if [ -n "$new" ] && [ "$new" != "$old" ]; then
            timeout 5 systemctl try-restart upower.service
            break
        fi
        sleep 0.1; i=$((i + 1))
    done ;;
esac
exit 0
K
    # Shows the startup animation. The start menu's own settings are left alone, so the older kernel stays easy to pick.
    if command -v update-grub >/dev/null; then
      own 644 /etc/default/grub.d/60-startup-animation.cfg <<'G'
case " $GRUB_CMDLINE_LINUX_DEFAULT " in
  *" splash "*) ;;
  *) GRUB_CMDLINE_LINUX_DEFAULT="quiet splash $GRUB_CMDLINE_LINUX_DEFAULT" ;;
esac
G
      sudo update-grub
    fi;;
  *) echo "Not a T2 MacBook, nothing to add.";;
esac
say "Done. Restart, then double-click any .exe or .msi file."
