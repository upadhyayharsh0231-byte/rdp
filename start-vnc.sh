#!/bin/bash

DISPLAY_NUM=99
VNC_PORT=5900
RESOLUTION="1280x720"

# Force kill any existing processes
pkill -9 Xvfb 2>/dev/null
pkill -9 x11vnc 2>/dev/null
pkill -9 chromium 2>/dev/null

# Clean up X11 locks and sockets
rm -f /tmp/.X${DISPLAY_NUM}-lock 2>/dev/null
rm -f /tmp/.X11-unix/X${DISPLAY_NUM} 2>/dev/null
rm -f /tmp/.lock-X${DISPLAY_NUM} 2>/dev/null

sleep 2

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
# Use simpler flags to ensure reliability
x11vnc -display :$DISPLAY_NUM -forever -shared -rfbport $VNC_PORT -nopw \
  -wait 2 -defer 2 -threads -nobell -noxinerama > /tmp/x11vnc.log 2>&1 &
X11VNC_PID=$!

# Give x11vnc more time to fully initialize
sleep 3

# Verify x11vnc process is running
if ! kill -0 $X11VNC_PID 2>/dev/null; then
  echo "ERROR: x11vnc process died"
  cat /tmp/x11vnc.log 2>/dev/null | tail -20
  exit 1
fi

# Wait for port to become available (more lenient check)
PORT_READY=0
for i in {1..20}; do
  if (ss -tuln 2>/dev/null | grep -q ":$VNC_PORT "); then
    PORT_READY=1
    break
  fi
  sleep 1
done

if [ $PORT_READY -eq 1 ]; then
  echo "✅ x11vnc started successfully on port $VNC_PORT (PID $X11VNC_PID)"
else
  echo "⚠️  x11vnc process running but port may not be fully ready. Continuing anyway..."
  echo "Last 20 lines of x11vnc log:"
  cat /tmp/x11vnc.log 2>/dev/null | tail -20
fi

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
