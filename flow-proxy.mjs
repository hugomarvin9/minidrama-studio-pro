// Proxy CORS local para flow-mcp (que no envía cabeceras CORS).
//
// Uso:  node flow-proxy.mjs            (escucha en 127.0.0.1:8790)
//       FLOW_PROXY_PORT=8791 node flow-proxy.mjs
//
// Enrutado: /proxy/<puerto>/<ruta>  ->  http://127.0.0.1:<puerto>/<ruta>
// Una instancia de flow-mcp por cuenta Google (puertos 8787, 8788, ...),
// cada una con su FLOW_MCP_HOME y su npm run login.
// Además sirve /local-config.json (image-api.local.json, ignorado por git).
import http from 'node:http';
import { readFileSync } from 'node:fs';

const PORT = Number(process.env.FLOW_PROXY_PORT || 8790);
const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET,POST,PUT,DELETE,OPTIONS',
  'Access-Control-Allow-Headers': '*',
  'Access-Control-Allow-Private-Network': 'true'
};

http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') { res.writeHead(204, CORS); res.end(); return; }
  // Config local del usuario (clave de API de imágenes etc.): solo se sirve a localhost.
  if (req.url.startsWith('/local-config.json')) {
    try {
      const cfg = readFileSync(new URL('./image-api.local.json', import.meta.url), 'utf8');
      res.writeHead(200, { ...CORS, 'Content-Type': 'application/json', 'Cache-Control': 'no-store' });
      res.end(cfg);
    } catch {
      res.writeHead(404, CORS);
      res.end('{}');
    }
    return;
  }
  const m = req.url.match(/^\/proxy\/(\d+)(\/.*)?$/);
  if (!m) {
    res.writeHead(404, CORS);
    res.end('uso: /proxy/<puerto>/<ruta>  p.ej. /proxy/8787/api/status');
    return;
  }
  const target = `http://127.0.0.1:${m[1]}${m[2] || '/'}`;
  const chunks = [];
  for await (const c of req) chunks.push(c);
  try {
    const headers = {};
    for (const [k, v] of Object.entries(req.headers)) {
      if (/^(host|connection|origin|referer|content-length)$/i.test(k)) continue;
      headers[k] = v;
    }
    const up = await fetch(target, {
      method: req.method,
      headers,
      body: ['GET', 'HEAD'].includes(req.method) ? undefined : Buffer.concat(chunks)
    });
    const buf = Buffer.from(await up.arrayBuffer());
    res.writeHead(up.status, {
      ...CORS,
      'Content-Type': up.headers.get('content-type') || 'application/octet-stream'
    });
    res.end(buf);
  } catch (err) {
    res.writeHead(502, CORS);
    res.end(JSON.stringify({ error: `flow-proxy: no hay nada en ${target} (${err.message})` }));
  }
}).listen(PORT, '127.0.0.1', () => {
  console.log(`flow-proxy escuchando en http://127.0.0.1:${PORT}  (/proxy/<puerto>/<ruta>)`);
});