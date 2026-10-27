FROM alpine:3.24

EXPOSE 8118 9050

RUN apk --no-cache add privoxy tor runit tini curl \
    && for f in /etc/privoxy/*.new; do mv "$f" "${f%.new}"; done \
    && mkdir -p /var/lib/tor \
    && chown -R tor:root /var/lib/tor \
    && chmod 700 /var/lib/tor

COPY service /etc/service/
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /etc/service/*/run /usr/local/bin/entrypoint.sh

HEALTHCHECK --interval=30s --timeout=20s --start-period=120s --retries=3 \
    CMD curl -fsS -m 15 -x http://127.0.0.1:8118 https://check.torproject.org/api/ip | grep -q '"IsTor":true' || exit 1

ENTRYPOINT ["tini", "--", "/usr/local/bin/entrypoint.sh"]
CMD ["runsvdir", "/etc/service"]
