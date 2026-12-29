// Paints assets/sky/langit.png: a sunny sky with clouds and a far volcano.
// Across is the full circle with straight ahead in the middle; up is 0 to 60 degrees.
const fs = require('fs'), path = require('path'), zlib = require('zlib');
const W = 3072, H = 576;
const clamp = (x, a = 0, b = 1) => Math.min(Math.max(x, a), b), mix = (a, b, t) => a + (b - a) * t;
const step = (a, b, x) => { x = clamp((x - a) / (b - a)); return x * x * (3 - 2 * x); };
const hash = (x, y) => { let n = Math.imul(x, 374761393) + Math.imul(y, 668265263) | 0; n = Math.imul(n ^ n >>> 13, 1274126177); return ((n ^ n >>> 16) >>> 0) / 4294967296; };
// Noise that joins up after `period` cells, so the circle has no seam.
function noise(x, y, period) {
  const i = Math.floor(x), j = Math.floor(y), u = step(0, 1, x - i), v = step(0, 1, y - j), w = k => ((k % period) + period) % period;
  return mix(mix(hash(w(i), j), hash(w(i + 1), j), u), mix(hash(w(i), j + 1), hash(w(i + 1), j + 1), u), v);
}
function layers(x, y, period, count) { let sum = 0, size = 0.5; for (let k = 0; k < count; k++) { sum += size * noise(x, y + k * 37, period); x *= 2; y *= 2; period *= 2; size /= 2; } return sum; }
const cloud = (u, up) => {
  const billow = 1 - Math.abs(2 * layers(u * 40, up / 6.5, 40, 5) - 1);
  return layers(u * 14, up / 19 + 5, 14, 3) * 1.15 + billow * 0.3 - 0.16 * step(30, 58, up) - 0.3 * step(10, 3, up);
};
const peak = u => { const d = (u - 0.485) * 360, e = (u - 0.545) * 360; const rough = (layers(u * 90, 3, 90, 4) - 0.5) * 1.5; return [Math.max(0.5, 11.5 * Math.exp(-Math.abs(d) / 9.5) - 1.2 * Math.exp(-d * d / 1.2) + rough * 0.8), 5.6 * Math.exp(-Math.abs(e) / 13) + rough * 0.7 + 1.2]; };
const raw = Buffer.alloc((W * 3 + 1) * H);
for (let x = 0; x < W; x++) {
  const u = x / W, [far, near] = peak(u);
  for (let y = 0; y < H; y++) {
    const up = (1 - (y + 0.5) / H) * 60;
    let c = [0, 1, 2].map(i => mix([134, 194, 236][i], [36, 104, 194][i], step(4, 46, up)));
    const d = cloud(u, up), thick = step(0.665, 0.715, d);
    if (thick > 0) { const lit = clamp(0.62 + (d - cloud(u - 0.004, up + 2.2)) * 3.4); c = c.map((v, i) => mix(v, mix([172, 192, 216][i], [255, 253, 246][i], lit), thick * 0.96)); }
    const slope = 0.5 + 0.5 * noise(u * 900, up * 0.8, 900);
    c = c.map((v, i) => mix(v, [112, 152, 186][i] + 10 * slope, step(-0.1, 0.1, far - up)));
    c = c.map((v, i) => mix(v, [118, 160, 150][i] + 8 * slope, step(-0.1, 0.1, near - up)));
    c = c.map((v, i) => mix(v, [240, 231, 209][i], step(6, 0.8, up)));
    const at = y * (W * 3 + 1) + 1 + x * 3; c.forEach((v, i) => { raw[at + i] = clamp(Math.round(v + hash(x, y) - 0.5), 0, 255); });
  }
}
const table = Array.from({ length: 256 }, (_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ n >>> 1 : n >>> 1; return n; });
const chunk = (type, data) => { const body = Buffer.concat([Buffer.from(type), data]); let c = -1; for (const b of body) c = table[(c ^ b) & 255] ^ c >>> 8; const out = Buffer.alloc(body.length + 8); out.writeUInt32BE(data.length); body.copy(out, 4); out.writeInt32BE(~c, body.length + 4); return out; };
const head = Buffer.alloc(13); head.writeUInt32BE(W); head.writeUInt32BE(H, 4); head[8] = 8; head[9] = 2;
fs.writeFileSync(path.join(__dirname, '../../assets/sky/langit.png'), Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]));
