import { clamp, mapRange, smoothstep } from './utils.js';

const PLANS = [
  {
    name: 'SHORT FORM',
    type: 'Vertical Edit',
    res: '1080 × 1920',
    fps: '23.976',
    dur: '00:00:45:00',
    features: ['Single video track', 'Basic audio leveling', 'Simple transitions', 'One revision'],
    price: '$25',
    cta: 'Select Essential',
    frameW: 50, frameH: 93,
    frameWM: 48, frameHM: 85,
    tracks: [
      { id: 'v1', label: 'V1', type: 'video', clips: [{ name: 'MAIN', l: 0, w: 88 }] },
      { id: 'v2', label: 'V2', type: 'video', clips: [{ name: 'TEXT', l: 6, w: 18 }, { name: 'TITLE', l: 38, w: 14 }] },
      { id: 'v3', label: 'V3', type: 'video', clips: [{ name: 'FX', l: 14, w: 7 }, { name: 'TRANS', l: 48, w: 5 }] },
      { id: 'a1', label: 'A1', type: 'audio', clips: [{ name: 'VO', l: 3, w: 82 }], wave: 'dialogue' },
      { id: 'a2', label: 'A2', type: 'audio', clips: [{ name: 'MUSIC', l: 0, w: 90 }], wave: 'music' },
    ]
  },
  {
    name: 'LONG FORM',
    type: 'Cinematic Edit',
    res: '1920 × 1080',
    fps: '23.976',
    dur: '00:02:15:00',
    features: ['Multi-track editing', 'Full sound design', 'Motion graphics & titles', 'Color grading', 'Advanced transitions', 'Unlimited revisions'],
    price: '$50',
    cta: 'Select Signature',
    frameW: 94, frameH: 95,
    frameWM: 92, frameHM: 52,
    tracks: [
      { id: 'v1', label: 'V1', type: 'video', clips: [{ name: 'MAIN', l: 0, w: 82 }] },
      { id: 'v2', label: 'V2', type: 'video', clips: [{ name: 'B-ROLL', l: 12, w: 34 }, { name: 'B-ROLL 2', l: 54, w: 24 }] },
      { id: 'v3', label: 'V3', type: 'video', clips: [{ name: 'GRAPHICS', l: 8, w: 10 }, { name: 'TITLES', l: 42, w: 15 }] },
      { id: 'v4', label: 'V4', type: 'video', clips: [{ name: 'COLOR', l: 0, w: 85 }] },
      { id: 'a1', label: 'A1', type: 'audio', clips: [{ name: 'DIALOGUE', l: 4, w: 78 }], wave: 'dialogue' },
      { id: 'a2', label: 'A2', type: 'audio', clips: [{ name: 'SCORE', l: 0, w: 88 }], wave: 'music' },
      { id: 'a3', label: 'A3', type: 'audio', clips: [{ name: 'SFX', l: 14, w: 6 }, { name: 'AMBIENT', l: 56, w: 28 }], wave: 'sfx' },
    ]
  }
];

function genWave(type) {
  const n = 60;
  let seed = type === 'dialogue' ? 42 : type === 'music' ? 17 : 88;
  const rng = () => { seed = (seed * 16807) % 2147483647; return (seed - 1) / 2147483646; };
  let pts = '';
  for (let i = 0; i <= n; i++) {
    const x = (i / n) * 100;
    let h;
    switch (type) {
      case 'dialogue': h = (Math.sin(i * 0.4) * 0.2 + rng() * 0.5) * 34; break;
      case 'music': h = (Math.sin(i * 0.5) * 0.4 + rng() * 0.2) * 36; break;
      case 'sfx': h = (rng() > 0.9 ? rng() * 0.7 : rng() * 0.1) * 38; break;
    }
    pts += `${i > 0 ? ' ' : ''}${x.toFixed(1)},${(50 - h).toFixed(1)} ${x.toFixed(1)},${(50 + h).toFixed(1)}`;
  }
  return pts;
}

export class PricingExperience {
  constructor(section) {
    this.section = section;
    this.queued = false;

    this.stage = section.querySelector('.pricing__stage');
    this.editor = section.querySelector('.pricing__editor');
    this.frame = section.querySelector('.pricing__frame');
    this.metaRes = section.querySelector('.pricing__meta-res');
    this.metaTc = section.querySelector('.pricing__meta-tc');
    this.planPanels = [...section.querySelectorAll('.pricing__plan-panel')];
    this.featureLists = [...section.querySelectorAll('.pricing__plan-features')];
    this.ctas = [...section.querySelectorAll('.pricing__plan-cta')];
    this.tracksContainer = section.querySelector('.pricing__tl-tracks');
    this.ph = section.querySelector('.pricing__tl-ph');
    this.videoShort = section.querySelector('.pricing__video--short');
    this.videoLong = section.querySelector('.pricing__video--long');

    this.trackEls = [];

    this._populateFeatures();
    this._buildTracks();

    this.update = this.update.bind(this);
    addEventListener('scroll', this.requestUpdate, { passive: true });
    addEventListener('resize', this.requestUpdate, { passive: true });
    this.requestUpdate();
  }

  _populateFeatures() {
    this.featureLists.forEach(list => {
      const idx = parseInt(list.dataset.plan);
      const plan = PLANS[idx];
      if (!plan) return;
      plan.features.forEach(f => {
        const li = document.createElement('li');
        li.textContent = f;
        list.appendChild(li);
      });
    });
  }

  _buildTracks() {
    if (!this.tracksContainer) return;
    const allTracks = [];
    PLANS.forEach((plan, planIdx) => {
      plan.tracks.forEach(t => {
        allTracks.push({ ...t, plan: planIdx });
      });
    });
    allTracks.sort((a, b) => {
      const labelA = a.label;
      const labelB = b.label;
      const numA = parseInt(labelA.slice(1)) || 0;
      const numB = parseInt(labelB.slice(1)) || 0;
      const typeOrder = a.type === 'video' ? 0 : 1;
      const typeOrderB = b.type === 'video' ? 0 : 1;
      if (typeOrder !== typeOrderB) return typeOrder - typeOrderB;
      return numA - numB;
    });

    allTracks.forEach(def => {
      const track = document.createElement('div');
      track.className = 'pricing__tl-track' + (def.type === 'audio' ? ' pricing__tl-track--audio' : '');
      track.dataset.plan = String(def.plan);

      const lbl = document.createElement('span');
      lbl.className = 'pricing__tl-track-label';
      lbl.textContent = def.label;
      track.appendChild(lbl);

      const clipsWrap = document.createElement('div');
      clipsWrap.className = 'pricing__tl-track-clips';

      def.clips.forEach(c => {
        const el = document.createElement('div');
        el.className = 'pricing__tl-clip';
        el.style.left = `${c.l}%`;
        el.style.width = `${c.w}%`;
        const nameSpan = document.createElement('span');
        nameSpan.className = 'pricing__tl-clip-name';
        nameSpan.textContent = c.name;
        el.appendChild(nameSpan);
        const cut = document.createElement('span');
        cut.className = 'pricing__tl-clip-cut';
        const trimL = document.createElement('span');
        trimL.className = 'pricing__tl-clip-trim';
        trimL.style.left = '0';
        const trimR = document.createElement('span');
        trimR.className = 'pricing__tl-clip-trim';
        trimR.style.right = '0';
        el.append(trimL, trimR, cut);
        clipsWrap.appendChild(el);
      });

      track.appendChild(clipsWrap);

      if (def.type === 'audio' && def.wave) {
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('class', 'pricing__tl-wave');
        svg.setAttribute('viewBox', '0 0 100 100');
        svg.setAttribute('preserveAspectRatio', 'none');
        const pl = document.createElementNS('http://www.w3.org/2000/svg', 'polyline');
        pl.setAttribute('points', genWave(def.wave));
        pl.setAttribute('fill', 'none');
        svg.appendChild(pl);
        track.appendChild(svg);
      }

      this.tracksContainer.appendChild(track);
      this.trackEls.push({ el: track, def });
    });
  }

  requestUpdate = () => {
    if (!this.queued) { this.queued = true; requestAnimationFrame(this.update); }
  };

  update() {
    this.queued = false;
    const distance = Math.max(1, this.section.offsetHeight - innerHeight);
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    const raw = clamp((scrollY - this.section.offsetTop) / distance);
    const progress = reduced ? 1 : raw;
    this.render(progress);
  }

  render(progress) {
    const entrance = smoothstep(mapRange(progress, 0, 0.10));
    const exit = smoothstep(mapRange(progress, 0.90, 1.0));
    const exitLine = smoothstep(mapRange(progress, 0.93, 0.98));

    this.stage.style.setProperty('--pkg-op', entrance.toFixed(3));
    this.stage.style.setProperty('--pkg-exit', exit.toFixed(3));
    this.stage.style.setProperty('--pkg-exit-line', exitLine.toFixed(3));

    if (progress <= 0 || progress >= 1) return;

    const editorP = mapRange(progress, 0.10, 0.90);
    const morphP = clamp(mapRange(progress, 0.48, 0.72));
    const planMix = clamp(mapRange(progress, 0.44, 0.68));
    const playheadX = 8 + editorP * 55;

    const isMobile = window.innerWidth <= 820;

    const p0 = PLANS[0];
    const p1 = PLANS[1];

    const frameW = isMobile
      ? p0.frameWM + (p1.frameWM - p0.frameWM) * morphP
      : p0.frameW + (p1.frameW - p0.frameW) * morphP;
    const frameH = isMobile
      ? p0.frameHM + (p1.frameHM - p0.frameHM) * morphP
      : p0.frameH + (p1.frameH - p0.frameH) * morphP;

    const ar9_16 = 9 / 16;
    const ar16_9 = 16 / 9;
    const frameAR = ar9_16 + (ar16_9 - ar9_16) * morphP;

    this.frame.style.setProperty('--frame-w', frameW.toFixed(0));
    this.frame.style.setProperty('--frame-h', frameH.toFixed(0));
    this.frame.style.setProperty('--frame-ar', frameAR.toFixed(5));
    if (isMobile) {
      this.frame.style.setProperty('--frame-w-m', frameW.toFixed(0));
      this.frame.style.setProperty('--frame-h-m', frameH.toFixed(0));
    }

    if (this.videoShort && this.videoLong) {
      this.videoShort.style.opacity = (1 - morphP).toFixed(3);
      this.videoLong.style.opacity = morphP.toFixed(3);
    }

    if (this.metaRes) {
      const res = morphP < 0.5 ? p0.res : p1.res;
      this.metaRes.textContent = res;
    }
    if (this.metaTc) {
      const tcPhase = clamp(editorP * 90);
      const sec = Math.floor(tcPhase);
      const fr = Math.floor((tcPhase - sec) * 24);
      const min = Math.floor(sec / 60);
      const s = sec % 60;
      this.metaTc.textContent = `00:${String(min).padStart(2,'0')}:${String(s).padStart(2,'0')}:${String(fr).padStart(2,'0')}`;
    }

    const p0op = 1 - smoothstep(clamp(mapRange(progress, 0.44, 0.54)));
    const p1op = smoothstep(clamp(mapRange(progress, 0.50, 0.68)));
    this.planPanels.forEach(panel => {
      const idx = parseInt(panel.dataset.plan);
      if (idx === 0) panel.style.setProperty('--p0-op', p0op.toFixed(3));
      if (idx === 1) panel.style.setProperty('--p1-op', p1op.toFixed(3));
    });

    const trackTransition = clamp(mapRange(progress, 0.45, 0.75));
    const isMobileShort = window.innerWidth <= 480;

    this.trackEls.forEach(({ el, def }) => {
      const plan = def.plan;
      const trackH = isMobileShort ? 1.2 : isMobile ? 1.4 : 2;
      const trackHVar = isMobileShort ? '--tl-track-h-m' : isMobile ? '--tl-track-h-m' : '--tl-track-h';

      if (plan === 0) {
        const visible = 1 - smoothstep(clamp((trackTransition - 0.1) / 0.3));
        const slideY = (1 - visible) * (trackH + 0.3) * 4;
        el.style.setProperty(trackHVar, `${trackH}rem`);
        el.style.setProperty('--tl-track-h', `${trackH}rem`);
        el.style.setProperty('--tl-track-op', (visible * entrance).toFixed(3));
        el.style.setProperty('--tl-track-y', `${-slideY}rem`);
      } else {
        const visible = smoothstep(clamp((trackTransition - 0.4) / 0.3));
        const slideY = (1 - visible) * (trackH + 0.3) * 4;
        el.style.setProperty(trackHVar, `${trackH}rem`);
        el.style.setProperty('--tl-track-h', `${trackH}rem`);
        el.style.setProperty('--tl-track-op', (visible * entrance).toFixed(3));
        el.style.setProperty('--tl-track-y', `${slideY}rem`);
      }
    });

    if (this.ph) {
      this.ph.style.setProperty('--tl-ph-x', `${playheadX}%`);
      this.ph.style.setProperty('--tl-ph-op', (entrance * (1 - exit * 0.8)).toFixed(3));
    }
  }
}
