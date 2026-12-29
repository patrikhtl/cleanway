#!/bin/bash
# Echter Durchlauf mit dem Paketmanager der Distro: installiert "tree" und entfernt es mit cleanway.
# Nur in einem Container oder einer VM als root starten!
set -u
case "$(. /etc/os-release; echo " $ID ${ID_LIKE:-} ")" in
  *" arch "*)               pacman -S --noconfirm --needed tree ;;
  *" debian "*|*" ubuntu "*) apt-get install -y tree ;;
  *" fedora "*)             dnf install -y tree ;;
  *suse*)                   zypper -n install tree ;;
  *" void "*)               xbps-install -y tree ;;
  *" alpine "*)             apk add tree ;;
esac >/dev/null || { echo "tree liess sich nicht installieren"; exit 1; }
id tester >/dev/null 2>&1 || useradd -m tester 2>/dev/null || adduser -D tester
mkdir -p /etc/sudoers.d; echo "tester ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/tester; chmod 440 /etc/sudoers.d/tester
install -m 755 "$(dirname "$0")/../cleanway" /usr/local/bin/cleanway
H=$(mktemp -d /home/tester/real.XXXXXX); mkdir -p "$H/.config/tree" /var/lib/tree /opt/tree; chown -R tester "$H"
command -v tree >/dev/null || { echo "FEHLT tree ist gar nicht da"; exit 1; }
cat >/tmp/real.exp <<X
set timeout 180
spawn sudo -u tester env HOME=$H CLEANWAY_LANG=en LC_ALL=C /usr/local/bin/cleanway tree
expect {
  -re {Uninstall now\? \[y/N\] $}   { send "y\r"; exp_continue }
  -re {Which ones should go.*none\) $} { send "a\r"; exp_continue }
  -re {Move to trash\? \[y/N\] $}   { send "y\r"; exp_continue }
  -re {as root\? \[y/N\] $}         { send "y\r"; exp_continue }
  -re {\[[Yy]/[Nn][^\]]*\][^\n]*: ?$|\[[Yy]/[Nn]\] ?$} { send "y\r"; exp_continue }
  timeout { exit 1 }
  eof
}
X
expect /tmp/real.exp; hash -r; bad=0
pruef(){ if eval "$2"; then echo "ok    $1"; else echo "FEHLT $1"; bad=1; fi; }
echo; pruef "Paket deinstalliert" '! command -v tree >/dev/null'
pruef "Home-Rest weg" '[ ! -e $H/.config/tree ]'
pruef "System-Reste weg" '[ ! -e /var/lib/tree ] && [ ! -e /opt/tree ]'
pruef "im System-Papierkorb" 'ls -d /var/cleanway-trash/*/opt/tree >/dev/null'
O=$(sudo -u tester env HOME="$H" CLEANWAY_LANG=en /usr/local/bin/cleanway --dry-run --orphans 2>&1); echo "$O" | tail -n 25
pruef "--orphans laeuft durch" 'grep -qE "Dry run|No orphaned" <<<"$O"'
exit $bad
