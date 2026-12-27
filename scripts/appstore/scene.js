// The App Store pictures: one long 3D scene per device, cut into pictures, so the ribbon, phones
// and objects run on from one to the next. Positions are in pixels from the strip's top left.
import * as L from './lib.js'; const { THREE } = L;
export const P = 1320, H = 2868, N = 8, T = P * N;
export const heads = [
 { a: 'Your private', y: 215 },
 { a: 'Fill it with', y: 215 }, { a: 'Only you can', y: 215 }, { a: 'Track every', y: 1880 },
 { a: 'Tap plus and', y: 215 }, { a: 'Look back and', y: 215 }, { a: 'Find all your', y: 1960 }, { a: 'Pick from three', y: 215 } ];
export async function build(kind = 'phone') {
  const pad = kind === 'pad';
  const g = await (await fetch('./glyphs.json')).json(), S = {}, F = {};
  await Promise.all(['cal','calday','calatlas','entryday','tonight','photos','places','journalatlas','composer'].map(async (n) => S[n] = await L.tex(`/raw/${pad ? 't' : 'p'}-${n}.jpg`)));
  await Promise.all(['06', '07', '10', '12', '13', '17', '19', '20', '23', '25'].map(async (n) => { F[+n] = await L.tex(`/photos/${n}.jpg`); }));
  const icon = await L.tex('/brand/folio-icon-1024.png');
  if (pad) return buildPad(g, S, F, icon);
  const s = new THREE.Scene();
  const put = (o, x, y, z = 0, rx = 0, ry = 0, rz = 0) => { o.position.set(x, -y, z); o.rotation.set(rx, ry, rz); s.add(o); return o; };
  s.add(L.sky(T, H, [[0,'#1f7d4c'],[.4,'#1b7355'],[.65,'#115450'],[1,'#092a31']], [[0,'#9bdca4'],[.4,'#74c9a5'],[.65,'#358c80'],[1,'#15494f']]));
  s.add(L.hills(T, 1520, 150, 1, -760, [[0,'#62ac75'],[.4,'#459a7b'],[.65,'#206c64'],[1,'#0f4249']]));
  s.add(L.hills(T, 1960, 160, 2.4, -600, [[0,'#3d8f58'],[.4,'#2b7f65'],[.65,'#155853'],[1,'#0b363d']]));
  s.add(L.hills(T, 2400, 130, 4.1, -430, [[0,'#257244'],[.4,'#1a664d'],[.65,'#0f4643'],[1,'#07282f']]));
  // sun by the first picture, moon by the last
  put(L.disc(330, '#ffd36b'), 2350, 1240, -800); put(L.disc(210, '#fdf0cf'), 9900, 1010, -800);
  put(L.cloud(1.1), 190, 1330, -700); put(L.cloud(.8), 2640, 1010, -680); put(L.cloud(.9, '#e4f3ea'), 5330, 1000, -690); put(L.cloud(.8, '#cfe6e0'), 7870, 1180, -690);
  s.add(L.ribbon([[-300,2050,-300],[250,1560,-320],[900,1250,-340],[1700,1500,-330],[2300,2350,-260],[2900,2500,-280],[3500,1700,-330],[4000,1350,-330],[4700,1500,-320],[5300,2300,-280],[6000,2350,-300],[6700,1350,-330],[7300,1500,-330],[7900,2250,-280],[8600,1650,-330],[9300,2200,-300],[10000,1300,-330],[10900,1500,-330]], 200));
  const word = (w, i, y, width, rz = .05) => put(L.puffy(g[w], width / g[w].w * 1000), P * i + P / 2 - 10, y, 420, -.16, -.2, rz);
  word('diary', 0, 640, 1080); word('photos', 1, 600, 1130); word('read it', 2, 600, 1120); word('mood', 3, 2290, 1080); word('write', 4, 640, 1090); word('smile', 5, 645, 1090); word('places', 6, 2370, 1130); word('looks', 7, 645, 1080);
  // 1 + 2: one phone across the gap, photos tumbling out of it
  put(L.phone(S.cal, { w: 1090 }), 880, 2090, 0, -.12, .3, -.2);
  put(L.tile(icon, 380), 215, 2480, 330, .1, .35, .16);
  const pr = (n, x, y, z, w, rz, rx = 0, ry = 0, a) => put(L.print(F[n], w, a), x, y, z, rx, ry, rz);
  pr(17, 1640, 1130, 60, 400, .2, .1, -.2); pr(19, 2170, 1090, 120, 500, -.12, .05, .2); pr(6, 1860, 1700, 240, 560, .1, 0, -.1); pr(13, 2440, 1880, 90, 520, -.2, 0, .15); pr(20, 1660, 2420, 200, 460, -.16, -.1, .1); pr(25, 2210, 2470, 300, 520, .12, -.1, -.12);
  // 3: private
  put(L.phone(S.calatlas, { w: 990 }), 3400, 2070, -40, -.1, -.32, .16);
  put(L.lock(1.42), 2990, 2330, 460, .08, .42, .14);
  // 4: phone hung from the top, the question lifted out, faces rolling on
  put(L.phone(S.tonight, { w: 1010, island: false }), 4640, 215, -60, .1, .18, .06);
  put(L.card(S.tonight, [61, 540, 1084, 593], 1200, 88), 4620, 1340, 330, 0, -.08, -.035);
  put(L.mood(5, 235), 5270, 2600, 420, .08, -.2, -.16); put(L.mood(4, 150), 4130, 2690, 380, 0, .25, .2); put(L.mood(3, 105), 4480, 2760, 330, 0, .1, -.1); put(L.mood(2, 92), 4800, 2720, 330, 0, -.1, .1);
  // 5: write
  put(L.phone(S.composer, { w: 1040 }), 5900, 2080, 0, -.1, .3, -.13);
  put(L.plus(235), 6400, 2420, 460, .1, -.35, .1);
  // 6: look back
  put(L.phone(S.photos, { w: 980, island: false }), 7300, 2010, -40, -.08, -.28, .12);
  pr(7, 6820, 1290, 240, 460, .14, 0, .2); pr(12, 6850, 2430, 330, 500, -.13, -.05, .2); pr(10, 7760, 2370, 280, 500, .14, 0, -.2); pr(23, 7760, 1180, 60, 380, -.16, 0, -.2);
  // 7: places
  put(L.phone(S.places, { w: 1080, island: false }), 8540, 640, -40, .08, .24, .08);
  put(L.pin(1.25), 9090, 900, 460, .1, -.3, -.3);
  // 8: three looks
  put(L.phone(S.journalatlas, { w: 760 }), 9600, 1700, -240, 0, .28, .13); put(L.phone(S.calday, { w: 760 }), 10200, 1700, -240, 0, -.28, -.13); put(L.phone(S.entryday, { w: 740, island: false }), 9900, 2160, 160, -.06, 0, 0);
  return s;
}

export const padHeads = ['Your private', 'Fill it with', 'Only you can', 'Track every', 'Tap plus and', 'Find all your', 'Pick from three'].map((a, i) => ({ a, size: 190, y: i === 3 ? 1745 : i === 5 ? 1800 : 235 }));
function buildPad(g, S, F, icon) {
  const P = 2064, H = 2752, T = P * 7, s = new THREE.Scene();
  const put = (o, x, y, z = 0, rx = 0, ry = 0, rz = 0) => { o.position.set(x, -y, z); o.rotation.set(rx, ry, rz); s.add(o); return o; };
  s.add(L.sky(T, H, [[0,'#1f7d4c'],[.4,'#1b7355'],[.65,'#115450'],[1,'#092a31']], [[0,'#9bdca4'],[.4,'#74c9a5'],[.65,'#358c80'],[1,'#15494f']]));
  s.add(L.hills(T, 1420, 160, 1, -760, [[0,'#62ac75'],[.4,'#459a7b'],[.65,'#206c64'],[1,'#0f4249']]));
  s.add(L.hills(T, 1860, 170, 2.4, -600, [[0,'#3d8f58'],[.4,'#2b7f65'],[.65,'#155853'],[1,'#0b363d']]));
  s.add(L.hills(T, 2300, 140, 4.1, -430, [[0,'#257244'],[.4,'#1a664d'],[.65,'#0f4643'],[1,'#07282f']]));
  put(L.disc(400, '#ffd36b'), 3700, 1200, -800); put(L.disc(290, '#fdf0cf'), 13416, 1000, -800);
  put(L.cloud(1.4), 250, 1230, -700); put(L.cloud(1.1), 4130, 960, -680); put(L.cloud(1.2, '#e4f3ea'), 8300, 960, -690); put(L.cloud(1.1, '#cfe6e0'), 12350, 1080, -690);
  s.add(L.ribbon([[-300,1900,-300],[500,1300,-330],[1500,1400,-340],[2700,2400,-260],[3800,2300,-280],[4900,1250,-330],[6200,1450,-330],[7300,2350,-280],[8500,2100,-300],[9500,1300,-330],[10800,1700,-330],[11800,2350,-280],[13000,1400,-330],[14700,1500,-330]], 250));
  const word = (w, i, y, width) => put(L.puffy(g[w], width / g[w].w * 1000), P * i + P / 2 - 10, y, 480, -.16, -.2, .045);
  word('diary', 0, 705, 1250); word('photos', 1, 660, 1420); word('read it', 2, 665, 1360); word('mood', 3, 2225, 1200); word('write', 4, 700, 1290); word('places', 5, 2190, 1380); word('looks', 6, 700, 1240);
  const ipad = (m, w) => L.phone(m, { w, ipad: true });
  put(ipad(S.entryday, 1720), 1150, 2060, 0, -.1, .22, -.11); put(L.tile(icon, 540), 300, 2330, 420, .1, .35, .14);
  const pr = (n, x, y, z, w, rz, rx = 0, ry = 0) => put(L.print(F[n], w), P + x, y + 75, z, rx, ry, rz);
  pr(17, 330, 1130, 60, 560, .16, .1, -.2); pr(19, 1010, 1210, 150, 680, -.08, .05, .1); pr(13, 1720, 1180, 90, 640, .1, 0, .15); pr(6, 480, 1960, 260, 740, .08, 0, -.1); pr(25, 1290, 2110, 320, 740, -.1, -.1, -.1); pr(20, 1960, 2030, 180, 640, .14, -.1, .1);
  put(ipad(S.calatlas, 1600), 5330, 2000, -40, -.1, -.24, .09); put(L.lock(1.95), 4560, 2080, 520, .08, .42, .14);
  put(ipad(S.tonight, 1620), 7230, 330, -60, .1, .14, .04); put(L.card(S.tonight, [313, 424, 1436, 402], 1720, 92), 7220, 1290, 380, 0, -.08, -.03);
  put(L.mood(5, 300), 8150, 2430, 460, .08, -.2, -.16); put(L.mood(4, 205), 6420, 2440, 420, 0, .25, .2); put(L.mood(3, 140), 6930, 2590, 360, 0, .1, -.1); put(L.mood(2, 125), 7480, 2600, 360, 0, -.1, .1);
  put(ipad(S.composer, 1700), 9330, 2010, 0, -.1, .22, -.09); put(L.card(S.composer, [456, 716, 1154, 1290], 1230, 80), 9310, 1930, 260, -.08, .16, -.07); put(L.plus(300), 10180, 2240, 560, .1, -.35, .1);
  put(ipad(S.places, 1660), 11370, 520, -40, .08, .18, .05); put(L.pin(1.6), 12250, 900, 500, .1, -.3, -.3);
  put(ipad(S.calatlas, 1220), 12890, 1780, -20, 0, .2, .1); put(ipad(S.cal, 1220), 13940, 1780, -20, 0, -.2, -.1); put(ipad(S.calday, 1260), 13416, 2130, 330, -.06, 0, 0);
  return s;
}
