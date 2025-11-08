const express = require('express');
const http = require('http');
const path = require('path');
const { spawn } = require('child_process');
const WebSocket = require('ws');
const net = require('net');
const ProfileManager = require('./ProfileManager');
const AuthManager = require('./middleware/auth');
const createProfileRoutes = require('./routes/profiles');

const app = express();
const PORT = 5000;
const VNC_HOST = 'localhost';
const VNC_PORT = 5900;

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static('public'));
app.use('/novnc', express.static('novnc'));

const profileManager = new ProfileManager();
const authManager = new AuthManager();

Promise.all([
  profileManager.initialize(),
  authManager.initialize()
]).then(() => {
  console.log('Profile Manager and Auth Manager ready');
}).catch(err => {
  console.error('Failed to initialize managers:', err);
});

app.use('/api', authManager.middleware(), createProfileRoutes(profileManager));

app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

app.get('/manager.html', (req, res) => {
  const apiKeyFromHeader = req.get('X-API-Key');
  const apiKeyFromQuery = req.query.api_key;
  
  if (!authManager.validateApiKey(apiKeyFromHeader) && !authManager.validateApiKey(apiKeyFromQuery)) {
    return res.status(401).send(`
      <!DOCTYPE html>
      <html>
      <head><title>Unauthorized</title></head>
      <body style="font-family: sans-serif; padding: 40px; text-align: center;">
        <h1>🔒 Authentication Required</h1>
        <p>Please provide your API key to access the Profile Manager.</p>
        <p style="margin-top: 30px;">Add <code>?api_key=YOUR_KEY</code> to the URL</p>
        <p style="color: #666; margin-top: 20px;">Check the server console logs for your API key.</p>
      </body>
      </html>
    `);
  }
  
  const fs = require('fs');
  const managerPath = path.join(__dirname, 'manager.html');
  let html = fs.readFileSync(managerPath, 'utf8');
  
  html = html.replace(
    "let apiKey = '';",
    `let apiKey = '${authManager.apiKey}';`
  );
  
  res.setHeader('Content-Type', 'text/html');
  res.setHeader('Cache-Control', 'no-cache, no-store, must-revalidate');
  res.send(html);
});

app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Cloud Browser is running' });
});

app.post('/api/send-key', (req, res) => {
  const { key } = req.body;
  
  if (!key) {
    return res.status(400).json({ error: 'Key parameter required' });
  }
  
  const { exec } = require('child_process');
  const display = process.env.DISPLAY || ':99';
  
  exec(`DISPLAY=${display} xdotool key ${key}`, (error, stdout, stderr) => {
    if (error) {
      console.error('Error sending key:', error);
      return res.status(500).json({ error: 'Failed to send key', details: error.message });
    }
    res.json({ success: true, key });
  });
});

const server = http.createServer(app);

const wss = new WebSocket.Server({ 
  server,
  path: '/websockify'
});

console.log('WebSocket server configured on path /websockify');

wss.on('connection', (ws) => {
  console.log('New WebSocket connection for VNC');
  
  let messageQueue = [];
  let flushTimer = null;
  
  const vncSocket = net.createConnection({
    host: VNC_HOST,
    port: VNC_PORT
  });

  vncSocket.setNoDelay(true);

  vncSocket.on('connect', () => {
    console.log('Connected to VNC server');
  });

  const flushMessages = () => {
    if (messageQueue.length > 0 && ws.readyState === WebSocket.OPEN) {
      const combined = Buffer.concat(messageQueue);
      ws.send(combined, { binary: true });
      messageQueue = [];
    }
    flushTimer = null;
  };

  vncSocket.on('data', (data) => {
    if (ws.readyState === WebSocket.OPEN) {
      messageQueue.push(data);
      
      if (messageQueue.length >= 5 || data.length > 8192) {
        if (flushTimer) {
          clearTimeout(flushTimer);
          flushTimer = null;
        }
        flushMessages();
      } else if (!flushTimer) {
        flushTimer = setTimeout(flushMessages, 16);
      }
    }
  });

  ws.on('message', (message) => {
    vncSocket.write(message);
  });

  ws.on('close', () => {
    console.log('WebSocket connection closed');
    if (flushTimer) clearTimeout(flushTimer);
    vncSocket.end();
  });

  vncSocket.on('close', () => {
    console.log('VNC connection closed');
    if (flushTimer) clearTimeout(flushTimer);
    ws.close();
  });

  vncSocket.on('error', (err) => {
    console.error('VNC socket error:', err.message);
    if (flushTimer) clearTimeout(flushTimer);
    ws.close();
  });

  ws.on('error', (err) => {
    console.error('WebSocket error:', err.message);
    if (flushTimer) clearTimeout(flushTimer);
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
  profileManager.close();
  server.close(() => {
    process.exit(0);
  });
});

process.on('SIGINT', () => {
  console.log('Shutting down gracefully...');
  profileManager.close();
  process.exit(0);
});
