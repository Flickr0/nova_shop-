import { mapRange, smoothstep } from './utils.js';

export class ProjectsTransition {
  constructor(stage) {
    this.stage = stage;
    this.window = stage.querySelector('.editor-window');
    this.parts = [
      stage.querySelector('.window-bar'),
      stage.querySelector('.media-panel'),
      stage.querySelector('.preview-panel'),
      stage.querySelector('.inspector'),
      stage.querySelector('.timeline')
    ];
    this.previewVideos = [...stage.querySelectorAll('.reel video')];
  }

  render(progress) {
    const destroy = smoothstep(mapRange(progress, .02, .54));
    const build = smoothstep(mapRange(progress, .68, .98));
    const shell = smoothstep(mapRange(progress, 0, .72));
    const close = smoothstep(mapRange(progress, .07, .52));
    const open = smoothstep(mapRange(progress, .61, .96));
    const set = (name, value) => this.stage.style.setProperty(name, value);
    set('--editor-exit', progress.toFixed(3));
    set('--clap-top', `${(1 - close) * 100}%`);
    set('--clap-bottom', `${open * 100}%`);
    set('--clap-bar-y', `${-12 + close * 12 - open * 15}vh`);
    set('--clap-bar-rotate', `${-18 + close * 18 - open * 42}deg`);
    this.stage.classList.toggle('is-project-transforming', progress > .015);
    this.stage.classList.toggle('is-clapper-visible', close > 0 && open < .995);
    this.stage.classList.toggle('is-project-portal-visible', build > .04);
    if (progress < .68) this.previewVideos.forEach(video => { if (video.paused) video.play().catch(() => {}); });
    this.window.style.transform = progress ? `translate3d(0, ${-progress * 5.5}vh, ${-progress * 320}px) rotateX(${progress * 15}deg) rotateZ(${progress * -1.8}deg) scale(${1 - progress * .15})` : '';
    this.window.style.filter = progress ? `brightness(${1 - shell * .58}) saturate(${1 - shell * .46})` : '';
    const routes = [
      [-2, -35, -80, -5], [-32, 9, -110, -11], [0, -13, 45, 2], [33, 5, -85, 10], [0, 34, -72, -3]
    ];
    this.parts.forEach((part, index) => {
      const [x, y, z, rotation] = routes[index];
      part.style.transform = progress ? `translate3d(${x * destroy}vw, ${y * destroy}vh, ${z * destroy}px) rotateZ(${rotation * destroy}deg) rotateX(${(index === 2 ? 13 : 0) * destroy}deg)` : '';
      part.style.filter = progress ? `brightness(${1 - destroy * .35})` : '';
    });
    set('--portal-top', `${(1 - build) * 52}%`); set('--portal-bottom', `${(1 - build) * 52}%`); set('--portal-side', `${(1 - build) * 50}%`);
    set('--portal-intro-y', `${(1 - build) * 4}rem`); set('--portal-intro-opacity', build.toFixed(3));
    set('--portal-card-y', `${(1 - build) * 5}rem`); set('--portal-card-z', `${-240 + build * 240}px`); set('--portal-card-tilt', `${(1 - build) * 17}deg`); set('--portal-card-rotate', `${(1 - build) * -2}deg`); set('--portal-brightness', .45 + build * .55);

  }
}
