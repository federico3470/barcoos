#!/bin/sh
# Sesión gráfica mínima del instalador BarcoOS.
xsetroot -solid "#071a2b" 2>/dev/null || true
xset s off 2>/dev/null || true
xset -dpms 2>/dev/null || true
setxkbmap es 2>/dev/null || true

openbox >/var/log/barco-openbox.log 2>&1 &
sleep 0.5

exec /usr/local/bin/barco-live-installer
