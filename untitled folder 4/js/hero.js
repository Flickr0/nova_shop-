import { clamp } from './utils.js';

export function initHeroFabric(canvas, getTransitionProgress) {
  const gl = canvas.getContext('webgl', { alpha: false, antialias: false, powerPreference: 'high-performance' });
  if (!gl) { canvas.style.display = 'none'; return; }

  const compile = (type, src) => {
    const s = gl.createShader(type);
    gl.shaderSource(s, src);
    gl.compileShader(s);
    if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) { console.warn(gl.getShaderInfoLog(s)); return null; }
    return s;
  };

  const link = (vs, fs) => {
    const p = gl.createProgram();
    gl.attachShader(p, vs);
    gl.attachShader(p, fs);
    gl.linkProgram(p);
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) { console.warn(gl.getProgramInfoLog(p)); return null; }
    return p;
  };

  const VS = 'attribute vec2 a;varying vec2 v;void main(){v=a*.5+.5;gl_Position=vec4(a,0,1);}';

  const N = 10;

  const FS = `precision highp float;
varying vec2 v;
uniform vec2 u_res;
uniform float u_time;
uniform float u_trans;
uniform vec2 u_mpos;
uniform vec2 u_mvel;
uniform float u_mvis;
uniform vec4 u_t0,u_t1,u_t2,u_t3,u_t4,u_t5,u_t6,u_t7,u_t8,u_t9;
uniform vec4 u_v0,u_v1,u_v2,u_v3,u_v4,u_v5,u_v6,u_v7,u_v8,u_v9;

float hash21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vnoise(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.-2.*f);
return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),f.x),f.y);}

float oneBump(vec2 px,vec2 op,vec2 ov,float str){
  vec2 d=px-op;
  float sp=length(ov);
  vec2 dir=sp>.001?normalize(ov):vec2(1,0);
  vec2 sd=vec2(-dir.y,dir.x);
  vec2 lc=vec2(dot(d,dir),dot(d,sd));
  float st=1.+min(sp*.4,2.2);
  vec2 nv=lc/vec2(.05*st,.062/sqrt(st));
  float push=exp(-dot(nv,nv)*1.5)*str;
  push*=1.+.4*abs(ov.x)*d.x/(abs(d.x)+.001);
  return push;
}

float getHeight(vec2 px){
  vec2 ax=vec2(u_res.x/min(u_res.x,u_res.y),1.);
  vec2 p=px*ax;
  float h=0.;
  h+=oneBump(p,u_t0.xy*ax,u_v0.xy,u_t0.z);
  h+=oneBump(p,u_t1.xy*ax,u_v1.xy,u_t1.z);
  h+=oneBump(p,u_t2.xy*ax,u_v2.xy,u_t2.z);
  h+=oneBump(p,u_t3.xy*ax,u_v3.xy,u_t3.z);
  h+=oneBump(p,u_t4.xy*ax,u_v4.xy,u_t4.z);
  h+=oneBump(p,u_t5.xy*ax,u_v5.xy,u_t5.z);
  h+=oneBump(p,u_t6.xy*ax,u_v6.xy,u_t6.z);
  h+=oneBump(p,u_t7.xy*ax,u_v7.xy,u_t7.z);
  h+=oneBump(p,u_t8.xy*ax,u_v8.xy,u_t8.z);
  h+=oneBump(p,u_t9.xy*ax,u_v9.xy,u_t9.z);
  if(u_mvis>.5) h+=oneBump(p,u_mpos*ax,u_mvel,.35);
  h+=sin(u_time*.05+px.x*3.7+px.y*2.3)*.00012;
  h+=sin(u_time*.08-px.x*2.1+px.y*4.1)*.00008;
  h+=sin(u_time*.035+px.x*1.3-px.y*1.9)*.00006;
  return h;
}

void main(){
  float eps=.003;
  float hc=getHeight(v);
  float hL=hc-getHeight(v+vec2(-eps,0));
  float hR=getHeight(v+vec2(eps,0))-hc;
  float hD=hc-getHeight(v+vec2(0,-eps));
  float hU=getHeight(v+vec2(0,eps))-hc;
  vec3 n=normalize(vec3((hL-hR)*5.,(hU-hD)*5.,1.));
  vec3 L1=normalize(vec3(.3,.35,1.));
  vec3 L2=normalize(vec3(-.45,.2,.85));
  vec3 V=vec3(0,0,1);
  float df1=max(dot(n,L1),0.);
  float df2=max(dot(n,L2),0.);
  vec3 H1=normalize(L1+V);
  vec3 H2=normalize(L2+V);
  float s1=pow(max(dot(n,H1),0.),90.);
  float s2=pow(max(dot(n,H2),0.),140.);
  vec2 ts=v*min(u_res.x,u_res.y)*.016;
  float wg=(step(.5,fract(ts.x))*step(.5,fract(ts.y)))+(step(.5,fract(ts.x+.5))*step(.5,fract(ts.y+.5)));
  float wv=vnoise(ts*11.)+.12*wg;
  float rough=.84+wv*.16;
  s1*=1.-rough*.55;
  s2*=1.-rough*.55;
  vec3 warm=vec3(.4,.38,.34);
  vec3 col=vec3(.015);
  col+=warm*s1*.09;
  col+=warm*s2*.05;
  col+=vec3(.009)*df1;
  col+=vec3(.005)*df2;
  col=mix(col,vec3(.026,.032,.036),u_trans*.72);
  gl_FragColor=vec4(max(col,0.),1.);
}`;

  const vs = compile(gl.VERTEX_SHADER, VS);
  const fs = compile(gl.FRAGMENT_SHADER, FS);
  if (!vs || !fs) { canvas.style.display = 'none'; return; }
  const prog = link(vs, fs);
  if (!prog) { canvas.style.display = 'none'; return; }

  const loc = {};
  ['u_res', 'u_time', 'u_trans', 'u_mpos', 'u_mvel', 'u_mvis'].forEach(n => loc[n] = gl.getUniformLocation(prog, n));
  for (let i = 0; i < N; i++) {
    loc['t' + i] = gl.getUniformLocation(prog, 'u_t' + i);
    loc['v' + i] = gl.getUniformLocation(prog, 'u_v' + i);
  }

  const buf = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, buf);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);

  let W = 0, H = 0;
  const resize = () => {
    const r = canvas.getBoundingClientRect();
    const dpr = Math.min(devicePixelRatio || 1, 1.5);
    W = Math.round(r.width * dpr);
    H = Math.round(r.height * dpr);
    canvas.width = W;
    canvas.height = H;
    gl.viewport(0, 0, W, H);
  };

  const mx = { x: .5, y: .5, tx: .5, ty: .5, vx: 0, vy: 0, vis: false };
  let inside = false;
  const trail = Array.from({ length: N }, () => ({ x: -10, y: -10, vx: 0, vy: 0, age: 999 }));

  const ptrMove = e => {
    if (matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    const r = canvas.getBoundingClientRect();
    mx.tx = clamp((e.clientX - r.left) / r.width);
    mx.ty = clamp(1 - (e.clientY - r.top) / r.height);
    mx.vis = true;
    inside = true;
    document.documentElement.style.setProperty('--fabric-mx', `${(e.clientX - r.left) / r.width}`);
    document.documentElement.style.setProperty('--fabric-my', `${(e.clientY - r.top) / r.height}`);
  };
  const ptrLeave = () => { inside = false; };

  addEventListener('pointermove', ptrMove, { passive: true });
  document.addEventListener('mouseleave', ptrLeave, { passive: true });
  addEventListener('resize', resize, { passive: true });
  resize();

  let prev = performance.now();

  const tick = now => {
    const dt = Math.min((now - prev) / 1000, .04);
    prev = now;

    const dx = mx.tx - mx.x;
    const dy = mx.ty - mx.y;
    mx.vx = (mx.vx + dx * 20 * dt) * Math.exp(-dt * 5.5);
    mx.vy = (mx.vy + dy * 20 * dt) * Math.exp(-dt * 5.5);
    mx.x += mx.vx * dt;
    mx.y += mx.vy * dt;
    const spd = Math.hypot(mx.vx, mx.vy);
    if (!inside && spd < .003) mx.vis = false;

    for (let i = N - 1; i > 0; i--) {
      trail[i].x = trail[i - 1].x;
      trail[i].y = trail[i - 1].y;
      trail[i].vx = trail[i - 1].vx;
      trail[i].vy = trail[i - 1].vy;
      trail[i].age = trail[i - 1].age + 1;
    }
    trail[0].x = mx.x;
    trail[0].y = mx.y;
    trail[0].vx = mx.vx;
    trail[0].vy = mx.vy;
    trail[0].age = 0;

    gl.useProgram(prog);
    gl.bindBuffer(gl.ARRAY_BUFFER, buf);
    gl.enableVertexAttribArray(0);
    gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);

    gl.uniform2f(loc.u_res, W, H);
    gl.uniform1f(loc.u_time, now * .001);
    gl.uniform1f(loc.u_trans, getTransitionProgress());
    gl.uniform2f(loc.u_mpos, mx.x, mx.y);
    gl.uniform2f(loc.u_mvel, mx.vx, mx.vy);
    gl.uniform1f(loc.u_mvis, mx.vis ? 1 : 0);

    for (let i = 0; i < N; i++) {
      const t = trail[i];
      const age = Math.min(t.age * .04, 1);
      const str = (1 - age) * (1 - age);
      gl.uniform4f(loc['t' + i], t.x, t.y, str, 0);
      gl.uniform4f(loc['v' + i], t.vx, t.vy, 0, 0);
    }

    gl.drawArrays(gl.TRIANGLES, 0, 3);
    requestAnimationFrame(tick);
  };

  requestAnimationFrame(tick);
}
