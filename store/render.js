// Builds the App Store artwork from real simulator screenshots and public-domain paintings.
// Usage: node render.js <shotsDir> <paintingsDir> <fontsDir>
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const [shots, art, fonts] = process.argv.slice(2).map(p => path.resolve(p));
const out = __dirname;
const uri = (file, type) => `data:${type};base64,${fs.readFileSync(file).toString('base64')}`;
const shot = n => uri(path.join(shots, `${n}.png`), 'image/png');
const paint = n => uri(path.join(art, n), 'image/jpeg');
const font = (pkg, name) => uri(path.join(fonts, pkg, 'package/files', name), 'font/woff2');

const css = `
@font-face{font-family:Cinzel;font-weight:700;src:url(${font('fontsource-cinzel-' + version('cinzel'), 'cinzel-latin-700-normal.woff2')})}
@font-face{font-family:Garamond;font-style:italic;src:url(${font('fontsource-eb-garamond-' + version('eb-garamond'), 'eb-garamond-latin-400-italic.woff2')})}
*{margin:0;padding:0;box-sizing:border-box}
body{overflow:hidden;background:#FBF8F1;font-family:Garamond,serif;color:#3A2C10}
.abs{position:absolute}
h1{font-family:Cinzel;font-weight:700;line-height:1.14;text-align:center;text-wrap:balance}
p{font-style:italic;text-align:center}
.phone{position:absolute;border-radius:11.5% / 5.3%;background:#14110c;
  box-shadow:0 60px 120px rgba(40,25,5,.45),0 0 0 3px #C9A24E}
.phone img{display:block;width:100%;border-radius:10% / 4.6%}
.paint{position:absolute;overflow:hidden}
.paint img{position:absolute;left:-4%;top:-4%;width:108%;height:108%;object-fit:cover}
`;
function version(name) {
  const dir = fs.readdirSync(fonts).find(d => d.startsWith(`fontsource-${name}-`) && !d.endsWith('.tgz'));
  return dir.slice(`fontsource-${name}-`.length);
}

// One painted sky and land running behind all six screenshots.
function panorama(width, height) {
  const pieces = ['full11396.jpg', 'full10497.jpg', 'full10481.jpg', 'full11325.jpg'];
  const each = width / pieces.length, blend = 560;
  return pieces.map((p, i) => {
    // Each painting starts `blend` pixels under its neighbour and fades in across that overlap.
    const left = i * each - (i ? blend : 0), w = each + (i ? blend : 0) + 2;
    const mask = i ? `-webkit-mask-image:linear-gradient(90deg,transparent,#000 ${blend}px);` : '';
    return `<div class="paint" style="left:${left}px;top:${height * 0.2}px;width:${w}px;height:${height * 0.8}px;${mask}"><img src="${paint(p)}"></div>`;
  }).join('') +
  `<div class="abs" style="inset:0;background:linear-gradient(#FBF8F1 0,#FBF8F1 ${height * 0.2}px,rgba(251,248,241,0) ${height * 0.46}px)"></div>`;
}

const phone = (name, x, y, w, tilt = 0) =>
  `<div class="phone" style="left:${x - w / 2}px;top:${y}px;width:${w}px;padding:${w * 0.022}px;transform:rotate(${tilt}deg)"><img src="${shot(name)}"></div>`;

const W = 1320, H = 2868;
const panels = [
  ['See the whole story, in order', 'Scripture timeline · flashbacks explained'],
  ['Book order, or as it happened', 'One tap untangles the record'],
  ['Walk the land', 'Full map with one-time unlock'],
  ['Read and search every verse', 'Offline · no account'],
  ['Share a verse worth keeping', 'Verse cards on luminous paintings'],
  ['Day or night, no ads', 'No subscription · no tracking'],
];

function screenshots() {
  const heads = panels.map(([h, s], i) =>
    `<div class="abs" style="left:${i * W + 90}px;top:150px;width:${W - 180}px"><h1 style="font-size:104px">${h}</h1><p style="font-size:58px;margin-top:34px;color:#5d4a1f">${s}</p></div>`).join('');
  // Phones alternate between sitting inside a panel and carrying across into the next one.
  const phones = [
    phone('timeline', 560, 700, 880, -5),
    phone('chronological', W + 100, 1180, 800, 7),
    phone('atlas', 2 * W + 600, 720, 900, -3),
    phone('place', 3 * W + 10, 1150, 800, 7),
    phone('chapter', 3 * W + 790, 760, 860, -4),
    phone('card', 4 * W + 520, 820, 880, 4),
    phone('gallery', 5 * W + 20, 1220, 780, -7),
    phone('night', 5 * W + 790, 760, 860, 4),
  ].join('');
  return panorama(6 * W, H) + phones + heads;
}

function header(w, h, safe, withPhones) {
  const cx = safe.x + safe.w / 2;
  let body = `<div class="paint" style="left:0;top:0;width:${w}px;height:${h}px"><img src="${paint('full10497.jpg')}" style="object-position:50% 58%"></div>
  <div class="abs" style="inset:0;background:radial-gradient(ellipse ${safe.w * 0.75}px ${safe.h * 0.8}px at ${cx}px ${safe.y + (withPhones ? safe.h * 0.2 : safe.h / 2)}px,rgba(251,248,241,.94),rgba(251,248,241,0))"></div>`;
  if (withPhones) {
    body += `<div class="abs" style="left:${safe.x}px;top:${safe.y}px;width:${safe.w}px"><h1 style="font-size:150px">Nephite Atlas</h1><p style="font-size:70px">Scripture maps, timeline and reader</p></div>` +
      phone('timeline', cx - 620, safe.y + 380, 430, -7) + phone('atlas', cx, safe.y + 300, 470) + phone('card', cx + 620, safe.y + 380, 430, 7);
  } else {
    body += `<div class="abs" style="left:${safe.x}px;top:${safe.y}px;width:${safe.w}px;height:${safe.h}px;display:flex;flex-direction:column;justify-content:center"><h1 style="font-size:168px">Nephite Atlas</h1><p style="font-size:74px;margin-top:20px">Walk the land. Follow the story.</p></div>`;
  }
  return body;
}

(async () => {
  const browser = await chromium.launch();
  const render = async (html, width, height, clips) => {
    const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
    await page.setContent(`<style>${css}</style><body style="width:${width}px;height:${height}px;position:relative">${html}</body>`);
    await page.evaluate(async () => { await document.fonts.ready; await Promise.all([...document.images].map(i => i.decode())); });
    for (const [file, clip] of clips) {
      const opts = { path: path.join(out, file), clip };
      if (file.endsWith('.jpg')) opts.quality = 92;
      await page.screenshot(opts);
    }
    await page.close();
  };
  await render(screenshots(), 6 * W, H, panels.map((_, i) => [`screenshots/en-US/0${i + 1}.jpg`, { x: i * W, y: 0, width: W, height: H }]));
  await render(header(3840, 1646, { x: 1097, y: 493, w: 1646, h: 661 }, false), 3840, 1646, [['art/product-page-header.png', { x: 0, y: 0, width: 3840, height: 1646 }]]);
  await render(header(3840, 2560, { x: 836, y: 765, w: 2168, h: 1030 }, true), 3840, 2560, [['art/search-results.jpg', { x: 0, y: 0, width: 3840, height: 2560 }]]);
  await browser.close();
})();
