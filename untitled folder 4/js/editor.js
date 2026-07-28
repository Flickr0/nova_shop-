import { clamp } from './utils.js';

const reels = [
  { sequence: 'Sequence 01 — Lucent', duration: '00:00:27:14', clip: 'lucent_master_v04' },
  { sequence: 'Sequence 02 — Tideline', duration: '00:00:19:06', clip: 'tideline_assembly_v02' },
  { sequence: 'Sequence 03 — Drift', duration: '00:00:34:12', clip: 'drift_titles_v07' }
];

export class Editor {
  constructor(stage) {
    this.stage = stage;
    this.reels = [...document.querySelectorAll('.reel')];
    this.videos = [...document.querySelectorAll('.reel video')];
    this.sequence = document.querySelector('[data-sequence]');
    this.durations = [...document.querySelectorAll('[data-duration]')];
    this.clip = document.querySelector('[data-clip]');
    this.activeIndex = 0;
    this.textTimers = new Map();
    this.videos.forEach(video => { video.muted = true; video.play().catch(() => {}); });
  }

  render(progress) {
    const position = clamp(progress) * (reels.length - 1);

    this.stage.style.setProperty('--editor-progress', clamp(progress));
    this.stage.style.setProperty('--reel-position', position);
    this.stage.style.setProperty('--playhead', (.13 + position * .37).toFixed(3));
    this.stage.style.setProperty('--clip-scale', (.88 + position * .09).toFixed(3));

    this.reels.forEach((reel, index) => {
      const distance = Math.abs(index - position), weight = Math.max(0, 1 - distance);
      reel.style.opacity = weight.toFixed(3);
      reel.style.transform = `translate3d(0, ${(index - position) * 11}%, 0) scale(${1.07 - weight * .07})`;
      reel.style.filter = `saturate(${.72 + weight * .28}) brightness(${.76 + weight * .24})`;
    });

    const nextIndex = Math.round(position);
    if (nextIndex !== this.activeIndex) this.updateText(nextIndex);
  }

  updateText(index) {
    this.activeIndex = index;
    const data = reels[index];
    const targets = [this.sequence, this.clip, ...this.durations];
    const values = [data.sequence, data.clip, data.duration, data.duration];
    targets.forEach((target, item) => {
      clearTimeout(this.textTimers.get(target));
      target.getAnimations().forEach(animation => animation.cancel());
      target.animate([{ opacity: 1, transform: 'translateY(0)' }, { opacity: 0, transform: 'translateY(-4px)' }], { duration: 130, easing: 'cubic-bezier(.4,0,.2,1)', fill: 'forwards' });
      this.textTimers.set(target, setTimeout(() => { target.textContent = values[item]; target.animate([{ opacity: 0, transform: 'translateY(4px)' }, { opacity: 1, transform: 'translateY(0)' }], { duration: 190, easing: 'cubic-bezier(.2,.7,.2,1)', fill: 'forwards' }); }, 115));
    });
    this.videos[index].play().catch(() => {});
  }
}
