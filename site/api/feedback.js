// POST /api/feedback - NowBar ilovasidagi "Fikr bildirish" formasidan keladi va GitHub issue ochadi.
// GitHub token faqat shu yerda, Vercel'ning GITHUB_TOKEN maxfiy o'zgaruvchisida turadi (ilovada emas).
// Token: fine-grained, faqat khabibkhanov/nowbar repo'si, faqat "Issues: Read and write".

const REPO = 'khabibkhanov/nowbar';
const TYPES = {
  bug: { label: 'bug', title: 'Xato' },
  idea: { label: 'enhancement', title: 'Taklif' },
  other: { label: 'feedback', title: 'Fikr' },
};
const LIMIT = { max: 5, windowMs: 60 * 60 * 1000 }; // bir IP dan soatiga 5 ta
const hits = new Map(); // oddiy cheklov: bitta server instansiyasi ichida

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

module.exports = async (req, res) => {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Faqat POST' });

  const ip = String(req.headers['x-forwarded-for'] || '').split(',')[0].trim() || 'unknown';
  if (rateLimited(ip)) return res.status(429).json({ error: "Juda ko'p xabar. Birozdan keyin urinib ko'ring." });

  const { type, message, contact, diagnostics } = req.body || {};
  const kind = TYPES[type];
  const diag = validDiagnostics(diagnostics);
  if (!kind || typeof message !== 'string' || message.trim().length < 3 || message.length > 5000
      || (contact != null && (typeof contact !== 'string' || contact.length > 200)) || diag === null) {
    return res.status(400).json({ error: "Xabar noto'g'ri" });
  }

  const token = process.env.GITHUB_TOKEN;
  if (!token) return res.status(503).json({ error: 'Server sozlanmagan' });

  const text = defuse(message.trim());
  const firstLine = text.split('\n')[0].slice(0, 70);
  const lines = [text, ''];
  if (contact && contact.trim()) lines.push(`**Aloqa:** ${defuse(contact.trim())}`, '');
  const diagEntries = Object.entries(diag);
  if (diagEntries.length) {
    lines.push('<details><summary>Texnik ma\'lumot</summary>', '', '| | |', '|---|---|');
    for (const [k, v] of diagEntries) lines.push(`| ${defuse(k)} | ${defuse(v).replace(/\|/g, '\\|')} |`);
    lines.push('', '</details>');
  }
  lines.push('', '_NowBar ilovasidagi "Fikr bildirish" orqali yuborildi._');

  const gh = await fetch(`https://api.github.com/repos/${REPO}/issues`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      Accept: 'application/vnd.github+json',
      'User-Agent': 'nowbar-feedback',
      'X-GitHub-Api-Version': '2022-11-28',
    },
    body: JSON.stringify({ title: `[${kind.title}] ${firstLine}`, body: lines.join('\n'), labels: [kind.label] }),
  });
  if (!gh.ok) {
    console.error('GitHub', gh.status, await gh.text());
    return res.status(502).json({ error: "Xabarni saqlab bo'lmadi" });
  }
  return res.status(201).json({ ok: true });
};
