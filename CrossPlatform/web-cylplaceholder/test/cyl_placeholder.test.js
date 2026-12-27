// [CN] 在无界面 Chrome 里加载真实脚本和一个测试页。CHROME 指定浏览器路径。
// [EN] Loads the real script and a test page in headless Chrome. CHROME sets the browser path.
'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const chrome = process.env.CHROME || '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

test('cyl-placeholder renders, escapes, reports the button and loads', { skip: !fs.existsSync(chrome) && 'no Chrome' }, () => {
  const script = fs.readFileSync(path.join(__dirname, '../src/cyl_placeholder.js'), 'utf8');
  const page = `<!DOCTYPE html><cyl-placeholder heading="<b>x</b>" hint="h" button-title="Retry" image="data:,"></cyl-placeholder>
<pre id="out"></pre><script>${script}</script><script>
  const element = document.querySelector('cyl-placeholder');
  const find = (selector) => element.shadowRoot.querySelector(selector);
  let actions = 0;
  document.addEventListener('cylaction', () => { actions += 1; });
  const result = { title: find('.title').textContent, markup: !!find('b'), alt: find('img').alt };
  find('button').click();
  element.setAttribute('loading', '');
  Object.assign(result, { actions, spinner: !!find('.spinner'), button: !!find('button'),
    busy: find('.stack').getAttribute('aria-busy') });
  element.hidden = true;
  result.display = getComputedStyle(element).display;
  document.getElementById('out').textContent = 'RESULT' + btoa(JSON.stringify(result)) + 'END';
</script>`;
  const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'cyl-web-'));
  try {
    const file = path.join(folder, 'page.html');
    fs.writeFileSync(file, page);
    // Headless Chrome can exit non-zero after it has printed the page, so the printed result decides.
    const dom = spawnSync(chrome, ['--headless', '--disable-gpu', `--user-data-dir=${folder}/profile`, '--dump-dom',
      `file://${file}`], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], timeout: 60000 }).stdout;
    const encoded = /RESULT([A-Za-z0-9+/=]+)END</.exec(dom);
    assert.ok(encoded, 'the test page did not finish');
    assert.deepStrictEqual(JSON.parse(Buffer.from(encoded[1], 'base64')), {
      title: '<b>x</b>', markup: false, alt: '', actions: 1, spinner: true, button: false, busy: 'true', display: 'none'
    });
  } finally {
    fs.rmSync(folder, { recursive: true, force: true });
  }
});
