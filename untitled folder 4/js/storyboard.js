import { clamp, mapRange, smoothstep } from './utils.js';

const STEP_NAMES = ['Brief', 'Selects', 'Rough Cut', 'Sound', 'Color', 'Motion', 'Polish', 'Delivery'];

export class StoryboardExperience {
  constructor(section) {
    this.section = section;
    this.book = section.querySelector('.storybook');
    this.spread = section.querySelector('.storybook__spread');
    this.pages = [...section.querySelectorAll('.storybook__page')];
    this.cover = section.querySelector('.storybook__cover');
    this.final = section.querySelector('.storybook__final');
    this.leftStep = section.querySelector('.storybook__left-step');
    this.queued = false;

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

  update() {
    this.queued = false;
    const distance = Math.max(1, this.section.offsetHeight - innerHeight);
    const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
    const raw = clamp((scrollY - this.section.offsetTop) / distance);
    const progress = reduced ? 1 : raw;

    const build = smoothstep(mapRange(progress, 0, 0.045)) * 0.2 + 0.8;
    const coverOpen = smoothstep(mapRange(progress, 0.05, 0.14));
    const readClamp = smoothstep(mapRange(progress, 0.16, 0.78));
    const finalFade = smoothstep(mapRange(progress, 0.955, 0.995));

    // Cover: open at start, stay open (do NOT close)
    // The book naturally fades/scales via --story-build and --final-fade
    const coverState = clamp(1 - coverOpen);

    this.book.style.setProperty('--story-build', build.toFixed(3));
    this.cover.style.setProperty('--cover-open', coverState.toFixed(3));
    this.final.style.setProperty('--final-fade', finalFade.toFixed(3));

    const sheetCount = this.pages.length;
    const scrollInterval = 1 / sheetCount;
    const turningIndex = Math.min(sheetCount - 1, Math.floor(readClamp * sheetCount));

    if (this.leftStep) {
      const idx = Math.min(sheetCount - 1, Math.round(readClamp * sheetCount));
      this.leftStep.textContent = `${String(idx + 1).padStart(2, '0')} / ${String(sheetCount).padStart(2, '0')} — ${STEP_NAMES[idx]}`;
    }

    this.pages.forEach((page, index) => {
      let localProgress;
      if (index < turningIndex) {
        localProgress = 1;
      } else if (index > turningIndex) {
        localProgress = 0;
      } else {
        localProgress = clamp((readClamp * sheetCount) - turningIndex);
      }

      const angle = localProgress * -180;

      page.style.setProperty('--turn', localProgress.toFixed(3));
      page.style.transform = `rotateY(${angle.toFixed(1)}deg)`;

      if (index === turningIndex) {
        page.style.zIndex = '100';
      } else if (index < turningIndex) {
        page.style.zIndex = String(index);
      } else {
        page.style.zIndex = String(50 + (sheetCount - index));
      }
      page.style.visibility = 'visible';
      page.style.pointerEvents = 'none';

      const front = page.querySelector('.storybook__page-front');
      const back = page.querySelector('.storybook__page-back');
      if (front) {
        const f = localProgress < 0.35 ? 1 : (localProgress < 0.5 ? 1 - (localProgress - 0.35) / 0.15 : 0);
        front.style.opacity = f.toFixed(3);
      }
      if (back) {
        const b = localProgress > 0.5 ? Math.min(1, (localProgress - 0.5) / 0.15) : 0;
        back.style.opacity = b.toFixed(3);
      }
    });

    if (reduced) {
      this.pages.forEach((page) => {
        page.style.transform = '';
        page.style.setProperty('--turn', '0');
        page.style.zIndex = '';
        const front = page.querySelector('.storybook__page-front');
        const back = page.querySelector('.storybook__page-back');
        if (front) front.style.opacity = '1';
        if (back) back.style.opacity = '1';
      });
    }
  }
}
