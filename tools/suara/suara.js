// Makes every sound in assets/audio, music included. Only the voices are
// recordings. Needs ffmpeg on PATH.
// Usage: node tools/suara/suara.js [name ...]
const path = require('path'), { spawnSync } = require('child_process');
const RATE = 44100, TAU = Math.PI * 2;
const out = path.join(__dirname, '../../assets/audio');

let seed = 1;
const random = () => { seed = Math.imul(seed ^ seed >>> 15, 0x2c1b3c6d) + 0x9e3779b9 | 0; let n = Math.imul(seed ^ seed >>> 13, 0x297a2d39); return ((n ^ n >>> 16) >>> 0) / 4294967296; };
const noise = () => random() * 2 - 1;
const between = (a, b) => a + (b - a) * random();
const mix = (a, b, t) => a + (b - a) * t;
const step = (a, b, x) => { x = Math.min(Math.max((x - a) / (b - a), 0), 1); return x * x * (3 - 2 * x); };
const pitch = midi => 440 * 2 ** ((midi - 69) / 12);

const silence = seconds => new Float32Array(Math.round(seconds * RATE));
/** Adds a sound of some length. Past the end it goes on at the start, so loops have no seam. */
function add(to, at, seconds, volume, wave) {
  const from = Math.round(at * RATE), count = Math.round(seconds * RATE);
  for (let i = 0; i < count; i++) to[(from + i) % to.length] += wave(i / RATE) * volume;
}
/** A filter that lets one band through. Frequency and width may change over time. */
function band() {
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  return (x, frequency, q) => {
    const w = TAU * Math.min(frequency, RATE * 0.45) / RATE, a = Math.sin(w) / (2 * q);
    const y = (a * (x - x2) + 2 * Math.cos(w) * y1 - (1 - a) * y2) / (1 + a);
    x2 = x1; x1 = x; y2 = y1; y1 = y;
    return y;
  };
}
function low() { let y = 0; return (x, frequency) => y += (x - y) * (1 - Math.exp(-TAU * frequency / RATE)); }

/** A few ringing tones, as from struck metal. */
function ring(to, at, volume, tones, fade) {
  for (const [frequency, size] of tones) add(to, at, fade * 5, volume * size, t => Math.sin(TAU * frequency * t) * Math.exp(-t / fade * (0.7 + frequency / 6000)) * step(0, 0.001, t));
}
function thud(to, at, volume, from, down, fade) {
  let phase = 0;
  add(to, at, fade * 6, volume, t => { phase += TAU * mix(down, from, Math.exp(-t / 0.03)) / RATE; return Math.sin(phase) * Math.exp(-t / fade) * step(0, 0.002, t); });
}
function hiss(to, at, seconds, volume, frequency, q, shape) {
  const filter = band();
  add(to, at, seconds, volume, t => filter(noise(), typeof frequency === 'function' ? frequency(t) : frequency, q) * shape(t));
}

// ---- Effects -------------------------------------------------------------

function chain() {
  const to = silence(1);
  for (let i = 0; i < 22; i++) {
    const at = i / 22, loud = i % 2 ? 0.7 : 1;
    hiss(to, at, 0.02, 1.6 * loud, between(3300, 3900), 3, t => Math.exp(-t / 0.003));
    ring(to, at, 0.12 * loud, [[2450, 1], [4120, 0.6]], 0.006);
  }
  return to;
}
function coin() {
  const to = silence(0.5);
  ring(to, 0, 0.4, [[1318.5, 1], [2637, 0.35], [5300, 0.2]], 0.05);
  ring(to, 0.06, 0.5, [[1975.5, 1], [3951, 0.35], [7100, 0.15]], 0.11);
  return to;
}
function splash() {
  const to = silence(0.9);
  hiss(to, 0, 0.8, 1.6, t => mix(700, 3600, Math.min(t / 0.25, 1)), 0.7, t => step(0, 0.03, t) * Math.exp(-t / 0.14));
  thud(to, 0, 0.4, 260, 90, 0.05);
  for (let i = 0; i < 16; i++) {
    const at = 0.08 + random() * 0.55, base = between(700, 1900);
    let phase = 0;
    add(to, at, 0.06, 0.2 * (1 - at), t => { phase += TAU * base * (1 + t * 12) / RATE; return Math.sin(phase) * Math.exp(-t / 0.014) * step(0, 0.002, t); });
  }
  return to;
}
function rattle(to, at, count, volume) {
  for (let i = 0; i < count; i++) ring(to, at + i * 0.055 + random() * 0.02, volume * 0.8 ** i, [[between(1500, 1900), 1], [between(2700, 3300), 0.7], [between(4600, 5400), 0.4]], 0.03);
}
function stumble() {
  const to = silence(0.7);
  thud(to, 0, 1, 210, 70, 0.07);
  hiss(to, 0, 0.1, 1.5, 900, 0.8, t => Math.exp(-t / 0.02));
  rattle(to, 0.03, 8, 0.28);
  return to;
}
function crash() {
  const to = silence(1.8);
  thud(to, 0, 1, 170, 45, 0.14);
  hiss(to, 0, 0.5, 3, 650, 0.6, t => Math.exp(-t / 0.07));
  ring(to, 0, 0.35, [[311, 1], [497, 0.9], [823, 0.7], [1370, 0.5], [2210, 0.4]], 0.16);
  rattle(to, 0.12, 14, 0.4);
  thud(to, 0.34, 0.6, 190, 80, 0.06);
  rattle(to, 0.36, 9, 0.25);
  // A bell that cannot stop.
  ring(to, 0.5, 0.18, [[2093, 1], [4310, 0.5]], 0.3);
  return to;
}
function horn() {
  const to = silence(0.62);
  for (const [at, long] of [[0, 0.16], [0.24, 0.34]]) {
    const soft = low();
    add(to, at, long, 0.5, t => {
      let sum = 0;
      for (const base of [415, 523]) for (let k = 1; k < 9; k++) sum += Math.sin(TAU * base * k * t + k) / k ** 0.7;
      return soft(Math.tanh(sum * 0.6), 3200) * step(0, 0.012, t) * step(long, long - 0.03, t);
    });
  }
  return to;
}

/** Two quick, thin beeps of a moped. */
function horn_motor() {
  const to = silence(0.42);
  for (const [at, long] of [[0, 0.1], [0.15, 0.2]]) {
    const soft = low();
    add(to, at, long, 0.5, t => {
      let sum = 0;
      for (let k = 1; k < 8; k++) sum += Math.sin(TAU * 740 * k * t + k) / k ** 0.6;
      return soft(Math.tanh(sum * 0.7), 4600) * step(0, 0.008, t) * step(long, long - 0.02, t);
    });
  }
  return to;
}
/** The bar falls into its lock. */
function portal_rests() {
  const to = silence(0.4);
  thud(to, 0, 1, 700, 240, 0.03);
  ring(to, 0, 0.4, [[1250, 1], [2130, 0.6], [3400, 0.3]], 0.06);
  return to;
}

/** Something light flies past. */
function lempar() {
  const to = silence(0.45);
  hiss(to, 0, 0.4, 1.4, t => mix(500, 1700, step(0, 0.16, t)) - 900 * step(0.16, 0.4, t), 1.6, t => step(0, 0.1, t) * step(0.4, 0.12, t));
  return to;
}
/** A bucket is emptied, and the water lands on the road. */
function siram() {
  const to = silence(1.5);
  hiss(to, 0, 0.5, 0.9, t => mix(500, 1500, t / 0.5), 0.8, t => step(0, 0.12, t) * step(0.5, 0.2, t));
  hiss(to, 1, 0.45, 1.3, t => mix(2600, 900, t / 0.45), 0.7, t => step(0, 0.02, t) * Math.exp(-t / 0.11));
  return to;
}
const PAN = [[830, 1], [1390, 0.8], [2270, 0.6], [3510, 0.4]];
function klontang() {
  const to = silence(0.9);
  [[0, 1], [0.16, 0.55], [0.27, 0.35], [0.35, 0.2]].forEach(([at, loud], i) => {
    thud(to, at, 0.4 * loud, 420, 200, 0.02);
    ring(to, at, 0.6 * loud, PAN.map(([f, size]) => [f * (1 + 0.03 * i), size]), 0.09);
  });
  return to;
}
/** The pan flies, hits the road and rolls on. */
function lempar_panci() {
  const to = silence(1.4);
  lempar().forEach((v, i) => to[i] += v * 0.6);
  const at = Math.round(0.6 * RATE);
  klontang().slice(0, to.length - at).forEach((v, i) => to[at + i] += v);
  return to;
}
/** Rubber on a back. */
function plak() {
  const to = silence(0.3);
  hiss(to, 0, 0.12, 2.4, 1300, 0.7, t => step(0, 0.001, t) * Math.exp(-t / 0.018));
  thud(to, 0, 0.8, 330, 130, 0.035);
  return to;
}

/** Money changes hands. */
function beli() {
  const to = silence(0.9);
  hiss(to, 0, 0.06, 1.4, 2600, 1, t => Math.exp(-t / 0.012));
  [[0.05, 1046.5], [0.14, 1318.5], [0.23, 1568], [0.32, 2093]].forEach(([at, f]) => ring(to, at, 0.4, [[f, 1], [f * 2, 0.35], [f * 4.1, 0.15]], 0.12));
  return to;
}

function helm() {
  const to = silence(0.45);
  thud(to, 0, 0.9, 520, 260, 0.03);
  hiss(to, 0, 0.05, 1.6, 1500, 1, t => Math.exp(-t / 0.008));
  ring(to, 0.12, 0.3, [[2900, 1], [4700, 0.5]], 0.03);
  return to;
}
function helm_off() {
  const to = silence(0.9);
  thud(to, 0, 1, 380, 130, 0.05);
  hiss(to, 0, 0.1, 2.2, 1100, 0.8, t => Math.exp(-t / 0.018));
  // It bounces on the road.
  [0.28, 0.46, 0.58, 0.66].forEach((at, i) => thud(to, at, 0.55 * 0.65 ** i, 620, 330, 0.02));
  return to;
}
/** Notes one after the other, each with a soft ring. */
function chime(to, notes, gap, volume) {
  notes.forEach((note, i) => ring(to, i * gap, volume, [[pitch(note), 1], [pitch(note) * 2, 0.4], [pitch(note) * 3, 0.15]], 0.09));
}
function magnet() {
  const to = silence(0.8);
  let phase = 0;
  add(to, 0, 0.6, 0.4, t => { phase += TAU * mix(180, 720, t / 0.6) * (1 + 0.05 * Math.sin(TAU * 18 * t)) / RATE; return (Math.sin(phase) + 0.3 * Math.sin(phase * 3)) * step(0, 0.04, t) * step(0.6, 0.45, t); });
  chime(to, [81, 88], 0.12, 0.25);
  return to;
}
function gorengan() {
  const to = silence(0.6);
  // Two crunchy bites.
  for (const at of [0, 0.24]) for (let i = 0; i < 14; i++) hiss(to, at + random() * 0.13, 0.03, between(1, 2.6), between(1800, 5200), 1.6, t => Math.exp(-t / 0.005));
  return to;
}
function jamu() {
  const to = silence(1.1);
  for (const at of [0, 0.15, 0.3]) {
    let phase = 0;
    add(to, at, 0.1, 0.8, t => { phase += TAU * mix(210, 480, t / 0.1) / RATE; return Math.sin(phase) * step(0, 0.01, t) * step(0.1, 0.05, t); });
  }
  const high = silence(1.1);
  chime(high, [69, 72, 76, 81], 0.07, 0.4);
  const late = Math.round(0.42 * RATE);
  for (let i = late; i < to.length; i++) to[i] += high[i - late];
  return to;
}
/** Wind that lifts, then a bright run of notes. */
function layangan() {
  const to = silence(1.5);
  hiss(to, 0, 1.1, 1.6, t => mix(500, 3200, t / 1.1), 1.4, t => step(0, 0.35, t) * step(1.1, 0.5, t));
  chime(to, [72, 76, 79, 84, 88], 0.09, 0.3);
  return to;
}
function smash() {
  const to = silence(1);
  thud(to, 0, 1, 240, 60, 0.09);
  hiss(to, 0, 0.35, 2.4, 1000, 0.6, t => Math.exp(-t / 0.05));
  ring(to, 0, 0.3, [[620, 1], [1010, 0.7], [1730, 0.5]], 0.09);
  hiss(to, 0.05, 0.6, 0.9, t => mix(900, 2600, t / 0.6), 1.2, t => step(0, 0.15, t) * step(0.6, 0.2, t));
  return to;
}

// ---- Voices: recordings in tools/suara/warga, made with ElevenLabs ---

/** Where each line starts and ends in its recording, in seconds. */
const LINES = {
  'sekar-1': { bubar: [0, 1.99], satu_lagi: [3.65, 5.24], lari: [6.93, 8.63], berhenti: [10.14, 11.8], awas: [13.3, 14.52] },
  'sekar-2': { bubar: [0, 2.9], satu_lagi: [3.36, 5.48], lari: [5.88, 7.97], berhenti: [8.3, 10.7], awas: [11.09, 12.43] },
  'agus-1': { bubar: [0, 1.95], satu_lagi: [3.18, 4.75], kabur: [6.07, 7.49], tangkap: [8.73, 9.47], kena: [10.56, 11.46] },
  'agus-2': { bubar: [0, 2.55], satu_lagi: [3.09, 5.1], kabur: [5.81, 7.56], tangkap: [8.05, 9.15], kena: [9.61, 10.84] },
  'bowo-1': { bubar: [0, 2.29], kejar: [3.7, 5.25], berhenti: [6.52, 8.06], lari: [9.33, 10.27], kena: [11.57, 12.51] },
  'bowo-2': { bubar: [0, 3.58], kejar: [4.53, 7.09], berhenti: [7.99, 10.31], lari: [10.96, 12.6], kena: [13.25, 14.75] },
  'bejo-1': { pulang: [0, 2.45], lho: [3.47, 5], bukan: [5.97, 8.1], rem_blong: [8.76, 10.3], ampun: [11.05, 14], aduh: [14.68, 16.58] },
  // Pak RT says the lines of Lecture.LINES in the same order.
  'pak_rt-2': {
    0: [0, 3.35], 1: [4.7, 7], 2: [8.35, 10.75], 3: [11.96, 15.02], 4: [16.3, 18.73],
    5: [19.99, 22.7], 6: [24, 26.1], 7: [27.41, 29.7], 8: [31.02, 33.12], 9: [34.5, 37.84],
  },
  'wulan-1': { bubar: [0, 2.15], satu_lagi: [3.59, 5.27], ke_mana: [6.77, 8.52], kabur: [9.75, 10.78], sini: [11.98, 12.84] },
  'wulan-2': { bubar: [0, 2.72], satu_lagi: [3.17, 5.44], ke_mana: [5.98, 8.12], kabur: [8.51, 9.88], sini: [10.17, 11.46] },
};
const tapes = {};
/** One line as sound, always equally loud. */
function line(tape, name) {
  if (!tapes[tape]) {
    const read = spawnSync('ffmpeg', ['-v', 'error', '-i', path.join(__dirname, 'warga', tape + '.mp3'), '-f', 'f32le', '-ac', 1, '-ar', RATE, '-'], { maxBuffer: 1 << 28 });
    if (read.status !== 0) throw new Error(`${tape}: ${read.stderr || read.error}`);
    tapes[tape] = new Float32Array(read.stdout.buffer.slice(read.stdout.byteOffset, read.stdout.byteOffset + read.stdout.length));
  }
  const [from, end] = LINES[tape][name].map(at => Math.round(at * RATE));
  const cut = tapes[tape].slice(from, end), fade = 0.015 * RATE;
  const loud = [...cut].filter(v => Math.abs(v) > 0.02);
  const size = Math.sqrt(loud.reduce((sum, v) => sum + v * v, 0) / loud.length) || 1;
  return cut.map((v, i) => v * 0.2 / size * Math.min(1, i / fade, (cut.length - i) / fade));
}
/** Pitch above 1 is a higher and quicker voice, for a few more people. */
function say(to, at, volume, tape, name, voice = 1) {
  const words = line(tape, name);
  add(to, at, words.length / RATE / voice, volume, t => {
    const i = t * RATE * voice, n = Math.floor(i);
    return mix(words[n] || 0, words[n + 1] || 0, i - n);
  });
}
/** The walls of the alley throw it back. */
function echo(dry) {
  const to = Float32Array.from(dry);
  for (const [late, loud] of [[0.031, 0.22], [0.053, 0.16], [0.089, 0.12], [0.137, 0.08]]) {
    const shift = Math.round(late * RATE);
    for (let i = 0; i < to.length; i++) to[(i + shift) % to.length] += dry[i] * loud;
  }
  return to;
}
/** Everyone shouts the same line. The first one leads. */
function together(seconds, voices) {
  const to = silence(seconds);
  voices.forEach(([tape, name, at], i) => say(to, at, i ? 0.6 : 1, tape, name));
  return echo(to);
}
const bubar = () => together(2.7, [['sekar-1', 'bubar', 0], ['agus-1', 'bubar', 0.14], ['wulan-1', 'bubar', 0.25], ['bowo-1', 'bubar', 0.1]]);
const satu_lagi = () => together(2.1, [['sekar-1', 'satu_lagi', 0], ['agus-1', 'satu_lagi', 0.12], ['wulan-1', 'satu_lagi', 0.2], ['bowo-1', 'kejar', 0.35]]);
const kena = () => together(1.6, [['agus-1', 'kena', 0], ['bowo-1', 'kena', 0.12]]);
const marah = () => together(3.4, [['wulan-1', 'sini', 0], ['sekar-1', 'awas', 0.7], ['bowo-1', 'kena', 1.5]]);
const teriak_sandal = () => echo(line('agus-1', 'tangkap'));
const teriak_air = () => echo(line('sekar-1', 'awas'));
const teriak_panci = () => echo(line('wulan-1', 'sini'));

const alone = {};
for (const name of Object.keys(LINES['bejo-1'])) alone['bejo_' + name] = () => line('bejo-1', name);
for (const name of Object.keys(LINES['pak_rt-2'])) alone['pak_rt_' + name] = () => line('pak_rt-2', name);

/** Steady rain on roofs and road, with single drops close by. */
function rain() {
  const long = 5, to = silence(long), dull = low(), soft = low();
  add(to, 0, long, 0.5, () => dull(noise(), 5200) - soft(noise(), 500) * 0.4);
  for (let i = 0; i < 420; i++) hiss(to, random() * long, 0.03, between(0.4, 1.8), between(1800, 6500), 1.4, t => Math.exp(-t / 0.004));
  return to;
}
function crowd() {
  const long = 18, dry = silence(long);
  const lines = [
    ['agus-1', 'kabur'], ['sekar-1', 'lari'], ['bowo-1', 'berhenti'], ['wulan-1', 'ke_mana'], ['agus-2', 'tangkap'], ['sekar-2', 'berhenti'],
    ['bowo-1', 'kejar'], ['wulan-2', 'kabur'], ['agus-1', 'tangkap'], ['sekar-2', 'lari'], ['bowo-2', 'lari'], ['wulan-2', 'ke_mana'],
    ['agus-2', 'kabur'], ['sekar-1', 'berhenti'], ['bowo-2', 'berhenti'], ['wulan-1', 'kabur'],
  ];
  // One clear voice after the other, with more people further back.
  lines.forEach(([tape, name], i) => say(dry, i * long / lines.length + between(0, 0.2), 1, tape, name));
  for (let i = 0; i < 26; i++) {
    const [tape, name] = lines[(i * 7 + 3) % lines.length];
    say(dry, i * long / 26 + between(0, 0.4), between(0.2, 0.38), tape, name, i % 2 ? between(0.86, 0.94) : between(1.07, 1.16));
  }
  // Sandals slapping on the road.
  for (let i = 0; i < long * 7; i++) hiss(dry, i / 7 + between(0, 0.05), 0.05, between(0.3, 0.7), between(800, 1700), 1.3, t => Math.exp(-t / 0.01));
  return echo(dry);
}

// ---- Music: a koplo tune written for this game ---------------------------

const BEAT = 60 / 138, BAR = BEAT * 4;
const CHORDS = { Am: [45, 57, 60, 64], G: [43, 55, 59, 62], F: [41, 57, 60, 65], E: [40, 56, 59, 64], Dm: [38, 57, 62, 65] };
const VERSE = ['Am', 'Am', 'G', 'G', 'F', 'F', 'E', 'E'], CHORUS = ['Dm', 'Am', 'E', 'Am', 'Dm', 'Am', 'E', 'Am'];
// [note, length in eighths], 0 is a rest.
const VERSE_TUNE = [
  [69, 2], [72, 1], [71, 1], [69, 2], [76, 2], [74, 1], [72, 1], [71, 1], [72, 1], [69, 4],
  [67, 2], [71, 1], [69, 1], [67, 2], [74, 2], [72, 1], [71, 1], [69, 1], [71, 1], [67, 4],
  [65, 2], [69, 1], [72, 1], [77, 2], [76, 1], [74, 1], [72, 2], [74, 1], [72, 1], [69, 4],
  [68, 2], [71, 2], [76, 2], [74, 1], [72, 1], [71, 3], [68, 1], [76, 2], [0, 2]];
const CHORUS_TUNE = [
  [74, 1], [77, 1], [76, 1], [74, 1], [81, 3], [79, 1], [76, 2], [72, 1], [74, 1], [76, 4],
  [74, 1], [72, 1], [71, 1], [68, 1], [71, 2], [74, 2], [72, 1], [71, 1], [69, 2], [76, 1], [76, 1], [76, 2],
  [77, 2], [76, 1], [77, 1], [74, 2], [81, 2], [79, 1], [76, 1], [72, 1], [74, 1], [72, 1], [71, 1], [69, 2],
  [71, 1], [72, 1], [74, 1], [76, 1], [77, 1], [76, 1], [74, 1], [68, 1], [69, 4], [0, 4]];
// Sixteenths of a bar. D: low drum that bends up, t: sharp slap, k: soft tap.
const DRUMS = ['t.tD.tD.t.tD.DD.', 't.tD.tD.t.tD.DkD', 't.tD.tD.t.tDkDD.'], FILL = 'D.DDt.ttD.DDtttt';

function kendang(to, at, kind) {
  if (kind === 'D') {
    let phase = 0;
    add(to, at, 0.34, 0.95, t => { phase += TAU * (72 + 62 * step(0.015, 0.16, t)) / RATE; return (Math.sin(phase) + 0.25 * Math.sin(phase * 2)) * Math.exp(-t / 0.1) * step(0, 0.003, t); });
    hiss(to, at, 0.03, 0.5, 700, 1, t => Math.exp(-t / 0.006));
  } else {
    const loud = kind === 't' ? 1 : 0.45;
    ring(to, at, 0.3 * loud, [[415, 1], [690, 0.8], [1090, 0.5]], 0.022);
    hiss(to, at, 0.06, 1.5 * loud, 1900, 1, t => Math.exp(-t / 0.011));
  }
}
function flute(to, at, seconds, note, before) {
  const breath = band();
  let phase = 0;
  add(to, at, seconds, 0.3, t => {
    // Slides in from the note before, and only long notes tremble.
    const bend = (before ? Math.max(Math.min(before - note, 3), -3) : -1) * Math.exp(-t / 0.022);
    const tremble = 0.32 * step(0.16, 0.36, t) * Math.sin(TAU * 6.1 * t);
    const f = pitch(note + 12 + bend + tremble);
    phase += TAU * f / RATE;
    const tone = Math.sin(phase) + 0.22 * Math.sin(phase * 2) + 0.1 * Math.sin(phase * 3) + 1.1 * breath(noise(), f, 6);
    return tone * step(0, 0.025, t) * step(seconds, seconds - 0.035, t);
  });
}
function organ(to, at, seconds, note, volume) {
  const f = pitch(note);
  add(to, at, seconds, volume, t => {
    let sum = 0;
    for (const [k, size] of [[1, 1], [2, 0.7], [3, 0.5], [4, 0.35], [6, 0.2], [8, 0.12]]) sum += Math.sin(TAU * f * k * t + 0.7 * Math.sin(TAU * 6.4 * t) * 0.12 * k) * size;
    return sum * step(0, 0.008, t) * step(seconds, seconds - 0.03, t);
  });
}
function bass(to, at, seconds, note) {
  const soft = low(), f = pitch(note);
  add(to, at, seconds, 0.75, t => soft(2 * ((f * t) % 1) - 1, 260 + 900 * Math.exp(-t / 0.05)) * step(0, 0.004, t) * step(seconds, seconds - 0.03, t));
}
function guitar(to, at, note, volume) {
  const wire = Float32Array.from({ length: Math.round(RATE / pitch(note)) }, noise);
  let i = 0;
  add(to, at, 0.13, volume, t => { const n = i % wire.length, y = wire[n]; wire[n] = (y + wire[(n + 1) % wire.length]) * 0.497; i++; return y * step(0.13, 0.08, t); });
}
function tune(to, from, notes, play) {
  let at = from, before = 0;
  for (const [note, eighths] of notes) {
    const long = eighths * BEAT / 2;
    if (note) play(to, at, long * 0.96, note, before);
    before = note; at += long;
  }
}
function music() {
  const parts = [VERSE, VERSE, CHORUS, CHORUS], bars = parts.flat(), long = bars.length * BAR;
  const [middle, left, right] = [silence(long), silence(long), silence(long)];
  bars.forEach((name, bar) => {
    const at = bar * BAR, chord = CHORDS[name], pattern = bar % 8 === 7 ? FILL : DRUMS[bar % 3];
    [...pattern].forEach((kind, i) => { if (kind !== '.') kendang(middle, at + i * BEAT / 4, kind); });
    for (let i = 0; i < 16; i++) hiss(right, at + i * BEAT / 4, 0.05, i % 4 === 2 ? 0.8 : 0.3, 7800, 1.2, t => Math.exp(-t / 0.012));
    const fifth = chord[0] + 7;
    [[0, 3, chord[0]], [3, 1, chord[0]], [4, 2, fifth], [6, 2, chord[0] + 12]].forEach(([when, size, note]) => bass(middle, at + when * BEAT / 2, size * BEAT / 2 * 0.9, note));
    for (let i = 1; i < 8; i += 2) chord.slice(1).forEach(note => guitar(left, at + i * BEAT / 2, note + 12, 0.28));
    chord.slice(1).forEach(note => organ(right, at, BAR * 0.97, note, 0.028));
  });
  const keys = (to, at, seconds, note) => organ(to, at, seconds, note, 0.13);
  tune(left, 0, VERSE_TUNE, keys);
  tune(middle, 8 * BAR, VERSE_TUNE, flute);
  tune(middle, 16 * BAR, CHORUS_TUNE, flute);
  tune(middle, 24 * BAR, CHORUS_TUNE, flute);
  tune(left, 24 * BAR, CHORUS_TUNE.map(([note, size]) => [note && note - 12, size]), keys);
  return [0, 1].map(side => middle.map((v, i) => v + left[i] * (side ? 0.55 : 1) + right[i] * (side ? 1 : 0.55)));
}

// ---- Files ---------------------------------------------------------------

function save(name, sides, quality) {
  let peak = 0;
  for (const side of sides) for (const v of side) peak = Math.max(peak, Math.abs(v));
  const data = Buffer.alloc(sides[0].length * sides.length * 2);
  sides[0].forEach((_, i) => sides.forEach((side, k) => data.writeInt16LE(Math.round(Math.tanh(side[i] / peak * 1.3) / Math.tanh(1.3) * 29000), (i * sides.length + k) * 2)));
  const made = spawnSync('ffmpeg', ['-y', '-v', 'error', '-f', 's16le', '-ar', RATE, '-ac', sides.length, '-i', '-', '-c:a', 'libvorbis', '-q:a', quality, '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', path.join(out, name + '.ogg')], { input: data, maxBuffer: 1 << 28 });
  if (made.status !== 0) throw new Error(`${name}: ${made.stderr || made.error}`);
  console.log(`${name}: ${(sides[0].length / RATE).toFixed(2)} s`);
}

const SOUNDS = { rain, chain, coin, splash, stumble, crash, horn, horn_motor, portal_rests, lempar, siram, klontang, lempar_panci, plak, teriak_sandal, teriak_air, teriak_panci, beli, helm, helm_off, magnet, gorengan, jamu, layangan, smash, crowd, bubar, satu_lagi, kena, marah, ...alone, music };
const wanted = process.argv.slice(2);
for (const [name, make] of Object.entries(SOUNDS)) {
  if (wanted.length && !wanted.includes(name)) continue;
  seed = 7;
  const made = make();
  save(name, name === 'music' ? made : [made], name === 'music' ? 4 : 3);
}
