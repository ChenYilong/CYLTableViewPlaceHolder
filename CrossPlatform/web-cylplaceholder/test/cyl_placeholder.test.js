// [CN] 在无界面 Chrome 里加载真实脚本和一个测试页。CHROME 指定浏览器路径。
// [EN] Loads the real script and a test page in headless Chrome. CHROME sets the browser path.
'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawn } = require('node:child_process');

// CHROME, else the usual macOS and Linux places. A CHROME that does not exist fails the run instead of skipping it.
const chrome = process.env.CHROME || ['/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/usr/bin/chromium', '/usr/bin/chromium-browser']
  .find((candidate) => fs.existsSync(candidate));
const skip = !chrome && 'no Chrome';
const script = fs.readFileSync(path.join(__dirname, '../src/cyl_placeholder.js'), 'utf8');

// Headless Chrome sometimes stays running after it has printed the page, so the printed result ends the run and the
// browser is then stopped. A page that prints no result fails: by an early exit, or by the time limit.
function printed(args) {
  return new Promise((resolve, reject) => {
    // Its own process group, so that the stop takes Chrome's child processes too.
    const child = spawn(chrome, args, { detached: true });
    let out = '';
    let errors = '';
    const finish = (settle, value) => {
      clearTimeout(limit);
      try { process.kill(-child.pid, 'SIGKILL'); } catch { /* it has exited */ }
      settle(value);
    };
    const fail = (why) => finish(reject, new Error(`the test page did not finish (${why}): ${errors}`));
    const limit = setTimeout(() => fail('time limit'), 120000);
    child.stderr.on('data', (chunk) => { errors += chunk; });
    child.stdout.on('data', (chunk) => {
      out += chunk;
      const encoded = /RESULT([A-Za-z0-9+/=]+)END</.exec(out);
      if (encoded) finish(resolve, JSON.parse(Buffer.from(encoded[1], 'base64')));
    });
    child.on('error', (error) => fail(error.message));
    child.on('close', (status) => fail(`exit ${status}`));
  });
}

// Loads the markup, then the component, then `code`, whose return value comes back from the printed page.
async function run(markup, code, flags = []) {
  const page = `<!DOCTYPE html>${markup}<pre id="out"></pre><script>${script}</script><script>
  document.getElementById('out').textContent = 'RESULT' + btoa(JSON.stringify((() => {${code}})())) + 'END';
</script>`;
  const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'cyl-web-'));
  try {
    const file = path.join(folder, 'page.html');
    fs.writeFileSync(file, page);
    return await printed(['--headless', '--disable-gpu', '--virtual-time-budget=5000', ...flags,
      `--user-data-dir=${folder}/profile`, '--dump-dom', `file://${file}`]);
  } finally {
    fs.rmSync(folder, { recursive: true, force: true, maxRetries: 5 });
  }
}

test('cyl-placeholder renders, escapes, reports the button and loads', { skip }, async () => {
  const result = await run('<cyl-placeholder heading="<b>x</b>" hint="h" button-title="Retry" image="data:,"></cyl-placeholder>', `
  const element = document.querySelector('cyl-placeholder');
  const find = (selector) => element.shadowRoot.querySelector(selector);
  const visible = (selector) => getComputedStyle(find(selector)).display !== 'none';
  let actions = 0;
  document.addEventListener('cylaction', () => { actions += 1; });
  const status = find('[role=status]');
  const result = { title: find('.title').textContent, markup: !!find('b'), alt: find('img').alt,
    buttonInStatus: !!status.querySelector('button'), idle: visible('.spinner') };
  find('button').focus();
  find('button').click();
  element.setAttribute('loading', '');
  element.setAttribute('heading', 'Loading');
  Object.assign(result, { actions, spinner: visible('.spinner'), button: visible('button'), image: visible('img'),
    busy: element.shadowRoot.querySelectorAll('[aria-busy]').length, sameStatus: find('[role=status]') === status,
    statusText: status.textContent });
  find('button').click();
  Object.assign(result, { actionsWhileLoading: actions, focused: element.shadowRoot.activeElement === find('button'),
    disabled: find('button').getAttribute('aria-disabled') });
  element.hidden = true;
  result.display = getComputedStyle(element).display;
  return result;`);
  assert.deepStrictEqual(result, {
    title: '<b>x</b>', markup: false, alt: '', buttonInStatus: false, idle: false, actions: 1, spinner: true, button: true,
    image: false, busy: 0, sameStatus: true, statusText: 'Loading', actionsWhileLoading: 1, focused: true, disabled: 'true', display: 'none'
  });
});

test('the title color follows the page color-scheme, not the OS alone', { skip }, async () => {
  const colors = (head, flags) => run(`${head}<cyl-placeholder heading="x"></cyl-placeholder>`, `
  const title = document.querySelector('cyl-placeholder').shadowRoot.querySelector('.title');
  return { dark: matchMedia('(prefers-color-scheme: dark)').matches, color: getComputedStyle(title).color };`, flags);
  // Both are forced: headless Chrome otherwise follows the machine's appearance.
  const [dark, light] = [0, 1].map((value) => [`--blink-settings=preferredColorScheme=${value}`]);
  const scheme = '<meta name="color-scheme" content="light dark">';
  assert.deepStrictEqual(await colors(scheme, light), { dark: false, color: 'rgb(0, 0, 0)' });
  assert.deepStrictEqual(await colors('', dark), { dark: true, color: 'rgb(0, 0, 0)' });
  assert.deepStrictEqual(await colors(scheme, dark), { dark: true, color: 'rgb(255, 255, 255)' });
});
