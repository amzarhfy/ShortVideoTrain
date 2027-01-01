// Draws each facial expression as a transparent PNG. Run: node src/blender/faces.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import puppeteer from 'puppeteer';

const OUT = path.join(path.dirname(fileURLToPath(import.meta.url)), 'faces');
const INK = '#1d1311';
const line = (d, w = 15) => `<path d="${d}" fill="none" stroke="${INK}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const eye = (x, y, rx = 29, ry = 48) =>
  `<ellipse cx="${x}" cy="${y}" rx="${rx}" ry="${ry}" fill="${INK}"/><ellipse cx="${x + 9}" cy="${y - 20}" rx="9" ry="12" fill="#fff"/>`;
const eyes = (...a) => eye(390, 500, ...a) + eye(634, 500, ...a);
const lashes = line('M352 470 L330 452', 9) + line('M672 470 L694 452', 9);
const blush = `<g fill="#ee7f6b" opacity=".38"><ellipse cx="300" cy="610" rx="58" ry="28"/><ellipse cx="724" cy="610" rx="58" ry="28"/></g>`;
const freckles = `<g fill="#a8643f" opacity=".7">${[[276, 590], [306, 606], [336, 588], [688, 588], [718, 606], [748, 590]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="7"/>`).join('')}</g>`;
const teeth = (d) => `<path d="${d}" fill="#fff" stroke="${INK}" stroke-width="13" stroke-linejoin="round"/>`;

const moods = {
  flat: eyes() + line('M345 405 Q390 388 436 402', 13) + line('M588 402 Q634 388 679 405', 13) + line('M452 680 Q512 690 572 676'),
  worried: eyes() + line('M340 412 Q385 378 434 372', 13) + line('M590 372 Q639 378 684 412', 13) + line('M446 700 Q512 655 578 700'),
  happy: eyes() + line('M345 396 Q390 364 436 388', 13) + line('M588 388 Q634 364 679 396', 13) + line('M420 655 Q512 745 604 655'),
  grin: eyes() + line('M345 396 Q390 364 436 388', 13) + line('M588 388 Q634 364 679 396', 13) +
    teeth('M400 640 Q512 660 624 640 Q606 765 512 765 Q418 765 400 640 Z') + line('M410 695 Q512 712 614 695', 8),
  shock: eyes(33, 56) + line('M340 372 Q390 340 436 362', 13) + line('M588 362 Q634 340 684 372', 13) +
    `<ellipse cx="512" cy="705" rx="42" ry="56" fill="${INK}"/><ellipse cx="512" cy="738" rx="25" ry="18" fill="#d9534f"/>`,
  sleepy: line('M340 505 Q390 535 440 505') + line('M584 505 Q634 535 684 505') +
    line('M345 420 Q390 400 436 412', 13) + line('M588 412 Q634 400 679 420', 13) + line('M450 668 Q512 712 574 668'),
};

fs.mkdirSync(OUT, { recursive: true });
const browser = await puppeteer.launch();
const page = await browser.newPage();
await page.setViewport({ width: 1024, height: 1024 });
for (const [name, art] of Object.entries(moods)) {
  for (const [prefix, extra] of [['', blush], ['juno_', blush + freckles + (name === 'sleepy' ? '' : lashes)]]) {
    await page.setContent(`<body style="margin:0"><svg width="1024" height="1024" xmlns="http://www.w3.org/2000/svg">${extra}${art}</svg>`);
    await page.screenshot({ path: path.join(OUT, `${prefix}${name}.png`), omitBackground: true });
  }
}
await browser.close();
console.log(fs.readdirSync(OUT).length, 'faces');
