import { chromium } from 'playwright-chromium';
const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: 980, height: 552 } });
for (const n of [14, 15]) {
  await p.goto(`http://localhost:3030/${n}`); await p.waitForTimeout(2500);
  await p.screenshot({ path: `/tmp/claude-1000/s/772139185324/scratchpad/s${n}.png` });
}
await b.close();
