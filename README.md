# docker-tor-privoxy-alpine

Small Alpine-based image running Tor and Privoxy (supervised by runit).
Privoxy exposes an HTTP proxy on port `8118` that forwards traffic through
Tor's SOCKS5 port (`9050`). Both services run as unprivileged users and access
is limited to loopback and private (RFC1918) networks.

Image: `ghcr.io/<owner>/docker-tor-privoxy-alpine` (tags: `latest`, `sha-<short>`).

## Usage

```
docker run -d -p 127.0.0.1:8118:8118 ghcr.io/<owner>/docker-tor-privoxy-alpine
curl --proxy 127.0.0.1:8118 https://check.torproject.org/api/ip
```

Do not publish the ports on public interfaces; bind to `127.0.0.1` or keep the
container on an internal docker network only. The image's `HEALTHCHECK` checks
Tor's bootstrap status and SOCKS listener, plus Privoxy's internal status page.
It does not contact `check.torproject.org`. CI uses that endpoint only for an
optional end-to-end diagnostic; Tor still needs network access to bootstrap.

## Role in flibusta-apps

Used as an HTTP proxy by `books_downloader` to reach book mirrors via Tor.

## License

MIT
