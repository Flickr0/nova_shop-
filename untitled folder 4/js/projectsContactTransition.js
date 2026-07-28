import { clamp, mapRange, smoothstep } from './utils.js';

export class ProjectsContactTransition {
  constructor(section) {
    this.section = section;
    this.stage = section.querySelector('.projects__stage');
    this.cards = [...section.querySelectorAll('.project-card')];
    this.surfaces = [...section.querySelectorAll('.project-card__surface')];
    this.portal = section.querySelector('.contact-portal');
    this.queued = false; this.wasActive = false;
    this.update = this.update.bind(this);
    addEventListener('scroll', this.requestUpdate, { passive: true });
    addEventListener('resize', this.requestUpdate, { passive: true });
    this.requestUpdate();
  }

  requestUpdate = () => { if (!this.queued) { this.queued = true; requestAnimationFrame(this.update); } };
  update() {
    this.queued = false;
    const travelled = Math.max(0, scrollY - this.section.offsetTop);
    const progress = matchMedia('(prefers-reduced-motion: reduce)').matches ? 1 : clamp((travelled - innerHeight * 2.9) / (innerHeight * 2.3));
    this.render(progress);
  }

  render(progress) {
    if (progress <= .001) {
      if (!this.wasActive) return;
      this.cards.forEach(card => { card.style.transform = ''; card.style.filter = ''; card.style.opacity = ''; });
      this.surfaces.forEach(surface => { surface.style.clipPath = ''; });
      this.portal.style.clipPath = '';
      this.stage.classList.remove('is-contact-transforming'); this.wasActive = false;
      requestAnimationFrame(() => window.dispatchEvent(new Event('scroll')));
      return;
    }
    this.wasActive = true;
    const retreat = smoothstep(mapRange(progress, .05, .62));
    const reveal = smoothstep(mapRange(progress, .42, .98));
    this.stage.style.setProperty('--projects-exit', progress.toFixed(3));
    this.stage.style.setProperty('--aperture-top', `${(1 - reveal) * 48}%`);
    this.stage.style.setProperty('--aperture-bottom', `${(1 - reveal) * 48}%`);
    this.stage.classList.add('is-contact-transforming');
    this.cards.forEach((card, index) => {
      const depth = (index - 1) * 1.4;
      card.style.transform = `translate3d(${depth * retreat}vw, ${-retreat * 3}vh, ${-retreat * (460 + index * 70)}px) rotateX(${retreat * 16}deg) rotateZ(${depth * retreat}deg) scale(${1 - retreat * .34})`;
      card.style.filter = `brightness(${1 - retreat * .5}) saturate(${1 - retreat * .55}) blur(${retreat * 1.5}px)`;
      card.style.opacity = String(1 - retreat * .92);
    });
    this.surfaces.forEach(surface => { surface.style.clipPath = `inset(${retreat * 18}% ${retreat * 14}% ${retreat * 18}% ${retreat * 14}% round 1.25rem)`; });
    this.portal.style.clipPath = `inset(${(1 - reveal) * 48}% 0 ${(1 - reveal) * 48}% 0)`;
  }
}
