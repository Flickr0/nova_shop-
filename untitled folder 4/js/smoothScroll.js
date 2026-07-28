export async function initSmoothScroll() {
  try {
    const { default: Lenis } = await import('https://cdn.jsdelivr.net/npm/lenis@1.1.20/dist/lenis.mjs');
    const lenis = new Lenis({ lerp: .075, smoothWheel: true, wheelMultiplier: .72, touchMultiplier: 1.05 });
    const frame = time => { lenis.raf(time); requestAnimationFrame(frame); };
    requestAnimationFrame(frame);
    return lenis;
  } catch {
    return null;
  }
}
