#!/bin/bash
# Arranque del instalador en el primer TTY del medio live.
[ -f /etc/profile ] && . /etc/profile
[ -f ~/.bashrc ] && . ~/.bashrc

if [ -z "${DISPLAY:-}" ] \
    && [ "$(tty 2>/dev/null)" = "/dev/tty1" ] \
    && [ ! -e /run/barco-gui-started ] \
    && ! grep -q 'barco.nogui=1' /proc/cmdline; then
    touch /run/barco-gui-started
    locale-gen >/dev/null 2>&1 || true
    export LANG=es_ES.UTF-8
    export LANGUAGE=es
    export LC_ALL=es_ES.UTF-8
    exec startx -- -nolisten tcp vt1
fi
