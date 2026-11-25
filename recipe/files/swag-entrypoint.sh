#!/bin/bash
# ReadyStack SWAG entrypoint: linuxserver.io's SWAG (nginx reverse proxy, certbot, optional fail2ban) as the non-root
# user swag, from linuxserver's own defaults and environment interface (URL, SUBDOMAINS, EXTRA_DOMAINS, ONLY_SUBDOMAINS,
# VALIDATION http|dns|duckdns, DNSPLUGIN, PROPAGATION, EMAIL, STAGING, DUCKDNSTOKEN). Differences from linuxserver's image,
# which runs as root under s6:
#   - nginx listens on 8080 and 8443 inside the container (publish them as -p 80:8080 -p 443:8443); the listen 80/443
#     lines of /config/nginx/site-confs/*.conf and proxy-confs/*.conf are moved to 8080/8443 at every start
#   - certificates are obtained and renewed with the webroot method through nginx (HTTP-01 on /config/www) instead of
#     certbot's standalone server on port 80; DNS validation is unchanged
#   - fail2ban runs only when the container is started with --cap-add NET_ADMIN (its bans are iptables rules); without it
#     nginx and certbot run and fail2ban stays off
#   - SWAG_CERTBOT=false keeps nginx on the self-signed or your own certificate in /config/keys and never runs certbot
set -euo pipefail
C=/config
LE="$C/etc/letsencrypt"
CB=(certbot --config-dir "$LE" --logs-dir "$C/log/letsencrypt" --work-dir /tmp/letsencrypt --config "$LE/cli.ini" --non-interactive)
log() { echo "swag: $*" >&2; }
lower() { printf '%s' "${1//\"/}" | tr '[:upper:]' '[:lower:]'; }
mkdir -p "$C"/nginx/site-confs "$C"/nginx/proxy-confs "$C"/keys "$C"/log/nginx "$C"/log/letsencrypt "$C"/log/fail2ban "$C"/www \
  "$LE"/renewal-hooks/pre "$LE"/renewal-hooks/post "$LE"/renewal-hooks/deploy "$C"/dns-conf "$C"/fail2ban /run/swag /tmp/letsencrypt /tmp/nginx

# ---- defaults (linuxserver's init-nginx, init-swag-samples, init-swag-config) ----
cp -n /defaults/nginx/nginx.conf.sample "$C/nginx/nginx.conf" 2>/dev/null || true
cp -n /defaults/nginx/ssl.conf.sample "$C/nginx/ssl.conf" 2>/dev/null || true
cp -n /defaults/nginx/site-confs/default.conf.sample "$C/nginx/site-confs/default.conf" 2>/dev/null || true
for f in /defaults/nginx/*.conf.sample; do b="$(basename "$f" .sample)"; [ -f "$C/nginx/$b" ] || cp "$f" "$C/nginx/$b"; cp "$f" "$C/nginx/$(basename "$f")"; done
cp -f /defaults/nginx/proxy-confs/*.sample "$C/nginx/proxy-confs/" 2>/dev/null || true
cp -n /defaults/dns-conf/* "$C/dns-conf/" 2>/dev/null || true
cp -nR /defaults/fail2ban/. "$C/fail2ban/" 2>/dev/null || true
[ -e "$C/www/index.html" ] || cp /defaults/www/index.html "$C/www/index.html"
for f in "$C/log/nginx/access.log" "$C/log/nginx/error.log"; do [ -f "$f" ] || : > "$f"; done
[ -f "$C/nginx/worker_processes.conf" ] || echo "worker_processes $(nproc);" > "$C/nginx/worker_processes.conf"
if ! grep -qs resolver "$C/nginx/resolver.conf"; then
  R=$(awk '$1=="nameserver" && $2 ~ /^[0-9]+(\.[0-9]+){3}$/ {printf " %s", $2}' /etc/resolv.conf); R="${R:- 127.0.0.11}"
  printf '# Generated at the first start from the container'"'"'s /etc/resolv.conf; edit it as you wish.\n\nresolver%s valid=30s;\n' "$R" > "$C/nginx/resolver.conf"
fi
# non-root: the container ports are 8080/8443 (published as 80/443); move listen lines of active confs
for f in "$C"/nginx/site-confs/*.conf "$C"/nginx/proxy-confs/*.conf; do
  [ -f "$f" ] || continue
  sed -i -E 's/(listen +(\[::\]:)?)443( |;)/\18443\3/; s/(listen +(\[::\]:)?)80( |;)/\18080\3/' "$f"
done
# non-root: nginx's pid file in a directory the user owns (linuxserver's nginx.conf says /run/nginx.pid)
sed -i -E 's#^(\s*pid\s+)/run/nginx\.pid;#\1/run/swag/nginx.pid;#' "$C/nginx/nginx.conf"
# OpenSSL 3.0 (Ubuntu 24.04) has no ML-KEM group: drop it from ssl_ecdh_curve instead of failing to start
sed -i -E '/^\s*ssl_ecdh_curve/ s/X25519MLKEM768://' "$C/nginx/ssl.conf"
# a self-signed certificate until a real one exists (linuxserver's init-keygen)
if [ ! -s "$C/keys/cert.key" ] || [ ! -s "$C/keys/cert.crt" ]; then
  log "generating a self-signed certificate in $C/keys"
  rm -f "$C/keys/cert.key" "$C/keys/cert.crt"
  openssl req -new -x509 -days 3650 -nodes -out "$C/keys/cert.crt" -keyout "$C/keys/cert.key" -subj "/CN=${URL:-swag}" >/dev/null 2>&1
fi
/opt/nginx/sbin/nginx -t -q

start_nginx() { /opt/nginx/sbin/nginx & NGINX_PID=$!; }
start_nginx

# ---- certificates (linuxserver's init-certbot-config, with webroot for HTTP validation) ----
certbot_enabled() { [ "$(lower "${SWAG_CERTBOT:-true}")" != "false" ]; }
if certbot_enabled; then
  URL="$(lower "${URL:-}")"; SUBDOMAINS="$(lower "${SUBDOMAINS:-www,}")"; EXTRA_DOMAINS="$(lower "${EXTRA_DOMAINS:-}")"
  ONLY_SUBDOMAINS="$(lower "${ONLY_SUBDOMAINS:-false}")"; VALIDATION="$(lower "${VALIDATION:-http}")"; DNSPLUGIN="$(lower "${DNSPLUGIN:-}")"
  STAGING="$(lower "${STAGING:-false}")"; EMAIL="${EMAIL:-}"; PROPAGATION="${PROPAGATION:-}"
  if [ -z "$URL" ]; then log "URL is required (your domain), or SWAG_CERTBOT=false to keep your own certificate"; exit 1; fi
  if [ "$VALIDATION" = duckdns ]; then
    VALIDATION=dns; DNSPLUGIN=duckdns
    [ -z "${DUCKDNSTOKEN:-}" ] || sed -i "s|^dns_duckdns_token=.*|dns_duckdns_token=${DUCKDNSTOKEN}|" "$C/dns-conf/duckdns.ini"
    if [ "$SUBDOMAINS" = wildcard ]; then ONLY_SUBDOMAINS=true; else SUBDOMAINS=""; fi; EXTRA_DOMAINS=""
  fi
  SUBDOMAINS="${SUBDOMAINS%,}"
  if [ "$ONLY_SUBDOMAINS" = true ] && [ "$SUBDOMAINS" != wildcard ]; then DOMAIN="${SUBDOMAINS%%,*}.$URL"; else DOMAIN="$URL"; fi
  DOMAINS=()
  { [ -z "$SUBDOMAINS" ] || [ "$ONLY_SUBDOMAINS" != true ]; } && DOMAINS+=("$URL")
  if [ "$SUBDOMAINS" = wildcard ]; then DOMAINS+=("*.$URL"); elif [ -n "$SUBDOMAINS" ]; then for s in ${SUBDOMAINS//,/ }; do DOMAINS+=("$s.$URL"); done; fi
  [ -z "$EXTRA_DOMAINS" ] || for d in ${EXTRA_DOMAINS//,/ }; do DOMAINS+=("$d"); done
  STATE="URL=$URL SUBDOMAINS=$SUBDOMAINS ONLY_SUBDOMAINS=$ONLY_SUBDOMAINS EXTRA_DOMAINS=$EXTRA_DOMAINS VALIDATION=$VALIDATION DNSPLUGIN=$DNSPLUGIN PROPAGATION=$PROPAGATION STAGING=$STAGING"
  if [ -f "$C/.readystack-certbot" ] && [ "$(cat "$C/.readystack-certbot")" != "$STATE" ]; then
    log "the validation parameters changed: removing the previous certificate so a new one is requested"
    rm -rf "$LE/accounts" "$LE/archive" "$LE/live" "$LE/renewal"
  fi
  printf '%s' "$STATE" > "$C/.readystack-certbot"
  if [ "$STAGING" = true ]; then SERVER=https://acme-staging-v02.api.letsencrypt.org/directory; else SERVER=https://acme-v02.api.letsencrypt.org/directory; fi
  {
    echo "agree-tos = true"; echo "max-log-backups = 0"; echo "server = $SERVER"; echo "domains = $(IFS=,; echo "${DOMAINS[*]}")"
    if [[ "$EMAIL" == *@* ]]; then echo "email = $EMAIL"; echo "no-eff-email = true"; else echo "register-unsafely-without-email = true"; fi
    if [ "$VALIDATION" = dns ]; then
      cred="$C/dns-conf/$DNSPLUGIN.ini"; [ "$DNSPLUGIN" = google ] && cred="$C/dns-conf/google.json"
      echo "preferred-challenges = dns"; echo "authenticator = dns-$DNSPLUGIN"
      case "$DNSPLUGIN" in route53|standalone) ;; *) echo "dns-$DNSPLUGIN-credentials = $cred" ;; esac
      case "$DNSPLUGIN" in gandi|route53|standalone) ;; *) [ -z "$PROPAGATION" ] || echo "dns-$DNSPLUGIN-propagation-seconds = $PROPAGATION" ;; esac
    else
      echo "preferred-challenges = http"; echo "authenticator = webroot"; echo "webroot-path = $C/www"
    fi
  } > "$LE/cli.ini"
  link_cert() {
    if [ -s "$LE/live/$DOMAIN/fullchain.pem" ]; then
      ln -sfn "../etc/letsencrypt/live/$DOMAIN" "$C/keys/letsencrypt"
      ln -sfn ./letsencrypt/fullchain.pem "$C/keys/cert.crt"; ln -sfn ./letsencrypt/privkey.pem "$C/keys/cert.key"
      /opt/nginx/sbin/nginx -s reload || true
    fi
  }
  if [ ! -s "$LE/live/$DOMAIN/fullchain.pem" ]; then
    log "requesting a certificate for ${DOMAINS[*]} ($VALIDATION validation)"
    if "${CB[@]}" certonly --renew-by-default; then link_cert; else log "certbot could not obtain a certificate; nginx keeps the current one and the renewal loop retries"; fi
  else
    link_cert
  fi
  # renewal (linuxserver's cron job, twice a day here); http-validated certificates renew through the webroot
  ( while sleep 43200; do
      if [ "$VALIDATION" = dns ]; then "${CB[@]}" renew --deploy-hook "/opt/nginx/sbin/nginx -s reload" || true
      else "${CB[@]}" renew --webroot -w "$C/www" --deploy-hook "/opt/nginx/sbin/nginx -s reload" || true; fi
      [ -s "$C/keys/cert.crt" ] || true
      [ -s "$LE/live/$DOMAIN/fullchain.pem" ] && [ ! -L "$C/keys/letsencrypt" ] && link_cert
    done ) &
fi

# ---- fail2ban: only with --cap-add NET_ADMIN ----
bnd=$(sed -n 's/^CapBnd:[[:space:]]*//p' /proc/self/status)
if [ "$(lower "${FAIL2BAN:-true}")" != "false" ] && [ $(( 0x$bnd >> 12 & 1 )) -eq 1 ]; then
  log "starting fail2ban (NET_ADMIN granted)"
  # linuxserver's init-fail2ban-config: the image's configuration with the filters, actions and jail.local of /config
  F=/run/swag/fail2ban; rm -rf "$F"; cp -R /etc/fail2ban "$F"
  [ -d "$C/fail2ban/filter.d" ] && cp -R "$C/fail2ban/filter.d/." "$F/filter.d/"
  [ -d "$C/fail2ban/action.d" ] && cp -R "$C/fail2ban/action.d/." "$F/action.d/"
  [ -f "$C/fail2ban/jail.local" ] || cp /defaults/fail2ban/jail.local "$C/fail2ban/jail.local"
  cp "$C/fail2ban/jail.local" "$F/jail.local"; cp /defaults/fail2ban/fail2ban.local "$F/fail2ban.local"
  XTABLES_LOCKFILE=/run/swag/xtables.lock /usr/libexec/readystack/netadmin-setpriv --inh-caps +net_admin --ambient-caps +net_admin -- \
    /usr/local/bin/python /opt/fail2ban/bin/fail2ban-server -f -x -c "$F" -s /run/swag/fail2ban.sock -p /run/swag/fail2ban.pid \
    >>"$C/log/fail2ban/fail2ban.log" 2>&1 &
else
  log "fail2ban is off (start the container with --cap-add NET_ADMIN to turn it on, or FAIL2BAN=false to silence this)"
fi
trap 'kill -TERM "$NGINX_PID" 2>/dev/null' TERM INT
wait "$NGINX_PID"
