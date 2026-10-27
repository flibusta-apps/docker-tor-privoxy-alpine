#!/bin/sh
# Run runsvdir and stop services gracefully on TERM/INT.
"$@" &
pid=$!

stop() {
    sv -w 10 force-stop /etc/service/* >/dev/null 2>&1
    kill -TERM "$pid" 2>/dev/null
    wait "$pid" 2>/dev/null
    exit 0
}
trap stop TERM INT

while kill -0 "$pid" 2>/dev/null; do
    wait "$pid"
done
