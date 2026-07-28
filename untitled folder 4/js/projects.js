import { clamp } from './utils.js';

const TRACK_DEFS = [
  { id: 'v5', label: 'V5', type: 'video', dir: 1, delay: 0.32, top: 0.5, h: 9, c: '#b8864a',
    clips: [
      { name: 'ttl_card', l: 1, w: 10, tc: '00:00:01:00-00:00:06:00', fx: 'CC', keys: [15, 40] },
      { name: 'lower_03', l: 14, w: 8, tc: '00:00:08:00-00:00:12:00', fx: 'MOTION' },
      { name: 'overlay', l: 26, w: 6, tc: '00:00:16:00-00:00:19:00', fx: 'CC' },
      { name: 'split_01', l: 38, w: 10, tc: '00:00:21:00-00:00:27:00', fx: 'KEY·MOTION', keys: [45] },
      { name: 'end_card', l: 70, w: 7, tc: '00:00:58:00-00:01:02:00', fx: 'WARP' }
    ]},
  { id: 'v4', label: 'V4', type: 'video', dir: -1, delay: 0.28, top: 10, h: 9, c: '#7a8a4a',
    clips: [
      { name: 'logo_anim', l: 4, w: 10, tc: '00:00:02:00-00:00:07:00', fx: 'MOTION·BLUR', keys: [8, 30] },
      { name: 'adjust_v1', l: 18, w: 16, tc: '00:00:10:00-00:00:18:00', fx: 'CURVES', keys: [35, 60, 80] },
      { name: 'text_anim', l: 42, w: 8, tc: '00:00:24:00-00:00:28:00', fx: 'POSITION' },
      { name: 'adjust_v2', l: 56, w: 12, tc: '00:00:32:00-00:00:38:00', fx: 'COLOR' }
    ]},
  { id: 'v3', label: 'V3', type: 'video', dir: 1, delay: 0.24, top: 19.5, h: 9, c: '#6a8a9a',
    clips: [
      { name: 'broll_01', l: 0, w: 14, tc: '00:00:00:00-00:00:07:00' },
      { name: 'broll_02', l: 18, w: 10, tc: '00:00:10:00-00:00:15:00', fx: 'WARP', keys: [85] },
      { name: 'broll_03', l: 30, w: 12, tc: '00:00:18:00-00:00:24:00' },
      { name: 'broll_04', l: 44, w: 6, tc: '00:00:26:00-00:00:29:00', fx: 'SPEED' },
      { name: 'broll_05', l: 54, w: 14, tc: '00:00:32:00-00:00:39:00' },
      { name: 'broll_06', l: 72, w: 8, tc: '00:00:48:00-00:00:52:00', fx: 'WARP' }
    ]},
  { id: 'v2', label: 'V2', type: 'video', dir: -1, delay: 0.20, top: 29, h: 9, c: '#6a9a8a',
    clips: [
      { name: 'INT_V1', l: 0, w: 26, tc: '00:00:00:00-00:00:14:00', fx: 'CC·CROP', keys: [12, 38] },
      { name: 'INT_V2', l: 30, w: 22, tc: '00:00:18:00-00:00:28:00', fx: 'CC' },
      { name: 'INT_V3', l: 56, w: 18, tc: '00:00:34:00-00:00:42:00', fx: 'CROP', keys: [70, 78] },
      { name: 'INT_V4', l: 80, w: 12, tc: '00:00:50:00-00:00:56:00' }
    ]},
  { id: 'v1', label: 'V1', type: 'video', dir: 1, delay: 0.16, top: 38.5, h: 9.5, c: '#5a7a5a',
    clips: [
      { name: 'main_v2', l: 0, w: 38, tc: '00:00:00:00-00:01:12:00', fx: 'CC·DEGAIN', keys: [10, 28, 52] },
      { name: 'main_v2b', l: 42, w: 26, tc: '00:01:14:00-00:01:52:00', keys: [68, 82] },
      { name: 'main_v2c', l: 72, w: 18, tc: '00:01:55:00-00:02:12:00', fx: 'DEGAIN', keys: [90] }
    ]},
  { id: 'a4', label: 'A4', type: 'audio', dir: -1, delay: 0.34, top: 49.5, h: 8.5, c: '#b8764a',
    clips: [
      { name: 'ambient', l: 0, w: 74, tc: '00:00:00:00-00:01:45:00' },
      { name: 'room_tone', l: 78, w: 14, tc: '00:01:48:00-00:02:00:00' }
    ], wave: 'atmos' },
  { id: 'a3', label: 'A3', type: 'audio', dir: 1, delay: 0.30, top: 59.5, h: 8.5, c: '#9a6a4a',
    clips: [
      { name: 'whoosh', l: 6, w: 4, tc: '00:00:03:00-00:00:05:00' },
      { name: 'impact', l: 22, w: 3, tc: '00:00:14:00-00:00:15:00' },
      { name: 'riser', l: 38, w: 7, tc: '00:00:24:00-00:00:28:00' },
      { name: 'transit', l: 54, w: 4, tc: '00:00:34:00-00:00:36:00' },
      { name: 'hit', l: 68, w: 2, tc: '00:00:44:00-00:00:45:00' },
      { name: 'sub', l: 80, w: 6, tc: '00:00:52:00-00:00:56:00' }
    ], wave: 'sfx' },
  { id: 'a2', label: 'A2', type: 'audio', dir: -1, delay: 0.12, top: 69.5, h: 8.5, c: '#a08a4a',
    clips: [{ name: 'score_v2', l: 0, w: 90, tc: '00:00:00:00-00:02:15:00' }], wave: 'music' },
  { id: 'a1', label: 'A1', type: 'audio', dir: 1, delay: 0.08, top: 79.5, h: 8.5, c: '#8a7a6a',
    clips: [
      { name: 'vo_int', l: 2, w: 16, tc: '00:00:01:00-00:00:12:00' },
      { name: 'vo_narr', l: 22, w: 20, tc: '00:00:16:00-00:00:28:00' },
      { name: 'vo_mid', l: 48, w: 14, tc: '00:00:32:00-00:00:40:00' },
      { name: 'vo_close', l: 68, w: 18, tc: '00:00:46:00-00:00:58:00' },
      { name: 'vo_tag', l: 90, w: 6, tc: '00:01:02:00-00:01:05:00' }
    ], wave: 'dialogue' }
];

function generateWaveform(type) {
  const n = 100;
  let seed = type === 'dialogue' ? 42 : type === 'music' ? 17 : type === 'sfx' ? 88 : 55;
  const rng = () => { seed = (seed * 16807) % 2147483647; return (seed - 1) / 2147483646; };
  let d = '';
  for (let i = 0; i <= n; i++) {
    const x = (i / n) * 100;
    let h;
    switch (type) {
      case 'dialogue': h = (Math.sin(i * 0.35) * 0.25 + rng() * 0.55) * 36; break;
      case 'music': h = (Math.sin(i * 0.6) * 0.45 + Math.sin(i * 0.15) * 0.2 + rng() * 0.15) * 38; break;
      case 'sfx': h = (rng() > 0.92 ? rng() * 0.75 : rng() * 0.12) * 40; break;
      case 'atmos': h = (Math.sin(i * 0.08) * 0.1 + rng() * 0.18) * 30; break;
    }
    d += `${i > 0 ? ' ' : ''}${x.toFixed(1)},${(50 - h).toFixed(1)} ${x.toFixed(1)},${(50 + h).toFixed(1)}`;
  }
  return d;
}

export class ProjectsExperience {
  constructor(section) {
    this.section = section;
    this.cards = [...section.querySelectorAll('.project-card')];
    this.videos = [...section.querySelectorAll('video')];
    this.activeIndex = -1;
    this.queued = false;
    this._handoffDone = false;
    this._lastRawProgress = 0;

    this.overlay = document.querySelector('.transition-overlay');
    this.trackEls = [];

    this.videos.forEach(v => v.pause());

    this._buildTracks();

    this.update = this.update.bind(this);
    addEventListener('scroll', this.requestUpdate, { passive: true });
    addEventListener('resize', this.requestUpdate, { passive: true });
    this.requestUpdate();
  }

  _buildTracks() {
    if (!this.overlay) return;

    TRACK_DEFS.forEach(def => {
      const track = document.createElement('div');
      track.className = 'tr-track' + (def.type === 'audio' ? ' tr-track--audio' : '');
      track.style.setProperty('--tr-top', `${def.top}%`);
      track.style.setProperty('--tr-h', `${def.h}%`);
      track.style.setProperty('--tr-c', def.c);
      track.style.setProperty('--tr-tx', `${def.dir * -108}vw`);

      const label = document.createElement('span');
      label.className = 'tr-label';
      label.textContent = def.label;
      track.appendChild(label);

      const clipsWrap = document.createElement('div');
      clipsWrap.className = 'tr-clips';

      def.clips.forEach(c => {
        const el = document.createElement('div');
        el.className = 'tr-clip';
        el.style.left = `${c.l}%`;
        el.style.width = `${c.w}%`;

        const nameSpan = document.createElement('span');
        nameSpan.className = 'tr-clip__name';
        nameSpan.textContent = c.name;
        el.appendChild(nameSpan);

        if (c.tc) {
          const tcSpan = document.createElement('span');
          tcSpan.className = 'tr-clip__tc';
          tcSpan.textContent = c.tc;
          el.appendChild(tcSpan);
        }

        if (c.fx) {
          const fxWrap = document.createElement('span');
          fxWrap.className = 'tr-clip__fx';
          fxWrap.textContent = c.fx;
          el.appendChild(fxWrap);
        }

        if (c.keys && c.keys.length) {
          const kw = document.createElement('span');
          kw.className = 'tr-clip__keys';
          c.keys.forEach(k => {
            const ki = document.createElement('i');
            ki.style.left = `${k}%`;
            kw.appendChild(ki);
          });
          el.appendChild(kw);
        }

        const cut = document.createElement('span');
        cut.className = 'tr-clip__cut';
        const trimL = document.createElement('span');
        trimL.className = 'tr-clip__trim';
        trimL.style.left = '0';
        const trimR = document.createElement('span');
        trimR.className = 'tr-clip__trim';
        trimR.style.right = '0';
        el.append(trimL, trimR, cut);

        clipsWrap.appendChild(el);
      });

      track.appendChild(clipsWrap);

      if (def.type === 'audio' && def.wave) {
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        svg.setAttribute('class', 'tr-wave');
        svg.setAttribute('viewBox', '0 0 100 100');
        svg.setAttribute('preserveAspectRatio', 'none');
        const polyline = document.createElementNS('http://www.w3.org/2000/svg', 'polyline');
        polyline.setAttribute('points', generateWaveform(def.wave));
        polyline.setAttribute('fill', 'none');
        svg.appendChild(polyline);
        track.appendChild(svg);
      }

      this.overlay.appendChild(track);
      this.trackEls.push(track);
    });
  }

  requestUpdate = () => {
    if (!this.queued) { this.queued = true; requestAnimationFrame(this.update); }
  };

  update() {
    this.queued = false;
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    const distance = innerHeight * 2.9;
    const rawProgress = (scrollY - this.section.offsetTop) / distance;
    const progress = reduced ? 0 : clamp(rawProgress);
    const position = progress * (this.cards.length - 1);
    this.section.style.setProperty('--gallery-progress', progress.toFixed(3));

    this.cards.forEach((card, index) => {
      const delta = index - position;
      const previous = Math.max(0, -delta);
      const incoming = Math.max(0, delta);
      const y = incoming * 108 - previous * 2.5;
      const z = -previous * 250 - incoming * 34;
      const scale = 1 - previous * .075 - Math.min(incoming, 1) * .045;
      const rotation = incoming * 1.1 - previous * 1.15;
      const tilt = previous * 1.3;
      card.style.zIndex = String(10 + index);
      const incomingVisibility = delta > 0 ? clamp((.64 - delta) * 2.75) : 1;
      card.style.opacity = String((1 - Math.min(previous, 1) * .18) * incomingVisibility);
      card.style.filter = `brightness(${1 - previous * .12}) saturate(${1 - previous * .1})`;
      card.style.transform = `translate3d(0, ${y}%, ${z}px) rotateX(${tilt}deg) rotateZ(${rotation}deg) scale(${scale})`;
      const video = this.videos[index];
      video.style.transform = `scale(${1.05 + Math.min(incoming, 1) * .025}) translateY(${previous * -.7}%)`;
    });

    const index = Math.round(position);
    const bounds = this.section.getBoundingClientRect();
    const isVisible = bounds.top < innerHeight && bounds.bottom > 0;
    if (isVisible && index !== this.activeIndex) this.activate(index);
    if (!isVisible) { this.videos.forEach(video => video.pause()); this.activeIndex = -1; }

    this._renderLayers(rawProgress, reduced);
  }

  activate(index) {
    this.activeIndex = index;
    this.videos.forEach((video, videoIndex) => {
      video.preload = videoIndex <= index + 1 ? 'auto' : 'metadata';
      if (videoIndex === index) video.play().catch(() => {});
      else video.pause();
    });
  }

  _renderLayers(rawProgress, reduced) {
    if (!this.overlay) return;

    const t = reduced ? 0 : clamp((rawProgress - 1) * (2.5 / 4));
    const direction = rawProgress - this._lastRawProgress;
    this._lastRawProgress = rawProgress;

    if (t <= 0 || t >= 1) {
      this.overlay.style.background = '';
      this.overlay.classList.remove('is-active');
      if (t >= 1) {
        if (!this._handoffDone) {
          this._handoffDone = true;
          this.section.style.opacity = '0';
          this.section.style.pointerEvents = 'none';
        }
      } else {
        if (this._handoffDone) {
          this._handoffDone = false;
          this.section.style.opacity = '1';
          this.section.style.pointerEvents = '';
        }
      }
      return;
    }

    this.overlay.classList.add('is-active');

    const entranceP = clamp(t / 0.30);
    const exitP = clamp((t - 0.55) / 0.30);

    let bgOpacity;
    if (t < 0.30) {
      bgOpacity = clamp(t / 0.30);
    } else if (t < 0.80) {
      bgOpacity = 1;
    } else {
      bgOpacity = 1 - clamp((t - 0.80) / 0.20);
    }

    if (t >= 0.30 && !this._handoffDone && direction > 0) {
      this._handoffDone = true;
      this.section.style.opacity = '0';
      this.section.style.pointerEvents = 'none';
    }
    if (this._handoffDone && t < 0.30 && direction < 0) {
      this._handoffDone = false;
      this.section.style.opacity = '1';
      this.section.style.pointerEvents = '';
    }

    this.overlay.style.background = `rgba(17,18,18,${bgOpacity.toFixed(3)})`;
    this.overlay.style.setProperty('--tr-glow-op', String(clamp(entranceP * 2)));
    this.overlay.style.setProperty('--tr-label-op', String(clamp(entranceP)));

    this.trackEls.forEach((el, i) => {
      const def = TRACK_DEFS[i];
      const dir = def.dir;
      const normDelay = (def.delay - 0.08) / (0.34 - 0.08);

      if (t < 0.55) {
        const enterDelay = normDelay * 0.55;
        const tEnter = clamp((entranceP - enterDelay) / (1 - enterDelay));
        const enterEased = tEnter * (2 - tEnter);
        const x = dir * -108 * (1 - enterEased);
        el.style.setProperty('--tr-tx', `${x}vw`);
        const entering = t < 0.30 || entranceP < 1;
        el.className = 'tr-track' + (def.type === 'audio' ? ' tr-track--audio' : '') + (entering ? ' is-entering' : '');
      } else {
        const exitDelay = (1 - normDelay) * 0.35;
        const tExit = clamp((exitP - exitDelay) / (1 - exitDelay));
        const exitEased = tExit * tExit;
        const x = dir * 108 * exitEased;
        el.style.setProperty('--tr-tx', `${x}vw`);
        el.className = 'tr-track' + (def.type === 'audio' ? ' tr-track--audio' : '') + ' is-exiting';
      }
    });
  }
}
