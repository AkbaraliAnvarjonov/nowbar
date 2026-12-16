// Hero'dagi jonli island: yopiq -> ochiq -> qo'shiq almashadi -> yopiq, tsikl bo'yicha.
// Ilovadagi xatti-harakatning soddalashtirilgan nusxasi (namunaviy qo'shiqlar bilan).
(() => {
  const tracks = [
    { title: 'Yulduzlar ostida', artist: 'NowBar', c1: '#fa5c73', c2: '#ffbd6b', acc: '#ffb36b', dur: 214 },
    { title: 'Tun shamoli', artist: 'NowBar', c1: '#4f6bff', c2: '#7fe3ff', acc: '#7cc4ff', dur: 187 },
    { title: 'Bahor kuyi', artist: 'NowBar', c1: '#16a34a', c2: '#c3ff7a', acc: '#5fe38a', dur: 242 },
  ];
  const $ = (id) => document.getElementById(id);
  const isl = $('isl'), meta = $('meta');
  const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
  const fmt = (s) => `${Math.floor(s / 60)}:${String(Math.floor(s % 60)).padStart(2, '0')}`;

  let i = 0, pos = 40, last = performance.now();

  function apply(t) {
    isl.style.setProperty('--c1', t.c1);
    isl.style.setProperty('--c2', t.c2);
    isl.style.setProperty('--acc', t.acc);
    $('t-title').textContent = t.title;
    $('t-artist').textContent = t.artist;
  }

  // Progress har kadrda yuradi (faqat ochiq paytda ko'rinadi).
  function tick(now) {
    const t = tracks[i];
    pos = Math.min(t.dur, pos + (now - last) / 1000);
    last = now;
    $('t-pos').textContent = fmt(pos);
    $('t-left').textContent = '-' + fmt(t.dur - pos);
    $('t-bar').style.width = (pos / t.dur) * 100 + '%';
    requestAnimationFrame(tick);
  }

  async function swap() {
    meta.classList.add('swap');
    await sleep(250);
    i = (i + 1) % tracks.length;
    pos = 3 + Math.random() * 20;
    apply(tracks[i]);
    meta.classList.remove('swap');
  }

  async function loop() {
    apply(tracks[i]);
    if (matchMedia('(prefers-reduced-motion: reduce)').matches) { isl.classList.add('open'); return; }
    for (;;) {
      await sleep(2000);
      isl.classList.add('open');   // sichqoncha notch'ga keldi
      await sleep(3000);
      await swap();                // ochiq paytda keyingi qo'shiq
      await sleep(2800);
      isl.classList.remove('open'); // sichqoncha ketdi
      await sleep(1600);
      await swap();                // yopiq holatda ham qo'shiq almashadi
    }
  }

  const clock = () => { const d = new Date(); $('clock').textContent = `${d.getHours()}:${String(d.getMinutes()).padStart(2, '0')}`; };
  clock(); setInterval(clock, 30000);
  requestAnimationFrame(tick);
  loop();
})();
