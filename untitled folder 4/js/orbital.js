import { clamp } from './utils.js';

const ORBIT_DATA = [
  { title: 'Drift', category: 'Title Sequence', client: 'North Archive', year: '2025', video: './assets/videos/2_rell.mp4' },
  { title: 'Lucent', category: 'Campaign Film', client: 'Solace Studio', year: '2025', video: './assets/videos/1_edet.mp4' },
  { title: 'Tideline', category: 'Brand Story', client: 'Orison', year: '2024', video: './assets/videos/1_rell.mp4' },
  { title: 'Static', category: 'Tech Commercial', client: 'Relay', year: '2026', video: './assets/videos/3_rell.mp4' },
  { title: 'Equinox', category: 'Fashion Film', client: 'Maison V', year: '2026', video: './assets/videos/1_rell.mp4' },
  { title: 'Meridian', category: 'Documentary', client: 'Field Record', year: '2024', video: './assets/videos/2_rell.mp4' },
];

function cubicBezier(t, p0, p1, p2, p3) {
  const s = 1 - t;
  return [
    s * s * s * p0[0] + 3 * s * s * t * p1[0] + 3 * s * t * t * p2[0] + t * t * t * p3[0],
    s * s * s * p0[1] + 3 * s * s * t * p1[1] + 3 * s * t * t * p2[1] + t * t * t * p3[1],
  ];
}

export class OrbitalShowcase {
  constructor(section) {
    this.section = section;
    this.stage = section.querySelector('.orbital__stage');
    this.info = section.querySelector('.orbital__info');
    this.giantText = section.querySelector('.orbital__giant-text');
    this.glow = section.querySelector('.orbital__glow');
    this.glowInner = section.querySelector('.orbital__glow-inner');
    this.progressCurrent = section.querySelector('.orbital__progress-current');
    this.progressFill = section.querySelector('.orbital__progress-fill');
    this.bgCanvas = section.querySelector('.orbital__bg');
    this.items = new Map();
    this.videos = [];
    this.activeIndex = -1;
    this.displayedIndex = -1;

    this.targetProgress = 0;
    this.currentProgress = 0;
    this.scrollTimer = null;
    this.isSnapping = false;

    this.queued = false;
    this.prevWidth = innerWidth;
    this.bp = this.getBezierPoints();
    this.scrollY = 0;

    this.update = this.update.bind(this);
    this.requestUpdate = this.requestUpdate.bind(this);

    addEventListener('scroll', this.onScroll, { passive: true });
    addEventListener('resize', this.requestUpdate, { passive: true });
    this.requestUpdate();
  }

  onScroll = () => {
    this.scrollY = scrollY;
    this.isSnapping = false;
    clearTimeout(this.scrollTimer);
    this.scrollTimer = setTimeout(() => {
      this.isSnapping = true;
      this.scrollTimer = null;
    }, 350);
    this.requestUpdate();
  };

  getBezierPoints() {
    const w = innerWidth;
    const h = innerHeight;
    const m = w < 680;
    const s = m ? 0.6 : 1;
    return {
      p0: [1.15 * w * s, 1.35 * h * s],
      p1: [0.85 * w, 0.4 * h],
      p2: [0.3 * w * s, 0.8 * h * s],
      p3: [-0.7 * w, -0.2 * h],
    };
  }

  requestUpdate() {
    if (!this.queued) {
      this.queued = true;
      requestAnimationFrame(this.update);
    }
  }

  createItem(data, index) {
    const el = document.createElement('figure');
    el.className = 'orbital__item';
    el.innerHTML = `<div class="orbital__item-media"><video playsinline preload="metadata" muted><source src="${data.video}" type="video/mp4" /></video></div>`;
    el.dataset.index = index;
    return el;
  }

  updateInfoPanel(index) {
    const data = ORBIT_DATA[index];
    const prevIndex = this.displayedIndex;
    this.displayedIndex = index;

    const titleEl = this.info.querySelector('.orbital__info-title');
    const metaEl = this.info.querySelector('.orbital__info-meta');
    if (!titleEl) return;

    const oldTitle = titleEl.textContent;
    if (oldTitle !== data.title) {
      titleEl.animate([
        { opacity: 1, transform: 'translateY(0)' },
        { opacity: 0, transform: 'translateY(-12px)' }
      ], { duration: 200, easing: 'ease', fill: 'forwards' }).onfinish = () => {
        titleEl.textContent = data.title;
        titleEl.animate([
          { opacity: 0, transform: 'translateY(12px)' },
          { opacity: 1, transform: 'translateY(0)' }
        ], { duration: 280, easing: 'ease-out', fill: 'forwards' });
      };

      if (metaEl) {
        metaEl.animate([
          { opacity: 1, transform: 'translateY(0)' },
          { opacity: 0, transform: 'translateY(-8px)' }
        ], { duration: 160, easing: 'ease', fill: 'forwards' }).onfinish = () => {
          metaEl.innerHTML = `<span>Client <strong>${data.client}</strong></span><span>Year <strong>${data.year}</strong></span>`;
          metaEl.animate([
            { opacity: 0, transform: 'translateY(8px)' },
            { opacity: 1, transform: 'translateY(0)' }
          ], { duration: 240, easing: 'ease-out', fill: 'forwards' });
        };
      }
    }

    this.updateGiantTitle(data.title);
  }

  updateGiantTitle(title) {
    const old = this.giantText.textContent;
    if (old === title) return;
    this.giantText.animate([
      { opacity: .04, transform: 'translateY(0) scale(1)' },
      { opacity: 0, transform: 'translateY(-12px) scale(.97)' }
    ], { duration: 250, easing: 'ease', fill: 'forwards' }).onfinish = () => {
      this.giantText.textContent = title;
      this.giantText.animate([
        { opacity: 0, transform: 'translateY(12px) scale(.97)' },
        { opacity: .04, transform: 'translateY(0) scale(1)' }
      ], { duration: 400, easing: 'ease-out', fill: 'forwards' });
    };
  }

  updateGlowPosition(nx, ny) {
    if (!this.glow) return;
    this.glow.style.transform = `translate(${nx}px, ${ny}px) translate(-50%, -50%)`;
  }

  updateProgress(current, total) {
    if (!this.progressCurrent) return;
    const item = Math.round(current);
    this.progressCurrent.textContent = String(item + 1).padStart(2, '0');
    if (this.progressFill) {
      const pct = ((current % 1) / 1) * 100;
      this.progressFill.style.width = `${clamp(pct).toFixed(1)}%`;
    }
  }

  update() {
    this.queued = false;
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    const vw = innerWidth;
    const vh = innerHeight;

    if (vw !== this.prevWidth) {
      this.prevWidth = vw;
      this.bp = this.getBezierPoints();
    }

    const scrollRange = Math.max(1, this.section.offsetHeight - vh);
    const rawProgress = clamp((this.scrollY - this.section.offsetTop) / scrollRange);

    if (reduced) {
      this.currentProgress = 0.5;
    } else {
      const spacing = 1 / ORBIT_DATA.length;

      if (this.isSnapping) {
        const nearest = Math.round(this.currentProgress / spacing) * spacing;
        const dist = nearest - this.targetProgress;
        if (Math.abs(dist) > 0.0003) {
          this.targetProgress += dist * 0.06;
        } else {
          this.targetProgress = nearest;
          this.isSnapping = false;
        }
      } else {
        this.targetProgress = rawProgress;
      }

      const delta = this.targetProgress - this.currentProgress;
      this.currentProgress += delta * (Math.abs(delta) > 0.002 ? 0.2 : 0.12);
    }

    const progress = clamp(this.currentProgress);

    const bp = this.bp;
    const { p0, p1, p2, p3 } = bp;
    const itemCount = ORBIT_DATA.length;
    const spacing = 1 / itemCount;
    const focusT = 0.45;
    let closestIdx = 0;
    let closestDist = Infinity;

    const [focusX, focusY] = cubicBezier(focusT, p0, p1, p2, p3);

    ORBIT_DATA.forEach((data, i) => {
      const t = ((progress + focusT - i * spacing) % 1 + 1) % 1;
      const [x, y] = cubicBezier(t, p0, p1, p2, p3);
      const normX = x - focusX;
      const normY = y - focusY;
      const dx = Math.abs(t - focusT);
      const dist = Math.min(dx, 1 - dx);
      const rawFocus = clamp(1 - dist * 1.8);
      const focus = rawFocus * rawFocus;
      const scale = 0.18 + 0.82 * focus;
      const opacity = focus < 0.01 ? 0 : 0.12 + 0.88 * focus;
      const blur = focus < 0.15 ? (1 - focus / 0.15) * 10 : 0;
      const z = focus * 280 - 100;

      if (dist < closestDist) { closestDist = dist; closestIdx = i; }

      let el = this.items.get(i);
      if (!el) {
        el = this.createItem(data, i);
        this.stage.appendChild(el);
        this.items.set(i, el);
        const video = el.querySelector('video');
        if (video) {
          video.muted = true;
          this.videos.push({ el: video, data });
        }
      }

      el.style.transform = `translate3d(${normX}px, ${normY}px, ${z}px) translate(-50%, -50%) scale(${scale})`;
      el.style.opacity = opacity.toFixed(3);
      el.style.filter = blur > 0.1 ? `blur(${blur.toFixed(1)}px)` : 'none';
      el.style.zIndex = String(Math.round(focus * 100) + 10);

      const video = el.querySelector('video');
      if (video) {
        if (focus > 0.6 && video.paused) {
          video.play().catch(() => {});
        } else if (focus < 0.3 && !video.paused) {
          video.pause();
        }
      }
    });

    if (closestIdx !== this.activeIndex) {
      this.activeIndex = closestIdx;
      this.updateInfoPanel(closestIdx);
    }

    const activeT = ((progress + focusT - closestIdx * spacing) % 1 + 1) % 1;
    const [activeX, activeY] = cubicBezier(activeT, p0, p1, p2, p3);
    this.updateGlowPosition(activeX - focusX, activeY - focusY);
    this.updateProgress(progress, itemCount);

    const rect = this.section.getBoundingClientRect();
    const isVisible = rect.top < vh && rect.bottom > 0;
    if (!isVisible) {
      this.videos.forEach(v => { if (!v.el.paused) v.el.pause(); });
    }
  }
}
