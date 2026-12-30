// Desenează cu WebGL cadrele scrise de „stelar-tool cadre”, cu exact shaderele jocului.
// node scripts/previzualizare.mjs <cadre.bin> <iesire.mp4 | dosar/> [pas] [scara]
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path'; import { spawn } from 'child_process';
const { chromium } = createRequire(import.meta.url)('playwright');
const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..', 'Packages/Stelar/Sources'), arta = root + '/StelarJoc/Resources/Arta/', sh = root + '/StelarRegie/Resources/shadere/';
const [bin, out, pas = '1'] = process.argv.slice(2), atlas = JSON.parse(fs.readFileSync(arta + 'atlas.json')), img = n => 'data:image/png;base64,' + fs.readFileSync(arta + n + '.png').toString('base64');
const cheie = k => { const [a, b = '-1'] = k.split('.'); return [a, +b] };
const sir = o => Object.keys(o).sort((a, b) => { const [p, i] = cheie(a), [q, j] = cheie(b); return p < q ? -1 : p > q ? 1 : i - j });
const nava = 'nava_' + fs.readFileSync(bin + '.nava'), jn = JSON.parse(fs.readFileSync(arta + nava + '.json'));   // cadrele navei vin după cele comune, ca în Tabel
const data = { cadre: [...sir(atlas.cadre).map(n => atlas.cadre[n]), ...sir(jn.cadre).map(n => [jn.cadre[n][0] + atlas.pagini.length, ...jn.cadre[n].slice(1)])], pagini: [...atlas.pagini, ...jn.pagini], tex: Object.fromEntries(['nava', 'nava_h', 'inamici', 'inamici_h', 'fx', 'planeta', 'planeta_n', 'cer', 'mediu', 'zgomot'].map(n => [n, img(n.replace(/^nava/, nava))])), sh: Object.fromEntries(['corp', 'fundal', 'inel', 'scut', 'raza', 'gaura'].map(n => [n, fs.readFileSync(sh + n + '.fsh', 'utf8')])) };
const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] }), p = await b.newPage(); p.on('console', m => console.error(m.text())); p.on('pageerror', e => { console.error(e); process.exit(1) });
await p.evaluate(async D => {
  const W = 416, H = 496, cv = document.createElement('canvas'); cv.width = W; cv.height = H; const g = cv.getContext('webgl', { alpha: false, antialias: false, preserveDrawingBuffer: true }), T = {};
  for (const k in D.tex) { const i = new Image(); i.src = D.tex[k]; await i.decode(); const t = T[k] = g.createTexture(); g.bindTexture(g.TEXTURE_2D, t); g.pixelStorei(g.UNPACK_FLIP_Y_WEBGL, true); g.pixelStorei(g.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true); g.pixelStorei(g.UNPACK_COLORSPACE_CONVERSION_WEBGL, g.NONE); g.texImage2D(g.TEXTURE_2D, 0, g.RGBA, g.RGBA, g.UNSIGNED_BYTE, i); for (const [a, v] of [[g.TEXTURE_MIN_FILTER, g.LINEAR], [g.TEXTURE_MAG_FILTER, g.LINEAR], [g.TEXTURE_WRAP_S, g.CLAMP_TO_EDGE], [g.TEXTURE_WRAP_T, g.CLAMP_TO_EDGE]]) g.texParameteri(g.TEXTURE_2D, a, v) }
  const A = ['p', 'q', 'l1', 'c1', 'l2', 'c2'], U = ['vedere', 'nori', 'soare', 'unda1', 'unda2', 'gaura', 'ambient', 'culoare'];
  const VS = 'attribute vec2 i_pos; attribute vec2 i_uv; attribute vec4 i_c;' + A.map(a => `attribute vec4 i_${a}; varying vec4 a_${a};`).join('') + 'varying vec2 v_tex_coord; varying vec4 v_color_mix; void main(){ gl_Position = vec4(i_pos / vec2(104.0, 124.0) - 1.0, 0.0, 1.0); v_tex_coord = i_uv; v_color_mix = i_c;' + A.map(a => `a_${a} = i_${a};`).join('') + '}';
  const HEAD = 'precision highp float; varying vec2 v_tex_coord; varying vec4 v_color_mix;' + A.map(a => `varying vec4 a_${a};`).join('') + U.map(u => u == 'soare' || true ? `uniform vec4 u_${u};` : '').join('') + 'uniform sampler2D u_texture, u_harta, u_mediu, u_straturi, u_cer; uniform vec2 u_pagina, u_ecran;\n';
  function prog(fs) { const p = g.createProgram(); for (const [t, s] of [[g.VERTEX_SHADER, VS], [g.FRAGMENT_SHADER, HEAD + fs]]) { const h = g.createShader(t); g.shaderSource(h, s); g.compileShader(h); if (!g.getShaderParameter(h, g.COMPILE_STATUS)) throw Error(g.getShaderInfoLog(h)); g.attachShader(p, h) } g.linkProgram(p); if (!g.getProgramParameter(p, g.LINK_STATUS)) throw Error(g.getProgramInfoLog(p)); return p }
  const P = { fx: prog('void main(){ gl_FragColor = texture2D(u_texture, v_tex_coord) * v_color_mix; }') }; for (const k in D.sh) P[k] = prog(D.sh[k]);
  const MAT = [['corp', 'nava', 0], ['corp', 'inamici', 0], ['fx', 'fx', 0], ['fx', 'fx', 1], ['inel', 'zgomot', 0], ['scut', 'zgomot', 0], ['raza', 'zgomot', 1], ['gaura', 'zgomot', 0]], N = 32, buf = g.createBuffer();
  const attr = ['i_pos', 'i_uv', 'i_c', ...A.map(a => 'i_' + a)], size = [2, 2, 4, 4, 4, 4, 4, 4, 4];
  function draw(name, tex, add, verts, F) {
    const p = P[name]; g.useProgram(p); let u = 0; const bind = (n, t) => { const l = g.getUniformLocation(p, n); if (!l) return; g.activeTexture(g.TEXTURE0 + u); g.bindTexture(g.TEXTURE_2D, T[t]); g.uniform1i(l, u++) };
    bind('u_texture', tex); bind('u_harta', tex + '_h'); bind('u_mediu', 'mediu'); bind('u_straturi', 'planeta_n'); bind('u_cer', 'cer'); U.forEach((n, i) => { const l = g.getUniformLocation(p, 'u_' + n); if (l) g.uniform4fv(l, F.slice(1 + i * 4, 5 + i * 4)) });
    const pg = D.pagini.find(q => q[0] == tex); let l = g.getUniformLocation(p, 'u_pagina'); if (l && pg) g.uniform2f(l, pg[1] / 2, pg[2] / 2); l = g.getUniformLocation(p, 'u_ecran'); if (l) g.uniform2f(l, 208, 248);
    g.enable(g.BLEND); g.blendFunc(g.ONE, add ? g.ONE : g.ONE_MINUS_SRC_ALPHA); g.bindBuffer(g.ARRAY_BUFFER, buf); g.bufferData(g.ARRAY_BUFFER, new Float32Array(verts), g.STREAM_DRAW); let o = 0; attr.forEach((n, i) => { const k = g.getAttribLocation(p, n); if (k >= 0) { g.enableVertexAttribArray(k); g.vertexAttribPointer(k, size[i], g.FLOAT, false, N * 4, o * 4) } o += size[i] }); g.drawArrays(g.TRIANGLES, 0, verts.length / N); for (let i = 0; i < 9; i++) g.disableVertexAttribArray(i)
  }
  const px = new Uint8Array(W * H * 4); let runs = 0;
  window.frame = b64 => {
    const s = atob(b64), by = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) by[i] = s.charCodeAt(i); const F = Array.from(new Float32Array(by.buffer)), z = Array(28).fill(0); runs = 1;
    const quad = (x, y, w, h, ax, ay, r, u0, v0, u1, v1, rest) => { const c = Math.cos(r), s = Math.sin(r), P = [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]], o = []; for (const [i, j] of P) { const dx = (i - ax) * w, dy = (j - ay) * h; o.push(x + dx * c - dy * s, y + dx * s + dy * c, u0 + (u1 - u0) * i, v0 + (v1 - v0) * j, ...rest) } return o };
    draw('fundal', 'planeta', 0, quad(0, 0, 208, 248, 0, 0, 0, 0, 0, 1, 1, z), F); let cur = -1, V = [];
    for (let k = 0; k < F[0]; k++) { const o = 33 + k * 35, m = F[o]; if (m != cur) { if (V.length) { draw(...MAT[cur], V, F); runs++ } V = []; cur = m }
      const [, c, x, y, sx, sy, r] = F.slice(o, o + 7), rest = F.slice(o + 7, o + 35); if (m < 4) { const [pg, X, Y, w, h, ax, ay] = D.cadre[c], [, pw, ph] = D.pagini[pg]; V.push(...quad(x, y, w / 2 * sx, h / 2 * sy, ax / w, 1 - ay / h, r, X / pw, 1 - (Y + h) / ph, (X + w) / pw, 1 - Y / ph, rest)) } else V.push(...quad(x, y, sx, sy, .5, .5, r, 0, 0, 1, 1, rest)) }
    if (V.length) { draw(...MAT[cur], V, F); runs++ } g.readPixels(0, 0, W, H, g.RGBA, g.UNSIGNED_BYTE, px); let t = ''; for (let i = 0; i < px.length; i += 32768) t += String.fromCharCode.apply(null, px.subarray(i, i + 32768)); return [btoa(t), runs];
  };
}, data);
const buf = fs.readFileSync(bin), video = out.endsWith('.mp4'), step = +pas; if (!video) fs.mkdirSync(out, { recursive: true });
const ff = spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', '416x496', '-r', String(60 / step), '-i', '-', ...(video ? ['-vf', 'vflip', '-c:v', 'libx264', '-crf', '14', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', out] : ['-vf', 'vflip', '-start_number', '0', out + '/%04d.png'])], { stdio: ['pipe', 'inherit', 'inherit'] });
let o = 0, k = 0, mr = 0; while (o < buf.length) { const n = buf.readFloatLE(o), len = (33 + n * 35) * 4; if (k % step == 0) { const [f, r] = await p.evaluate(b => window.frame(b), buf.subarray(o, o + len).toString('base64')); mr = Math.max(mr, r); if (!ff.stdin.write(Buffer.from(f, 'base64'))) await new Promise(q => ff.stdin.once('drain', q)) } o += len; k++ }
ff.stdin.end(); await new Promise(q => ff.on('close', q)); await b.close(); console.log(`${k} cadre, cel mult ${mr} grupuri de desenare`);
