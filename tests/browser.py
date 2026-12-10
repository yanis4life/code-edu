import base64
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import urllib.request
import urllib.error

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'test-results'
OUT.mkdir(exist_ok=True)
PORT = int(os.environ.get('TEST_PORT', '8787'))
BASE = f'http://127.0.0.1:{PORT}'
DRIVER = 'http://127.0.0.1:9515'

def http(method, url, payload=None):
    data = None if payload is None else json.dumps(payload).encode()
    request = urllib.request.Request(url, data=data, method=method, headers={'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return json.loads(response.read())
    except urllib.error.HTTPError as error:
        raise RuntimeError(error.read().decode()) from None

def ready(url):
    deadline = time.monotonic() + 30
    while time.monotonic() < deadline:
        try:
            with urllib.request.urlopen(url, timeout=1):
                return
        except Exception:
            time.sleep(0.2)
    raise RuntimeError(f'Service did not start: {url}')

session = None
profile = tempfile.TemporaryDirectory(prefix='codedu-browser-')
server_log = (OUT / 'server.log').open('w')
driver_log = (OUT / 'browser.log').open('w')
server = subprocess.Popen(['node', 'tests/test-server.mjs'], cwd=ROOT, stdout=server_log, stderr=server_log)
driver = subprocess.Popen(['chromedriver', '--port=9515', '--allowed-ips=127.0.0.1'], stdout=driver_log, stderr=driver_log)
results = []
try:
    ready(BASE + '/api/v1/health')
    ready(DRIVER + '/status')
    options = {'args': ['--headless=new', '--no-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--window-size=1440,1000', '--user-data-dir=' + profile.name]}
    binary = os.environ.get('CHROME_BIN')
    if not binary:
        binary = shutil.which('chromium-browser') or shutil.which('chromium') or shutil.which('google-chrome')
    if binary:
        options['binary'] = binary
    session = http('POST', DRIVER + '/session', {'capabilities': {'alwaysMatch': {'browserName': 'chrome', 'goog:chromeOptions': options, 'goog:loggingPrefs': {'browser': 'ALL'}}}})['value']['sessionId']
    def command(method, path, payload=None):
        return http(method, DRIVER + '/session/' + session + path, payload).get('value')
    def execute(script, *args):
        return command('POST', '/execute/sync', {'script': script, 'args': list(args)})
    def wait_for(script):
        deadline = time.monotonic() + 15
        while time.monotonic() < deadline:
            if execute(script):
                return
            time.sleep(0.15)
        raise AssertionError('Browser condition timed out: ' + script)
    def visit(path):
        command('POST', '/url', {'url': BASE + path})
        wait_for('return document.readyState === "complete"')
    def screenshot(name):
        (OUT / (name + '.png')).write_bytes(base64.b64decode(command('GET', '/screenshot')))
    def size(width):
        command('POST', '/window/rect', {'width': width, 'height': 1000})
    def overflow():
        return execute('return document.documentElement.scrollWidth > innerWidth + 1')
    for width in [1440, 1024, 768, 390, 320]:
        size(width)
        visit('/')
        assert not overflow(), f'Home overflow at {width}'
        assert execute('return document.querySelector("h1").textContent.includes("Learn to code")')
        execute('document.querySelector("#demo-name").value = "Yanis"; document.querySelector("#demo-run").click()')
        assert execute('return document.querySelector("#demo-output").textContent') == 'Hello, Yanis'
        screenshot(f'home-{width}')
        results.append(f'Home at {width}px: layout and code exercise passed')
    size(1440)
    visit('/login')
    execute('document.querySelector("#login").value = "yanis4life"; document.querySelector("#password").value = "wrong"; document.querySelector("form").requestSubmit()')
    wait_for('return !document.querySelector("#error").hidden')
    assert 'Invalid credentials' in execute('return document.querySelector("#error").textContent')
    execute('document.querySelector("#password").value = "Test-password-123"; document.querySelector("form").requestSubmit()')
    wait_for('return location.pathname === "/dashboard" && !!document.querySelector("#courses-grid")')
    wait_for('return document.querySelectorAll("#stats .stat-card").length === 5')
    for width in [1440, 1024, 768, 390, 320]:
        size(width)
        assert not overflow(), f'Dashboard overflow at {width}'
        screenshot(f'dashboard-{width}')
        if width <= 900:
            execute('document.querySelector(".menu-toggle").click()')
            assert execute('return document.querySelector(".menu-toggle").getAttribute("aria-expanded")') == 'true'
            execute('document.querySelector(".sidebar-backdrop").click()')
            assert execute('return document.querySelector(".menu-toggle").getAttribute("aria-expanded")') == 'false'
        results.append(f'Dashboard at {width}px: progress, navigation and layout passed')
    for path, selector in [('/languages', '.grid-cards .card'), ('/lesson?lang=javascript', '.tabs'), ('/leaderboard', 'table'), ('/projects', '#create-project-btn'), ('/snippets', 'h1'), ('/friends', 'h1'), ('/messages', '.chat-layout'), ('/duel', 'h1'), ('/contests', 'h1'), ('/profile', 'h1')]:
        visit(path)
        wait_for(f'return !!document.querySelector({json.dumps(selector)})')
        assert not overflow(), f'Route overflow: {path}'
        assert execute('return document.querySelectorAll("main .skeleton").length') == 0, f'Stale loading state: {path}'
        results.append(f'Authenticated route {path}: rendered')
    visit('/projects')
    execute('document.querySelector("#create-project-btn").click()')
    wait_for('return !!document.querySelector("[role=dialog]")')
    execute('document.querySelector("#project-name").value = "Browser test project"; document.querySelector("#project-desc").value = "Created through the application flow"; document.querySelector(".modal .btn-primary").click()')
    wait_for('return document.querySelector("#projects-grid")?.textContent.includes("Browser test project")')
    results.append('Project creation through the form: passed')
    visit('/snippets')
    execute('document.querySelector("#create-snippet-btn").click()')
    wait_for('return !!document.querySelector("#snippet-title")')
    execute('document.querySelector("#snippet-title").value = "Browser snippet"; document.querySelector("#snippet-code").value = "console.log(42);"; document.querySelector(".modal form").requestSubmit()')
    wait_for('return !document.querySelector("[role=dialog]") && document.querySelector("#snippets-list")?.textContent.includes("Browser snippet")')
    execute('document.querySelector("#snippets-list button").click()')
    wait_for('return !!document.querySelector("#snippet-content")')
    assert 'console.log(42)' in execute('return document.querySelector("#snippet-content").textContent')
    results.append('Snippet creation and full code retrieval: passed')
    visit('/duel')
    execute('document.querySelector("#duel-create-btn").click()')
    wait_for('return !!document.querySelector("#active-duel .challenge-form")')
    execute('const form = document.querySelector("#active-duel form"); const field = form.querySelector("select,textarea"); field.value = field.tagName === "SELECT" ? "0" : "test"; form.requestSubmit()')
    wait_for('return document.querySelector("#active-duel").textContent.includes("1/5 rounds")')
    results.append('Practice duel creation and round submission: passed')
    visit('/dashboard')
    size(1440)
    execute('document.querySelector("[aria-label=\\"Toggle theme\\"]").click()')
    assert execute('return document.documentElement.dataset.theme') in ['light', 'dark']
    screenshot('dashboard-theme')
    command('POST', '/goog/cdp/execute', {'cmd': 'Emulation.setEmulatedMedia', 'params': {'features': [{'name': 'prefers-reduced-motion', 'value': 'reduce'}]}})
    visit('/')
    assert execute('return getComputedStyle(document.querySelector(".practice-window")).animationName') == 'none'
    results.append('Theme and reduced-motion checks: passed')
    logs = command('POST', '/log', {'type': 'browser'})
    unexpected = [entry for entry in logs if entry['level'] == 'SEVERE' and not any(text in entry['message'] for text in ['fonts.googleapis', 'fonts.gstatic', 'cdnjs.cloudflare', '401', '404', 'favicon'])]
    (OUT / 'console.json').write_text(json.dumps(logs, indent=2))
    assert not unexpected, json.dumps(unexpected)
    (OUT / 'browser-results.json').write_text(json.dumps({'passed': results}, indent=2))
    print(f'{len(results)} browser checks passed; screenshots in test-results.')
finally:
    if session:
        try:
            http('DELETE', DRIVER + '/session/' + session)
        except Exception:
            pass
    for process in [driver, server]:
        process.terminate()
        try:
            process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            process.kill()
    server_log.close()
    driver_log.close()
    profile.cleanup()
