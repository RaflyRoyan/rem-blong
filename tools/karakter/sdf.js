// Distance-field shapes and the mesher used by pahat.js.
const { min, max, abs, sqrt, hypot, ceil } = Math;
const mix = (a, b, t) => a + (b - a) * t;
const clamp = (x, a = 0, b = 1) => min(max(x, a), b);
const step = (a, b, x) => { x = clamp((x - a) / (b - a)); return x * x * (3 - 2 * x); };
const join = (a, b, k) => { const h = max(k - abs(a - b), 0) / k; return min(a, b) - h * h * k / 4; };
const cut = (a, b, k) => -join(-a, -b, k);
const unit = v => { const l = hypot(...v) || 1; return v.map(x => x / l); };

function ball(p, c, r) {
  const x = (p[0] - c[0]) / r[0], y = (p[1] - c[1]) / r[1], z = (p[2] - c[2]) / r[2];
  const near = hypot(x, y, z), slope = hypot(x / r[0], y / r[1], z / r[2]);
  return slope < 1e-9 ? -min(...r) : near * (near - 1) / slope;
}
function cone(p, a, b, ra, rb) {
  const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], v = [p[0] - a[0], p[1] - a[1], p[2] - a[2]];
  const t = clamp((u[0] * v[0] + u[1] * v[1] + u[2] * v[2]) / (u[0] ** 2 + u[1] ** 2 + u[2] ** 2));
  return hypot(v[0] - u[0] * t, v[1] - u[1] * t, v[2] - u[2] * t) - mix(ra, rb, t);
}
// An upright column with an oval section. rx and rz may depend on height.
function column(p, bottom, top, rx, rz, round) {
  const side = (hypot(p[0] / rx, p[2] / rz) - 1) * min(rx, rz);
  return cut(side, max(p[1] - top, bottom - p[1]), round);
}

// Surface nets: one vertex per grid cell that the surface crosses.
function surface(f, [lo, hi], h) {
  const n = [0, 1, 2].map(i => ceil((hi[i] - lo[i]) / h) + 2), [X, Y, Z] = n;
  const v = new Float32Array(X * Y * Z), id = (x, y, z) => x + X * (y + Y * z);
  for (let z = 0; z < Z; z++) for (let y = 0; y < Y; y++) for (let x = 0; x < X; x++)
    v[id(x, y, z)] = f([lo[0] + x * h, lo[1] + y * h, lo[2] + z * h]);
  const cell = new Int32Array(X * Y * Z).fill(-1), P = [], T = [];
  for (let z = 0; z < Z - 1; z++) for (let y = 0; y < Y - 1; y++) for (let x = 0; x < X - 1; x++) {
    const s = [0, 0, 0]; let c = 0;
    for (let ax = 0; ax < 3; ax++) for (let a = 0; a < 2; a++) for (let b = 0; b < 2; b++) {
      const A = [0, 0, 0]; A[(ax + 1) % 3] = a; A[(ax + 2) % 3] = b;
      const B = [...A]; B[ax] = 1;
      const u = v[id(x + A[0], y + A[1], z + A[2])], w = v[id(x + B[0], y + B[1], z + B[2])];
      if ((u < 0) !== (w < 0)) { const t = u / (u - w); for (let i = 0; i < 3; i++) s[i] += mix(A[i], B[i], t); c++; }
    }
    if (c) { cell[id(x, y, z)] = P.length; P.push([lo[0] + (x + s[0] / c) * h, lo[1] + (y + s[1] / c) * h, lo[2] + (z + s[2] / c) * h]); }
  }
  for (let z = 1; z < Z - 1; z++) for (let y = 1; y < Y - 1; y++) for (let x = 1; x < X - 1; x++) for (let ax = 0; ax < 3; ax++) {
    const q = [x, y, z]; q[ax]++;
    const a = v[id(x, y, z)] < 0;
    if (a === v[id(...q)] < 0) continue;
    const u = (ax + 1) % 3, w = (ax + 2) % 3;
    const at = (i, j) => { const r = [x, y, z]; r[u] -= i; r[w] -= j; return cell[id(...r)]; };
    const A = at(0, 0), B = at(1, 0), C = at(1, 1), D = at(0, 1);
    if (min(A, B, C, D) < 0) continue;
    if (a) T.push([A, B, C], [A, C, D]); else T.push([A, C, B], [A, D, C]);
  }
  return { P, T };
}

// Removes edges in order of least visible change (quadric error).
function simplify({ P, T }, goal) {
  const Q = P.map(() => new Float64Array(10)), tris = P.map(() => new Set()), live = T.map(() => true);
  const plane = t => {
    const [a, b, c] = t.map(i => P[i]);
    const u = b.map((x, i) => x - a[i]), w = c.map((x, i) => x - a[i]);
    const n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
    const l = hypot(...n) || 1e-12;
    return [n[0] / l, n[1] / l, n[2] / l, l];
  };
  T.forEach((t, k) => {
    const [a, b, c, area] = plane(t), d = -(a * P[t[0]][0] + b * P[t[0]][1] + c * P[t[0]][2]);
    const q = [a * a, a * b, a * c, a * d, b * b, b * c, b * d, c * c, c * d, d * d];
    for (const i of t) { tris[i].add(k); for (let j = 0; j < 10; j++) Q[i][j] += q[j] * area; }
  });
  const error = (q, [x, y, z]) => q[0] * x * x + 2 * q[1] * x * y + 2 * q[2] * x * z + 2 * q[3] * x + q[4] * y * y + 2 * q[5] * y * z + 2 * q[6] * y + q[7] * z * z + 2 * q[8] * z + q[9];
  const heap = [], age = new Int32Array(P.length);
  const push = e => { let i = heap.push(e) - 1; while (i) { const j = (i - 1) >> 1; if (heap[j][0] <= e[0]) break; heap[i] = heap[j]; i = j; } heap[i] = e; };
  const pop = () => { const top = heap[0], e = heap.pop(); if (heap.length) { let i = 0; for (;;) { let j = 2 * i + 1; if (j >= heap.length) break; if (j + 1 < heap.length && heap[j + 1][0] < heap[j][0]) j++; if (heap[j][0] >= e[0]) break; heap[i] = heap[j]; i = j; } heap[i] = e; } return top; };
  const offer = (a, b) => {
    const q = Q[a].map((x, i) => x + Q[b][i]), m = P[a].map((x, i) => (x + P[b][i]) / 2);
    let best = m, cost = error(q, m);
    for (const o of [P[a], P[b]]) { const c = error(q, o); if (c < cost) { cost = c; best = o; } }
    const len = hypot(P[a][0] - P[b][0], P[a][1] - P[b][1], P[a][2] - P[b][2]);
    push([cost + len * len * 1e-9, a, b, best, age[a] + age[b]]);
  };
  for (const t of T) for (let i = 0; i < 3; i++) if (t[i] < t[(i + 1) % 3]) offer(t[i], t[(i + 1) % 3]);
  let count = T.length;
  while (count > goal && heap.length) {
    const [, a, b, spot, when] = pop();
    if (when !== age[a] + age[b] || !tris[a].size || !tris[b].size) continue;
    let flips = false;
    for (const [i, o] of [[a, b], [b, a]]) for (const k of tris[i]) {
      if (T[k].includes(o)) continue;
      const before = plane(T[k]), old = P[i]; P[i] = spot; const after = plane(T[k]); P[i] = old;
      if (before[0] * after[0] + before[1] * after[1] + before[2] * after[2] < 0.25) { flips = true; break; }
    }
    if (flips) continue;
    P[a] = [...spot];
    for (let j = 0; j < 10; j++) Q[a][j] += Q[b][j];
    for (const k of tris[b]) {
      if (T[k].includes(a)) { live[k] = false; count--; for (const i of T[k]) if (i !== b) tris[i].delete(k); }
      else { T[k] = T[k].map(i => i === b ? a : i); tris[a].add(k); }
    }
    tris[b].clear(); age[a]++; age[b] += 1e6;
    const around = new Set(); for (const k of tris[a]) for (const i of T[k]) if (i !== a) around.add(i);
    for (const i of around) offer(a, i);
  }
  const used = new Map(), points = [], out = [];
  T.forEach((t, k) => { if (live[k]) out.push(t.map(i => { if (!used.has(i)) { used.set(i, points.length); points.push(P[i]); } return used.get(i); })); });
  return { P: points, T: out };
}

module.exports = { mix, clamp, step, join, cut, unit, ball, cone, column, surface, simplify };
