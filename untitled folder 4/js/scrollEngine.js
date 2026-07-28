import { clamp } from './utils.js';

export class ScrollEngine {
  constructor(transition, onUpdate) {
    this.transition = transition;
    this.onUpdate = onUpdate;
    this.isQueued = false;
    this.render = this.render.bind(this);
    addEventListener('scroll', this.requestUpdate, { passive: true });
    addEventListener('resize', this.requestUpdate, { passive: true });
    this.requestUpdate();
  }

  requestUpdate = () => {
    if (!this.isQueued) {
      this.isQueued = true;
      requestAnimationFrame(this.render);
    }
  };

  render() {
    this.isQueued = false;
    const heroDistance = innerHeight * 2.6;
    const editorDistance = innerHeight * 3;
    const exitDistance = innerHeight * 2.4;
    const travelled = Math.max(0, scrollY - this.transition.offsetTop);
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    this.onUpdate({
      hero: reduced ? 1 : clamp(travelled / heroDistance),
      editor: reduced ? 1 : clamp((travelled - heroDistance) / editorDistance),
      editorExit: reduced ? 1 : clamp((travelled - heroDistance - editorDistance) / exitDistance)
    });
  }
}
