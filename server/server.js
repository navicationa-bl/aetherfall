// Aetherfall online relay (WebSocket). Usage: cd server && npm install && npm start  (PORT env optional, default 8080)
// In the game: Ayarlar > Çevrimiçi > ws://SUNUCU_IP:8080
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { WebSocketServer } from 'ws';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const DIST = path.resolve(__dirname, 'public');
const PORT = Number(process.env.PORT || 8080);
const MAX_PLAYERS = Number(process.env.MAX_PLAYERS || 64);
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.png': 'image/png', '.svg': 'image/svg+xml', '.webmanifest': 'application/manifest+json', '.ico': 'image/x-icon' };

const server = http.createServer((req, res) => {
  const url = decodeURIComponent((req.url || '/').split('?')[0]);
  if (url === '/health') { res.writeHead(200, { 'content-type': 'application/json' }); res.end(JSON.stringify({ ok: true, players: clients.size })); return; }
  let file = path.join(DIST, url === '/' ? 'index.html' : url);
  if (!file.startsWith(DIST)) { res.writeHead(403); res.end(); return; }
  fs.stat(file, (err, st) => {
    if (err || !st.isFile()) file = path.join(DIST, 'index.html');
    fs.readFile(file, (e, data) => {
      if (e) { res.writeHead(404); res.end('Aetherfall sunucusu çalışıyor. Oyundan ws:// adresiyle bağlanın.'); return; }
      res.writeHead(200, { 'content-type': TYPES[path.extname(file)] || 'application/octet-stream' }); res.end(data);
    });
  });
});

const wss = new WebSocketServer({ server, maxPayload: 4096 });
const clients = new Map(); let nextId = 1;
const clean = (s, n) => String(s || '').replace(/[<>]/g, '').slice(0, n);

wss.on('connection', (ws) => {
  if (clients.size >= MAX_PLAYERS) { ws.close(1013, 'full'); return; }
  const c = { id: nextId++, ws, name: 'Yolcu', x: 0, y: 0, z: 0, r: 0, s: 0, c: 'kael', lastChat: 0 };
  clients.set(c.id, c);
  ws.send(JSON.stringify({ t: 'welcome', id: c.id, count: clients.size }));
  ws.on('message', (raw) => {
    let m; try { m = JSON.parse(raw); } catch { return; }
    if (m.t === 'join') { c.name = clean(m.name, 20) || 'Yolcu'; c.c = clean(m.char, 16); broadcast({ t: 'chat', name: 'Sistem', text: `${c.name} Talvera'ya katıldı.` }); }
    else if (m.t === 'st') { for (const k of ['x', 'y', 'z', 'r', 's']) if (Number.isFinite(m[k])) c[k] = m[k]; c.c = clean(m.c, 16); }
    else if (m.t === 'chat') { const now = Date.now(); if (now - c.lastChat < 800) return; c.lastChat = now; broadcast({ t: 'chat', name: c.name, text: clean(m.text, 200) }); }
  });
  ws.on('close', () => { clients.delete(c.id); broadcast({ t: 'leave', id: c.id }); });
});
function broadcast(o) { const s = JSON.stringify(o); for (const c of clients.values()) if (c.ws.readyState === 1) c.ws.send(s); }
setInterval(() => {
  const players = [...clients.values()].map((c) => ({ id: c.id, n: c.name, x: c.x, y: c.y, z: c.z, r: c.r, s: c.s, c: c.c }));
  broadcast({ t: 'state', players });
}, 100);
server.listen(PORT, () => console.log(`Aetherfall sunucusu http://localhost:${PORT} (ws aynı port)`));
