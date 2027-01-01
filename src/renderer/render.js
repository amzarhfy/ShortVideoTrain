// Headless renderer: loads render.html in Puppeteer, renders each scene, saves PNGs.
// Usage: node src/renderer/render.js <script.json> <outdir>
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import puppeteer from 'puppeteer';

const here = dirname(fileURLToPath(import.meta.url));
const scriptPath = process.argv[2];
const outDir = process.argv[3] || 'output/frames';

if (!scriptPath) {
  console.error('Usage: node src/renderer/render.js <script.json> <outdir>');
  process.exit(1);
}

const script = JSON.parse(readFileSync(resolve(process.cwd(), scriptPath), 'utf8'));
mkdirSync(resolve(process.cwd(), outDir), { recursive: true });

const browser = await puppeteer.launch({
  headless: true,
  args: ['--use-gl=angle', '--enable-webgl', '--no-sandbox', '--disable-dev-shm-usage'],
});
const page = await browser.newPage();
await page.setViewport({ width: 1080, height: 1920 });
await page.goto('file://' + resolve(here, 'render.html'), { waitUntil: 'networkidle0' });
await page.waitForFunction('window.__ready === true');

// Render each unique scene once, then map to per-shot frames
const sceneNames = [...new Set(script.shots.map((s) => s.scene))];
const sceneImages = {};
for (const name of sceneNames) {
  const dataUrl = await page.evaluate((n) => window.renderShot(n), name);
  sceneImages[name] = Buffer.from(dataUrl.split(',')[1], 'base64');
  console.log(`rendered scene: ${name}`);
}

for (let i = 0; i < script.shots.length; i++) {
  const shot = script.shots[i];
  const buf = sceneImages[shot.scene];
  const file = resolve(process.cwd(), outDir, `shot_${String(i).padStart(3, '0')}.png`);
  writeFileSync(file, buf);
}

await browser.close();
console.log(`wrote ${script.shots.length} frames to ${outDir}`);
