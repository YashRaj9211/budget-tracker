/* Dekh Kar loading screen. Needs dekhkar-mascot.js first.
 *
 * He eats the coins and grows. When the app is ready he fills the screen, blinks, and you go in through his eye.
 *
 *   <dekh-loader id="loader" fixed></dekh-loader>
 *   loader.progress = 0.4;        optional; leave it out if you can't measure it
 *   await loader.done();          plays the ending, then the loader removes itself
 *   loader.fail('Couldn’t load your budget');   he coughs the coins back up; Try again fires 'retry'
 *
 * Tapping the screen throws him an extra coin.
 * Fills its nearest positioned parent; "fixed" covers the whole window.
 * meals="2": he always finishes this many coins before the ending, however fast the load.
 * delay="250": quick loads never show it. theme="light" or "dark"; otherwise it follows <html class="dark">.
 */
(() => {
  const SLOW = [[7, 'bored', 'Taking longer than usual'], [14, 'watchful', 'Still hungry. Check your connection?'], [26, 'sleepy', 'Still hungry. Check your connection?']];
  const D = 'M18 330C21 270 25 246 26 208C28 150 46 107 82 88C135.5 64.5 170.9 77 200 93C236.4 113 259.9 155 259.9 209.5C255.5 253 264 272 268 330';
  const EL = [127.45, 149.83], ER = [181.45, 146.83], MID = [154.45, 148.33], TILT = -3.67 * Math.PI / 180, FOOT = 300, TOP = 74;
  const mix = (a, b, t) => a + (b - a) * t, clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), out = t => 1 - (1 - t) ** 3, inn = t => t * t * t;
  let line = null;
  const contour = () => {
    if (line) return line; const e = document.createElementNS('http://www.w3.org/2000/svg', 'path'); e.setAttribute('d', D); const n = 84, len = e.getTotalLength(), p = [...Array(n + 1)].map((_, i) => { const q = e.getPointAtLength(len * i / n); return [q.x, q.y]; });
    return line = p.map(([x, y], i) => { const a = p[Math.max(0, i - 1)], b = p[Math.min(n, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1; return [x, y, dy / l, -dx / l]; });
  };

  class DekhLoader extends HTMLElement {
    #c; #x; #text; #btn; #ro; #raf = 0; #last = 0; #t = 0; #W = 0; #H = 0; #still; #dark; #timers = []; #gone = false;
    #p = null; #goal = 0; #size = 0; #sv = 0; #air = []; #next = .35; #side = 1; #lean = 0; #lv = 0; #st = 0; #stv = 0; #lumps = []; #gulp = 0; #e = null; #g = [0, 0]; #mood = 'neutral'; #end = -1; #blink = 0; #nb = 1.6; #noise = []; #nt = 0; #over = null; #failed = false; #bite = 0; #eaten = 0;

    connectedCallback() {
      if (this.shadowRoot) return;
      const s = this.attachShadow({ mode: 'open' }); this.#dark = this.getAttribute('theme') ? this.getAttribute('theme') === 'dark' : document.documentElement.classList.contains('dark');
      s.innerHTML = `<style>
:host{position:absolute;inset:0;z-index:50;display:block;overflow:hidden;opacity:0;container-type:size;font:600 clamp(20px,6.2cqmin,30px)/1.15 Poppins,"Plus Jakarta Sans",system-ui,sans-serif;letter-spacing:-.03em;color:${this.#dark ? '#ECEFEA' : '#1C1C1C'};touch-action:manipulation;user-select:none;-webkit-user-select:none;-webkit-tap-highlight-color:transparent}
:host([fixed]){position:fixed;z-index:99999}:host(.in){opacity:1}:host(.end){pointer-events:none}
canvas{position:absolute;inset:0;width:100%;height:100%}
div{position:absolute;inset:max(20px,8cqh) 24px auto;text-align:center;text-wrap:balance;transition:opacity .25s;opacity:0}div.on{opacity:1}:host(.end) div{opacity:0;transition:none}
button{font:500 16px/1 Poppins,system-ui,sans-serif;letter-spacing:0;min-height:48px;margin-top:16px;padding:0 26px;border:0;border-radius:999px;background:${this.#dark ? '#ECEFEA;color:#1C1C1C' : '#1E1E1E;color:#fff'};cursor:pointer}button[hidden]{display:none}button:focus-visible{outline:3px solid currentColor;outline-offset:3px}
</style><canvas></canvas><div><span role="status"></span><br><button hidden>Try again</button></div>`;
      this.#c = s.querySelector('canvas'); this.#x = this.#c.getContext('2d'); this.#text = s.querySelector('span'); this.#btn = s.querySelector('button');
      this.#btn.onclick = e => { e.stopPropagation(); this.start(); this.dispatchEvent(new CustomEvent('retry', { bubbles: true })); };
      this.#still = matchMedia('(prefers-reduced-motion: reduce)').matches;
      this.addEventListener('pointerdown', e => { if (e.composedPath()[0] === this.#btn || this.#failed) return; const r = this.getBoundingClientRect(); this.#toss((e.clientX - r.left) * this.#W / r.width, (e.clientY - r.top) * this.#H / r.height, true); });
      const n = DekhMascot.eyes.neutral; this.#e = { L: n.L.map(p => [...p]), R: n.R.map(p => [...p]), p: [...n.p], rp: [...n.rp] };
      this.#ro = new ResizeObserver(() => { const k = Math.min(2, devicePixelRatio || 1); this.#W = this.clientWidth; this.#H = this.clientHeight; this.#c.width = this.#W * k; this.#c.height = this.#H * k; this.#x.setTransform(k, 0, 0, k, 0, 0); if (this.classList.contains('in') && this.#W) this.#draw(); }); this.#ro.observe(this);
      const show = () => { this.classList.add('in'); this.start(); }, delay = +(this.getAttribute('delay') ?? 250); if (delay > 0) this.#timers.push(setTimeout(show, delay)); else show();
    }
    disconnectedCallback() { cancelAnimationFrame(this.#raf); this.#ro?.disconnect(); this.#timers.splice(0).forEach(clearTimeout); }

    get #meals() { return +(this.getAttribute('meals') ?? 2); }
    get progress() { return this.#p; }
    set progress(v) { this.#p = v == null ? null : clamp(+v || 0); }
    start() {
      this.#timers.splice(0).forEach(clearTimeout); this.#failed = false; this.#btn.hidden = true; this.#say(''); this.#mood = 'neutral'; this.#goal = 0; this.#next = this.#t + .1; this.#eaten = 0;
      this.#text.textContent = 'Loading';
      const pace = +(this.getAttribute('pace') || 1);
      for (const [t, mood, text] of SLOW) this.#timers.push(setTimeout(() => { this.#mood = mood; this.#say(text); }, t * 1000 / pace));
      this.#last = performance.now(); cancelAnimationFrame(this.#raf); this.#raf = requestAnimationFrame(this.#tick);
    }
    fail(text = 'Couldn’t load your budget') {
      this.#timers.splice(0).forEach(clearTimeout); if (!this.classList.contains('in')) { this.classList.add('in'); this.start(); this.#timers.splice(0).forEach(clearTimeout); }
      this.#failed = true; this.#mood = 'sad'; this.#say(''); this.#text.textContent = text; this.#btn.hidden = true;
      this.#timers.push(setTimeout(() => { this.#btn.hidden = false; this.#say(text); }, this.#still ? 0 : 950)); // once the coins have fallen past
      const h = this.#head(), n = 5 + Math.round(this.#size * 7), k = this.#H / 844; this.#air = this.#still ? [] : [...Array(n)].map((_, i) => ({ up: 1, x: h[0], y: h[1] + 20, vx: (i / (n - 1) - .5) * this.#W * 1.5 + (Math.random() - .5) * 60, vy: -(760 + Math.random() * 420) * Math.sqrt(k), s: Math.random() * 6, w: 9 + Math.random() * 8, wait: i % 3 * .05 }));
      this.#goal = .16; this.#stv = 5;
    }
    async done() {
      if (this.#gone) return; this.#gone = true; this.#timers.splice(0).forEach(clearTimeout);
      if (this.classList.contains('in')) {
        this.#text.textContent = 'Ready'; this.classList.add('end');
        if (this.#still) { this.style.transition = 'opacity .25s'; this.classList.remove('in'); await new Promise(r => setTimeout(r, 260)); }
        else await new Promise(r => { this.#over = r; setTimeout(r, 4000); /* never hold the app up, even if frames stall */ this.#mood = 'neutral'; if (this.#failed) this.#eaten = this.#meals; });
      }
      this.remove();
    }
    #say(t) { this.#text.parentNode.classList.toggle('on', !!t); if (t) this.#text.textContent = t; }

    // where he is for a given size: foot point and scale
    #place(z = this.#size) { const w = Math.min(this.#W, this.#H * .78), k = mix(.36, 1.22, z) * w / 250, top = this.#H * mix(.77, .27, z); return { x: this.#W / 2, y: top + (FOOT - TOP) * k, k }; }
    #warp(x, y, b) { const h = FOOT - y, s = this.#st; return [b.x + ((x - 146) * (1 - s * .55) + this.#lean * h * Math.max(0, h) / 200) * b.k, b.y - h * (1 + s) * b.k]; }
    #head() { return this.#warp(150, 82, this.#place()); }
    #mouth() { return this.#warp(153, 214, this.#place()); }
    #toss(x, y, extra) { if (this.#air.length > 7 || this.#gone && extra || this.#end >= 0 || this.#still) return; this.#air.push({ x0: x, y0: y, t: 0, len: extra ? .55 : .7, h: this.#H * (extra ? .1 : .16) + Math.random() * this.#H * .08, s: Math.random() * 6, w: 11 + Math.random() * 6, x, y, extra }); }

    #tick = now => {
      if (!this.isConnected) return; const gap = clamp((now - this.#last) / 1000, 0, .15); this.#last = now;
      if (this.#still) { this.#size = this.#p ?? .45; this.#draw(); this.#raf = requestAnimationFrame(this.#tick); return; }
      for (let n = Math.ceil(gap / .034), i = 0; i < n; i++) if (this.#step(gap / n)) return; // small steps keep real time on slow phones
      this.#draw(); this.#raf = requestAnimationFrame(this.#tick);
    };
    #step(dt) {
      const t = this.#t += dt;
      const G = this.#air.filter(c => !c.up), first = G[0];
      if (this.#over && this.#end < 0 && this.#eaten >= this.#meals && !G.length && this.#gulp < .4) { this.#end = 0; this.#gulp = 0; this.#air = []; }
      const open = first && this.#end < 0 ? clamp((first.t - .3) / .3) : this.#gulp > 0 && this.#end < 0 && !this.#failed ? .3 * Math.abs(Math.sin(this.#gulp * 7)) : 0; this.#bite = mix(this.#bite, open, 1 - Math.exp(-dt * (open ? 20 : 34)));
      // throw another coin when there's progress he hasn't eaten yet; with nothing to measure, each is worth less than the last
      if (!this.#failed && this.#end < 0 && t > this.#next && G.length < 3 && !(this.#gone && this.#eaten + G.length >= this.#meals)) {
        const due = this.#p === null ? .8 : this.#p, pending = this.#goal + G.filter(c => !c.extra).length * .16;
        if (due - pending > .03) { this.#side = -this.#side; const r = Math.random(); this.#toss(r < .3 ? this.#W * mix(.2, .8, Math.random()) : this.#side > 0 ? this.#W + 40 : -40, r < .3 ? -50 : this.#H * mix(.15, .5, Math.random())); this.#next = t + (this.#p === null ? .5 + this.#goal * 1.3 : .3); }
      }
      const h = this.#head(), mouth = this.#mouth();
      for (const c of this.#air) {
        c.s += c.w * dt;
        if (c.up) { if ((c.wait -= dt) > 0) continue; c.vy += 1900 * dt * this.#H / 844; c.x += c.vx * dt; c.y += c.vy * dt; if (c.y > this.#H + 80) c.dead = 1; continue; }
        c.t += dt / c.len; const q = Math.min(1, c.t); c.x = mix(c.x0, mouth[0], q); c.y = mix(c.y0, mouth[1], q) - 4 * c.h * q * (1 - q);
        if (c.t >= 1) { c.dead = 1; this.#eaten++; this.#gulp = 1; this.#stv -= 3.4; this.#lv *= .3; this.#lumps.push(0); if (!c.extra) this.#goal = this.#p === null ? this.#goal + (.8 - this.#goal) * .3 : Math.min(this.#p, this.#goal + Math.max(.16, (this.#p - this.#goal) * .5)); else this.#sv += .35; }
      }
      this.#air = this.#air.filter(c => !c.dead); this.#lumps = this.#lumps.map(l => l + dt * 2.1).filter(l => l < 1); this.#gulp = Math.max(0, this.#gulp - dt * 3.2);
      // springs: size, lean, stretch
      this.#sv += ((this.#goal - this.#size) * 130 - this.#sv * 13) * dt; this.#size = Math.max(0, this.#size + this.#sv * dt);
      const near = first ? clamp((first.t - .45) / .5) : 0, want = this.#end >= 0 ? 0 : first ? clamp((first.x - this.#W / 2) / this.#W * 1.3, -.42, .42) : Math.sin(t * 1.4) * .02;
      this.#lv += ((want - this.#lean) * 150 - this.#lv * 15) * dt; this.#lean += this.#lv * dt;
      this.#stv += ((first ? near * .3 - (1 - near) * .07 : Math.sin(t * 2.4) * .012) - this.#st) * 210 * dt - this.#stv * 13 * dt; this.#st = clamp(this.#st + this.#stv * dt, -.3, .45);
      if (t > this.#nb) { this.#blink = 1; this.#nb = t + 1.8 + Math.random() * 3; } this.#blink = Math.max(0, this.#blink - dt * 6.5);
      // eyes
      const b = this.#place(), mood = this.#gulp > .15 && !this.#failed ? 'happy' : first && this.#mood !== 'surprised' ? (near > .3 ? 'surprised' : 'neutral') : this.#mood, m = DekhMascot.eyes[mood];
      const quick = this.#end >= 0; let g = first ? [clamp((first.x - b.x) / (this.#W * .3), -1, 1), clamp((first.y - (h[1] + 60 * b.k)) / (this.#H * .22), -1, 1)] : this.#failed ? [Math.sin(t * .9) * .3, .55] : this.#end >= 0 ? [Math.sin(this.#end * 16) * .8, 0] : [Math.sign(Math.sin(t * .9)) * .7, Math.sin(t * .6) * .4];
      const a = 1 - Math.exp(-dt * (quick ? 34 : 20)); for (const i of [0, 1]) this.#g[i] = mix(this.#g[i], g[i], a);
      for (const k of ['L', 'R']) for (let i = 0; i < m[k].length; i++) for (const j of [0, 1]) this.#e[k][i][j] = mix(this.#e[k][i][j], m[k][i][j], a);
      for (const k of ['p', 'rp']) { const q = m[k], w = q[2] ? [7 + this.#g[0] * 8, 3 + this.#g[1] * 11, q[2]] : [6, 0, 0]; for (const i of [0, 1, 2]) this.#e[k][i] = mix(this.#e[k][i], w[i], a); }
      if (t > this.#nt) { this.#nt = t + .12; this.#noise = [...Array(9)].map(() => (Math.random() - .5) * 2.4); } // the outline is redrawn by hand, 8 times a second
      if (this.#end >= 0 && (this.#end += dt) > 1.22) { this.#over(); return true; }
    }

    #coin(c, r) {
      const x = this.#x, k = Math.cos(c.s), w = Math.max(.1, Math.abs(k)), d = r * .17 * Math.sqrt(1 - k * k * .85); if (!c.up) r *= 1 - .5 * clamp((c.t - .6) / .4); x.save(); x.translate(c.x, c.y); x.rotate(c.w * .02);
      x.fillStyle = '#000'; x.beginPath(); x.ellipse(d, 0, r * w, r, 0, 0, 7); x.ellipse(-d * .2, 0, r * w, r, 0, 0, 7); x.fill();
      x.fillStyle = '#A8F5A2'; x.beginPath(); x.ellipse(-d, 0, r * w * .94, r * .95, 0, 0, 7); x.fill(); x.strokeStyle = '#000'; x.lineWidth = r * .1; x.stroke();
      x.translate(-d, 0); x.scale(w * r / 21, r / 21); x.strokeStyle = '#000'; x.lineWidth = 3.6; x.lineCap = x.lineJoin = 'round'; x.beginPath(); x.moveTo(-7, -10); x.lineTo(7.5, -10); x.moveTo(-7, -4.2); x.lineTo(7.5, -4.2); x.moveTo(-7, -10); x.lineTo(-2.5, -10); x.bezierCurveTo(5.6, -10, 5.6, 1.6, -2.5, 1.6); x.lineTo(-6.4, 1.6); x.lineTo(4.6, 11.5); x.stroke(); x.restore();
    }
    #draw() {
      const x = this.#x, W = this.#W, H = this.#H, b = this.#place(), E = this.#e, r = Math.min(W, H) * .078, z = this.#end; if (!W) return;
      x.globalCompositeOperation = 'source-over'; x.clearRect(0, 0, W, H); x.fillStyle = this.#dark ? '#181C18' : '#EEF0EC'; x.fillRect(0, 0, W, H);
      for (const c of this.#air) if (c.up && !(c.wait > 0)) this.#coin(c, r);
      const n = this.#noise, wob = i => { if (!n.length) return 0; const u = i / 84 * 8, k = Math.min(7, Math.floor(u)), f = u - k; return mix(n[k], n[k + 1], f * f * (3 - 2 * f)); };
      const bite = this.#bite;
      const pts = contour().map(([px, py, nx, ny], i) => { let d = wob(i); for (const l of this.#lumps) d += 17 * Math.exp(-(((py - mix(225, 330, l)) / 26) ** 2)) * Math.sin(Math.min(1, (1 - l) * 3) * Math.PI / 2); return this.#warp(px + nx * d, py + ny * d, b); });
      const eyes = this.#warp(MID[0], MID[1] - bite * 14, b); let ex = eyes[0], ey = eyes[1], ek = b.k, ang = TILT + this.#lean * .55, hole = 0, lid = this.#blink > 0 ? Math.max(.06, Math.abs(this.#blink * 2 - 1)) : 1, cx = MID[0], cy = MID[1], pup = 1;
      x.fillStyle = '#000';
      if (z >= 0) { // grow until everything is black, blink, open onto the app, go in through his eye
        const q = clamp(z / .34), grow = 1 + inn(q) * 16, X = mix(ex, W / 2, out(q)), Y = mix(ey, H * .47, out(q)); for (const p of pts) { p[0] = X + (p[0] - ex) * grow; p[1] = Y + (p[1] - ey) * grow; }
        ex = X; ey = Y; ek = mix(ek, Math.min(W, H) * .66 / 92, out(q)); if (z > .34) x.fillRect(0, 0, W, H);
        if (z > .4) lid = z < .5 ? Math.max(.04, 1 - (z - .4) / .1) : clamp((z - .5) / .13, .04); hole = z > .5 ? 1 : 0;
        if (z > .8) { const o = clamp((z - .8) / .42), Z = 1 + inn(o) * (Math.max(W, H) / ek / 12 + 10), f = out(clamp(o * 1.6)); cx = mix(MID[0], ER[0] - 1, f); cy = mix(MID[1], ER[1] + 5, f); ex = mix(ex, W / 2, f); ey = mix(ey, H / 2, f); ek *= Z; pup = 1 - clamp(o * 3.5); ang *= 1 - f; }
      }
      x.beginPath(); pts.forEach((p, i) => i ? x.lineTo(...p) : x.moveTo(...p)); x.lineTo(pts.at(-1)[0] + 20, Math.max(H, pts.at(-1)[1]) + 400); x.lineTo(pts[0][0] - 20, Math.max(H, pts[0][1]) + 400); x.closePath(); x.fill();
      if (this.#dark && z < .34) { x.strokeStyle = '#ECEFEA'; x.lineWidth = Math.max(2.5, r * .1); x.lineJoin = 'round'; x.stroke(); } // black on dark needs an edge
      const poly = p => { x.beginPath(); p.forEach((v, i) => i ? x.lineTo(v[0], v[1]) : x.moveTo(v[0], v[1])); x.closePath(); x.fill(); };
      x.save(); x.translate(ex, ey); x.rotate(ang - TILT); x.scale(ek, ek); x.translate(this.#g[0] * (z >= 0 ? 0 : 9), this.#g[1] * (z >= 0 ? 0 : 7));
      for (const [c, pt, p] of [[EL, E.L, E.p], [ER, E.R, E.rp]]) {
        x.save(); x.translate(c[0] - cx, c[1] - cy); x.rotate(TILT); x.scale(1, lid); x.fillStyle = '#fff';
        if (hole) x.globalCompositeOperation = 'destination-out'; poly(pt); x.globalCompositeOperation = 'source-over'; x.fillStyle = '#000';
        const s = p[2] * pup; if (s > .04) { x.translate(p[0] - 7.5, p[1] - 6); x.scale(s, s); x.translate(7.5, 6); x.beginPath(); x.moveTo(-17.8, -10.5); x.lineTo(-5.8, -10.5); x.bezierCurveTo(-1.1, -10.5, 2.7, -6.7, 2.7, -2.3); x.quadraticCurveTo(2.7, -1.5, 1.9, -1.5); x.lineTo(-17.8, -1.5); x.bezierCurveTo(-23.6, -1.5, -23.6, -10.5, -17.8, -10.5); x.fill(); }
        x.restore();
      }
      x.restore();
      if (bite > .04 && z < 0) { // the mouth, then the coins in front of him on their way in
        const [mx, my] = this.#mouth(), w = 36 * b.k, o = 32 * b.k * bite; x.save(); x.translate(mx, my); x.rotate(TILT + this.#lean * .55);
        x.beginPath(); x.ellipse(0, 0, w * (.75 + .25 * bite), o, 0, 0, 7); x.fillStyle = '#fff'; x.fill(); x.clip();
        x.beginPath(); x.ellipse(0, 0, w * (.75 + .25 * bite) - 5 * b.k, Math.max(0, o - 5 * b.k), 0, 0, 7); x.fillStyle = '#1E1E1E'; x.fill(); x.clip();
        x.beginPath(); x.ellipse(0, o * .85, w * .62, o * .6, 0, 0, 7); x.fillStyle = '#FF6B6B'; x.fill(); x.restore();
      }
      for (const c of this.#air) if (!c.up) this.#coin(c, r);
    }
  }
  if (!customElements.get('dekh-loader')) customElements.define('dekh-loader', DekhLoader);
})();
