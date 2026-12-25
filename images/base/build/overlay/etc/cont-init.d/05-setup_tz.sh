#!/usr/bin/env bash

set -e

gow_log "**** Configure timezone ****"

if [[ -n "${TZ:-}" ]]; then
    ZONEINFO="/usr/share/zoneinfo/${TZ}"
    if [[ -f "${ZONEINFO}" ]]; then
        if mountpoint -q /etc/localtime 2>/dev/null; then
            gow_log "/etc/localtime is bind-mounted; skipping symlink update."
        else
            gow_log "Setting timezone to ${TZ}"
            ln -snf "${ZONEINFO}" /etc/localtime
            if ! mountpoint -q /etc/timezone 2>/dev/null; then
                echo "${TZ}" > /etc/timezone
            fi
        fi
    else
        gow_log "Warning: timezone '${TZ}' not found in /usr/share/zoneinfo; leaving default timezone."
    fi
else
    gow_log "TZ is not set; leaving default timezone."
fi

gow_log "DONE"
