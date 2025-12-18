#!/bin/bash

DISPLAY_NUM=99
VNC_PORT=5900
RESOLUTION="1280x720"

rm -f /tmp/.X${DISPLAY_NUM}-lock 2>/dev/null
rm -f /tmp/.X11-unix/X${DISPLAY_NUM} 2>/dev/null

pkill -f "Xvfb :${DISPLAY_NUM}" 2>/dev/null
pkill -f "x11vnc.*${VNC_PORT}" 2>/dev/null
pkill -f chromium 2>/dev/null

sleep 1

PROFILE_DIR="$HOME/cloud-browser-data"

echo "Setting up permanent browser profile..."
mkdir -p "$PROFILE_DIR"

echo "Cleaning up only lock files (keeping login data)..."
rm -rf "$PROFILE_DIR/SingletonLock" 2>/dev/null
rm -rf "$PROFILE_DIR/SingletonSocket" 2>/dev/null
rm -rf "$PROFILE_DIR/SingletonCookie" 2>/dev/null

echo "Starting virtual display :$DISPLAY_NUM..."
Xvfb :$DISPLAY_NUM -screen 0 ${RESOLUTION}x24 -ac -nolisten tcp &
XVFB_PID=$!
export DISPLAY=:$DISPLAY_NUM

sleep 2

echo "Starting x11vnc on port $VNC_PORT with low-resource optimization..."
x11vnc -display :$DISPLAY_NUM -forever -shared -rfbport $VNC_PORT -nopw -bg -o /tmp/x11vnc.log \
  -wait 5 \
  -defer 5 \
  -threads \
  -nobell \
  -noxinerama \
  -solid \
  -cpumax 50

sleep 2

echo "Starting Chromium browser with low-resource optimization..."
chromium --user-data-dir="$PROFILE_DIR" \
  --no-sandbox \
  --disable-dev-shm-usage \
  --disable-gpu \
  --disable-software-rasterizer \
  --disable-extensions \
  --disable-sync \
  --disable-breakpad \
  --disable-component-extensions-with-background-pages \
  --disable-default-apps \
  --disable-plugins \
  --disable-preconnect \
  --disable-background-networking \
  --disable-component-update \
  --disable-domain-reliability \
  --disable-hang-monitor \
  --disable-client-side-phishing-detection \
  --disable-popup-blocking \
  --disable-password-manager-ui \
  --no-default-browser-check \
  --no-pings \
  --window-size=1280,720 \
  --no-first-run \
  --disable-first-run-ui \
  --enable-features=NetworkService,NetworkServiceInProcess,V8CodeCache \
  --disable-features=RendererCodeIntegrity,TranslateUI,AutofillServerCommunication \
  --disable-session-crashed-bubble \
  --bwsi \
  "https://www.google.com" &

echo "VNC server ready on port $VNC_PORT"
echo "Display: $DISPLAY"

wait
