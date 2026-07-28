import { clamp, smoothstep } from './utils.js';

const lerp = (a, b, t) => a + (b - a) * t;

const WAYPOINTS = [
  { x: 50, y: 8 },
  { x: 57, y: 20 },
  { x: 43, y: 32 },
  { x: 50, y: 44 },
  { x: 56, y: 56 },
  { x: 44, y: 68 },
  { x: 50, y: 80 },
  { x: 52, y: 92 },
];

export class WorkspaceCanvas {
  constructor(section) {
    this.section = section;
    this.canvas = section.querySelector('.ws-canvas');
    this.bg = section.querySelector('.ws-bg');
    this.route = section.querySelector('.ws-route');
    this.routePath = this.route && this.route.querySelector('.ws-route__path');
    this.nodes = [...section.querySelectorAll('.ws-node')];
    this.pathLen = this.routePath ? this.routePath.getTotalLength() : 0;

    // Animated elements
    this.playheads = [...section.querySelectorAll('[data-anim="playhead"]')];
    this.waveforms = [...section.querySelectorAll('[data-anim="waveform"]')];
    this.pulsers = [...section.querySelectorAll('[data-anim="pulse"]')];
    this.glows = [...section.querySelectorAll('[data-anim="glow"]')];
    this.drawLines = [...section.querySelectorAll('[data-anim="draw"]')];
    this.clips = [...section.querySelectorAll('[data-anim="clip"]')];

    this.time = 0;

    this.update = this.update.bind(this);
    addEventListener('scroll', this.requestUpdate, { passive: true });
    addEventListener('resize', this.requestUpdate, { passive: true });
    this.requestUpdate();
  }

  requestUpdate = () => {
    if (!this.queued) {
      this.queued = true;
      requestAnimationFrame(this.update);
    }
  };

  getTarget(t) {
    const n = WAYPOINTS.length - 1;
    const idx = t * n;
    const i = Math.min(Math.floor(idx), n - 1);
    const frac = idx - i;
    const eased = smoothstep(clamp(frac));
    return {
      x: lerp(WAYPOINTS[i].x, WAYPOINTS[i + 1].x, eased),
      y: lerp(WAYPOINTS[i].y, WAYPOINTS[i + 1].y, eased),
    };
  }

  update() {
    this.queued = false;
    this.time += 0.008;

    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (reduced) {
      this.nodes.forEach(n => { n.style.opacity = '1'; n.style.transform = ''; });
      this.canvas.style.transform = '';
      this.bg.style.transform = '';
      if (this.route) this.route.style.transform = '';
      return;
    }

    // Scroll progress
    const rect = this.section.getBoundingClientRect();
    const sectionTop = rect.top + scrollY;
    const sectionHeight = this.section.offsetHeight;
    const viewportHeight = innerHeight;
    const scrollable = Math.max(1, sectionHeight - viewportHeight);
    const progress = clamp((scrollY - sectionTop) / scrollable);

    // Camera: translate canvas to follow path
    const target = this.getTarget(progress);
    const canvasW = this.canvas.offsetWidth;
    const canvasH = this.canvas.offsetHeight;
    const tx = window.innerWidth / 2 - (target.x / 100) * canvasW;
    const ty = window.innerHeight / 2 - (target.y / 100) * canvasH;
    this.canvas.style.transform = `translate(${tx.toFixed(1)}px, ${ty.toFixed(1)}px)`;

    // Parallax layers
    this.bg.style.transform = `translate(${(-tx * 0.7).toFixed(1)}px, ${(-ty * 0.7).toFixed(1)}px)`;
    if (this.route) {
      this.route.style.transform = `translate(${(-tx * 0.3).toFixed(1)}px, ${(-ty * 0.3).toFixed(1)}px)`;
    }

    // Self-drawing SVG path
    if (this.routePath && this.pathLen) {
      const draw = smoothstep(clamp(progress * 1.1));
      this.routePath.style.strokeDasharray = `${this.pathLen}`;
      this.routePath.style.strokeDashoffset = `${this.pathLen * (1 - draw)}`;
    }

    // Glow pulse
    this.glows.forEach(g => {
      const pulse = 0.4 + 0.3 * Math.sin(this.time * 3 + g.dataset.index || 0);
      g.style.opacity = pulse.toFixed(2);
    });

    // Node progressive reveal
    const total = WAYPOINTS.length;
    this.nodes.forEach((node, i) => {
      const nodeProgress = i / (total - 1);
      const dist = clamp(Math.abs(progress - nodeProgress) * 5);
      const proximity = smoothstep(clamp(1 - dist));

      node.style.opacity = (0.03 + proximity * 0.97).toFixed(3);
      node.style.transform = `scale(${(0.92 + proximity * 0.08).toFixed(4)})`;

      // Sub-element sequencing: panels first, then notes, then decorations
      const panels = node.querySelectorAll('.ws-panel');
      const notes = node.querySelectorAll('.ws-note');
      const decos = node.querySelectorAll('.ws-sketch, .ws-thumb, .ws-filmstrip, .ws-drive, .ws-flowarrow');
      const annots = node.querySelectorAll('.ws-annot, .ws-conn-label');
      panels.forEach(el => { el.style.opacity = clamp(proximity * 2).toFixed(2); });
      notes.forEach(el => { el.style.opacity = clamp((proximity - 0.15) * 1.6).toFixed(2); });
      decos.forEach(el => { el.style.opacity = clamp((proximity - 0.25) * 1.4).toFixed(2); });
      annots.forEach(el => { el.style.opacity = clamp((proximity - 0.35) * 1.3).toFixed(2); });

      // Pulsing dot
      if (this.pulsers[i]) {
        const speed = 2 + proximity * 4;
        const pulse = 0.4 + 0.6 * (0.5 + 0.5 * Math.sin(this.time * speed + i));
        this.pulsers[i].style.transform = `translate(-50%, -50%) scale(${(0.8 + pulse * 0.4).toFixed(2)})`;
        this.pulsers[i].style.opacity = (0.3 + pulse * 0.5).toFixed(2);
      }
    });

    // Playhead animation
    this.playheads.forEach(ph => {
      const base = 0.1;
      const range = 0.8;
      const pos = base + range * (0.5 + 0.5 * Math.sin(progress * Math.PI * 6 + this.time * 0.5));
      ph.style.left = `${(pos * 100).toFixed(1)}%`;
    });

    // Waveform bar animation
    this.waveforms.forEach(wf => {
      const bars = [...wf.children];
      bars.forEach((bar, j) => {
        const phase = j * 1.2;
        const h = 0.2 + 0.6 * (0.5 + 0.5 * Math.sin(this.time * 4 + phase));
        bar.style.height = `${(h * 100).toFixed(0)}%`;
        bar.style.alignSelf = j % 2 === 0 ? 'flex-start' : 'flex-end';
      });
    });

    // Draw lines — simple global draw
    this.drawLines.forEach(line => {
      try {
        const len = line.getTotalLength();
        line.style.strokeDasharray = `${len}`;
        line.style.strokeDashoffset = `${len * (1 - progress)}`;
      } catch (_) {}
    });

    // Clip width animation (subtle breathing)
    this.clips.forEach(clip => {
      const breathe = 1 + 0.03 * Math.sin(this.time * 2 + parseFloat(clip.style.left || '0'));
      clip.style.transform = `scaleX(${breathe.toFixed(3)})`;
    });
  }
}
