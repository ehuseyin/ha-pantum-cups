#!/bin/bash
# Add-on entry point: driver -> dbus/avahi -> cupsd. Then every 30 s look for Pantum printers on USB and
# create a shared queue for each one (also when a printer is switched on later); every 10 s publish each
# queue's state to Home Assistant (pantum-status).
set -u
export LC_ALL=C.UTF-8
export DATA=${PANTUM_DATA:-/data}   # add-on storage (overridable for testing)
log() { echo "[pantum] $*"; }
opt() { jq -r --arg k "$1" '.[$k] // empty' "$DATA/options.json" 2>/dev/null; }

DRIVER_PATH=$(opt driver_path); DRIVER_PATH=${DRIVER_PATH:-/share/pantum}
DRIVER_URL=$(opt driver_url)
PAPER=$(opt paper_size); PAPER=${PAPER:-A4}
PPD_OPT=$(opt ppd)
LANGUAGE=$(opt language); LANGUAGE=${LANGUAGE:-en}
AIRPRINT=$(jq -r 'if .airprint == false then "false" else "true" end' "$DATA/options.json" 2>/dev/null || echo true)

pantum-driver-install "$DRIVER_PATH" "$DRIVER_URL" || { sleep 60; exit 1; }

mkdir -p /run/dbus /run/cups
rm -f /run/dbus/pid /run/avahi-daemon/pid
dbus-daemon --system
if [ "$AIRPRINT" = "true" ]; then
  # 1.0.5: the add-on publishes AirPrint itself (pantum-airprint) as plain IPP, so the host name shown on
  # iPhones is "pantum" instead of the container name
  sed -i -E 's/^#?host-name=.*/host-name=pantum/' /etc/avahi/avahi-daemon.conf
  mkdir -p /etc/avahi/services && rm -f /etc/avahi/services/AirPrint-*.service
  avahi-daemon --daemonize --no-drop-root || log "avahi did not start: continuing without AirPrint / discovery"
fi

# 1.0.4: keep the TLS certificate and the queues (printers.conf + PPDs, with the printer UUID) in $DATA, so an
# add-on update or restart does not give the printer a new identity (iPhone: "the identity has changed")
mkdir -p "$DATA/ssl" "$DATA/cups/ppd" && chmod 700 "$DATA/ssl"
sed -i '/^ServerKeychain /d' /etc/cups/cups-files.conf
echo "ServerKeychain $DATA/ssl" >> /etc/cups/cups-files.conf
if [ -f "$DATA/cups/printers.conf" ]; then
  cp "$DATA/cups/printers.conf" /etc/cups/printers.conf
  mkdir -p /etc/cups/ppd && cp "$DATA"/cups/ppd/*.ppd /etc/cups/ppd/ 2>/dev/null
  chown root:lp /etc/cups/printers.conf /etc/cups/ppd/*.ppd 2>/dev/null
  chmod 600 /etc/cups/printers.conf
fi
save_queues() {  # copy printers.conf + PPDs to $DATA when they changed
  [ -f /etc/cups/printers.conf ] || return 0
  cmp -s /etc/cups/printers.conf "$DATA/cups/printers.conf" && return 0
  cp /etc/cups/printers.conf "$DATA/cups/printers.conf"
  rm -f "$DATA"/cups/ppd/*.ppd; cp /etc/cups/ppd/*.ppd "$DATA/cups/ppd/" 2>/dev/null
  return 0
}

cupsd -f &
CUPS=$!
for _ in $(seq 1 30); do lpstat -r >/dev/null 2>&1 && break; sleep 1; done
sleep 2   # lpadmin can fail with "Bad file descriptor" right after cupsd starts
log "CUPS ready (AirPrint: $AIRPRINT) - web UI on port 631"
# queues restored from $DATA (1.0.4): make sure they accept and print jobs
for q in $(lpstat -e 2>/dev/null); do cupsenable "$q"; cupsaccept "$q"; done

urldecode() { printf '%b' "${1//%/\\x}"; }

ppd_for() {  # USB model name ("P2500 series") -> PPD file name
  local model="$1" want f base
  if [ -n "$PPD_OPT" ]; then
    [ -f "/usr/share/cups/model/Pantum/$PPD_OPT" ] && { echo "$PPD_OPT"; return 0; }
    log "ppd \"$PPD_OPT\" not found"; return 1
  fi
  want=$(echo "pantum $model" | tr 'A-Z' 'a-z' | tr -c 'a-z0-9\n' ' ' | tr -s ' ' | sed 's/ $//')
  for f in /usr/share/cups/model/Pantum/*.ppd; do
    base=$(basename "$f" .ppd | tr 'A-Z' 'a-z' | tr -c 'a-z0-9\n' ' ' | tr -s ' ' | sed 's/ $//')
    [ "$base" = "$want" ] && { basename "$f"; return 0; }
  done
  return 1
}

declare -A WARNED=()
setup() {
  local uris uri model queue ppd
  uris="$ONLINE"
  [ -z "$uris" ] && return 1
  for uri in $uris; do
    case "$uri" in
      usb://Pantum/*) model=$(urldecode "$(echo "$uri" | sed -E 's|^usb://Pantum/([^?]*).*|\1|')") ;;
      *) model=$(echo "${PPD_OPT:-Printer}" | sed -E 's/^Pantum[ -]//; s/\.ppd$//') ;;   # PANTUM_URI (network / test)
    esac
    queue="Pantum_$(echo "$model" | sed -E 's/ [Ss]eries$//; s/[^A-Za-z0-9]+/_/g')"
    if [ "$(lpstat -v "$queue" 2>/dev/null | awk '{print $NF}')" = "$uri" ]; then
      # 1.0.5: queues from older versions were called "Pantum P2500 series": rename to "Pantum P2500"
      lpstat -l -p "$queue" 2>/dev/null | grep -qxF "	Description: Pantum ${model% [Ss]eries}" \
        || lpadmin -p "$queue" -D "Pantum ${model% [Ss]eries}"
      continue
    fi
    if ! ppd=$(ppd_for "$model"); then
      if [ -z "${WARNED[$uri]:-}" ]; then
        log "no PPD found for \"$model\". Set the 'ppd' option to one of:"
        ls /usr/share/cups/model/Pantum/ | paste -sd ',' | sed 's/,/, /g' | fold -s -w 110 | sed 's/^/    /'
        WARNED[$uri]=1
      fi
      continue
    fi
    lpadmin -p "$queue" -E -v "$uri" -P "/usr/share/cups/model/Pantum/$ppd" -D "Pantum ${model% [Ss]eries}" \
            -o printer-is-shared=true -o "PageSize=$PAPER" \
      && { lpstat -d 2>/dev/null | grep -q 'destination:' || lpadmin -d "$queue"; } \
      && cupsenable "$queue" && cupsaccept "$queue" \
      && log "printer ready: $queue ($ppd) - $uri"
  done
  return 0
}

usb_uris() { echo "${PANTUM_URI:-$(lpinfo --include-schemes usb -v 2>/dev/null | awk '$2 ~ /^usb:\/\/Pantum\// {print $2}')}"; }
# 1.0.3: what is plugged in is read from /sys (Pantum USB vendor id 232b); CUPS is only asked (lpinfo, one
# "CUPS-Get-Devices" log line each time) when that changes, not every 30 s. Without /sys: ask CUPS as before.
usb_seen() {
  [ -n "${PANTUM_URI:-}" ] && { echo test; return; }
  [ -d /sys/bus/usb/devices ] || { echo nosys; return; }
  for d in /sys/bus/usb/devices/*; do
    [ "$(cat "$d/idVendor" 2>/dev/null)" = "232b" ] && echo "$(basename "$d"):$(cat "$d/serial" 2>/dev/null)"
  done
}

warned=0; tick=0; ONLINE=""; SEEN="-"
while kill -0 "$CUPS" 2>/dev/null; do
  if [ $((tick % 3)) -eq 0 ]; then
    now=$(usb_seen)
    if [ "$now" != "$SEEN" ] || [ "$now" = "nosys" ] || { [ -n "$now" ] && [ -z "$ONLINE" ]; }; then
      ONLINE=$(usb_uris); SEEN=$now
    fi
    if ! setup && [ $warned -eq 0 ]; then
      log "no Pantum printer on USB yet (cable / power?) - checking every 30 s"; warned=1
    fi
    save_queues
    [ "$AIRPRINT" = "true" ] && pantum-airprint
  fi
  for q in $(lpstat -v 2>/dev/null | awk '{sub(/:$/, "", $3); print $3 "|" $4}'); do
    queue=${q%%|*}; uri=${q#*|}
    case "$queue" in Pantum_*) ;; *) continue ;; esac
    if echo "$ONLINE" | grep -qxF "$uri"; then on=on; else on=off; fi
    pantum-status "$queue" "$on" "$LANGUAGE"
  done
  tick=$((tick + 1))
  sleep 10 & wait $!
done
log "cupsd stopped"
exit 1
