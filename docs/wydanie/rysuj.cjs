// Oryginalne plansze referencyjne 35–36. Uruchom w pustym katalogu.
// Siatka logiczna jest powiększana bez interpolacji. Stałe ziarno zachowuje układ miasta.
const fs = require("fs"),
  z = require("zlib");
for (const name of ["ikona.png", "start.png", "promocja.png"]) {
  if (fs.existsSync(name)) throw new Error("Plik już istnieje: " + name);
}
let W,
  H,
  p,
  seed = 13;
function rand(n) {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return Math.floor((seed / 4294967296) * n);
}
function init(w, h, c) {
  W = w;
  H = h;
  p = new Array(w * h).fill(c);
}
function dot(x, y, c) {
  x = Math.floor(x);
  y = Math.floor(y);
  if (x >= 0 && x < W && y >= 0 && y < H) p[y * W + x] = c;
}
function rect(x, y, w, h, c) {
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) dot(x + i, y + j, c);
}
function line(x, y, x1, y1, c) {
  let n = Math.max(Math.abs(x1 - x), Math.abs(y1 - y), 1);
  for (let i = 0; i <= n; i++)
    dot(
      Math.round(x + ((x1 - x) * i) / n),
      Math.round(y + ((y1 - y) * i) / n),
      c,
    );
}
function disc(x, y, r, c) {
  for (let j = -r; j <= r; j++)
    for (let i = -r; i <= r; i++)
      if (i * i + j * j <= r * r) dot(x + i, y + j, c);
}

// Kodowanie PNG RGB lub RGBA, bez bibliotek zewnętrznych.
function save(file, scale, alpha = false) {
  let w = W * scale,
    h = H * scale,
    b = alpha ? 4 : 3,
    row = 1 + w * b,
    buf = Buffer.alloc(row * h),
    hdr = Buffer.alloc(13);
  hdr.writeUInt32BE(w);
  hdr.writeUInt32BE(h, 4);
  hdr[8] = 8;
  hdr[9] = alpha ? 6 : 2;
  for (let y = 0; y < h; y++)
    for (let x = 0; x < w; x++) {
      let v = p[Math.floor(x / scale) + W * Math.floor(y / scale)],
        off = y * row + 1 + x * b;
      buf.writeUIntBE(v, off, 3);
      if (alpha) buf[off + 3] = 255;
    }
  function chunk(k, data) {
    let c = Buffer.concat([Buffer.from(k), data]),
      r = 0xffffffff;
    for (let a of c) {
      r ^= a;
      for (let i = 0; i < 8; i++) r = (r >>> 1) ^ (r & 1 ? 0xedb88320 : 0);
    }
    let a = Buffer.alloc(4),
      d = Buffer.alloc(4);
    a.writeUInt32BE(data.length);
    d.writeUInt32BE(~r >>> 0);
    return Buffer.concat([a, c, d]);
  }
  fs.writeFileSync(
    file + ".png",
    Buffer.concat([
      Buffer.from("89504e470d0a1a0a", "hex"),
      chunk("IHDR", hdr),
      chunk("IDAT", z.deflateSync(buf)),
      chunk("IEND", Buffer.alloc(0)),
    ]),
  );
}
const ink = 0x090f14,
  copper = 0xb77840,
  gold = 0xf5c277,
  shine = 0xffebae,
  red = 0x6a3926;

// Miedziany medalion.
function crest(x, y) {
  disc(x, y + 2, 28, ink);
  disc(x, y, 27, red);
  disc(x, y, 26, copper);
  disc(x, y, 25, ink);
  disc(x, y, 23, 0x563323);
  disc(x, y, 22, 0x172326);
  for (let i = 0; i < 85; i++) {
    let a = rand(41) - 20,
      b = rand(41) - 20;
    if (a * a + b * b < 420) dot(x + a, y + b, 0x223337);
  }
  for (let i of [-1, 1])
    for (let j of [-1, 1]) {
      let a = x + 14 * i,
        b = y + 14 * j;
      disc(a, b + 1, 2, ink);
      disc(a, b, 1, copper);
      dot(a, b - 1, shine);
    }
  for (let j = 0; j < 20; j++) {
    let w = j < 8 ? 4 + j : 12;
    rect(x - w, y - 17 + j, w * 2 + 1, 1, j < 2 ? shine : copper);
    rect(x - w + 1, y - 17 + j, 2, 1, gold);
    if (j > 4) {
      let a = Math.min(7, j - 3);
      rect(x - a, y - 17 + j, 2 * a + 1, 1, ink);
    }
  }
  for (let j = 0; j < 24; j++) {
    let w = j < 4 ? 18 : Math.floor(18 - (j - 3) * 0.84);
    rect(x - w, y - 5 + j, 2 * w + 1, 1, ink);
    if (j > 0) {
      rect(x - w + 1, y - 5 + j, w * 2 - 1, 1, j < 3 ? gold : red);
      if (j > 2) {
        rect(x - w + 2, y - 5 + j, w - 2, 1, copper);
        rect(x - w + 1, y - 5 + j, 2, 1, gold);
        rect(x + w - 2, y - 5 + j, 1, 1, copper);
      }
    }
  }
  rect(x - 15, y - 4, 23, 1, shine);
  disc(x, y + 3, 6, ink);
  disc(x, y + 3, 3, gold);
  disc(x, y + 2, 2, shine);
  for (let j = 0; j < 10; j++) {
    let w = 2 + Math.floor(j / 4);
    rect(x - w - 1, y + 5 + j, 2 * w + 3, 1, ink);
    rect(x - w + 1, y + 5 + j, 2 * w - 1, 1, j < 5 ? gold : copper);
  }
  for (let a of [-1, 1]) {
    line(x + 8 * a, y + 3, x + 13 * a, y + 3, gold);
    line(x + 8 * a, y + 6, x + 10 * a, y + 6, copper);
  }
  for (let a of [-1, 1]) {
    line(x + 2 * a, y - 22, x + 6 * a, y - 21, shine);
    line(x + 7 * a, y - 21, x + 13 * a, y - 18, copper);
  }
}
init(64, 64, ink);
for (let j = 0; j < 64; j += 5)
  for (let i = -rand(16); i < 64; i += 16)
    rect(i, j, 15, 4, [0x192326, 0x151f25, 0x203037][rand(3)]);
crest(32, 31);
save("ikona", 8, true);

// Ręcznie określone glify 5 × 7.
let font = {
  L: [24, 8, 8, 8, 8, 9, 31],
  O: [14, 17, 17, 17, 17, 17, 14],
  C: [15, 17, 16, 16, 16, 17, 14],
  K: [19, 18, 20, 24, 20, 18, 19],
  P: [30, 17, 17, 30, 16, 16, 24],
  I: [14, 4, 4, 4, 4, 4, 14],
  R: [30, 17, 17, 30, 20, 18, 17],
  D: [30, 9, 9, 9, 9, 9, 30],
  S: [15, 16, 16, 14, 1, 1, 30],
};
function title(txt, x, y, sp) {
  let w = txt.length * (5 + sp) - sp;
  x -= Math.floor(w / 2);
  for (let a of txt) {
    for (let j = 6; j >= 0; j--)
      for (let i = 0; i < 5; i++)
        if (font[a][j] & (16 >> i)) {
          dot(x + i, y + j, j < 2 ? shine : j < 6 ? gold : copper);
        }
    x += 5 + sp;
  }
}

// Panorama z trzech warstw dachów.
function town(w, h, name) {
  init(w, h, ink);
  let cx = w / 2,
    cy = Math.floor(h / 2);
  let sky = [
    0x101a22, 0x16232c, 0x203039, 0x2b4149, 0x3c5458, 0x506365, 0x697771,
    0x98846b,
  ];
  for (let j = 0; j < h * 0.68; j++)
    for (let i = 0; i < w; i++)
      dot(i, j, sky[Math.min(7, Math.floor((j + rand(4)) / (h * 0.083)))]);
  let mx = Math.floor(w * 0.74),
    my = Math.floor(h * 0.27);
  disc(mx, my, 17, 0x6f786e);
  disc(mx, my, 14, 0xbcb392);
  disc(mx, my, 12, 0xe3d3a9);
  for (let i = 0; i < 45; i++) {
    let x = rand(w),
      y = rand(cy);
    line(x, y, x + rand(25), y, 0x394b50);
  }
  function tower(x, y, b, col, roof) {
    rect(x - b, y, b * 2 + 1, h - y, col);
    if (roof) {
      for (let i = 0; i < b * 3; i++) {
        let t = Math.floor(i / 3);
        rect(x - t - 1, y - b * 3 + i, t * 2 + 3, 1, col);
      }
      rect(x, y - b * 3 - 5, 1, 7, col);
      rect(x + 1, y - b * 3 - 4, 5, 2, red);
    } else for (let j = -b; j <= b; j += 3) rect(x + j, y - 2, 2, 3, col);
    for (let j = -b + 2; j <= b - 2; j += 3)
      for (let k = 3; k <= 24; k += 6)
        if (rand(4) == 0) rect(x + j, y + k, 1, 2, copper);
  }
  for (let i = 0; i < 45; i++)
    tower(
      rand(w),
      Math.floor(h * 0.53) + rand(10),
      3 + rand(4),
      0x36454a,
      rand(2),
    );
  for (let i of [-1, 1]) {
    let x = cx + i * Math.floor(w * 0.32);
    for (let j = -2; j <= 2; j++)
      tower(x + j * 12, cy - 7 + rand(14), 6, 0x202c32, j % 2 == 0);
    tower(x, cy - 17, 7, 0x162229, 1);
  }
  for (let j = 0; j < 3; j++) {
    let y = cy + 14 + j * 19,
      base = [0x19262c, 0x121d22, ink][j];
    for (let x = -15; x < w; x += 17 + rand(10)) {
      let yy = y + rand(14),
        r = 8 + rand(10);
      rect(x - r, yy, r * 2, h - yy, base);
      for (let i = 0; i < r; i++) {
        rect(x - i, yy - r + i, i * 2 + 1, 1, base);
        dot(x - i, yy - r + i, 0x465152);
      }
      rect(x + 4, yy - r, 3, r, base);
      for (let a = 0; a < 3; a++)
        if (rand(3)) {
          rect(x - 6 + a * 5, yy + 3, 2, 4, red);
          rect(x - 6 + a * 5, yy + 3, 1, 3, rand(2) ? gold : copper);
        }
    }
  }
  for (let j = 0; j < 600; j++) {
    let x = rand(w),
      y = rand(h);
    if (y < cy + 20 && rand(4) == 0) line(x, y, x - 1, y + 2, 0x455457);
  }
  let t = cy + 15;
  for (let j = -4; j < 29; j++) {
    let a = 42 - Math.floor(Math.abs(j - 12) * 0.6);
    rect(cx - a, t + j, 2 * a, 1, ink);
  }
  for (let a of [-1, 1]) {
    line(cx + 33 * a, t - 3, cx + 40 * a, t + 11, copper);
    line(cx + 40 * a, t + 11, cx + 33 * a, t + 25, red);
    line(cx + 30 * a, t + 25, cx + 5 * a, t + 25, red);
    line(cx + 32 * a, t - 3, cx + 10 * a, t - 3, red);
  }
  crest(cx, cy - 15);
  title("LOCKPICK", cx, t, 3);
  title("LORDS", cx, t + 11, 4);
  for (let i of [-1, 1]) {
    line(cx + 26 * i, t + 14, cx + 34 * i, t + 14, copper);
    disc(cx + 25 * i, t + 14, 1, gold);
  }
  line(cx - 17, t + 22, cx + 17, t + 22, red);
  disc(cx, t + 22, 1, gold);
  save(name, 4);
}
town(320, 180, "start");
town(256, 125, "promocja");
