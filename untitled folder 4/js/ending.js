import { clamp } from './utils.js';

export class EndingExperience {
  constructor(section) {
    this.section = section;
    this.stage = section.querySelector('.ending__stage');
    this.queued = false;

    this.update = this.update.bind(this);
    addEventListener('scroll', this.requestUpdate, { passive: true });
    addEventListener('resize', this.requestUpdate, { passive: true });
    this.requestUpdate();
  }

  requestUpdate = () => {
    if (!this.queued) { this.queued = true; requestAnimationFrame(this.update); }
  };

  update() {
    this.queued = false;
    const distance = Math.max(1, this.section.offsetHeight - innerHeight);
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    const progress = reduced ? 1 : clamp((scrollY - this.section.offsetTop) / distance);
    this.stage.style.setProperty('--ending-op', progress.toFixed(3));
  }
}
