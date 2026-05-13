#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "This script must be run as root (e.g. sudo ./run.sh)." >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script requires apt-get (Debian/Ubuntu)." >&2
  exit 1
fi

if ! command -v hostapd >/dev/null 2>&1 || ! command -v dnsmasq >/dev/null 2>&1 || ! command -v nginx >/dev/null 2>&1; then
  apt-get update
  apt-get install -y hostapd dnsmasq nginx
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

HOSTAPD_PID=
DNSMASQ_PID=

cleanup() {
  [[ -n "${HOSTAPD_PID:-}" ]] && kill "$HOSTAPD_PID" 2>/dev/null || true
  [[ -n "${DNSMASQ_PID:-}" ]] && kill "$DNSMASQ_PID" 2>/dev/null || true
  systemctl stop nginx
  iptables --flush
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

export $(grep -v '^#' .env | xargs)

envsubst < hostapd.tmpl > hostapd.conf
envsubst < dnsmasq.tmpl > dnsmasq.conf

ifconfig "$INTERFACE" up "$GATEWAY" netmask 255.255.255.0

if command -v ip >/dev/null 2>&1; then
  if [[ -z "$(ip route show exact "${NET}/24" 2>/dev/null || true)" ]]; then
    route add -net "$NET" netmask 255.255.255.0 gw "$GATEWAY"
  fi
else
  if ! route -n | awk -v dest="$NET" -v gw="$GATEWAY" 'NR == 1 { next } $1 == dest && $2 == gw && $3 == "255.255.255.0" { found = 1 } END { exit !found }'; then
    route add -net "$NET" netmask 255.255.255.0 gw "$GATEWAY"
  fi
fi

iptables --flush

# Allow DHCP and DNS traffic
iptables -A INPUT -i "$INTERFACE" -p udp --dport 53 -j ACCEPT
iptables -A INPUT -i "$INTERFACE" -p udp --dport 67 -j ACCEPT

# Allow access to the portal server itself
iptables -A INPUT -i "$INTERFACE" -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -i "$INTERFACE" -p tcp --dport 443 -j ACCEPT

# Redirect HTTP traffic to the captive portal
iptables -t nat -A PREROUTING -i "$INTERFACE" -p tcp --dport 80 -j DNAT --to-destination $GATEWAY:80
iptables -t nat -A PREROUTING -i "$INTERFACE" -p tcp --dport 443 -j DNAT --to-destination $GATEWAY:80

cat <<EOF > /etc/nginx/sites-available/captive-portal
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    # Redirect Apple's captive portal check
    location /hotspot-detect.html {
        return 302 http://${GATEWAY}/;
    }

    # Redirect Android's captive portal check
    location /generate_204 {
        return 302 http://${GATEWAY}/;
    }

    # Proxy to Flask application
    location / {
        proxy_pass http://127.0.0.1:${FLASK_RUN_PORT};
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }
}
EOF

shopt -s nullglob
rm -f /etc/nginx/sites-enabled/*
shopt -u nullglob
ln -sf /etc/nginx/sites-available/captive-portal /etc/nginx/sites-enabled/captive-portal
nginx -t
systemctl restart nginx

hostapd hostapd.conf &
HOSTAPD_PID=$!

dnsmasq -C dnsmasq.conf -d &
DNSMASQ_PID=$!

source .venv/bin/activate
python -m flask run
