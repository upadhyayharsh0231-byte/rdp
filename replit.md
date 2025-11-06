# Cloud Browser Project

## Overview
A cloud-based browser system that provides full interactive access to a real Chromium browser instance via VNC protocol. Users can control the browser remotely through a web interface with complete mouse and keyboard interaction.

## Architecture

### Components
1. **Xvfb (Virtual Framebuffer)**: Creates a virtual display (:99) for running the browser headlessly
2. **Chromium Browser**: Real browser instance running on the virtual display
3. **x11vnc**: VNC server that streams the virtual display
4. **WebSocket Proxy**: Bridges VNC protocol to WebSockets for web access
5. **noVNC Client**: Web-based VNC viewer embedded in the interface
6. **Express Server**: Hosts the web interface and static files

### Technology Stack
- **Backend**: Node.js with Express
- **VNC Server**: x11vnc
- **Display**: Xvfb (X Virtual Framebuffer)
- **Browser**: Chromium
- **Client**: noVNC (HTML5 VNC client)
- **WebSocket**: ws library for WebSocket-to-VNC proxy

## Project Structure
```
/
├── server.js                 # Main Express server
├── websockify-proxy.js       # WebSocket-to-VNC proxy
├── start-vnc.sh             # VNC and browser startup script
├── package.json             # Node.js dependencies
├── public/
│   └── index.html           # Web interface
└── novnc/                   # noVNC client library
```

## Configuration

### Display Settings
- Display: :99
- Resolution: 1920x1080x24
- VNC Port: 5900 (internal)
- WebSocket Port: 6080
- Web Server Port: 5000

### Browser Settings
- Chromium with flags: --no-sandbox, --disable-dev-shm-usage, --disable-gpu
- Maximized window mode
- No first-run wizard
- **Persistent profile**: Stored in ~/cloud-browser-data (logins, cookies, history saved forever)

## How It Works

1. **Startup Sequence**:
   - Express server starts on port 5000
   - start-vnc.sh launches Xvfb virtual display
   - x11vnc server attaches to the display
   - Chromium browser opens on the virtual display
   - WebSocket proxy connects VNC to web clients

2. **User Connection**:
   - User accesses web interface
   - noVNC client connects via WebSocket to proxy
   - Proxy forwards VNC protocol to x11vnc server
   - User sees and controls real browser in real-time

## Features
- Full interactive browser control via VNC
- No automation or headless mode - real browser instance
- Mouse and keyboard support
- **Best quality mode**: Maximum image quality (quality=9, compression=0)
- **Dual view modes**: 
  - Scaled mode (default): Fits browser to window
  - Scrolling mode: Native resolution with scrollbars for scrolling
- Fullscreen mode support
- Auto-connect on page load
- Auto-reconnect on connection drop
- Connection refresh capability

## Quality Settings
- **JPEG Quality**: 9 (highest, 0-9 range)
- **Compression**: 0 (no compression for best quality)
- **Reconnect**: Enabled for automatic recovery

## Recent Changes
- 2025-11-06: **Enabled persistent logins** - All logins, cookies, and browsing data now saved permanently in ~/cloud-browser-data
- 2025-11-06: Added best quality settings (quality=9, compression=0)
- 2025-11-06: Added scrolling mode toggle for native resolution viewing
- 2025-11-06: Fixed Chromium profile lock issue
- 2025-11-06: Initial project setup with VNC-based cloud browser implementation

## User Preferences
- None specified yet

## Notes
- This is a real browser instance, not headless or automated
- VNC provides pixel-perfect rendering and full interactivity
- The browser runs continuously while the server is active
- All interactions are real-time with minimal latency
