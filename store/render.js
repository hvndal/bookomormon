// Builds every App Store picture from real simulator screenshots and the app's own paintings.
// The seven screenshots are one church nave: pointed windows, shared columns and light that runs across.
//
//   node store/render.js <shotsDir> <fontsDir> <outDir> [locale ...]
//
// shotsDir holds one folder per app language (en/, ja/, …) from the build workflow. fontsDir holds the
// unpacked fontsource-cinzel and fontsource-eb-garamond packages; Noto fonts must be installed.
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const [shotsArg, fontsArg, outArg, ...only] = process.argv.slice(2);
const shotsDir = path.resolve(shotsArg), fontsDir = path.resolve(fontsArg), out = path.resolve(outArg);
const root = __dirname, assets = path.join(root, '../app/Resources/Assets.xcassets');
const listing = JSON.parse(fs.readFileSync(path.join(root, 'listing.json')));
const pages = JSON.parse(fs.readFileSync(path.join(root, 'cpp-pages.json')));

// Store locale -> [app language folder, page language, upload-tool folder]
const LOCALES = {
  'en-US': ['en', 'en'], 'en-GB': ['en', 'en-GB'], 'en-CA': ['en', 'en-CA'], 'en-AU': ['en', 'en-AU'],
  'es-MX': ['es', 'es-MX'], 'es-ES': ['es', 'es'], 'pt-BR': ['pt-BR', 'pt-BR'], 'pt-PT': ['pt-PT', 'pt-PT'],
  'fr-FR': ['fr', 'fr'], 'fr-CA': ['fr', 'fr-CA'], 'de-DE': ['de', 'de'], it: ['it', 'it'], nl: ['nl', 'nl', 'nl-NL'],
  sv: ['sv', 'sv'], da: ['da', 'da'], no: ['nb', 'nb'], fi: ['fi', 'fi'], pl: ['pl', 'pl'], cs: ['cs', 'cs'],
  sk: ['sk', 'sk'], sl: ['sl', 'sl', 'sl-SI'], hr: ['hr', 'hr'], hu: ['hu', 'hu'], ro: ['ro', 'ro'], el: ['el', 'el'],
  ru: ['ru', 'ru'], uk: ['uk', 'uk'], tr: ['tr', 'tr'], ar: ['ar', 'ar', 'ar-SA'], hi: ['hi', 'hi'], ja: ['ja', 'ja'],
  ko: ['ko', 'ko'], 'zh-Hant': ['zh-Hant', 'zh-Hant'], 'zh-Hans': ['zh-Hans', 'zh-Hans'], id: ['id', 'id'],
  ms: ['ms', 'ms'], th: ['th', 'th'], vi: ['vi', 'vi'],
};
const CJK = { ja: 'JP', ko: 'KR', 'zh-Hant': 'TC', 'zh-Hans': 'SC' };
// Scripts the two display faces do not cover.
const NOTO = { vi: 'Noto Serif', ru: 'Noto Serif', uk: 'Noto Serif', el: 'Noto Serif', ar: 'Noto Naskh Arabic',
  hi: 'Noto Serif Devanagari', th: 'Noto Serif Thai', ja: 'Noto Serif CJK JP', ko: 'Noto Serif CJK KR',
  'zh-Hant': 'Noto Serif CJK TC', 'zh-Hans': 'Noto Serif CJK SC' };
// Words a browser would otherwise split across two lines.
const KEEP = { th: ['คณะนักร้อง', 'กลางวัน', 'ข้อพระคัมภีร์'], 'zh-Hans': ['经节'], hi: ['हिन्दी में'],
  vi: ['thánh thư', 'ca đoàn', 'chính thức'] };
function typeset(text, lang) {
  let s = text.replace(/ —/g, '\u00a0—') // a dash stays with the words before it
    .replace(/(\p{L})-(?=\p{L})/gu, '$1-\u2060'); // and a hyphenated word stays whole
  if (lang.startsWith('fr')) s = s.replace(/ ([?!:;»])/g, '\u00a0$1').replace(/« /g, '«\u00a0');
  for (const words of KEEP[lang] || []) s = s.split(words).join(`<span style="white-space:nowrap">${words}</span>`);
  return s;
}
// Cinzel draws the Croatian đ as a D with a loose bar; its ð is the correctly crossed letter.
const title = (text, lang) => typeset(NOTO[lang] ? text : text.replace(/đ/g, 'ð').replace(/Đ/g, 'Ð'), lang);

// These pages get their own first picture even where no keyword points at them.
const ALWAYS_PAGES = ['en-US', 'es-MX', 'pt-BR', 'de-DE', 'fr-FR', 'ja', 'ko'];

const uri = (file, type) => `data:${type};base64,${fs.readFileSync(file).toString('base64')}`;
const cache = new Map();
const cached = (key, make) => cache.get(key) || cache.set(key, make()).get(key);
const art = n => cached(n, () => uri(path.join(assets, `${n}.imageset/${n}.jpg`), 'image/jpeg'));
const ornament = cached('ornament', () => uri(path.join(assets, 'ornament.imageset/ornament.svg'), 'image/svg+xml'));

const LATIN = 'U+0000-00FF,U+0131,U+0152-0153,U+02C6,U+02DA,U+02DC,U+2000-206F,U+20AC,U+2122';
const LATIN_EXT = 'U+0100-02AF,U+1E00-1E9F,U+1EF2-1EFF,U+20A0-20AB,U+20AD-20CF';
function face(family, pkg, style, weight) {
  const dir = fs.readdirSync(fontsDir).find(d => d.startsWith(`fontsource-${pkg}-`) && !d.endsWith('.tgz'));
  return [['latin', LATIN], ['latin-ext', LATIN_EXT]].map(([subset, range]) => {
    const file = path.join(fontsDir, dir, 'package/files', `${pkg}-${subset}-${weight}-${style}.woff2`);
    return `@font-face{font-family:${family};font-style:${style};font-weight:${weight};unicode-range:${range};src:url(${uri(file, 'font/woff2')})}`;
  }).join('');
}
const faces = face('Cinzel', 'cinzel', 'normal', 700) + face('Garamond', 'eb-garamond', 'italic', 400);

const css = lang => {
  const noto = NOTO[lang];
  const head = noto ? `'${noto}'` : `Cinzel,'Noto Serif'`;
  const sub = noto ? `'${noto}'` : `Garamond,'Noto Serif'`;
  return `${faces}
*{margin:0;padding:0;box-sizing:border-box}
body{overflow:hidden;position:relative;background:#FBF8F1;color:#3A2C10;line-break:strict;
  word-break:${lang === 'ja' ? 'auto-phrase' : lang === 'ko' ? 'keep-all' : 'normal'}}
.abs{position:absolute}
.fit{display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center}
h1{font-family:${head};font-weight:700;line-height:${['ar', 'hi', 'th'].includes(lang) ? 1.4 : 1.16};text-wrap:balance;width:100%}
p{font-family:${sub};font-style:${noto ? 'normal' : 'italic'};text-wrap:balance;width:100%;color:#5d4a1f;line-height:1.35}
.phone{position:absolute;direction:ltr;border-radius:11.5% / 5.3%;background:#14110c;
  box-shadow:0 70px 130px rgba(40,25,5,.5),0 0 0 4px #C9A24E,0 0 0 9px #7a5a1c}
.phone img{display:block;width:100%;border-radius:10% / 4.6%}`;
};

// ---- Architecture ----------------------------------------------------------
const arch = (x0, x1, apex, spring, bottom) => {
  const mid = (x0 + x1) / 2, shoulder = apex + (x1 - x0) * 0.16;
  return `M${x0} ${bottom}L${x0} ${spring}Q${x0} ${shoulder} ${mid} ${apex}Q${x1} ${shoulder} ${x1} ${spring}L${x1} ${bottom}Z`;
};

function windowAt(i, x0, x1, apex, spring, bottom, painting, shade = 0, tracery = true) {
  const d = arch(x0, x1, apex, spring, bottom), w = x1 - x0, mid = (x0 + x1) / 2;
  const sub = apex + w * 0.34, ring = apex + w * 0.23, r = w * 0.085;
  return `<clipPath id="w${i}"><path d="${d}"/></clipPath>
  <path d="${d}" fill="none" stroke="#9c7a31" stroke-width="86"/>
  <path d="${d}" fill="none" stroke="#EFE3C6" stroke-width="70"/>
  <path d="${d}" fill="none" stroke="#B8933F" stroke-width="30"/>
  <image href="${art(painting)}" x="${x0}" y="${apex}" width="${w}" height="${bottom - apex}" preserveAspectRatio="xMidYMid slice" clip-path="url(#w${i})"/>
  <g clip-path="url(#w${i})">
    <rect x="${x0}" y="${apex}" width="${w}" height="${bottom - apex}" fill="#0E1424" opacity="${shade}"/>
    <g fill="none" stroke="#F8F0DC" stroke-width="11" opacity=".9"${tracery ? '' : ' display="none"'}>
      <path d="${arch(x0, mid, sub, spring + 60, spring + 60)}"/><path d="${arch(mid, x1, sub, spring + 60, spring + 60)}"/>
      <circle cx="${mid}" cy="${ring}" r="${r}"/>
      ${[0, 1, 2, 3].map(k => `<circle cx="${mid + Math.cos(k * Math.PI / 2) * r * 0.48}" cy="${ring + Math.sin(k * Math.PI / 2) * r * 0.48}" r="${r * 0.4}" stroke-width="7"/>`).join('')}
    </g>
  </g>
  <path d="${d}" fill="none" stroke="#C9A24E" stroke-width="9"/>`;
}

function column(x, top, bottom, width) {
  const h = width / 2;
  return `<rect x="${x - h}" y="${top}" width="${width}" height="${bottom - top}" fill="url(#shaft)"/>
  ${[-0.24, -0.08, 0.08, 0.24].map(f => `<rect x="${x + f * width - 4}" y="${top + 60}" width="8" height="${bottom - top - 120}" fill="#b39a63" opacity=".38"/>`).join('')}
  <path d="M${x - h - 34} ${top}h${width + 68}l-34 70h-${width}z" fill="#EADBB6"/>
  <rect x="${x - h - 40}" y="${top - 26}" width="${width + 80}" height="28" fill="#B8933F"/>
  <rect x="${x - h - 30}" y="${bottom - 70}" width="${width + 60}" height="70" fill="#DCC99B"/>
  <rect x="${x - h - 30}" y="${bottom - 70}" width="${width + 60}" height="10" fill="#B8933F"/>`;
}

const rosette = (x, y, r) => `<g stroke="#B8933F" stroke-width="5" fill="none"><circle cx="${x}" cy="${y}" r="${r}"/>
  ${Array.from({ length: 8 }, (_, k) => `<ellipse cx="${x}" cy="${y - r * 0.52}" rx="${r * 0.2}" ry="${r * 0.44}" transform="rotate(${k * 45} ${x} ${y})"/>`).join('')}</g>`;

function nave(width, height, { bay, apex, spring, floor, paintings, shades = [], inset = 112, tracery = true }) {
  const count = paintings.length;
  let s = `<svg class="abs" style="left:0;top:0;direction:ltr" width="${width}" height="${height}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="wall" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FCF9F2"/><stop offset=".6" stop-color="#F3EBD8"/><stop offset="1" stop-color="#E5D6B2"/></linearGradient>
    <linearGradient id="shaft" x1="0" x2="1"><stop offset="0" stop-color="#BFA974"/><stop offset=".45" stop-color="#FAF3E1"/><stop offset="1" stop-color="#C7B07C"/></linearGradient>
    <linearGradient id="floor" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#DCC99B"/><stop offset="1" stop-color="#A98C54"/></linearGradient>
    <linearGradient id="ray" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFE7A8" stop-opacity=".55"/><stop offset="1" stop-color="#FFE7A8" stop-opacity="0"/></linearGradient>
  </defs>
  <rect width="${width}" height="${height}" fill="url(#wall)"/>`;
  // Dressed stone.
  for (let y = spring - 400, row = 0; y < floor; y += 132, row++) {
    s += `<path d="M0 ${y}H${width}" stroke="#D8C69A" stroke-width="3" opacity=".45"/>`;
    for (let x = (row % 2) * 150; x < width; x += 300) s += `<path d="M${x} ${y}v132" stroke="#D8C69A" stroke-width="3" opacity=".35"/>`;
  }
  for (let i = 0; i < count; i++) {
    s += windowAt(i, i * bay + inset, (i + 1) * bay - inset, apex, spring, floor, paintings[i], shades[i] || 0, tracery);
  }
  // Floor tiles running toward each window.
  s += `<rect y="${floor}" width="${width}" height="${height - floor}" fill="url(#floor)"/>`;
  for (let i = 0; i < count; i++) {
    const mid = (i + 0.5) * bay;
    s += `<clipPath id="f${i}"><rect x="${i * bay}" y="${floor}" width="${bay}" height="${height - floor}"/></clipPath><g clip-path="url(#f${i})" stroke="#F4EBD2" stroke-width="4" opacity=".6">`;
    for (let k = -6; k <= 6; k++) s += `<path d="M${mid + k * bay / 12} ${floor}L${mid + k * bay / 6.4} ${height}"/>`;
    s += '</g>';
  }
  [22, 70, 148, 260].forEach(dy => { s += `<path d="M0 ${floor + dy}H${width}" stroke="#F4EBD2" stroke-width="4" opacity=".6"/>`; });
  for (let i = 0; i <= count; i++) {
    s += column(i * bay, spring, floor + 60, 150) + rosette(i * bay, spring - 250, 78);
  }
  // Morning light across the whole nave.
  for (let x = -600; x < width; x += bay * 1.35) {
    s += `<path d="M${x} 0h240l${height * 0.75} ${height}h-520z" fill="url(#ray)" style="mix-blend-mode:soft-light"/>`;
  }
  return s + '</svg>';
}

// ---- Layout ----------------------------------------------------------------
const W = 1320, H = 2868;
const PAINTING = { timeline: 'dawn', chronological: 'voyage', atlas: 'valley', place: 'painting05', player: 'hall',
  chapter: 'desk', card: 'tree', story: 'tree', widget: 'dawn', gallery: 'painting00', library: 'hall', search: 'plates',
  night: 'sea', 'event-dream': 'tree', 'event-ship': 'voyage', 'event-liberty': 'painting01', 'event-benjamin': 'painting05' };

const shot = (folder, name) => cached(`${folder}/${name}`, () => uri(path.join(shotsDir, folder, `${name}.png`), 'image/png'));
const phone = (folder, name, x, y, w, tilt = 0) =>
  `<div class="phone" style="left:${x - w / 2}px;top:${y}px;width:${w}px;padding:${w * 0.02}px;transform:rotate(${tilt}deg)"><img src="${shot(folder, name)}"></div>`;
const heading = (left, caption, lang) =>
  `<div class="fit abs" data-fit style="left:${left + 80}px;top:80px;width:${W - 160}px;height:500px">
     <h1 style="font-size:124px">${title(caption.headline, lang)}</h1><p style="font-size:60px;margin-top:26px">${typeset(caption.sub, lang)}</p>
   </div><img class="abs" src="${ornament}" style="left:${left + W / 2 - 230}px;top:566px;width:460px">`;

// [screen, slide, x within the slide, y, width, tilt]
const PHONES = [
  ['timeline', 0, 620, 1090, 810, -3], ['chronological', 1, 700, 1090, 810, 3],
  ['place', 2, 1010, 1390, 560, 6], ['atlas', 2, 550, 1070, 810, -3],
  ['chapter', 3, 300, 1370, 590, -7], ['player', 3, 800, 1070, 790, 3],
  ['card', 4, 660, 1070, 830, 0],
  ['gallery', 5, 1150, 1420, 600, 6], ['library', 5, 560, 1070, 790, -3],
  ['night', 6, 750, 1070, 800, 3],
];
const SLIDES = ['dawn', 'voyage', 'valley', 'hall', 'tree', 'painting05', 'sea'];
const SHADES = [0, 0, 0, 0, 0, 0, 0.55];

// In right-to-left languages the store shows the first picture on the right, so the nave is mirrored.
const column_ = (slide, rtl) => rtl ? 6 - slide : slide;

function screenshots(folder, copy, rtl, lang) {
  const order = rtl ? [...SLIDES].reverse() : SLIDES, shades = rtl ? [...SHADES].reverse() : SHADES;
  const back = nave(7 * W, H, { bay: W, apex: 660, spring: 1220, floor: 2590, paintings: order, shades });
  const phones = PHONES.map(([name, slide, x, y, w, tilt]) =>
    phone(folder, name, column_(slide, rtl) * W + (rtl ? W - x : x), y, w, rtl ? -tilt : tilt)).join('');
  const heads = copy.captions.map((c, i) => heading(column_(i, rtl) * W, c, lang)).join('');
  return back + phones + heads;
}

// The first picture of a custom product page. It uses the same columns, so it joins any other slide.
function hero(folder, page, text, lang) {
  const shade = page.screen === 'night' ? 0.55 : 0;
  return nave(W, H, { bay: W, apex: 660, spring: 1220, floor: 2590, paintings: [PAINTING[page.screen]], shades: [shade] }) +
    phone(folder, page.screen, W / 2, 1070, 830) + heading(0, text, lang);
}

// Wide pictures without words, so one file serves every language.
const header = (w, h) => nave(w, h, { bay: w / 5, apex: 170, spring: 640, floor: 1450, inset: 100,
  paintings: ['voyage', 'dawn', 'tree', 'hall', 'plates'] });
const universal = (w, h) => nave(w, h, { bay: w / 5, apex: 500, spring: 1250, floor: 2560, inset: 130,
  paintings: ['voyage', 'dawn', 'tree', 'hall', 'plates'] });

// Where the line under the search picture promises narration, the third phone shows the player.
const HEARD = ['en-US', 'en-GB', 'es-ES', 'pt-PT', 'fr-FR', 'hu', 'ro', 'el', 'tr', 'id', 'ms', 'th'];

function search(folder, copy, lang) {
  const w = 3840, h = 2560;
  return nave(w, h, { bay: w / 3, apex: 120, spring: 760, floor: 2300, paintings: ['voyage', 'dawn', 'tree'] }) +
    `<div class="abs" style="left:950px;top:760px;width:1940px;height:420px;background:radial-gradient(closest-side,rgba(251,248,241,.97) 55%,rgba(251,248,241,0))"></div>` +
    `<div class="fit abs" data-fit style="left:1100px;top:780px;width:1640px;height:390px">
       <h1 style="font-size:160px">${title(copy.searchTitle, lang)}</h1><p style="font-size:78px;margin-top:18px">${typeset(copy.searchLine, lang)}</p></div>` +
    phone(folder, 'timeline', 1300, 1330, 520, -6) + phone(folder, 'atlas', 1920, 1220, 560) + phone(folder, HEARD.includes(copy.locale) ? 'player' : 'card', 2540, 1330, 520, 6);
}

// Square pictures for purchases featured on the store page. No words, no screenshots.
const casserole = `<g transform="translate(512 560) scale(.85)" stroke="#7a5a1c" stroke-width="14" stroke-linejoin="round">
  ${[-110, 0, 110].map(x => `<path d="M${x} -228c-20 -20 20 -34 0 -56" fill="none" stroke="#FFF6DC" stroke-linecap="round" stroke-width="16"/>`).join('')}
  <path d="M-250 -60h500c0 130-60 190-250 190s-250-60-250-190z" fill="#C9A24E"/>
  <path d="M-250 -40h-70a36 36 0 0 0 0 72h84M250 -40h70a36 36 0 0 1 0 72h-84" fill="none"/>
  <path d="M-285 -60c0-66 128-116 285-116s285 50 285 116z" fill="#EBD494"/>
  <circle cy="-196" r="30" fill="#C9A24E"/></g>`;
function promo(painting, extra = '') {
  // A drawing in the window replaces its stonework, which would otherwise run into it.
  return nave(1024, 1024, { bay: 1024, apex: 90, spring: 430, floor: 880, inset: 150, paintings: [painting], tracery: !extra }) +
    (extra ? `<svg class="abs" style="left:0;top:0" width="1024" height="1024">${extra}</svg>` : '');
}
const PROMOS = { 'unlock.full': promo('plates'), 'tip.casserole': promo('dawn', casserole),
  'supporter.ward': promo('hall'), 'supporter.stake': promo('tree') };

// ---- Rendering -------------------------------------------------------------
(async () => {
  const browser = await chromium.launch();
  const render = async (label, lang, html, width, height, clips) => {
    const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
    await page.setContent(`<!doctype html><html lang="${lang}" dir="${lang === 'ar' ? 'rtl' : 'ltr'}"><style>${css(lang)}</style><body style="width:${width}px;height:${height}px">${html}</body></html>`);
    // A missing font would be replaced silently, with boxes where the letters should be.
    if (NOTO[lang]) {
      const installed = await page.evaluate(async name => {
        try { await new FontFace('probe', `local('${name}')`).load(); return true; } catch { return false; }
      }, `${NOTO[lang]} Bold`);
      if (!installed) throw new Error(`font not installed: ${NOTO[lang]}`);
    }
    const overflowing = await page.evaluate(async () => {
      await document.fonts.ready;
      await Promise.all([...document.images].map(i => i.decode()));
      const failed = [];
      // Shrink long translations until they fit their box.
      for (const box of document.querySelectorAll('[data-fit]')) {
        const [h1, p] = box.children;
        const over = () => box.scrollHeight > box.clientHeight || h1.scrollWidth > h1.clientWidth ||
          h1.offsetHeight > parseFloat(getComputedStyle(h1).lineHeight) * 2.4;
        while (over() && parseFloat(h1.style.fontSize) > 56) {
          h1.style.fontSize = parseFloat(h1.style.fontSize) - 3 + 'px';
          p.style.fontSize = Math.max(38, parseFloat(p.style.fontSize) - 1.5) + 'px';
        }
        if (over()) failed.push(h1.textContent);
      }
      return failed;
    });
    for (const text of overflowing) {
      console.error(`::error::caption does not fit (${label}): ${text}`);
      process.exitCode = 1;
    }
    for (const [file, clip] of clips) {
      const target = path.join(out, file);
      fs.mkdirSync(path.dirname(target), { recursive: true });
      await page.screenshot({ path: target, clip, ...(file.endsWith('.jpg') ? { quality: 82 } : {}) });
    }
    await page.close();
  };
  const full = (width, height) => ({ x: 0, y: 0, width, height });
  const write = (file, text) => {
    const target = path.join(out, file);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    fs.writeFileSync(target, text + '\n');
  };

  if (!only.length) {
    await render('header', 'en', header(3840, 1646), 3840, 1646, [['product-page-header.png', full(3840, 1646)]]);
    await render('universal', 'en', universal(5244, 2950), 5244, 2950, [['universal-asset.png', full(5244, 2950)]]);
    for (const [id, html] of Object.entries(PROMOS)) {
      await render(id, 'en', html, 1024, 1024, [[`in-app-purchases/promo-${id}.jpg`, full(1024, 1024)]]);
    }
    for (const name of ['paywall', 'tipjar']) {
      fs.mkdirSync(path.join(out, 'in-app-purchases'), { recursive: true });
      fs.copyFileSync(path.join(shotsDir, 'en', `${name}.png`), path.join(out, `in-app-purchases/review-${name}.png`));
    }
  }

  const pageNotes = Object.fromEntries(pages.map(p => [p.id, []]));
  for (const copy of listing) {
    const [folder, lang, upload = copy.locale] = LOCALES[copy.locale] || [];
    if (!folder || (only.length && !only.includes(copy.locale))) continue;
    const rtl = lang === 'ar';

    const meta = { name: copy.name, subtitle: copy.subtitle, keywords: copy.keywords, promotional_text: copy.promo, description: copy.description };
    for (const [file, text] of Object.entries(meta)) write(`fastlane/metadata/${upload}/${file}.txt`, text);

    await render(copy.locale, lang, screenshots(folder, copy, rtl, lang), 7 * W, H,
      copy.captions.map((_, i) => [`fastlane/screenshots/${upload}/0${i + 1}.jpg`, { x: column_(i, rtl) * W, y: 0, width: W, height: H }]));
    await render(copy.locale, lang, search(folder, copy, lang), 3840, 2560, [[`search-results/${copy.locale}.jpg`, full(3840, 2560)]]);

    for (const page of pages) {
      const text = copy.pages && copy.pages[page.id];
      if (!text) continue;
      const keywords = text.keywords || [];
      const own = keywords.length || ALWAYS_PAGES.includes(copy.locale);
      if (own) {
        await render(`${page.id}/${copy.locale}`, lang, hero(folder, page, text, lang), W, H,
          [[`custom-pages/${page.id}/${copy.locale}.jpg`, full(W, H)]]);
      }
      pageNotes[page.id].push(`| ${copy.locale} | ${keywords.join(', ')} | ${text.headline} | ${text.sub} | ${text.promo} | ${own ? 'own' : 'default set'} |`);
    }
    console.log(copy.locale, 'done');
  }

  // One sheet to follow while creating the pages in App Store Connect.
  const doc = ['# Custom product pages', '',
    'For each page: create it in App Store Connect, add the listed languages, paste the promotional text, select the keywords,',
    'add the link, and upload `<page>/<locale>.jpg` as the first screenshot followed by that language\'s standard screenshots.', ''];
  for (const page of pages) {
    const replaced = { timeline: 1, chronological: 2, atlas: 3, place: 3, player: 4, chapter: 4, card: 5, story: 5, gallery: 6, library: 6, night: 7 }[page.screen];
    const rest = [1, 2, 3, 4, 5, 6, 7].filter(n => n !== replaced).map(n => `0${n}`).join(', ');
    doc.push(`## ${page.name} (\`${page.id}\`)`, '', `Link: \`${page.link}\`. After its first screenshot add: ${rest}.`, '',
      '| Locale | Keywords | Headline | Small line | Promotional text | First screenshot |', '|---|---|---|---|---|---|',
      ...pageNotes[page.id], '');
  }
  if (!only.length) write('custom-pages/pages.md', doc.join('\n'));
  await browser.close();
})();
