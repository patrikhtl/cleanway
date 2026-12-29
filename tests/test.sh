#!/bin/bash
# Testet cleanway im Wegwerf-System (als root starten, Testbenutzer: tester)
S=/usr/local/bin/cleanway; L=de
id tester >/dev/null 2>&1 || useradd -m tester 2>/dev/null || adduser -D tester
mkdir -p /etc/sudoers.d /etc/systemd/system/multi-user.target.wants; echo "tester ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/tester; chmod 440 /etc/sudoers.d/tester
install -m 755 "$(dirname "$0")/../cleanway" $S
 ok=0; bad=0
t(){ if eval "$2"; then ok=$((ok+1)); echo "ok    $1"; else bad=$((bad+1)); echo "FEHLT $1"; echo "$O" | head -40 | sed 's/^/      | /'; fi; }
F=$(mktemp -d /tmp/suite.XXXXXX); mkdir $F/bin
cat >$F/bin/pm <<'X'
#!/bin/bash
n=$(basename $0); g=$HOME/gone; inst(){ echo kate; [ -e $g ] || echo zzprog; }
alle(){ printf '/usr/share/zzprog/plugins/a\n/usr/lib/zzdienst.service\n'; seq 600 | sed 's#^#/usr/share/x/#'; }
weg(){ echo "CALL $n $*"; [ -e $HOME/verweigert ] || touch $g; }
case "$n $1" in
 "pacman -Qq") inst;; "pacman -Qlq") [ $# -gt 1 ] && echo /usr/bin/zzprog || alle;; "pacman -Rns") weg "$@";;
 "rpm -qa") inst;; "rpm -qal") alle;; "rpm -ql") echo /usr/bin/zzprog;;
 "dnf remove"|"zypper remove"|"xbps-remove -R"|"apk del") weg "$@";;
 "xbps-query -l") inst | sed 's/.*/ii &-1.0_1 text/';; "xbps-query -f") [ $2 = kate ] && alle || echo /usr/bin/zzprog;;
 "apk info") if [ "$2" = -L ]; then echo "$3 contains:"; [ $3 = kate ] && alle | sed 's#^/##' || echo usr/bin/zzprog; else inst; fi;;
esac
X
for n in pacman rpm dnf zypper xbps-remove xbps-query apk; do cp $F/bin/pm $F/bin/$n; done
printf '#!/bin/bash\nexec /usr/bin/sudo env PATH="$PATH" HOME="$HOME" "$@"\n' >$F/bin/sudo; chmod -R 755 $F
neu(){ H=$(mktemp -d /home/tester/s.XXXXXX); mkdir -p $H/.config/{zzprog,kate} "$H/.cache/ZZProg cache" $H/.mozx/zzprog $H/Dokumente/zzprog $H/zzprog $H/.ssh/zzprog $H/.local/{share/Trash/zzprog,share/applications,bin}
 touch $H/.local/share/applications/zzprog.desktop; printf "ID=$1\n" >$H/os; chown -R tester $H
 mkdir -p /etc/zzprog /opt/zzprog /var/lib/zzprog /usr/share/zzprog/plugins /usr/lib/xzzprogx; touch /usr/share/zzprog/plugins/a /usr/lib/zzdienst.service /etc/zzprog.conf.pacsave
 ln -sfn /usr/lib/zzdienst.service /etc/systemd/system/multi-user.target.wants/zzprog-aktiv.service
 ln -sfn /gibts/nicht /etc/systemd/system/multi-user.target.wants/zzprog.service; }
run(){ local i=$1; shift; O=$(printf -- "$i" | sudo -u tester env HOME=$H PATH=$F/bin:/usr/bin:/bin CLEANWAY_OS_RELEASE=$H/os CLEANWAY_LANG=$L $X bash $S "$@" 2>&1); R=$?; }
has(){ grep -qF -- "$1" <<<"$O"; }

neu arch
run '' ;            t "ohne Argument: Hilfe" 'has Aufruf && [ $R = 0 ]'
run '' --help;      t "--help zeigt pacman" 'has "Paketmanager: pacman"'
for w in 'a*' '../etc' 'ab' '$(id)'; do run '' "$w"; t "ungueltiges Wort '$w' abgelehnt" 'has Ungültiges && [ $R = 1 ]'; done
O=$(CLEANWAY_LANG=de bash $S zzprog 2>&1); t "als root verweigert" 'has "ohne sudo"'
run 'n\n\n' zzprog; t "Nein: bleibt installiert, Warnung" 'has "bleibt installiert" && ! has CALL && has "Nichts gelöscht" && [ ! -e $H/gone ]'
t "findet Home-Reste" 'has "~/.config/zzprog" && has "~/.cache/ZZProg cache" && has "~/.mozx/zzprog" && has "~/zzprog" && has zzprog.desktop'
t "findet System-Reste" 'has " /etc/zzprog" && has "/opt/zzprog" && has "/var/lib/zzprog" && has pacsave && has "wants/zzprog.service"'
t "laesst Dokumente, .ssh, Papierkorb aus" '! has Dokumente && ! has .ssh && ! has Trash'
t "laesst Paket-Ordner anderer aus" '! has /usr/share/zzprog && ! has xzzprogx'
t "laesst aktiven Dienst aus" '! has zzprog-aktiv'
touch $H/verweigert; run 'j\n' zzprog; t "Deinstallation scheitert: Abbruch" 'has CALL && has "noch installiert" && [ $R = 1 ] && [ -d $H/.config/zzprog ]'
neu arch; run 'j\n1 999\n' zzprog; t "ungueltige Nummer: nichts geloescht" 'has "Ungültige Eingabe" && [ -d "$H/.cache/ZZProg cache" ]'
for e in 0 -1 3-1 1-999 x s 'a b'; do run "$e\n" zzprog; t "Eingabe '$e' abgelehnt" 'has "Ungültige Eingabe"'; done
run '1,2\nn\n' zzprog; t "Nein bei Papierkorb" 'has "Im Home nichts" && [ -d $H/.config/zzprog ]'
run '1,2\nj\n' zzprog; t "Nummern mit Beistrich, Leerzeichen im Namen" '[ ! -e "$H/.cache/ZZProg cache" ] && [ ! -e $H/.config/zzprog ] && [ -d $H/zzprog ] && [ -d /opt/zzprog ]'
t "liegt im Papierkorb" '[ $(ls $H/.local/share/Trash/files | wc -l) = 2 ]'
run 'h\nj\n' zzprog; t "h nimmt nur Home" '[ ! -e $H/zzprog ] && [ -d /opt/zzprog ] && [ -d $H/.config/kate ] && [ -d $H/Dokumente/zzprog ]'
run 'h\n' zzprog; t "h ohne Home-Treffer: Hinweis" 'has "nichts Passendes" && has "Nichts gelöscht"'
run 'a\nn\n' zzprog; t "a + Nein bei Root: System bleibt" 'has "Im System nichts" && [ -d /opt/zzprog ]'
run 'a\nj\n' zzprog; t "a + Ja: System weg, Fremdes bleibt" '[ ! -e /opt/zzprog ] && [ ! -e /etc/zzprog ] && [ ! -L /etc/systemd/system/multi-user.target.wants/zzprog.service ] && [ -e /usr/share/zzprog/plugins/a ] && [ -L /etc/systemd/system/multi-user.target.wants/zzprog-aktiv.service ] && [ -d /usr/lib/xzzprogx ]'
z=$(ls -d /var/cleanway-trash/*/opt/zzprog | tail -1); mv "$z" /opt/zzprog; t "Zurueckholen geht" '[ -d /opt/zzprog ]'
run 'n\n' --empty; t "--empty + Nein" 'has "Nichts gelöscht" && [ -d /var/cleanway-trash ]'
run 'j\n' --empty; t "--empty + Ja" 'has geleert && has /etc/zzprog.conf.pacsave && [ ! -e /var/cleanway-trash ]'
run '' --empty; t "--empty bei leerem Korb" 'has "ist leer"'
neu arch; touch $H/gone; echo '[2026-10-02T10:00:00+0200] [ALPM] removed zzprog (3-1)' >/var/log/pacman.log; echo '[2026-10-02T10:00:00+0200] [ALPM] removed kate (3-1)' >>/var/log/pacman.log
run '' --old; t "--old zeigt Entferntes, nicht Installiertes" 'has "2026-10-02   ~/.config/zzprog" && ! has kate'
X=CLEANWAY_MIN_DATEIEN=99999; run '\n' zzprog; X=; t "unvollstaendige Paketliste: System aus" 'has unvollständig && ! has "SYSTEM  "'
run '\n' zzgibtsnicht; t "nichts gefunden" 'has "Keine Reste" && [ $R = 0 ]'
run '\n' nixda zzprog; t "zweites Suchwort" 'has "~/.config/zzprog"'
for p in fedora:"dnf remove zzprog" opensuse-leap:"zypper remove --clean-deps zzprog" void:"xbps-remove -R zzprog" alpine:"apk del zzprog"; do
 neu ${p%%:*}; run 'j\na\nj\nj\n' zzprog; t "${p%%:*}: alles" 'has "CALL ${p#*:}" && [ ! -e $H/.config/zzprog ] && [ ! -e /opt/zzprog ] && [ -e /usr/share/zzprog/plugins/a ]'
done
neu nixos; run '\n' zzprog; t "nixos: nur Home" 'has "suche nur im Home" && has "~/.config/zzprog" && ! has "SYSTEM  "'
neu arch; touch $H/gone; echo '[2026-10-02T10:00:00+0200] [ALPM] removed zzprog (3-1)' >/var/log/pacman.log
mkdir -p $H/.config/{altkram,neukram,systemd,org.kde.kate} $H/.factorio $H/.local/share/{Steam/steamapps,MeinSpiel} $H/.cache/mozilla/zzprog /var/lib/altdienst
touch -d 2025-01-01 $H/.config/altkram/x $H/.factorio/x $H/.local/share/MeinSpiel/save; touch $H/.config/neukram/x
printf '"AppState"\n{\n\t"name"\t\t"Factorio"\n\t"installdir"\t\t"Factorio"\n}\n' >$H/.local/share/Steam/steamapps/appmanifest_1.acf; chown -R tester $H
run '\n' --orphans
t "verwaist: Log-Treffer sicher" 'grep -q "sicher.*~/.config/zzprog" <<<"$O" && grep -q "sicher.*~/.cache/mozilla/zzprog" <<<"$O"'
t "verwaist: Unbekanntes unklar" 'grep -q "unklar.*~/.config/altkram" <<<"$O" && grep -q "unklar.*~/.local/share/MeinSpiel" <<<"$O" && grep -q "unklar  SYSTEM.*/var/lib/altdienst" <<<"$O"'
t "verwaist: Installiertes, Allgemeines, Steam-Spiel nicht dabei" '! has .config/kate && ! has org.kde.kate && ! has .config/systemd && ! has .factorio && ! has .ssh'
t "verwaist: kuerzlich benutzt uebersprungen" 'grep -qx "  ~/.config/neukram" <<<"$O"'
run 'a\n' --orphans; t "verwaist: a gibt es nicht" 'has "Ungültige Eingabe"'
run 's\nj\nj\n' --orphans; t "verwaist: s nimmt nur sichere" '[ ! -e $H/.config/zzprog ] && [ -d $H/.config/altkram ] && [ -d /var/lib/altdienst ]'
X=CLEANWAY_MIN_DATEIEN=99999; run '\n' --orphans; X=; t "verwaist: unvollstaendige Liste bricht ab" 'has "breche lieber ab" && [ $R = 1 ]'
neu arch; touch $H/gone; mkdir -p $H/.config/altkram $H/.local/share/app.skuza.AltKram /var/lib/altkram; chown -R tester $H
run '' --keep; t "behalten: leer" 'has "ist leer"'
run '\n' --orphans; t "vor behalten: altkram dabei" 'has "~/.config/altkram" && has app.skuza.AltKram'
run '' --keep altkram zzprog; run '' --keep ALTKRAM; run '' --keep; t "behalten: gespeichert, nicht doppelt" 'has "  altkram" && has "  zzprog" && [ $(wc -l <$H/.config/cleanway/keep) = 2 ]'
run '\n' --orphans; t "behalten: aus --orphans raus" '! has "~/.config/altkram" && ! has app.skuza.AltKram && ! has /var/lib/altkram && ! has zzprog && has altdienst'
run '' --old; t "behalten: aus --old raus" '! has "~/.config/zzprog"'
run '' --unkeep zzprog; run '' --old; t "vergessen: wieder da" 'has "~/.config/zzprog"'
run '' --unkeep altkram; run '\n' --orphans; t "vergessen: Liste leer, alles wieder da" 'has "~/.config/altkram" && [ ! -s $H/.config/cleanway/keep ]'
run '' --keep 'a*'; t "behalten: ungueltiger Name" 'has "Ungültiger Name" && [ $R = 1 ]'
neu arch; run 'n\n1-3\nj\n' zzprog; t "Bereich 1-3" '[ $(ls $H/.local/share/Trash/files | wc -l) = 3 ]'
neu arch; for d in hicolor Papirus; do mkdir -p $H/.local/share/icons/$d/16x16/apps; touch $H/.local/share/icons/$d/16x16/apps/zzprog.svg; done; chown -R tester $H
run 'n\n\n' zzprog; t "Icon-Themes bleiben, hicolor wird gefunden" 'has icons/hicolor/16x16/apps/zzprog.svg && ! has Papirus'
run '' -rf; t "unbekannte Option" 'has "Unbekannte Option" && [ $R = 1 ]'
run '' --version; t "--version" 'has "cleanway 1"'
neu arch; mkdir -p $H/.config/{myzzprogger,ZzprogSoftware,zzprog-extra,Applications} $H/.local/share/applications; chown -R tester $H
run 'n\na\nj\nn\n' zzprog
t "aehnliche Namen gekennzeichnet" 'grep -q "ähnlich.*~/.config/myzzprogger" <<<"$O" && ! grep -q "ähnlich.*ZzprogSoftware" <<<"$O" && ! grep -q "ähnlich.*zzprog-extra" <<<"$O"'
t "a laesst aehnliche stehen" '[ -d $H/.config/myzzprogger ] && [ ! -e $H/.config/zzprog ] && [ ! -e $H/.config/ZzprogSoftware ]'
run '\n' applications autostart; t "Sammelordner werden nie angeboten" '! has "~/.local/share/applications" && ! has "~/.config/Applications"'
neu arch; run '' --dry-run zzprog; t "--dry-run aendert nichts" 'has Probelauf && ! has CALL && [ -d $H/.config/zzprog ] && [ ! -e $H/gone ]'
run '' --dry-run --orphans; t "--dry-run --orphans" 'has Probelauf || has "Keine verwaisten"'
D=$(mktemp -d /tmp/xdg.XXXXXX); mkdir -p $D/zzprog; chown -R tester $D; X=XDG_CONFIG_HOME=$D; run 'n\nh\nn\n' zzprog; X=
t "verlegte XDG-Ordner zaehlen als Home" 'grep -q " $D/zzprog" <<<"$O" && ! grep -q "SYSTEM.*$D" <<<"$O"'
mkdir -p "$H/.config/zzprog mit"$'\n'"umbruch"; chown -R tester $H; run 'n\na\nj\nn\n' zzprog; t "Zeilenumbruch im Namen" '[ -z "$(find $H/.config -name "zzprog*")" ]'
neu arch; L=en; run 'y\na\ny\ny\n' zzprog; t "Englisch komplett" 'has "removed: ~/.config/zzprog" && has "removed: /opt/zzprog" && ! has "gelöscht"'
run '' --help; t "englische Hilfe" 'has "--orphans"'; run '' --old; t "--old" 'has "according to the log"'
for o in --orphans; do run '\n' $o; t "$o" 'has "Comparing your folders"'; done
run 'y\n' --empty; t "--empty" 'has "System trash emptied"'; L=de
echo; echo "bestanden: $ok, Fehler: $bad"; [ $bad = 0 ]
