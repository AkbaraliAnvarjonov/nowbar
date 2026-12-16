// Vaqtinchalik (o'tish davri): 1.5.0 dan oldingi NowBar'lar fikrni shu manzilga yuboradi.
// Endi fikrlar nowbar.renth.uz'da qabul qilinadi, bu yerda faqat o'sha yerga uzatiladi.
module.exports = async (req, res) => {
  const r = await fetch('https://nowbar.renth.uz/api/feedback', {
    method: req.method,
    headers: { 'Content-Type': 'application/json' },
    body: req.method === 'POST' ? JSON.stringify(req.body || {}) : undefined,
  });
  res.status(r.status).send(await r.text());
};
