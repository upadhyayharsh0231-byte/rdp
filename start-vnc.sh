#!/bin/bash

DISPLAY_NUM=99
VNC_PORT=5900
RESOLUTION="1920x1080"

rm -f /tmp/.X${DISPLAY_NUM}-lock 2>/dev/null
rm -f /tmp/.X11-unix/X${DISPLAY_NUM} 2>/dev/null

pkill -f "Xvfb :${DISPLAY_NUM}" 2>/dev/null
pkill -f "x11vnc.*${VNC_PORT}" 2>/dev/null
pkill -f chromium 2>/dev/null

sleep 1

echo "Cleaning up Chromium profile locks..."
rm -rf ~/.config/chromium/Singleton* 2>/dev/null
rm -rf /home/runner/workspace/.config/chromium/Singleton* 2>/dev/null
rm -rf /tmp/chromium-profile 2>/dev/null
mkdir -p /tmp/chromium-profile

echo "Starting virtual display :$DISPLAY_NUM..."
Xvfb :$DISPLAY_NUM -screen 0 ${RESOLUTION}x24 -ac -nolisten tcp &
XVFB_PID=$!
export DISPLAY=:$DISPLAY_NUM

sleep 2

echo "Starting x11vnc on port $VNC_PORT..."
x11vnc -display :$DISPLAY_NUM -forever -shared -rfbport $VNC_PORT -nopw -bg -o /tmp/x11vnc.log

sleep 2

echo "Starting Chromium browser..."
chromium --user-data-dir=/tmp/chromium-profile --no-sandbox --disable-dev-shm-usage --disable-gpu --window-size=1920,1080 --no-first-run --start-maximized &

echo "VNC server ready on port $VNC_PORT"
echo "Display: $DISPLAY"

wait
