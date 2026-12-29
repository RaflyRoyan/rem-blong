// Sculpts every character and writes assets/characters/<name>.glb.
// Usage: node tools/karakter/pahat.js [name ...]
//
// Shapes are described facing +Z with the ground at y = 0, then written
// facing -Z, one mesh per joint and relative to that joint. The joint
// positions below must match scripts/view/person.gd.
const fs = require('fs'), path = require('path');
const { execFile } = require('child_process');
const { mix, clamp, step, join, cut, unit, ball, cone, column, surface, simplify } = require('./sdf');
const { min, max, abs, hypot, sin, cos, exp, PI } = Math;

const HIP = 0.64, NECK = 1.2, THIGH = 0.3, UPPER_ARM = 0.23;
// Patterns drawn by character.gdshader.
const PLAIN = 0, STRIPES = 1, SASH = 2, FLOWERS = 3, BATIK = 4, EYE = 5, HAIR = 6, SARUNG = 7, TINT = 8;

const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255);
const mirror = p => [abs(p[0]), p[1], p[2]];
const flat = h => { const c = rgb(h); return () => c; };

const PEOPLE = {
  bejo: { skin: '#bd8258', brow: 'ramah', mouth: 'senyum', hair: 'jabrik', hairColor: '#35211a', tash: 0.8, top: '#239a92', topPattern: STRIPES, collar: '#17706c', cuff: '#f6ead2', bottom: 'pendek', pants: '#cda468', sash: true, shoe: '#ff8a2a', strap: '#d9481c' },
  ibu_daster: { skin: '#cf9468', brow: 'marah', mouth: 'cemberut', hair: 'rol', hairColor: '#2a1a15', lips: '#b8323f', girth: 1.1, top: '#c23f7c', topPattern: FLOWERS, collar: '#f7d774', cuff: '#f7d774', bottom: 'rok', pants: '#c23f7c', pantsPattern: FLOWERS, shoe: '#7b54c4', strap: '#ffd84f', lashes: true },
  bapak_sarung: { skin: '#94623f', brow: 'marah', mouth: 'cemberut', hair: 'peci', hairColor: '#231a18', tash: 1.7, girth: 0.98, belly: 0.05, top: '#f1ece0', singlet: true, bottom: 'rok', pants: '#1f6b57', pantsPattern: SARUNG, shoe: '#6b4a33', strap: '#3c2a1f' },
  ibu_kerudung: { skin: '#d3a077', brow: 'marah', mouth: 'cemberut', hair: 'kerudung', hairColor: '#f09ab4', lips: '#c04a55', girth: 1.06, top: '#6b5bc4', longSleeves: true, collar: '#6b5bc4', cuff: '#54469f', bottom: 'rok', pants: '#4b3e92', shoe: '#e9dcc4', strap: '#b98f4e', lashes: true },
  bapak_kumis: { skin: '#aa7347', brow: 'marah', mouth: 'cemberut', hair: 'pendek', hairColor: '#241815', tash: 1.5, girth: 1.04, belly: 0.02, top: '#e98a2b', collar: '#fff0d6', cuff: '#fff0d6', bottom: 'panjang', pants: '#3f5470', shoe: '#3a2c26', strap: '#1f1816' },
  pak_rt: { skin: '#ad754b', brow: 'marah', mouth: 'cemberut', hair: 'peci', hairColor: '#a5a3a6', tash: 1.9, tashColor: '#d9d7d8', browColor: '#bdbabc', glasses: true, girth: 1.12, belly: 0.095, top: '#6d3a1e', topPattern: BATIK, collar: '#4d2712', cuff: '#4d2712', bottom: 'panjang', pants: '#2c2f3b', shoe: '#2a2220', strap: '#15110f', points: true },
  perusuh: { skin: '#a87148', brow: 'marah', mouth: 'cemberut', hair: 'pendek', hairColor: '#1d1412', top: '#ffffff', topPattern: TINT, collar: '#26262c', cuff: '#26262c', bottom: 'panjang', pants: '#333a4a', shoe: '#2a2220', strap: '#15110f' },
};

function person(who) {
  const girth = who.girth || 1, belly = who.belly || 0;
  const parts = [];
  // group: joint name, origin: joint position, tris: triangle budget
  const add = (group, origin, f, color, box, h, tris, rough, pattern = PLAIN) =>
    parts.push({ group, origin, f, color, box, h, tris, rough, pattern });

  // ---------------------------------------------------------------- head
  const eyeAt = [0.116, 1.55, 0.196], eyeSize = [0.082, 0.095, 0.08];
  const skinTone = rgb(who.skin), blush = skinTone.map((v, i) => mix(v, rgb('#c95a45')[i], 0.75));
  const lipTone = who.lips ? rgb(who.lips) : null;

  function skull(p, drop) {
    const m = mirror(p);
    let d = ball(p, [0, 1.56, -0.01], [0.29, 0.285, 0.265]);
    d = join(d, ball(p, [0, 1.42 - drop * 0.4, 0.035], [0.25, 0.18 + drop * 0.4, 0.215]), 0.1);
    d = join(d, ball(m, [0.135, 1.42, 0.15], [0.1, 0.085, 0.09]), 0.07);
    d = join(d, ball(p, [0, 1.29 - drop, 0.12], [0.1, 0.055, 0.075]), 0.08);
    d = join(d, ball(p, [0, 1.47, 0.285], [0.052, 0.043, 0.052]), 0.035);
    return join(d, ball(m, [0.034, 1.458, 0.285], [0.026, 0.024, 0.028]), 0.02);
  }
  const MOUTHS = {
    senyum(p) { const x = p[0] - 0.008; return max(p[1] - 1.372 - 1.5 * x * x, 1.318 + 4.6 * x * x - p[1], abs(x) - 0.125) * 0.8; },
    cemberut(p) { const x = p[0], top = 1.375 - 2.4 * x * x; return max(p[1] - top, top - 0.034 + 0.6 * abs(x) * 0.3 - p[1], abs(x) - 0.088) * 0.8; },
    teriak(p) { return (hypot(p[0] / 0.088, (p[1] - 1.322) / 0.078) - 1) * 0.078; },
  };
  const angry = who.brow === 'marah';
  const lidLine = (m, wide) => wide ? 1.645 - 2.6 * (m[0] - 0.112) ** 2 : angry ? 1.6 + 0.32 * (m[0] - 0.11) - 1.2 * (m[0] - 0.12) ** 2 : 1.631 - 2.6 * (m[0] - 0.112) ** 2;

  function face(name, mouthName, worried = mouthName === 'teriak' && !angry) {
    const shouting = mouthName === 'teriak', drop = shouting ? 0.045 : 0, wide = worried;
    const lipsAt = MOUTHS[mouthName], mouth = p => max(lipsAt(p), 0.05 - p[2]);
    const base = p => skull(p, drop), grow = r => eyeSize.map(v => v + r);
    const skin = p => {
      const m = mirror(p), b = base(p);
      let d = cut(b, -ball(m, [0.116, 1.55, 0.262], [0.088, 0.1, 0.045]), 0.03);
      d = join(d, max(ball(m, eyeAt, grow(0.011)), lidLine(m, wide) - m[1]), 0.012);
      d = join(d, max(ball(m, eyeAt, grow(0.008)), m[1] - 1.481 - 1.6 * (m[0] - 0.116) ** 2), 0.012);
      const ear = cut(ball(m, [0.312, 1.475, -0.02], [0.05, 0.092, 0.066]), -ball(m, [0.338, 1.48, 0.022], [0.03, 0.06, 0.04]), 0.02);
      return cut(who.hair === 'kerudung' ? d : join(d, ear, 0.03), -max(mouth(p), -(b + 0.045)), 0.008);
    };
    const tone = p => {
      const m = mirror(p);
      let t = 0.6 * exp(-(((m[0] - 0.17) / 0.07) ** 2 + ((p[1] - 1.425) / 0.055) ** 2)) * (p[2] > 0.1 ? 1 : 0);
      t += 0.45 * exp(-((p[0] / 0.05) ** 2 + ((p[1] - 1.465) / 0.04) ** 2)) * (p[2] > 0.25 ? 1 : 0);
      t += 0.4 * step(0.3, 0.35, m[0]) * (abs(p[1] - 1.48) < 0.12 ? 1 : 0);
      let c = skinTone.map((v, i) => mix(v, blush[i], clamp(t)));
      if (p[2] > 0.1) { const near = step(0.02, 0.006, abs(mouth(p))); c = c.map((v, i) => mix(v, blush[i], near * 0.6)); }
      return c;
    };
    const on = [0, NECK, 0];
    add(name, on, skin, tone, [[-0.4, 1.12, -0.32], [0.4, 1.88, 0.38]], 0.0085, 3000, 0.5);
    add(name, on, p => ball(mirror(p), eyeAt, eyeSize), flat('#fbf8f2'), [[-0.21, 1.44, 0.1], [0.21, 1.66, 0.3]], 0.011, 420, 0.12, EYE);
    const thick = who.lashes ? 0.0095 : 0.0065;
    add(name, on, p => { const m = mirror(p); return max(ball(m, eyeAt, grow(0.014)), abs(m[1] - lidLine(m, wide) + 0.002) - thick, 0.2 - p[2]); }, flat('#1a0d0a'), [[-0.22, 1.54, 0.15], [0.22, 1.68, 0.31]], 0.005, 260, 0.7);
    add(name, on, p => max(mouth(p) - 0.006, base(p) + 0.032, -(base(p) + 0.065)), flat('#571419'), [[-0.15, 1.2, 0.05], [0.15, 1.42, 0.33]], 0.0065, 180, 0.6);
    if (mouthName !== 'cemberut') add(name, on, p => max(mouth(p) + 0.002, base(p) + 0.013, -(base(p) + 0.05), (shouting ? 1.366 : 1.336 + p[0] * p[0]) - p[1]), flat('#fffaf0'), [[-0.14, 1.28, 0.08], [0.14, 1.42, 0.33]], 0.005, 200, 0.25);
    if (lipTone) add(name, on, p => hypot(mouth(p) - 0.004, base(p)) - 0.0105, () => lipTone, [[-0.16, 1.2, 0.05], [0.16, 1.43, 0.34]], 0.0065, 420, 0.35);
    if (shouting) add(name, on, p => max(ball(p, [0, 1.255, 0.2], [0.055, 0.035, 0.07]), base(p) + 0.014), flat('#d9605f'), [[-0.07, 1.2, 0.1], [0.07, 1.31, 0.3]], 0.007, 120, 0.4);
    const spots = angry ? [[0.05, 1.662, 0.284], [0.12, 1.7, 0.252], [0.2, 1.712, 0.172]] : worried ? [[0.056, 1.742, 0.246], [0.12, 1.73, 0.24], [0.196, 1.672, 0.182]] : [[0.056, 1.71, 0.26], [0.12, 1.726, 0.241], [0.196, 1.686, 0.182]];
    const bulk = angry ? 1.1 : 1;
    add(name, on, p => { const m = mirror(p); return join(cone(m, spots[0], spots[1], 0.015 * bulk, 0.02 * bulk), cone(m, spots[1], spots[2], 0.02 * bulk, 0.007), 0.02); }, flat(who.browColor || '#1f110c'), [[-0.24, 1.62, 0.13], [0.24, 1.8, 0.33]], 0.0065, 300, 0.8);
  }
  face('head_calm', who.mouth);
  face('head_shout', 'teriak');
  if (!angry) face('head_sad', 'cemberut', true);

  const cap = 'head_top', neck = [0, NECK, 0], strands = rgb(who.hairColor);
  if (who.tash) {
    const t = who.tash, r = 0.0085 * (0.35 + t * 0.85);
    for (const group of who.hair === 'jabrik' ? [cap, 'scalp'] : [cap]) add(group, neck, p => { const m = mirror(p); return join(cone(m, [0.012, 1.42, 0.296], [0.06, 1.412, 0.282], r, r), cone(m, [0.06, 1.412, 0.282], [0.07 + 0.034 * t, 1.402 - 0.012 * t, 0.262 - 0.022 * t], r, 0.003), 0.008); }, flat(who.tashColor || '#2a1711'), [[-0.18, 1.33, 0.17], [0.18, 1.46, 0.34]], 0.006, 300, 0.8);
  }
  if (who.glasses) {
    const rim = p => { const m = mirror(p); const r = hypot(m[0] - 0.116, m[1] - 1.548) - 0.103; const lens = hypot(r, m[2] - 0.292 + 0.25 * (m[0] - 0.1) ** 2 * 4) - 0.0085; const arm = cone(m, [0.216, 1.56, 0.28], [0.318, 1.545, 0.0], 0.0075, 0.0075); const bridge = cone(p, [-0.02, 1.565, 0.295], [0.02, 1.565, 0.295], 0.008, 0.008); return min(lens, arm, bridge); };
    add(cap, neck, rim, flat('#1b1715'), [[-0.34, 1.42, -0.03], [0.34, 1.67, 0.32]], 0.0065, 900, 0.3);
  }
  const scalp = (p, line) => max(ball(p, [0, 1.6, -0.035], [0.303, 0.272, 0.272]), 1.4 - p[1], min(p[2], line - 0.3 * p[0] * p[0] - p[1]));
  const strandColor = () => strands;
  if (who.hair === 'jabrik' || who.hair === 'pendek') {
    const spiky = who.hair === 'jabrik', locks = [];
    let seed = 11; const random = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
    [0, 0.33, 0.7, 1.05, 1.4].forEach((rise, ring) => {
      if (!spiky && ring < 2) return; // short hair lies flat at the sides
      const n = [10, 10, 9, 6, 3][ring];
      for (let i = 0; i < n; i++) {
        const a = 2 * PI * (i + 0.5 * (ring % 2)) / n + (random() - 0.5) * 0.2;
        const x = cos(rise) * sin(a), y = sin(rise), z = cos(rise) * cos(a);
        const front = step(-0.2, 0.9, z), wobble = random();
        if ((z > 0.3 && y < 0.74) || (abs(x) > 0.75 && y < 0.1 && z > 0.15)) continue;
        const from = [x * 0.27, 1.6 + y * 0.26, -0.045 + z * 0.22];
        const long = (spiky ? mix(0.09, 0.25, step(0.1, 0.95, y)) : mix(0.05, 0.1, y)) * (0.85 + wobble * 0.35) * (1 + 0.45 * front);
        const out = unit(spiky ? [x * 0.7 - 0.22, y * 0.8 + 0.45, z * 0.75 + 0.05] : [x * 0.7 + 0.5, y * 0.5 + 0.05, z * 0.7 + 0.25]);
        const lean = spiky ? [0.75, 0.42, -0.25] : [0.6, -0.35, 0.2];
        const mid = from.map((v, j) => v + out[j] * long * 0.55);
        const tip = mid.map((v, j) => v + (out[j] * 0.6 + lean[j] * 0.6) * long * 0.62);
        locks.push([from, mid, tip, (spiky ? mix(0.066, 0.088, step(0, 0.6, y)) : 0.07) + random() * 0.018]);
      }
    });
    const hair = p => { let d = scalp(p, 1.84); for (const [a, b, c, r] of locks) d = join(d, join(cone(p, a, b, r, r * 0.78), cone(p, b, c, r * 0.78, 0.004), 0.02), 0.014); return d; };
    add(cap, neck, hair, strandColor, [[-0.5, 1.36, -0.45], [0.66, 2.3, 0.46]], 0.0115, spiky ? 4200 : 2600, 0.62, HAIR);
    // Pressed flat, to wear under a helmet.
    if (spiky) add('scalp', neck, p => scalp(p, 1.84), strandColor, [[-0.36, 1.36, -0.36], [0.36, 1.92, 0.3]], 0.013, 700, 0.62, HAIR);
  } else if (who.hair === 'rol') {
    add(cap, neck, p => { let d = scalp(p, 1.79); d = join(d, ball(p, [0, 1.62, -0.28], [0.13, 0.13, 0.1]), 0.04); return join(d, cone(mirror(p), [0.27, 1.66, 0.02], [0.3, 1.45, -0.02], 0.05, 0.035), 0.05); }, strandColor, [[-0.4, 1.36, -0.42], [0.4, 1.92, 0.3]], 0.012, 1500, 0.6, HAIR);
    const rolls = [[[-0.1, 1.86, 0.13], [0.1, 1.86, 0.13]], [[-0.11, 1.905, -0.01], [0.11, 1.905, -0.01]], [[-0.1, 1.86, -0.15], [0.1, 1.86, -0.15]], [[0.25, 1.74, 0.1], [0.27, 1.75, -0.09]], [[-0.25, 1.74, 0.1], [-0.27, 1.75, -0.09]]];
    const roller = (p, [a, b]) => { const u = unit(b.map((v, i) => v - a[i])), mid = a.map((v, i) => (v + b[i]) / 2), v = p.map((q, i) => q - mid[i]), along = v[0] * u[0] + v[1] * u[1] + v[2] * u[2]; const away = hypot(...v.map((q, i) => q - u[i] * along)); return cut(abs(away - 0.052) - 0.014, abs(along) - hypot(...b.map((q, i) => q - a[i])) / 2, 0.012); };
    add(cap, neck, p => min(...rolls.map(r => roller(p, r))), flat('#f583ad'), [[-0.36, 1.64, -0.25], [0.36, 2.0, 0.22]], 0.01, 2000, 0.55);
  } else if (who.hair === 'peci') {
    add(cap, neck, p => scalp(p, 1.75), strandColor, [[-0.36, 1.36, -0.36], [0.36, 1.92, 0.3]], 0.013, 700, 0.7, HAIR);
    add(cap, neck, p => { const q = [p[0], p[1] - 0.12 * (p[2] + 0.02) * 0.6, p[2] + 0.025]; const t = clamp((q[1] - 1.72) / 0.27); return column(q, 1.725, 1.99 - 0.35 * p[0] * p[0], mix(0.298, 0.262, t), mix(0.285, 0.258, t), 0.03); }, flat('#201e27'), [[-0.34, 1.66, -0.36], [0.34, 2.06, 0.32]], 0.013, 900, 0.85);
  } else if (who.hair === 'kerudung') {
    const veil = p => {
      let d = ball(p, [0, 1.55, -0.035], [0.35, 0.345, 0.325]);
      const t = clamp((1.34 - p[1]) / 0.32), ripple = 0.012 * sin(Math.atan2(p[0], p[2]) * 9) * t;
      d = join(d, column(p, 1.0 + 0.1 * abs(p[0]), 1.4, mix(0.23, 0.365, t) + ripple, mix(0.21, 0.29, t) + ripple, 0.03), 0.09);
      d = cut(d, -ball(p, [0, 1.515, 0.3], [0.232, 0.262, 0.25]), 0.025);
      return cut(d, -column(p, 0.9, 1.22, 0.215, 0.165, 0.04), 0.02);
    };
    add(cap, neck, veil, strandColor, [[-0.42, 0.96, -0.42], [0.42, 1.94, 0.4]], 0.0125, 3000, 0.85);
  }

  // --------------------------------------------------------------- torso
  const hip = [0, HIP, 0];
  const trunk = (p, grow = 0) => {
    const t = clamp((p[1] - 0.62) / 0.56), narrow = step(0.86, 1, t);
    const rx = (mix(0.215, 0.2, t) - 0.05 * narrow) * girth + belly * 0.45 * exp(-(((t - 0.3) / 0.3) ** 2)) + grow;
    const bulge = p[2] > 0 ? (0.02 + belly * 1.5) * exp(-(((t - 0.3) / 0.32) ** 2)) : 0;
    const rz = (mix(0.168, 0.145, t) - 0.03 * narrow) * girth + bulge + grow;
    return column(p, 0.6 - grow * 3, 1.19 + grow, rx, rz, 0.05);
  };
  const neckHole = p => ball(p, [0, 1.24, -0.02], [0.083, 0.07, 0.083]);
  if (who.singlet) {
    // The bare chest, then the vest over it.
    add('torso', hip, p => trunk(p, -0.008), () => skinTone, [[-0.32, 0.56, -0.26], [0.32, 1.24, 0.36]], 0.013, 900, 0.5);
    const scoop = p => max(trunk(p, 0.006), 0.018 * 0 - min(ball(p, [0, 1.2, 0.1], [0.105, 0.14, 0.3]), ball(p, [0, 1.22, -0.14], [0.1, 0.09, 0.16])), abs(p[0]) - 0.155 - 0.8 * max(1.02 - p[1], 0));
    add('torso', hip, scoop, flat(who.top), [[-0.34, 0.54, -0.28], [0.34, 1.26, 0.38]], 0.011, 1300, 0.85);
  } else {
    const wrinkle = p => 0.004 * sin(p[1] * 38 + p[0] * 22) * step(0.95, 0.65, p[1]);
    add('torso', hip, p => max(trunk(p) + wrinkle(p), -neckHole(p)), flat(who.top), [[-0.36, 0.54, -0.28], [0.36, 1.26, 0.38]], 0.012, 1500, 0.85, who.topPattern);
    add('torso', hip, p => hypot(hypot(p[0] / 1.05, p[2] + 0.02) - 0.094, p[1] - 1.186 + 0.12 * p[2]) - 0.015, flat(who.collar), [[-0.14, 1.13, -0.16], [0.14, 1.24, 0.13]], 0.0085, 420, 0.85);
  }
  add('torso', hip, p => cone(p, [0, 1.08, -0.03], [0, 1.32, -0.02], 0.08, 0.084), () => skinTone.map(v => v * 0.88), [[-0.12, 0.98, -0.14], [0.12, 1.42, 0.1]], 0.014, 220, 0.5);
  if (who.sash) {
    const over = p => join(trunk(p, 0.02), cone(p, [0.12, 1.14, 0], [0.2, 1.12, 0], 0.105, 0.1), 0.03);
    const cloth = p => {
      const u = p[0] * 0.8 - (p[1] - 0.93) * 0.6;
      const band = max(over(p), abs(u) - 0.075, -trunk(p, 0.001));
      const knot = ball(p, [0.235, 0.71, 0.075], [0.06, 0.055, 0.06]);
      const tails = join(cone(p, [0.24, 0.69, 0.09], [0.28, 0.57, 0.125], 0.03, 0.048), cone(p, [0.235, 0.69, 0.05], [0.3, 0.6, 0.02], 0.03, 0.043), 0.01);
      return join(join(band, knot, 0.03), tails, 0.02);
    };
    add('torso', hip, cloth, flat('#8e1f35'), [[-0.36, 0.48, -0.26], [0.38, 1.3, 0.28]], 0.0095, 2000, 0.9, SASH);
  }

  // ---------------------------------------------------------------- hips
  if (who.bottom === 'rok') {
    // The waist is narrow so that it stays inside the shirt when the body leans.
    const skirt = p => { const t = clamp((0.72 - p[1]) / 0.52), a = Math.atan2(p[0], p[2]), fold = 0.013 * sin(a * 9) * t * t - 0.06 * step(0.64, 0.72, p[1]); return column(p, 0.15, 0.74, (mix(0.2, 0.285, t) + belly * 0.4 * (1 - t)) * girth + fold, (mix(0.16, 0.3, Math.sqrt(t)) + belly * 0.7 * (1 - t)) * girth + fold, 0.025); };
    add('skirt', hip, skirt, flat(who.pants), [[-0.4, 0.11, -0.4], [0.4, 0.78, 0.42]], 0.013, 1300, 0.9, who.pantsPattern);
  } else {
    add('skirt', hip, p => ball(p, [0, 0.655, 0.01 + belly * 0.3], [0.2 * girth, 0.12, 0.158 * girth + belly * 0.5]), flat(who.pants), [[-0.28, 0.5, -0.24], [0.28, 0.8, 0.3]], 0.015, 500, 0.9);
  }

  // --------------------------------------------------- arms and legs, s = +1 is his left
  for (const s of [1, -1]) {
    const tag = s === 1 ? 'l' : 'r', bare = who.singlet, origin = [0, 0, 0];
    const mir = f => p => f([p[0] * s, p[1], p[2]]);
    const limb = (group, f, color, box, ...rest) => add(`${group}_${tag}`, origin, mir(f), typeof color === 'string' ? flat(color) : color, s === 1 ? box : [[-box[1][0], box[0][1], box[0][2]], [-box[0][0], box[1][1], box[1][2]]], ...rest);
    const cuffAt = who.longSleeves ? -0.4 : -0.155;
    limb('arm', p => cone(p, [0, 0, 0], [0, -UPPER_ARM, 0], 0.058, 0.049), () => skinTone, [[-0.08, -0.3, -0.08], [0.08, 0.08, 0.08]], 0.011, 420, 0.5);
    if (!bare) {
      limb('arm', p => cut(cone(p, [0, 0, 0], [0, -0.22, 0], 0.084, who.longSleeves ? 0.072 : 0.1), (who.longSleeves ? -0.27 : cuffAt) - p[1], 0.015), who.top, [[-0.13, -0.29, -0.13], [0.13, 0.1, 0.13]], 0.012, 420, 0.85, who.topPattern === TINT ? TINT : PLAIN);
      if (!who.longSleeves) limb('arm', p => hypot(hypot(p[0], p[2]) - 0.09, max(abs(p[1] - cuffAt - 0.006) - 0.012, 0)) - 0.008, who.cuff, [[-0.12, -0.19, -0.12], [0.12, -0.11, 0.12]], 0.009, 320, 0.85);
    }
    const lower = p => cone(p, [0, 0, 0], [0, -0.19, 0], 0.049, 0.036);
    const at = (a, b, c) => [-c, -0.19 - a, -b];
    const hand = pose => p => {
      let d = join(lower(p), join(cone(p, at(0.03, -0.022, 0), at(0.075, -0.026, 0), 0.035, 0.031), cone(p, at(0.03, 0.018, 0), at(0.075, 0.024, 0), 0.035, 0.031), 0.03), 0.025);
      for (let i = 0; i < 4; i++) {
        const o = (i - 1.5) * 0.028, long = [0.082, 0.098, 0.092, 0.072][i];
        const straight = pose === 'open' || (pose === 'point' && i === 0);
        const bones = straight ? [at(0.09, o, 0), at(0.09 + long * 0.55, o * 1.35, 0.003), at(0.09 + long, o * 1.65, 0.008)] : [at(0.088, o, 0.0), at(0.108, o, 0.042), at(0.066, o, 0.062)];
        d = join(d, join(cone(p, bones[0], bones[1], 0.0205, 0.019), cone(p, bones[1], bones[2], 0.019, 0.0165), 0.006), 0.006);
      }
      const thumb = pose === 'open' ? [at(0.03, -0.03, 0.005), at(0.06, -0.066, 0.015), at(0.095, -0.078, 0.02)] : [at(0.03, -0.034, 0.01), at(0.066, -0.052, 0.04), at(0.088, -0.02, 0.07)];
      return join(d, join(cone(p, thumb[0], thumb[1], 0.024, 0.021), cone(p, thumb[1], thumb[2], 0.021, 0.0175), 0.006), 0.018);
    };
    for (const pose of ['fist', 'open', ...(who.points ? ['point'] : [])]) {
      const group = `forearm_${pose}`;
      limb(group, hand(pose), () => skinTone, [[-0.13, -0.42, -0.14], [0.1, 0.07, 0.14]], 0.0085, 1100, 0.5);
      if (who.longSleeves) limb(group, p => cut(cone(p, [0, 0, 0], [0, -0.17, 0], 0.07, 0.062), -0.165 - p[1], 0.015), who.top, [[-0.09, -0.2, -0.09], [0.09, 0.09, 0.09]], 0.012, 320, 0.85);
    }
    const long = who.bottom === 'panjang';
    limb('leg', p => cone(p, [0, 0, 0], [0, -THIGH, 0], 0.072, 0.058), () => skinTone, [[-0.1, -0.38, -0.1], [0.1, 0.09, 0.1]], 0.013, 320, 0.5);
    if (long) limb('leg', p => cone(p, [0, 0.0, 0], [0, -THIGH, 0], 0.102, 0.088), who.pants, [[-0.13, -0.42, -0.13], [0.13, 0.12, 0.13]], 0.014, 420, 0.9);
    if (who.bottom === 'pendek') {
      limb('leg', p => cut(cone(p, [0, 0, 0], [0, -0.26, 0], 0.106, 0.126), -0.205 - p[1], 0.015), who.pants, [[-0.15, -0.23, -0.15], [0.15, 0.13, 0.15]], 0.013, 480, 0.9);
      limb('leg', p => hypot(hypot(p[0], p[2]) - 0.119, max(abs(p[1] + 0.195) - 0.016, 0)) - 0.009, '#a9814e', [[-0.15, -0.24, -0.15], [0.15, -0.15, 0.15]], 0.01, 360, 0.9);
    }
    // The foot is described at its place on the ground, 0.124 m to the side.
    const ground = f => p => f([p[0] + 0.124, p[1] + HIP - THIGH, p[2]]);
    const foot = q => {
      let d = cone(q, [0.124, 0.34, 0], [0.124, 0.1, -0.012], 0.059, 0.043);
      d = join(d, cone(q, [0.124, 0.085, -0.03], [0.134, 0.075, 0.085], 0.046, 0.043), 0.04);
      [[0.108, 0.028], [0.126, 0.021], [0.141, 0.02], [0.155, 0.019], [0.168, 0.017]].forEach(([x, r], i) => { d = join(d, cone(q, [x * 0.98, 0.066, 0.09], [x + 0.002, 0.058, 0.158 - i * 0.011], r, r), 0.012); });
      return d;
    };
    limb('shin', ground(foot), () => skinTone, [[-0.1, -0.36, -0.12], [0.1, 0.08, 0.2]], 0.0095, 1000, 0.5);
    if (long) limb('shin', p => cut(cone(p, [0, 0, 0], [0, -0.27, -0.005], 0.088, 0.086), -0.255 - p[1], 0.015), who.pants, [[-0.12, -0.29, -0.12], [0.12, 0.12, 0.12]], 0.014, 380, 0.9);
    const sole = q => { const w = 0.066 + 0.018 * step(-0.1, 0.14, q[2]); return max((hypot((q[0] - 0.133) / w, (q[2] - 0.04) / 0.158) - 1) * 0.07, abs(q[1] - 0.02) - 0.02) - 0.004; };
    limb('shin', ground(sole), p => p[1] + HIP - THIGH > 0.022 ? rgb(who.shoe) : rgb(who.shoe).map(v => mix(v, 1, 0.6)), [[-0.1, -0.36, -0.14], [0.12, -0.28, 0.22]], 0.0095, 340, 0.7);
    limb('shin', ground(q => { const top = [0.128, 0.114, 0.075]; return join(cone(q, [0.121, 0.088, 0.13], top, 0.012, 0.014), join(cone(q, top, [0.076, 0.05, 0], 0.014, 0.013), cone(q, top, [0.186, 0.045, 0], 0.014, 0.013), 0.01), 0.01); }), who.strap, [[-0.08, -0.33, -0.04], [0.1, -0.2, 0.17]], 0.0065, 320, 0.6);
  }
  return parts;
}

// Turns one part into triangles, with colour, roughness and baked shading.
function sculpt(part, neighbours) {
  const { f, h, origin, color, rough, pattern } = part;
  const raw = surface(f, part.box, h), { P, T } = simplify(raw, part.tris);
  const slope = (p, e) => unit([0, 1, 2].map(i => { const a = [...p], b = [...p]; a[i] += e; b[i] -= e; return f(a) - f(b) + 1e-9; }));
  const out = { position: [], normal: [], color: [], uv: [], index: [] };
  for (const start of P) {
    const p = [...start];
    for (let k = 0; k < 2; k++) { const d = f(p), n = slope(p, h * 0.4); if (abs(d) < h) for (let i = 0; i < 3; i++) p[i] -= n[i] * d * 0.7; }
    const n = slope(p, h * 0.5);
    let shade = 0;
    for (const [reach, weight] of [[0.02, 0.45], [0.05, 0.3], [0.1, 0.2]]) {
      const q = p.map((v, i) => v + n[i] * reach);
      let near = 1e9; for (const other of neighbours) near = min(near, other.f(q));
      shade += weight * clamp((reach - near) / reach);
    }
    const light = 1 - 0.6 * clamp(shade), tint = [0.55, 0.47, 0.48];
    out.position.push(-(p[0] - origin[0]), p[1] - origin[1], -(p[2] - origin[2]));
    out.normal.push(-n[0], n[1], -n[2]);
    out.color.push(...color(p).map((v, i) => clamp(v * mix(tint[i], 1, light))), rough);
    out.uv.push(pattern, 0);
  }
  for (const t of T) out.index.push(...t);
  return out;
}

function writeGlb(file, groups) {
  const doc = { asset: { version: '2.0', generator: 'pahat.js' }, scene: 0, scenes: [{ nodes: [] }], nodes: [], meshes: [], materials: [{ name: 'character' }], accessors: [], bufferViews: [], buffers: [] };
  const chunks = []; let size = 0;
  const store = (values, type, whole, bounds) => {
    const data = Buffer.from((whole ? new Uint32Array(values) : new Float32Array(values)).buffer);
    doc.bufferViews.push({ buffer: 0, byteOffset: size, byteLength: data.length }); chunks.push(data); size += data.length;
    const width = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4 }[type];
    const entry = { bufferView: doc.bufferViews.length - 1, componentType: whole ? 5125 : 5126, count: values.length / width, type };
    if (bounds) for (const [key, pick, start] of [['min', min, 1e9], ['max', max, -1e9]]) entry[key] = [0, 1, 2].map(i => { let m = start; for (let k = i; k < values.length; k += 3) m = pick(m, Math.fround(values[k])); return m; });
    return doc.accessors.push(entry) - 1;
  };
  for (const [name, g] of Object.entries(groups)) {
    doc.meshes.push({ name, primitives: [{ attributes: { POSITION: store(g.position, 'VEC3', false, true), NORMAL: store(g.normal, 'VEC3'), COLOR_0: store(g.color, 'VEC4'), TEXCOORD_0: store(g.uv, 'VEC2') }, indices: store(g.index, 'SCALAR', true), material: 0 }] });
    doc.scenes[0].nodes.push(doc.nodes.push({ name, mesh: doc.meshes.length - 1 }) - 1);
  }
  doc.buffers.push({ byteLength: size });
  let text = Buffer.from(JSON.stringify(doc)); text = Buffer.concat([text, Buffer.alloc((4 - text.length % 4) % 4, 32)]);
  const head = Buffer.alloc(20), bin = Buffer.alloc(8);
  [0x46546c67, 2, 28 + text.length + size, text.length, 0x4e4f534a].forEach((v, i) => head.writeUInt32LE(v, i * 4));
  bin.writeUInt32LE(size, 0); bin.writeUInt32LE(0x004e4942, 4);
  fs.writeFileSync(file, Buffer.concat([head, text, bin, ...chunks]));
}

function make(name) {
  const parts = person(PEOPLE[name]), groups = {};
  for (const part of parts) {
    const mesh = sculpt(part, parts.filter(o => o.group === part.group || (part.group.startsWith('head') && o.group === 'head_top' && part.group !== 'head_top')));
    if (!mesh.index.length) throw new Error(`${name}: empty part in ${part.group}`);
    const g = groups[part.group] ||= { position: [], normal: [], color: [], uv: [], index: [] }, base = g.position.length / 3;
    for (const key of ['position', 'normal', 'color', 'uv']) for (const v of mesh[key]) g[key].push(v);
    for (const i of mesh.index) g.index.push(base + i);
  }
  writeGlb(path.join(__dirname, '../../assets/characters', `${name}.glb`), groups);
  const count = k => groups[k] ? groups[k].index.length / 3 : 0;
  const shown = Object.keys(groups).filter(k => !/shout|sad|open|point|scalp/.test(k)).reduce((n, k) => n + count(k), 0);
  console.log(`${name}: ${shown} triangles shown at once`);
}

const wanted = process.argv.slice(2);
if (wanted.length === 1) make(wanted[0]);
else {
  // Each person takes a while, so sculpt a few at a time.
  const queue = wanted.length ? wanted : Object.keys(PEOPLE);
  const next = () => { const name = queue.shift(); if (name) execFile(process.execPath, [__filename, name], (error, out, err) => { process.stdout.write(out + err); if (error) process.exitCode = 1; next(); }); };
  for (let i = 0; i < 4; i++) next();
}
