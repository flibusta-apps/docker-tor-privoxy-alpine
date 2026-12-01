FROM alpine:3.24@sha256:3f4d6b32e26703c6082839234f43769d5046b3ac7c910033911d1e71d8cd630a

EXPOSE 8118 9050

RUN apk --no-cache add privoxy tor runit tini curl netcat-openbsd \
    && for f in /etc/privoxy/*.new; do mv "$f" "${f%.new}"; done \
    && mkdir -p /var/lib/tor \
    && chown -R tor:root /var/lib/tor \
    && chmod 700 /var/lib/tor

COPY service /etc/service/
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY healthcheck.sh /usr/local/bin/healthcheck.sh
RUN chmod +x /etc/service/*/run /usr/local/bin/entrypoint.sh /usr/local/bin/healthcheck.sh

HEALTHCHECK --interval=30s --timeout=20s --start-period=120s --retries=3 \
    CMD ["/usr/local/bin/healthcheck.sh"]

ENTRYPOINT ["tini", "--", "/usr/local/bin/entrypoint.sh"]
CMD ["runsvdir", "/etc/service"]
