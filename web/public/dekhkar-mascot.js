/* Dekh Kar mascot: one file, no dependencies. Drawn from budget-tracker-icon.svg.
 *
 *   <dekh-mascot mood="thinking" interactive naps style="width:96px"></dekh-mascot>
 *
 *   m.mood = 'happy'              change how he feels
 *   m.react('surprised', 900)     feel something briefly, then go back
 *   m.progress = 0.4              coins pile up on his head: 0 to 1, or 'auto'; null drops them
 *   m.spent(320, 500)             pick the mood from money spent out of a budget
 *   m.lookAt(x, y)                look at a point on screen; lookAt() to stop
 *   DekhMascot.moods              every mood: { name: { label, use } }
 *   DekhMascot.svg('happy')       a still picture as SVG text; svg('happy', { bare: true }) without the tile
 *
 * tone="mint": mint tile in place of the grey one.   bare: only him, no tile.
 * interactive: follows the pointer; each tap drops a coin on his head; can be stroked.
 * naps: gets sleepy, then falls asleep.   Fires 'moodchange' with event.detail.mood.
 */
(() => {
  const N = 36, L = [127.45, 149.83], R = [181.45, 146.83], LEAN = -3.67, HW = 17.02, HH = 22.79, TAU = Math.PI * 2;
  // the icon's own eye, as top and bottom edges sampled left to right
  const TOP = [-21, -22.2, -22.6, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.8, -22.7, -22.7, -22.6, -22.6, -22.5, -22.4, -22.3, -22.2, -22.1, -21.9, -21.8, -21.6, -21.4, -21.2, -21, -20.7, -20.5, -20.2, -19.9, -19.7, -19.3, -19, -18.6, -18.3, -17.9, -17.4, -17, -16.5, -16, -15.5, -14.9, -14.3, -13.7, -13, -12.3, -11.5, -10.6, -9.7, -8.6, -7.4, -6.1, -4.4, -2.2, 2.8];
  const PUPIL = 'M-17.8 -10.5H-5.8C-1.1 -10.5 2.7 -6.7 2.7 -2.3Q2.7 -1.5 1.9 -1.5H-17.8C-23.6 -1.5 -23.6 -10.5 -17.8 -10.5Z';
  const RUPEE = 'M-7 -10H7.5M-7 -4.2H7.5M-7 -10H-2.5C5.6 -10 5.6 1.6 -2.5 1.6H-6.4L4.6 11.5';
  const ICON = 'M82 87.9934C39 115.994 3 137.994 3 137.994L-95 197V440H308L265.5 288.494C265.5 288.494 255.5 252.994 259.913 209.494C259.913 154.994 236.415 112.999 200 92.9935C170.918 77.0168 135.5 64.4939 82 87.9934Z';
  const WHOLE = b => `M82 88C46 107 28 150 26 208C25 246 21 270 18 ${b}H268C264 272 255.5 253 259.9 209.5C259.9 155 236.4 113 200 93C170.9 77 135.5 64.5 82 88Z`;
  const SIT = 'M82 88C46 107 28 150 26 208C25 238 22 254 20 268C18 288 28 298 48 299H238C258 298 268 288 266 268C263 248 257 238 259.9 209.5C259.9 155 236.4 113 200 93C170.9 77 135.5 64.5 82 88Z';

  // ---- every eye is 2N points (left to right over the top, then back), so any two can morph
  const eye = (o = {}) => {
    const { sx = 1, sy = 1, round = 0, top = -99, ta = 0, tc = 0, bot = 99, bc = 0 } = o, w = (round || HW) * sx, h = (round ? round * 1.12 : HH) * sy;
    const base = u => { if (round) return -h * Math.sqrt(Math.max(0, 1 - u * u)); const p = (u + 1) * 30, i = Math.min(59, Math.max(0, Math.floor(p))); return (TOP[i] + (TOP[i + 1] - TOP[i]) * (p - i)) * sy; };
    const under = u => round ? h * Math.sqrt(Math.max(0, 1 - u * u)) : (Math.abs(u) > .97 ? HH - (Math.abs(u) - .97) * 60 : HH) * sy;
    const T = u => Math.max(base(u), top + ta * u + tc * (1 - u * u)), B = u => Math.min(under(u), bot + bc * (1 - u * u));
    let a = null, b = 0;
    for (let i = 0; i <= 240; i++) { const u = -1 + i / 120; if (T(u) <= B(u) + .01) { if (a === null) a = u; b = u; } }
    if (a === null) { a = -.8; b = .8; }
    const us = [...Array(N)].map((_, i) => (a + b) / 2 - (b - a) / 2 * Math.cos(Math.PI * i / (N - 1)));
    return [...us.map(u => [u * w, Math.min(T(u), B(u))]), ...us.reverse().map(u => [u * w, Math.max(T(u), B(u))])];
  };
  const radial = f => [...Array(2 * N)].map((_, i) => { const a = Math.PI + TAU * i / (2 * N), r = f(a); return [r * Math.cos(a), r * Math.sin(a)]; });
  const cross = radial(a => { const q = ((a - Math.PI / 4) % (Math.PI / 2) + Math.PI / 2) % (Math.PI / 2), d = Math.min(q, Math.PI / 2 - q); return Math.min(23, 4.6 / Math.max(.17, Math.sin(d))); });
  const heart = (() => {
    const p = [...Array(400)].map((_, i) => { const t = Math.PI + TAU * i / 400; return [1.5 * 16 * Math.sin(t) ** 3, -1.5 * (13 * Math.cos(t) - 5 * Math.cos(2 * t) - 2 * Math.cos(3 * t) - Math.cos(4 * t)) - 2]; });
    return radial(a => { let r = 0, d = 9; for (const [x, y] of p) { const q = Math.abs(((Math.atan2(y, x) - a) % TAU + TAU + Math.PI) % TAU - Math.PI); if (q < d) { d = q; r = Math.hypot(x, y); } } return r; });
  })();

  // ---- moods. p = pupil [x, y, size] from its place in the icon; "ta" slants the lid: positive = cross, negative = sad
  const SMILE = { round: 21, bot: 6, bc: -18 }, SHUT = { round: 20, sy: .7, top: -2, tc: 11 };
  const M = {
    neutral:  { label: 'Side-eye', use: 'his resting face, straight from your icon' },
    happy:    { label: 'Happy', use: 'under budget today', e: SMILE, p: [6, 0, 0], move: 'sway' },
    payday:   { label: 'Payday', use: 'income added', e: { round: 23 }, p: [6, 0, 0], money: 1, look: [0, -4], move: 'bounce' },
    proud:    { label: 'Proud', use: 'a month finished under budget', e: { top: 1, tc: -3 }, p: [8, 13, .9], tilt: -4, look: [0, -8] },
    love:     { label: 'In love', use: 'a friend settled up', shape: heart, p: [6, 0, 0], move: 'pulse' },
    wink:     { label: 'Wink', use: 'a tip or shortcut', p: [7, 2, 1], r: SMILE, rp: [6, 0, 0], tilt: 4 },
    curious:  { label: 'Curious', use: 'searching transactions', p: [13, -2, 1], r: { sx: 1.18, sy: 1.18 }, tilt: 7 },
    counting: { label: 'Counting', use: 'adding up or importing', e: { sy: .9 }, p: [6, 9, 1], look: [0, 4], move: 'scan' },
    thinking: { label: 'Thinking', use: 'insights loading', p: [12, -4, 1], l: { top: -12 }, look: [4, -7], tilt: 3, move: 'ponder' },
    listening:{ label: 'Listening', use: 'voice entry is on', e: { sx: 1.08, sy: 1.08 }, p: [7, 4, 1], tilt: -6, move: 'pulse' },
    surprised:{ label: 'Surprised', use: 'a big expense', e: { round: 23, sy: 1.1 }, p: [8, 6, .8], look: [0, -6] },
    watchful: { label: 'Watchful', use: 'most of the budget is gone', e: { top: -7, bot: 13 }, p: [0, 7, 1], move: 'shifty' },
    worried:  { label: 'Worried', use: 'one more expense and you’re over', e: { sx: .95, top: -14, ta: -9 }, p: [6, 6, .85], move: 'shiver' },
    sad:      { label: 'Sad', use: 'over budget', e: { top: -6, ta: -13 }, p: [6, 14, .95], look: [0, 8], tilt: -3, sink: 10, move: 'slow' },
    angry:    { label: 'Angry', use: 'over budget, again', e: { sx: 1.08, top: -3, ta: 13 }, p: [7, 13, .9], move: 'shake' },
    bored:    { label: 'Bored', use: 'no transactions yet', e: { top: 0 }, p: [14, 12, 1], look: [8, 2], tilt: 4, sink: 4, move: 'slow' },
    confused: { label: 'Confused', use: 'no category, or no results', e: { sx: .82, sy: .82 }, p: [6, 3, .85], r: { sx: 1.15, sy: 1.12, top: -12, ta: 5 }, rp: [9, 6, 1], tilt: 9 },
    sleepy:   { label: 'Sleepy', use: 'idle for a while', e: { top: 5, ta: -2 }, p: [6, 13, 1], look: [0, 4], sink: 6, move: 'nod' },
    asleep:   { label: 'Asleep', use: 'a no-spend day', e: SHUT, p: [6, 0, 0], look: [0, 8], tilt: -4, sink: 12, move: 'breathe', shut: 1 },
    broke:    { label: 'Broke', use: 'something failed', shape: cross, p: [6, 0, 0], tilt: -5, sink: 8, move: 'spin', shut: 1 }
  };
  for (const m of Object.values(M)) {
    const f = o => ({ ...o, ta: -(o.ta || 0) });
    m.L = m.shape || eye({ ...m.e, ...m.l }); m.R = m.shape || eye(f({ ...(m.r && m.r.round ? {} : m.e), ...m.r }));
    m.p ||= [0, 0, 1]; m.rp ||= m.p; m.look ||= [0, 0]; m.tilt ||= 0; m.sink ||= 0; m.money ||= 0;
  }
  const path = p => 'M' + p.map(([x, y]) => x.toFixed(2) + ' ' + y.toFixed(2)).join('L') + 'Z';
  const COIN = '<rect x="-31" y="-12.6" width="62" height="12.6" rx="4.5" fill="#6fd875"/><path d="M-26.5 -12.6H26.5A4.5 4.5 0 0 1 31 -8.1V-7.6H-31V-8.1A4.5 4.5 0 0 1 -26.5 -12.6Z" fill="#a8f5a2"/><path d="M-21 -5V-2.6M-10.5 -5V-2.6M0 -5V-2.6M10.5 -5V-2.6M21 -5V-2.6" stroke="#2e7d32" stroke-width="2.2" stroke-linecap="round"/>';
  const MAX = 8, HEAD = [139, 82], STEP = 12.2;
  const mint = (a, b, k) => { const c = [[255, 255, 255], [168, 245, 162]]; return `rgb(${c[0].map((v, i) => Math.round(v + (c[1][i] - v) * k))})`; };

  let n = 0;
  const draw = (mood, { bare = false, tone = 'grey', sit = false } = {}) => {
    const u = 'dkm' + (++n), m = M[mood], k = m.look, bg = tone === 'mint' ? ['#D3FACF', '#A8F5A2'] : ['#F5F5F5', '#D9D9D9'];
    const one = (c, p, q, w) => `<g class="${w}" transform="translate(${c[0] + k[0]} ${c[1] + k[1]}) rotate(${LEAN})"><path class="w" d="${path(p)}" fill="${mint(0, 0, m.money)}"/><path class="p" d="${PUPIL}" fill="#000" transform="translate(${q[0]} ${q[1]}) translate(-7.5 -6) scale(${q[2]}) translate(7.5 6)"${q[2] ? '' : ' opacity="0"'}/><path class="m" d="${RUPEE}" stroke="#000" stroke-width="4" stroke-linecap="round" stroke-linejoin="round" opacity="${m.money}"/></g>`;
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${sit ? '6 60 272 248' : bare ? '0 0 300 330' : '0 0 300 300'}" fill="none" aria-hidden="true">${bare || sit ? '' : `<defs><clipPath id="${u}"><rect x="7" y="7" width="286" height="286" rx="68"/></clipPath></defs><rect width="300" height="300" rx="68" fill="${bg[0]}"/>`}<g${bare || sit ? '' : ` clip-path="url(#${u})"`}>${bare || sit ? '' : `<rect x="7" y="7" width="286" height="286" rx="68" fill="${bg[1]}"/>`}<g class="d"${sit ? '' : ` transform="translate(0 ${m.sink}) rotate(${m.tilt} 150 300)"`}><path d="${sit ? SIT : bare ? WHOLE(1200) : ICON}" fill="#000" stroke="#000"/><g${sit ? ` transform="translate(0 ${m.sink * .7}) rotate(${m.tilt} 154 148)"` : ''}>${one(L, m.L, m.p, 'l')}${one(R, m.R, m.rp, 'r')}</g></g><g class="c">${`<g opacity="0">${COIN}</g>`.repeat(MAX)}</g></g></svg>`;
  };

  class DekhMascot extends HTMLElement {
    static observedAttributes = ['mood', 'progress'];
    static moods = Object.fromEntries(Object.entries(M).map(([k, m]) => [k, { label: m.label, use: m.use }]));
    static eyes = Object.fromEntries(Object.entries(M).map(([k, m]) => [k, { L: m.L, R: m.R, p: m.p, rp: m.rp, shut: !!m.shut }]));
    static svg = (mood, o) => draw(M[mood] ? mood : 'neutral', o).replace(/<g class="c">.*?<\/g><\/g>/s, '');
    #base = 'neutral'; #now = 'neutral'; #timer = 0; #raf = 0; #last = 0; #t = 0; #aim = null; #blink = 0; #next = 2; #calm = 0; #rub = 0; #rubAt = 0; #px = null;
    #glance = [0, 0]; #glanceAt = 3; #napping = false; #off = []; #hop = 0; #s = null; #el = null; #still = null; #pile = 0; #pileAt = 0; #coins = [];

    get mood() { return this.#base; }
    set mood(v) { this.setAttribute('mood', v); }
    get progress() { const v = this.getAttribute('progress'); return v === null ? null : v === 'auto' ? v : Math.max(0, Math.min(1, +v || 0)); }
    set progress(v) { v == null ? this.removeAttribute('progress') : this.setAttribute('progress', v); }
    attributeChangedCallback(k, _, v) { if (k === 'progress') return this.#kick(); this.#base = M[v] ? v : 'neutral'; clearTimeout(this.#timer); this.#timer = 0; this.#wake(); this.#feel(this.#base); }

    connectedCallback() {
      const root = this.shadowRoot || this.attachShadow({ mode: 'open' }), bare = this.hasAttribute('bare');
      root.innerHTML = `<style>:host{display:inline-block;width:160px;aspect-ratio:${bare ? '300/330' : 1};border-radius:23%;-webkit-tap-highlight-color:transparent;user-select:none;-webkit-user-select:none}:host([interactive]){cursor:pointer;touch-action:pan-y}:host(:focus-visible){outline:3px solid #5B47D6;outline-offset:4px}svg{display:block;width:100%;height:100%${bare ? ';overflow:visible' : ''}}</style>` + draw(this.#now, { bare, tone: this.getAttribute('tone') || 'grey' });
      const q = s => root.querySelector(s), m = M[this.#now], side = s => ({ g: q('.' + s), w: q(`.${s} .w`), p: q(`.${s} .p`), m: q(`.${s} .m`) });
      this.#el = { d: q('.d'), l: side('l'), r: side('r'), c: [...q('.c').children] };
      this.#coins = this.#el.c.map(() => ({ on: 0, k: 0, x: 0, y: 0, r: 0, vx: 0, vy: 0 }));
      this.#s = { L: m.L.map(p => [...p]), R: m.R.map(p => [...p]), p: [...m.p], rp: [...m.rp], look: [...m.look], gaze: [0, 0], tilt: m.tilt, sink: m.sink, money: m.money };
      const on = (t, e, f, o) => { t.addEventListener(e, f, o); this.#off.push(() => t.removeEventListener(e, f, o)); };
      this.#still = matchMedia('(prefers-reduced-motion: reduce)'); on(this.#still, 'change', () => this.#kick());
      if (this.hasAttribute('interactive')) {
        this.tabIndex = 0; this.setAttribute('role', 'button');
        on(window, 'pointermove', e => { this.#calm = 0; this.#wake(); this.lookAt(e.clientX, e.clientY); }, { passive: true });
        on(window, 'pointerup', e => { if (e.pointerType !== 'mouse') setTimeout(() => { this.#aim = null; }, 900); }, { passive: true });
        on(window, 'keydown', () => { this.#calm = 0; this.#wake(); });
        on(this, 'pointermove', e => this.#stroke(e), { passive: true });
        on(this, 'pointerleave', () => { this.#px = null; });
        on(this, 'click', () => this.tap());
        on(this, 'keydown', e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); this.tap(); } });
      }
      this.#say(); this.#kick();
    }
    disconnectedCallback() { cancelAnimationFrame(this.#raf); this.#raf = 0; clearTimeout(this.#timer); this.#timer = 0; this.#off.splice(0).forEach(f => f()); }

    lookAt(x, y) { this.#aim = x == null ? null : [x, y]; this.#kick(); }
    react(mood, ms = 1200) { if (!M[mood]) return; clearTimeout(this.#timer); this.#feel(mood); this.#timer = setTimeout(() => { this.#timer = 0; this.#feel(this.#base); }, ms); }
    /* money spent out of a limit → how he feels about it */
    spent(amount, limit) { const k = limit > 0 ? amount / limit : 0; this.mood = k > 1.25 ? 'angry' : k > 1 ? 'sad' : k > .92 ? 'worried' : k > .75 ? 'watchful' : k > 0 ? 'happy' : 'asleep'; return this.mood; }
    /* a coin lands on his head; the seventh is one too many */
    tap() {
      this.#calm = 0; this.#hop = 1; if (this.#wake()) return this.react('surprised', 1100);
      this.#pile++; this.#pileAt = this.#t; const c = this.#pile;
      if (c >= 7) { this.spill(); this.react('broke', 2400); } else if (c >= 5) this.react('worried', 2600); else if (c >= 3) this.react('watchful', 1900);
      else { this.react('surprised', 1500); setTimeout(() => { if (this.#now === 'surprised') this.react('happy', 1500); }, 520); }
    }
    spill() { this.#pile = 0; for (const c of this.#coins) if (c.on === 1) { c.on = 2; c.vx = (Math.random() - .5) * 260; c.vy = -120 - Math.random() * 170; c.vr = (Math.random() - .5) * 620; } this.#kick(); }
    #stroke(e) {
      const t = performance.now(); if (t - this.#rubAt > 500) this.#rub = 0; this.#rubAt = t;
      if (this.#px) this.#rub += Math.abs(e.clientX - this.#px[0]) + Math.abs(e.clientY - this.#px[1]); this.#px = [e.clientX, e.clientY];
      if (this.#rub > this.clientWidth * 3.2) { this.#rub = 0; if (this.#now !== 'broke') this.react('love', 2200); }
    }
    #wake() { const w = this.#napping; if (w) { this.#napping = false; this.#feel(this.#base); } return w; }
    #feel(m) { if (m === this.#now) return; this.#now = m; this.#say(); this.#kick(); this.dispatchEvent(new CustomEvent('moodchange', { bubbles: true, detail: { mood: m } })); }
    #say() { this.setAttribute('aria-label', 'Dekh Kar mascot, ' + M[this.#now].label.toLowerCase() + (this.hasAttribute('interactive') ? '. Press to drop a coin on his head' : '')); if (!this.hasAttribute('role')) this.setAttribute('role', 'img'); }
    #kick() { if (!this.#raf && this.isConnected && this.#el) { this.#last = performance.now(); this.#raf = requestAnimationFrame(this.#tick); } }

    #tick = now => {
      this.#raf = 0; if (!this.isConnected) return;
      const dt = Math.min(.05, (now - this.#last) / 1000), still = this.#still.matches, m = M[this.#now], s = this.#s, E = this.#el, t = (this.#t += dt); this.#last = now;
      if (this.hasAttribute('naps') && !this.#timer && !still) { this.#calm += dt; if (this.#base === 'neutral' && this.#calm > 20) { this.#napping = true; this.#feel(this.#calm > 30 ? 'asleep' : 'sleepy'); } }
      if (this.#pile && t - this.#pileAt > 7) this.spill();
      // gaze: -1 to 1 each way; [-1, 0] is where the icon looks
      let g = null;
      if (this.#aim) { const r = this.getBoundingClientRect(), x = this.#aim[0] - r.left - r.width * .51, y = this.#aim[1] - r.top - r.height * .5, d = Math.hypot(x, y) || 1, k = Math.min(1, d / (r.width * .6 + 30)); g = [x / d * k, y / d * k]; }
      else if (!still && this.#now === 'neutral') { if (t > this.#glanceAt) { this.#glanceAt = t + 1.6 + Math.random() * 3; this.#glance = Math.random() < .55 ? null : [Math.random() * 2 - 1, Math.random() * 1.2 - .6]; } g = this.#glance; }
      // coins
      const pr = this.progress, room = this.hasAttribute('bare') ? MAX : 6; let want = Math.min(room, this.#pile), falling = null;
      if (pr !== null) { let v = pr; if (pr === 'auto') { const c = (t * .22) % 1.3; v = still ? .5 : c > 1 ? -1 : c; } want = v < 0 ? 0 : Math.min(room, Math.ceil(v * room - .001)); }
      const up = this.#coins.filter(c => c.on === 1).length; if (want < up && !this.#pile) this.spill();
      this.#coins.forEach((c, i) => {
        const below = i === 0 || (this.#coins[i - 1].on === 1 && this.#coins[i - 1].k > .55);
        if (!c.on && i < want && below) { c.on = 1; c.k = still ? 1 : 0; c.r = (Math.random() - .5) * 30; c.dx = (Math.random() - .5) * 7; }
        if (c.on === 1) {
          const was = c.k; c.k = Math.min(1, c.k + dt * 2.6); if (was < 1 && c.k === 1) this.#hop = Math.max(this.#hop, .55); if (c.k < 1) falling = c;
          const q = c.k * c.k, w = still ? 0 : Math.sin(t * 2.1 + i * .22) * i * i * .16;
          c.x = HEAD[0] + c.dx + w; c.y = HEAD[1] - i * STEP - (1 - q) * 230; c.a = c.r * (1 - q) - 2 + w * .5;
        } else if (c.on === 2) { c.vy += 1150 * dt; c.x += c.vx * dt; c.y += c.vy * dt; c.a += c.vr * dt; if (c.y > 460 || still) c.on = 0; }
      });
      if (pr !== null && up + (falling ? 1 : 0) > 0 && !m.shut) g = falling ? [.15, -1] : [Math.sin(t * 1.3) * .5, -.95];
      // small movements that belong to a mood
      let dx = 0, dy = 0, rot = 0, sc = 1, ex = 0, ey = 0, spin = 0;
      if (!still) {
        dy = Math.sin(t * 1.7) * 1.4;
        switch (m.move) {
          case 'sway': rot = Math.sin(t * 5) * 2; break;
          case 'bounce': dy = -Math.abs(Math.sin(t * 7)) * 11 + 2; rot = Math.sin(t * 7) * 2; break;
          case 'pulse': sc = 1 + Math.max(0, Math.sin(t * 6)) * .1; break;
          case 'ponder': ex = Math.sin(t * 1.3) * 7 - 4; break;
          case 'scan': { const p = (t * .8) % 1; ex = p < .82 ? -7 + 15 * p / .82 : 8 - 15 * (p - .82) / .18; break; }
          case 'shiver': dx = Math.sin(t * 46); break;
          case 'shake': dx = Math.sin(t * 30) * 1.4; break;
          case 'shifty': ex = 7 + Math.max(-1, Math.min(1, Math.sin(t * 1.9) * 3)) * 8; break;
          case 'nod': dy = 2 + Math.max(0, Math.sin(t * 1.4)) ** 3 * 9; break;
          case 'slow': dy = 2 + Math.sin(t * 1.1) * 2; break;
          case 'breathe': dy = Math.sin(t * 1.5) * 4; break;
          case 'spin': spin = t * 150; rot = Math.sin(t * 3) * 3; break;
        }
        this.#hop = Math.max(0, this.#hop - dt * 3.4); dy += Math.sin(this.#hop * Math.PI) * 7;
      }
      const a = still ? 1 : 1 - Math.exp(-dt * 13), to = (v, w, f = a) => v + (w - v) * f;
      const aim = q => g && !m.shut ? [q[2] && !m.free ? 7 + g[0] * 8 : q[0], q[2] ? 3 + g[1] * 11 + Math.max(0, (q[1] - 8) * .6) : q[1], q[2]] : q;
      for (const [k, q] of [['L', m.L], ['R', m.R]]) for (let i = 0; i < 2 * N; i++) { const p = s[k][i]; p[0] = to(p[0], q[i][0]); p[1] = to(p[1], q[i][1]); }
      for (const [k, q] of [['p', aim(m.p)], ['rp', aim(m.rp)]]) for (const i of [0, 1, 2]) s[k][i] = to(s[k][i], q[i]);
      for (const i of [0, 1]) { s.look[i] = to(s.look[i], m.look[i]); s.gaze[i] = to(s.gaze[i], g && !m.shut ? g[i] : 0, a * .7); }
      s.tilt = to(s.tilt, m.tilt, a * .7); s.sink = to(s.sink, m.sink + (pr !== null && !this.hasAttribute('bare') ? 16 : 0), a * .6); s.money = to(s.money, m.money);
      let bl = 1;
      if (!still && !m.shut) { if (t > this.#next) { this.#blink = 1; this.#next = t + 2 + Math.random() * 4; } if (this.#blink > 0) { this.#blink -= dt * 6.5; bl = this.#blink <= 0 ? 1 : Math.max(.06, Math.abs(this.#blink * 2 - 1)); } }
      const X = s.look[0] + s.gaze[0] * 6, Y = s.look[1] + s.gaze[1] * 5, dot = m.shape || !m.p[2] && !m.rp[2];
      const face = (e, c, pts, q, d) => {
        e.g.setAttribute('transform', `translate(${(c[0] + X).toFixed(2)} ${(c[1] + Y).toFixed(2)}) rotate(${(LEAN + d * spin).toFixed(1)}) scale(${sc.toFixed(3)} ${(sc * bl).toFixed(3)})`);
        e.w.setAttribute('d', path(pts)); e.w.setAttribute('fill', mint(0, 0, s.money)); e.m.setAttribute('opacity', s.money.toFixed(2));
        e.p.setAttribute('transform', `translate(${(q[0] + (dot ? 0 : ex)).toFixed(2)} ${(q[1] + ey).toFixed(2)}) translate(-7.5 -6) scale(${Math.max(0, q[2]).toFixed(3)}) translate(7.5 6)`); e.p.setAttribute('opacity', q[2] < .05 ? 0 : 1);
      };
      face(E.l, L, s.L, s.p, 1); face(E.r, R, s.R, s.rp, -1);
      const bx = dx + s.gaze[0] * 2, by = dy + s.sink + s.gaze[1], br = s.tilt + rot + s.gaze[0] * 1.2, turn = `translate(${bx.toFixed(2)} ${by.toFixed(2)}) rotate(${br.toFixed(2)} 150 300)`;
      E.d.setAttribute('transform', turn);
      this.#coins.forEach((c, i) => { E.c[i].setAttribute('opacity', c.on ? 1 : 0); if (c.on) E.c[i].setAttribute('transform', `${c.on === 1 ? turn + ' ' : ''}translate(${c.x.toFixed(1)} ${c.y.toFixed(1)}) rotate(${c.a.toFixed(1)})`); });
      if (!still) this.#raf = requestAnimationFrame(this.#tick);
    };
  }
  window.DekhMascot = DekhMascot;
  if (!customElements.get('dekh-mascot')) customElements.define('dekh-mascot', DekhMascot);
})();
