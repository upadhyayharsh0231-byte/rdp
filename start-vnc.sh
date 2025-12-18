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

echo "Starting x11vnc on port $VNC_PORT..."
x11vnc -display :$DISPLAY_NUM -forever -shared -rfbport $VNC_PORT -nopw \
  -wait 2 -defer 2 -threads -nobell > /tmp/x11vnc.log 2>&1 &
X11VNC_PID=$!
sleep 2

# Verify x11vnc is running
for i in {1..10}; do
  if kill -0 $X11VNC_PID 2>/dev/null && netstat -tuln 2>/dev/null | grep -q :$VNC_PORT || ss -tuln 2>/dev/null | grep -q :$VNC_PORT; then
    echo "x11vnc started successfully on port $VNC_PORT (PID $X11VNC_PID)"
    break
  fi
  if [ $i -eq 10 ]; then
    echo "ERROR: x11vnc failed to start"
    cat /tmp/x11vnc.log 2>/dev/null | tail -10
    kill -9 $X11VNC_PID 2>/dev/null
    exit 1
  fi
  sleep 1
done

echo "Starting Chromium browser with low-resource optimization..."
chromium --user-data-dir="$PROFILE_DIR" \
  --no-sandbox \
  --disable-dev-shm-usage \
  --disable-gpu \
  --disable-extensions \
  --disable-sync \
  --disable-breakpad \
  --disable-default-apps \
  --disable-plugins \
  --disable-preconnect \
  --disable-background-networking \
  --disable-component-update \
  --disable-hang-monitor \
  --disable-client-side-phishing-detection \
  --no-default-browser-check \
  --no-pings \
  --window-size=1280,720 \
  --no-first-run \
  --disable-first-run-ui \
  --enable-features=NetworkService,NetworkServiceInProcess,V8CodeCache \
  --disable-features=RendererCodeIntegrity,TranslateUI \
  --disable-session-crashed-bubble \
  "https://www.google.com" &
CHROMIUM_PID=$!
echo "Chromium started with PID $CHROMIUM_PID"

echo "VNC server ready on port $VNC_PORT"
echo "Display: $DISPLAY"

# Keep services running
while kill -0 $X11VNC_PID 2>/dev/null || kill -0 $CHROMIUM_PID 2>/dev/null; do
  sleep 60
  # Restart x11vnc if it crashed
  if ! kill -0 $X11VNC_PID 2>/dev/null; then
    echo "x11vnc crashed, restarting..."
    x11vnc -display :$DISPLAY_NUM -forever -shared -rfbport $VNC_PORT -nopw \
      -wait 2 -defer 2 -threads -nobell > /tmp/x11vnc.log 2>&1 &
    X11VNC_PID=$!
    sleep 2
  fi
done
