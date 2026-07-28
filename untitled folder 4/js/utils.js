export const clamp = (value, min = 0, max = 1) => Math.min(max, Math.max(min, value));
export const mapRange = (value, start, end) => clamp((value - start) / (end - start));
export const smoothstep = value => value * value * (3 - 2 * value);
export const easeOutCubic = value => 1 - Math.pow(1 - value, 3);
