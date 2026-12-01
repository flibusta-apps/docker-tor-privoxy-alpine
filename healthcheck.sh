#!/bin/sh

cookie=$(hexdump -v -e '1/1 "%02x"' /var/lib/tor/control_auth_cookie) || exit 1
if ! printf 'AUTHENTICATE %s\r\nGETINFO status/bootstrap-phase\r\nQUIT\r\n' "$cookie" |
    /usr/bin/nc -w 3 -U /var/lib/tor/control.sock |
    grep -Eq '^250-status/bootstrap-phase=.*[[:space:]]PROGRESS=100([[:space:]]|$)'; then
    echo "Tor has not finished bootstrapping" >&2
    exit 1
fi

/usr/bin/nc -z -w 3 127.0.0.1 9050 || exit 1
# Privoxy serves this internal page itself; no upstream request is made.
curl -fsS --max-time 5 --noproxy '' --proxy http://127.0.0.1:8118 \
    --output /dev/null http://config.privoxy.org/show-status
