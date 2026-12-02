const UPSTREAM_ORIGIN = 'https://verdi-voice-agent.ai.studio';

module.exports = async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.statusCode = 204;
    res.end();
    return;
  }

  if (req.method === 'GET') {
    try {
      const upstream = await fetch(`${UPSTREAM_ORIGIN}/api/voices`);
      const text = await upstream.text();
      res.statusCode = upstream.status;
      res.setHeader('Content-Type', 'application/json');
      res.end(text);
    } catch (err) {
      res.statusCode = 502;
      res.setHeader('Content-Type', 'application/json');
      res.end(JSON.stringify({ error: err && err.message ? err.message : 'Upstream voices unavailable' }));
    }
    return;
  }

  if (req.method !== 'POST') {
    res.statusCode = 405;
    res.setHeader('Content-Type', 'application/json');
    res.end(JSON.stringify({ error: 'Method Not Allowed' }));
    return;
  }

  try {
    let payload = req.body;
    if (!payload) {
      const chunks = [];
      for await (const chunk of req) {
        chunks.push(Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk));
      }
      const raw = Buffer.concat(chunks).toString('utf8');
      payload = raw ? JSON.parse(raw) : {};
    } else if (typeof payload === 'string') {
      payload = JSON.parse(payload);
    }

    const bodyText = JSON.stringify({
      text: String(payload.text || ''),
      voice: String(payload.voice || 'visionary'),
    });

    const controller = new AbortController();
    req.on('close', () => controller.abort());

    const upstream = await fetch(`${UPSTREAM_ORIGIN}/api/agent/respond-stream`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: bodyText,
      signal: controller.signal,
    });

    res.statusCode = upstream.status;
    res.setHeader('Content-Type', upstream.headers.get('content-type') || 'text/event-stream; charset=utf-8');
    res.setHeader('Cache-Control', 'no-cache, no-transform');

    if (!upstream.body) {
      const text = await upstream.text();
      res.end(text);
      return;
    }

    const reader = upstream.body.getReader();
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      if (value) {
        res.write(Buffer.from(value));
      }
    }
    res.end();
  } catch (err) {
    if (err && err.name === 'AbortError') {
      res.end();
      return;
    }
    if (!res.headersSent) {
      res.statusCode = 502;
      res.setHeader('Content-Type', 'application/json');
    }
    res.end(`data: ${JSON.stringify({ type: 'error', message: err && err.message ? err.message : 'Relay error' })}\n\n`);
  }
};
