import { easeOutCubic, mapRange, smoothstep } from './utils.js';

export class TransitionManager {
  constructor(stage) { this.stage = stage; this.letters = [...document.querySelectorAll('h1 span:not(.word-gap)')]; }
  render(progress) {
    const set = (name, value) => this.stage.style.setProperty(name, value);
    const fracture = smoothstep(mapRange(progress, .16, .49)), form = smoothstep(mapRange(progress, .22, .77)), settle = easeOutCubic(mapRange(progress, .68, 1));
    set('--hero-vignette', 1 - form * .75); set('--cue-opacity', 1 - smoothstep(mapRange(progress, .04, .18))); set('--cue-y', `${-progress * 5}rem`); set('--role-opacity', 1 - smoothstep(mapRange(progress, .12, .4))); set('--role-shift', `${fracture * -9}rem`); set('--role-scale', 1 + fracture * .8);
    const vectors = [[-31,-18,-.18],[-19,14,.12],[-9,-21,-.08],[2,18,.16],[12,-17,-.13],[23,12,.1],[33,-14,-.15]];
    this.letters.forEach((letter, index) => { const [x, y, rotation] = vectors[index % vectors.length], lag = fracture; letter.style.setProperty('--tx', `${x * lag}vw`); letter.style.setProperty('--ty', `${y * lag}vh`); letter.style.setProperty('--tz', `${-lag * 190}px`); letter.style.setProperty('--rot', `${rotation * lag * 360}deg`); letter.style.setProperty('--sx', 1 + lag * .3); letter.style.setProperty('--sy', 1 - lag * .91); letter.style.setProperty('--letter-opacity', 1 - lag * .92); letter.style.setProperty('--blur', `${lag * 2.2}px`); });
    set('--aura-opacity', form * .9); set('--aura-scale', .35 + form * .8); set('--aura-y', `${(1 - form) * 13}rem`); set('--window-y', `${(1 - form) * 28}vh`); set('--window-z', `${-420 + form * 420}px`); set('--window-rx', `${(1 - form) * 25}deg`); set('--window-rz', `${(1 - form) * -4}deg`); set('--window-top', `${(1 - form) * 50}%`); set('--window-bottom', `${(1 - form) * 50}%`); set('--window-side', `${(1 - form) * 50}%`); set('--window-brightness', .42 + form * .58);
    set('--bar-mask', `${(1 - smoothstep(mapRange(progress, .42, .61))) * 100}%`); set('--preview-mask', `${(1 - smoothstep(mapRange(progress, .42, .68))) * 50}%`); set('--preview-mask-bottom', `${(1 - smoothstep(mapRange(progress, .42, .68))) * 50}%`); set('--preview-mask-side', `${(1 - smoothstep(mapRange(progress, .42, .68))) * 50}%`); set('--side-mask', `${(1 - smoothstep(mapRange(progress, .54, .79))) * 100}%`); set('--timeline-mask', `${(1 - smoothstep(mapRange(progress, .63, .88))) * 100}%`); this.stage.classList.toggle('is-complete', settle > .98);
  }
}
