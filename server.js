const express = require('express');
const http = require('http');
const path = require('path');
const { spawn } = require('child_process');
const WebSocket = require('ws');
const net = require('net');

const app = express();
const PORT = 5000;
const VNC_HOST = 'localhost';
const VNC_PORT = 5900;

app.use(express.static('public'));
app.use('/novnc', express.static('novnc'));

app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Cloud Browser is running' });
});

const server = http.createServer(app);

const wss = new WebSocket.Server({ 
  server,
  path: '/websockify'
});

console.log('WebSocket server configured on path /websockify');

wss.on('connection', (ws) => {
  console.log('New WebSocket connection for VNC');
  
  const vncSocket = net.createConnection({
    host: VNC_HOST,
    port: VNC_PORT
  });

  vncSocket.on('connect', () => {
    console.log('Connected to VNC server');
  });

  vncSocket.on('data', (data) => {
    if (ws.readyState === WebSocket.OPEN) {
      ws.send(data, { binary: true });
    }
  });

  ws.on('message', (message) => {
    vncSocket.write(message);
  });

  ws.on('close', () => {
    console.log('WebSocket connection closed');
    vncSocket.end();
  });

  vncSocket.on('close', () => {
    console.log('VNC connection closed');
    ws.close();
  });

  vncSocket.on('error', (err) => {
    console.error('VNC socket error:', err.message);
    ws.close();
  });

  ws.on('error', (err) => {
    console.error('WebSocket error:', err.message);
    vncSocket.end();
  });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Cloud Browser server running on http://0.0.0.0:${PORT}`);
  console.log('WebSocket proxy integrated on /websockify path');
  console.log('Starting VNC and browser services...');
  
  const vncProcess = spawn('./start-vnc.sh', {
    stdio: 'inherit',
    shell: true
  });

  vncProcess.on('error', (err) => {
    console.error('Failed to start VNC:', err);
  });
});

process.on('SIGTERM', () => {
  console.log('Shutting down gracefully...');
  server.close(() => {
    process.exit(0);
  });
});
