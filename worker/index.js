// nowbar.renth.uz - Cloudflare Worker.
// Statik sayt (site/) Cloudflare tomonidan to'g'ridan-to'g'ri beriladi; Worker faqat /api/* uchun ishlaydi.
// POST /api/feedback - NowBar ilovasidagi "Fikr bildirish" formasidan keladi va private repo'da issue ochadi.
// GitHub token faqat Worker secret'ida (GITHUB_TOKEN): fine-grained, faqat nowbar-feedback, "Issues: Read and write".

const REPO = 'khabibkhanov/nowbar-feedback';
const TYPES = {
  bug: { label: 'bug', title: 'Xato' },
  idea: { label: 'enhancement', title: 'Taklif' },
  other: { label: 'feedback', title: 'Fikr' },
};
const LIMIT = { max: 5, windowMs: 60 * 60 * 1000 }; // bir IP dan soatiga 5 ta
const hits = new Map(); // oddiy cheklov: bitta isolate ichida

function rateLimited(ip) {
  const now = Date.now();
  const recent = (hits.get(ip) || []).filter((t) => now - t < LIMIT.windowMs);
  if (recent.length >= LIMIT.max) return true;
  recent.push(now);
  hits.set(ip, recent);
  return false;
}

// Foydalanuvchi matnidagi @mention'lar GitHub'da begona odamlarga bildirishnoma yubormasin.
const defuse = (text) => text.replace(/@/g, '@​');

function validDiagnostics(d) {
  if (d == null) return {};
  if (typeof d !== 'object' || Array.isArray(d)) return null;
  const entries = Object.entries(d);
  if (entries.length > 20) return null;
  for (const [k, v] of entries) {
    if (typeof v !== 'string' || k.length > 40 || v.length > 200) return null;
  }
  return d;
}

const json = (status, body) => Response.json(body, { status });

async function feedback(request, env) {
  if (request.method !== 'POST') return json(405, { error: 'Faqat POST' });

  const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
  if (rateLimited(ip)) return json(429, { error: "Juda ko'p xabar. Birozdan keyin urinib ko'ring." });

  let body;
  try { body = await request.json(); } catch { return json(400, { error: "Xabar noto'g'ri" }); }
  const { type, message, contact, diagnostics } = body || {};
  const kind = TYPES[type];
  const diag = validDiagnostics(diagnostics);
  if (!kind || typeof message !== 'string' || message.trim().length < 3 || message.length > 5000
      || (contact != null && (typeof contact !== 'string' || contact.length > 200)) || diag === null) {
    return json(400, { error: "Xabar noto'g'ri" });
  }
  if (!env.GITHUB_TOKEN) return json(503, { error: 'Server sozlanmagan' });

  const text = defuse(message.trim());
  const firstLine = text.split('\n')[0].slice(0, 70);
  const lines = [text, ''];
  if (contact && contact.trim()) lines.push(`**Aloqa:** ${defuse(contact.trim())}`, '');
  const diagEntries = Object.entries(diag);
  if (diagEntries.length) {
    lines.push("<details><summary>Texnik ma'lumot</summary>", '', '| | |', '|---|---|');
    for (const [k, v] of diagEntries) lines.push(`| ${defuse(k)} | ${defuse(v).replace(/\|/g, '\\|')} |`);
    lines.push('', '</details>');
  }
  lines.push('', '_NowBar ilovasidagi "Fikr bildirish" orqali yuborildi._');

  const gh = await fetch(`https://api.github.com/repos/${REPO}/issues`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${env.GITHUB_TOKEN}`,
      Accept: 'application/vnd.github+json',
      'User-Agent': 'nowbar-feedback',
      'X-GitHub-Api-Version': '2022-11-28',
    },
    body: JSON.stringify({ title: `[${kind.title}] ${firstLine}`, body: lines.join('\n'), labels: [kind.label] }),
  });
  if (!gh.ok) {
    console.error('GitHub', gh.status, await gh.text());
    return json(502, { error: "Xabarni saqlab bo'lmadi" });
  }
  return json(201, { ok: true });
}

export default {
  async fetch(request, env) {
    const { pathname } = new URL(request.url);
    if (pathname === '/api/feedback') return feedback(request, env);
    return json(404, { error: 'Topilmadi' });
  },
};
