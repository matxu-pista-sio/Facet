// Full-page screenshot of an SSR page at device scale 1.
// usage: node shot.cjs <page.html> <light|dark> <out.png> [width=1200]
const puppeteer = require('puppeteer-core');

const CHROME = process.env.CHROME || '/opt/google/chrome/chrome';

(async () => {
  const [file, hash, out, width = '1200'] = process.argv.slice(2);
  const browser = await puppeteer.launch({
    executablePath: CHROME, headless: 'new',
    args: ['--force-device-scale-factor=1', '--hide-scrollbars', '--font-render-hinting=none',
      // headless reports (hover:none) and (pointer:none); antd gates some hover styles (and hides the
      // Select clear icon / Splitter collapse bar) on these, so emulate a desktop mouse
      '--blink-settings=primaryHoverType=2,availableHoverTypes=2,primaryPointerType=4,availablePointerTypes=4'],
  });
  const page = await browser.newPage();
  page.on('console', (m) => console.log('console:', m.type(), m.text()));
  page.on('pageerror', (e) => console.log('pageerror:', e.message));
  // one tall viewport up front: a second setViewport() resets the emulated hover/pointer media features
  await page.setViewport({ width: +width, height: 10000, deviceScaleFactor: 1 });
  await page.goto('file://' + file + (hash ? '#' + hash : ''), { waitUntil: 'load' });
  await page.evaluate(() => document.fonts.ready);
  await new Promise((r) => setTimeout(r, 1500)); // let forced-state transitions (max 0.3s) settle
  const h = await page.evaluate(() => Math.ceil(Math.max(...[...document.querySelectorAll('.page')].map((e) => e.getBoundingClientRect().bottom))));
  await page.screenshot({ path: out, clip: { x: 0, y: 0, width: +width, height: h } });
  console.log(out, `${width}x${h}`);
  await browser.close();
})();
