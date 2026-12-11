import base64
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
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

def http(method, url, payload=None, timeout=30):
    data = None if payload is None else json.dumps(payload).encode()
    request = urllib.request.Request(url, data=data, method=method, headers={'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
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
server = subprocess.Popen([sys.executable, 'tests/python_browser_server.py'], cwd=ROOT, stdout=server_log, stderr=server_log)
driver = subprocess.Popen([os.environ.get('CHROMEDRIVER_BIN', 'chromedriver'), '--port=9515', '--allowed-ips=127.0.0.1'], stdout=driver_log, stderr=driver_log)
results = []
try:
    ready(BASE + '/api/v1/health')
    ready(DRIVER + '/status')
    options = {'args': ['--headless=new', '--no-sandbox', '--disable-dev-shm-usage', '--disable-gpu', '--disable-background-networking', '--disable-extensions', '--disable-default-apps', '--no-first-run', '--window-size=1440,1000', '--user-data-dir=' + profile.name]}
    options['prefs'] = {'download.default_directory': profile.name, 'download.prompt_for_download': False}
    binary = os.environ.get('CHROME_BIN')
    if not binary:
        binary = shutil.which('chromium-browser') or shutil.which('chromium') or shutil.which('google-chrome')
    if binary:
        options['binary'] = binary
    session = http('POST', DRIVER + '/session', {'capabilities': {'alwaysMatch': {'browserName': 'chrome', 'goog:chromeOptions': options, 'goog:loggingPrefs': {'browser': 'ALL'}}}}, timeout=120)['value']['sessionId']
    def command(method, path, payload=None):
        return http(method, DRIVER + '/session/' + session + path, payload).get('value')
    def execute(script, *args):
        return command('POST', '/execute/sync', {'script': script, 'args': list(args)})
    def type_text(text):
        actions = []
        for char in text:
            actions.extend([{'type': 'keyDown', 'value': char}, {'type': 'keyUp', 'value': char}])
        command('POST', '/actions', {'actions': [{'type': 'key', 'id': 'keyboard', 'actions': actions}]})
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
    for path, selector in [('/languages', '.grid-cards .card'), ('/lesson?lang=javascript', '.tabs'), ('/leaderboard', 'table'), ('/projects', '#create-project-btn'), ('/snippets', 'h1'), ('/friends', 'h1'), ('/messages', '.chat-layout'), ('/duel', 'h1'), ('/contests', 'h1'), ('/profile', 'h1'), ('/admin', '.similarity-tool-form')]:
        visit(path)
        wait_for(f'return !!document.querySelector({json.dumps(selector)})')
        assert not overflow(), f'Route overflow: {path}'
        assert execute('return document.querySelectorAll("main .skeleton").length') == 0, f'Stale loading state: {path}'
        results.append(f'Authenticated route {path}: rendered')
    visit('/admin')
    execute('document.querySelector("#similarity-challenge-id").value = "1"; document.querySelector(".similarity-tool-form").requestSubmit()')
    wait_for('return document.querySelector(".similarity-status").textContent.includes("fewer than two successful")')
    results.append('Admin GPU similarity tool: empty state and challenge request passed')
    size(1440)
    visit('/lesson?lang=javascript')
    wait_for('return !!document.querySelector(".option-row")')
    execute('document.querySelectorAll(".lesson-layout .tabs .tab-btn")[2].click(); document.querySelector(".option-row").click(); document.querySelector("#submit-btn").click()')
    wait_for('return !!document.querySelector("#result-box .result-pass a")')
    execute('document.querySelector("#result-box .result-pass a").click()')
    wait_for('return !!document.querySelector("#challenge-editor textarea")')
    execute('document.querySelectorAll(".lesson-layout .tabs .tab-btn")[2].click()')
    assert execute('return document.querySelectorAll(".tab-pane.active").length') == 1
    assert execute('return document.activeElement.value.slice(document.activeElement.selectionStart, document.activeElement.selectionEnd)') == '___'
    element = command('POST', '/element', {'using': 'css selector', 'value': '#challenge-editor textarea'})['element-6066-11e4-a52e-4f735466cecf']
    type_text('Ada')
    typed = execute('return document.querySelector(".editor-input").value')
    assert typed == 'let name = "Ada";\nconsole.log(name);', repr(typed)
    assert execute('const a=getComputedStyle(document.querySelector(".editor-input")),b=getComputedStyle(document.querySelector(".editor-highlight code"));return a.fontSize===b.fontSize && a.lineHeight===b.lineHeight')
    execute('document.querySelector("#submit-btn").click()')
    wait_for('return !!document.querySelector("#result-box .result-pass")')
    results.append('JavaScript level 2: real keyboard input replaces the blank and passes')
    for width in [390, 320]:
        size(width)
        assert not overflow(), f'Lesson overflow at {width}'
        execute('document.querySelector(".editor-input").value = "___ + ___"; document.querySelector("#next-blank").click()')
        type_text('1')
        execute('document.querySelector("#next-blank").click()')
        type_text('2')
        assert execute('return document.querySelector(".editor-input").value') == '1 + 2'
        screenshot(f'lesson-edit-{width}')
        results.append(f'Lesson blank navigation and typing at {width}px: passed')
    size(1440)
    visit('/ai')
    wait_for('return !!document.querySelector("#ai-message") && document.querySelector("#ai-balance").textContent.includes("240 coins")')
    execute('document.querySelector("#ai-message").value = "Explain console.log"; document.querySelector(".tutor-composer").requestSubmit()')
    wait_for('return document.querySelectorAll(".tutor-turn").length === 2')
    assert '230 coins' in execute('return document.querySelector("#ai-balance").textContent')
    for width in [1440, 390, 320]:
        size(width)
        assert not overflow(), f'AI overflow at {width}'
        screenshot(f'ai-{width}')
    results.append('AI tutor: message, response, coin charge and responsive conversation passed')
    visit('/lesson?lang=python')
    wait_for('return !!document.querySelector(".option-row")')
    execute('document.querySelectorAll(".lesson-layout .tabs .tab-btn")[2].click(); document.querySelector(".option-row").click(); document.querySelector("#submit-btn").click()')
    wait_for('return !!document.querySelector("#result-box .result-pass")')
    visit('/shop')
    wait_for('return document.querySelectorAll(".shop-item").length === 34')
    execute('document.querySelector("[data-item=accent-amber] button").click()')
    wait_for('return document.documentElement.dataset.accent === "amber"')
    assert '210 coins' in execute('return document.querySelector("#shop-balance").textContent')
    for width in [1440, 390, 320]:
        size(width)
        assert not overflow(), f'Shop overflow at {width}'
        screenshot(f'shop-{width}')
    execute('document.querySelector("[data-filter=reference]").click(); document.querySelector("#shop-search").value = "JavaScript"; document.querySelector("#shop-search").dispatchEvent(new Event("input"))')
    assert execute('return document.querySelectorAll(".shop-item").length') == 1
    execute('document.querySelector("[data-item=javascript-reference] button").click()')
    wait_for('return document.querySelector("[data-item=javascript-reference] button").textContent === "Download guide"')
    execute('document.querySelector("[data-item=javascript-reference] button").click()')
    wait_for('return document.querySelector("#shop-status").textContent.includes("downloaded")')
    deadline = time.monotonic() + 10
    while not (Path(profile.name) / 'javascript-reference.md').exists() and time.monotonic() < deadline:
        time.sleep(.15)
    assert (Path(profile.name) / 'javascript-reference.md').read_text().startswith('# JavaScript reference pack')
    results.append('Shop filters, resource purchase and real Markdown download: passed')
    execute('document.querySelector("#shop-search").value = ""; document.querySelector("#shop-search").dispatchEvent(new Event("input")); document.querySelector("[data-filter=tools]").click()')
    for tool in ['notebook', 'flashcards', 'timer']:
        execute(f'document.querySelector("[data-item=tool-{tool}] button").click()')
        wait_for(f'return document.querySelector("[data-item=tool-{tool}] button").textContent === "Open tool"')
    visit('/tools?tool=notebook')
    wait_for('return !!document.querySelector("#note-title")')
    execute('document.querySelector("#note-title").value = "My first code note"; document.querySelector("#note-content").value = "console.log(42);"; document.querySelector(".note-editor").requestSubmit()')
    wait_for('return document.querySelector("#note-status").textContent.includes("Saved")')
    visit('/tools?tool=notebook')
    wait_for('return document.querySelector("#note-content")?.value === "console.log(42);"')
    for width in [1440, 390, 320]:
        size(width)
        assert not overflow(), f'Notebook overflow at {width}'
        screenshot(f'notebook-{width}')
    results.append('Notebook purchase, private note creation, reload and mobile layout: passed')
    visit('/tools?tool=flashcards')
    wait_for('return !!document.querySelector("#review-reveal")')
    assert execute('return document.querySelector("#review-answer").hidden')
    execute('document.querySelector("#review-reveal").click()')
    assert not execute('return document.querySelector("#review-answer").hidden')
    execute('document.querySelector("#review-grades button:nth-child(2)").click()')
    assert '89 due' in execute('return document.querySelector("#review-count").textContent')
    assert not overflow(), 'Flashcard overflow on mobile'
    screenshot('flashcards-mobile')
    results.append('Flashcards purchase, answer reveal and spaced review scheduling: passed')
    visit('/tools?tool=timer')
    wait_for('return !!document.querySelector("#timer-start")')
    execute('document.querySelector("#timer-start").click()')
    assert execute('return document.querySelector("#timer-start").disabled')
    execute('document.querySelector("#timer-pause").click()')
    assert 'Paused' in execute('return document.querySelector("#timer-status").textContent')
    execute('document.querySelector("#timer-start").click()')
    visit('/tools?tool=timer')
    wait_for('return !!document.querySelector("#timer-pause") && !document.querySelector("#timer-pause").disabled')
    execute('const key="codedu-timer-yanis4life";const state=JSON.parse(localStorage.getItem(key));state.end=Date.now()-1000;localStorage.setItem(key,JSON.stringify(state))')
    visit('/tools?tool=timer')
    wait_for('return document.querySelector("#timer-summary")?.textContent.includes("1 completed")')
    assert not overflow(), 'Timer overflow on mobile'
    screenshot('timer-mobile')
    results.append('Study timer purchase, pause, resume, navigation and session completion: passed')
    visit('/dashboard')
    assert execute('return document.documentElement.dataset.accent') == 'amber'
    results.append('Shop: purchase, equip, persistent accent and responsive layout passed')
    visit('/profile?u=admin')
    wait_for('return !!document.querySelector("h1 .role-admin")')
    assert execute('return document.querySelector("h1 .user-name").textContent') == 'ADMINadmin'
    assert execute('return [...document.querySelectorAll(".side-link")].some(a => a.getAttribute("href") === "/admin")')
    visit('/profile?u=yanis4life')
    wait_for('return !!document.querySelector("h1 .role-owner")')
    assert execute('return document.querySelector("h1 .user-name").textContent') == 'OWNERyanis4life'
    results.append('Administrator and owner badges precede account names')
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
