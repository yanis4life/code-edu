import base64
import hashlib
import hmac
import json
import os
import re
import secrets
import sqlite3
import threading
import time
import uuid
from datetime import date, datetime, timedelta, timezone
from pathlib import Path
from urllib.parse import quote
from urllib.request import Request as UrlRequest, urlopen

from flask import Flask, Response, current_app, g, jsonify, request, send_file, send_from_directory
from werkzeug.exceptions import HTTPException
from werkzeug.middleware.proxy_fix import ProxyFix
from werkzeug.utils import secure_filename

from code_similarity import analyze_code_similarity

ROOT = Path(__file__).resolve().parent
PUBLIC = Path(os.environ.get('CODEEDU_PUBLIC_DIR', ROOT / 'public')).resolve()
SCHEMA_FILES = [ROOT / 'schema' / name for name in ('schema.sql', 'economy.sql', 'shop.sql')]
LANGUAGES = ['javascript', 'python', 'html', 'css', 'sql', 'php', 'java', 'kotlin', 'xml']
LANG_META = {
    'javascript': ('JavaScript', '#f0db4f'),
    'python': ('Python', '#4b8bbe'),
    'html': ('HTML', '#e34c26'),
    'css': ('CSS', '#264de4'),
    'sql': ('SQL', '#00758f'),
    'php': ('PHP', '#777bb3'),
    'java': ('Java', '#f89820'),
    'kotlin': ('Kotlin', '#7f52ff'),
    'xml': ('XML', '#ff6600')
}
STORE_DATA = json.loads((ROOT / 'python_data' / 'store.json').read_text())
RATE_STATE = {}
RATE_LOCK = threading.Lock()
INIT_LOCK = threading.Lock()
INITED_DATABASES = set()


class ApiError(Exception):
    def __init__(self, status, code, message):
        self.status = status
        self.code = code
        self.message = message
        super().__init__(message)


def b64url(data):
    return base64.urlsafe_b64encode(data).decode().rstrip('=')


def unb64url(value):
    return base64.urlsafe_b64decode(value + '=' * ((4 - len(value) % 4) % 4))


def config_secret(app):
    value = app.config.get('JWT_SECRET') or os.environ.get('JWT_SECRET')
    if value:
        if len(value) < 32:
            raise RuntimeError('JWT_SECRET must contain at least 32 characters')
        return value.encode()
    secret_path = Path(app.config['DATABASE']).resolve().parent / '.jwt_secret'
    secret_path.parent.mkdir(parents=True, exist_ok=True)
    if not secret_path.exists():
        try:
            descriptor = os.open(secret_path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
            with os.fdopen(descriptor, 'wb') as handle:
                handle.write(secrets.token_bytes(48))
        except FileExistsError:
            pass
    return secret_path.read_bytes()


def db_connect(path):
    conn = sqlite3.connect(path, timeout=20, isolation_level=None)
    conn.row_factory = sqlite3.Row
    conn.execute('PRAGMA foreign_keys = ON')
    conn.execute('PRAGMA busy_timeout = 20000')
    conn.execute('PRAGMA journal_mode = WAL')
    return conn


def supports_fts5():
    probe = sqlite3.connect(':memory:')
    try:
        probe.execute('CREATE VIRTUAL TABLE fts_probe USING fts5(content)')
        return True
    except sqlite3.OperationalError:
        return False
    finally:
        probe.close()


def init_database(path):
    target = Path(path).expanduser().resolve()
    target.parent.mkdir(parents=True, exist_ok=True)
    cache_key = str(target)
    if cache_key in INITED_DATABASES:
        return
    with INIT_LOCK:
        if cache_key in INITED_DATABASES:
            return
        conn = db_connect(str(target))
        try:
            conn.execute('CREATE TABLE IF NOT EXISTS app_migrations (version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL DEFAULT (datetime(\'now\')))')
            for sql_file in SCHEMA_FILES:
                script = sql_file.read_text()
                if sql_file.name == 'schema.sql' and not supports_fts5():
                    script = re.sub(r'CREATE VIRTUAL TABLE IF NOT EXISTS (?:lessons_fts|users_fts)\b.*?;', '', script, flags=re.S)
                    script = re.sub(r'CREATE TRIGGER IF NOT EXISTS (?:lessons|users)_(?:ai|ad|au)\b.*?END;', '', script, flags=re.S)
                conn.executescript(script)
            seeded = conn.execute('SELECT 1 FROM app_migrations WHERE version = 1').fetchone()
            if not seeded:
                conn.executescript((ROOT / 'schema' / 'seed.sql').read_text())
                conn.execute('INSERT OR IGNORE INTO app_migrations(version) VALUES (1)')
        finally:
            conn.close()
        INITED_DATABASES.add(cache_key)


def encode_jwt(payload, secret, ttl):
    now = int(time.time())
    header = b64url(json.dumps({'alg': 'HS256', 'typ': 'JWT'}, separators=(',', ':')).encode())
    body = dict(payload, iss='code-edu', iat=now, exp=now + ttl)
    encoded = b64url(json.dumps(body, separators=(',', ':')).encode())
    material = header + '.' + encoded
    signature = b64url(hmac.new(secret, material.encode(), hashlib.sha256).digest())
    return material + '.' + signature


def decode_jwt(token, secret, issuer='code-edu'):
    try:
        header, body, signature = token.split('.')
        expected = b64url(hmac.new(secret, (header + '.' + body).encode(), hashlib.sha256).digest())
        if not hmac.compare_digest(expected, signature):
            return None
        head = json.loads(unb64url(header))
        claims = json.loads(unb64url(body))
        if head.get('alg') != 'HS256' or head.get('typ') != 'JWT':
            return None
        if claims.get('iss') != issuer or int(claims.get('exp', 0)) <= int(time.time()):
            return None
        return claims
    except (ValueError, TypeError, KeyError, json.JSONDecodeError):
        return None


def hash_password(password, iterations=100000):
    salt = secrets.token_bytes(16)
    digest = hashlib.pbkdf2_hmac('sha256', password.encode(), salt, iterations, dklen=32)
    return 'pbkdf2${}${}${}'.format(iterations, b64url(salt), b64url(digest))


def verify_password(password, stored):
    try:
        scheme, raw_iterations, salt, expected = stored.split('$')
        if scheme != 'pbkdf2':
            return False
        iterations = int(raw_iterations)
        actual = hashlib.pbkdf2_hmac('sha256', password.encode(), unb64url(salt), iterations, dklen=32)
        return hmac.compare_digest(b64url(actual), expected)
    except (ValueError, TypeError):
        return False


def ok(data=None, status=200):
    response = jsonify({'ok': True, 'data': data})
    response.status_code = status
    return response


def fail(status, code, message):
    response = jsonify({'ok': False, 'error': {'code': code, 'message': message}})
    response.status_code = status
    return response


def user_row(user_id):
    return one('SELECT id, username, email, bio, avatar_key, xp, level, role, banned, streak, longest_streak, last_active_date, settings_json, created_at FROM users WHERE id = ?', (user_id,))


def current_user():
    if hasattr(g, 'current_user'):
        return g.current_user
    g.current_user = None
    header = request.headers.get('Authorization', '')
    if not header.startswith('Bearer '):
        return None
    claims = decode_jwt(header[7:].strip(), config_secret(current_app))
    if not claims or claims.get('typ') != 'access':
        return None
    user = user_row(claims.get('sub'))
    if not user or user['banned']:
        return None
    wallet_row = one('SELECT coins, accent FROM wallets WHERE user_id = ?', (user['id'],)) or {'coins': 0, 'accent': 'lime'}
    g.current_user = dict(user)
    g.current_user.update(wallet_row)
    return g.current_user


def require_user():
    user = current_user()
    if not user:
        raise ApiError(401, 'unauthorized', 'Authentication required')
    return user


def require_admin():
    user = require_user()
    if user['role'] not in ('admin', 'owner'):
        raise ApiError(403, 'forbidden', 'Admin access required')
    return user


def conn():
    if 'database' not in g:
        g.database = db_connect(current_app.config['DATABASE'])
    return g.database


def one(sql, params=()):
    row = conn().execute(sql, params).fetchone()
    return dict(row) if row is not None else None


def all_rows(sql, params=()):
    return [dict(row) for row in conn().execute(sql, params).fetchall()]


def execute(sql, params=()):
    return conn().execute(sql, params)


def json_body(limit=262144):
    if request.content_length and request.content_length > limit:
        raise ApiError(413, 'too_large', 'Request body too large')
    value = request.get_json(silent=True)
    if value is None:
        if not request.data:
            return {}
        raise ApiError(400, 'bad_request', 'Body must be valid JSON')
    if not isinstance(value, dict):
        raise ApiError(400, 'bad_request', 'Body must be a JSON object')
    return value


def level_from_xp(xp):
    return max(1, int((xp / 50) ** 0.5) + 1)


def level_progress(xp):
    level = level_from_xp(xp)
    floor = 50 * (level - 1) * (level - 1)
    next_at = 50 * level * level
    return {'level': level, 'xp': xp, 'xpIntoLevel': xp - floor, 'xpForNextLevel': next_at - floor, 'nextLevelAt': next_at}


def profile_view(user):
    progress = level_progress(user['xp'])
    return {
        'id': user['id'], 'username': user['username'], 'email': user['email'],
        'bio': user.get('bio') or '', 'avatar_url': '/files/' + user['avatar_key'] if user.get('avatar_key') else None,
        **progress, 'streak': user.get('streak', 0), 'longest_streak': user.get('longest_streak', 0),
        'role': user.get('role', 'user'), 'coins': user.get('coins', 0), 'accent': user.get('accent', 'lime'),
        'created_at': user.get('created_at')
    }


def issue_session(user_id):
    secret = config_secret(current_app)
    access = encode_jwt({'sub': user_id, 'typ': 'access'}, secret, 900)
    refresh = b64url(secrets.token_bytes(48))
    token_hash = hashlib.sha256(refresh.encode()).hexdigest()
    expiry = (datetime.now(timezone.utc) + timedelta(days=7)).isoformat()
    execute('INSERT INTO refresh_tokens(token_hash,user_id,expires_at) VALUES(?,?,?)', (token_hash, user_id, expiry))
    return access, refresh


def unlock_lesson(user, lesson):
    if lesson['level_num'] == 1:
        return True
    previous = one('SELECT p.passed FROM lessons l LEFT JOIN progress p ON p.lesson_id=l.id AND p.user_id=? WHERE l.language=? AND l.level_num=?', (user['id'] if user else '', lesson['language'], lesson['level_num'] - 1))
    return bool(previous and previous.get('passed') == 1)


def public_challenge(row):
    payload = json.loads(row.get('payload_json') or '{}')
    view = {'id': row['id'], 'lesson_id': row['lesson_id'], 'type': row['type'], 'prompt': row['prompt'], 'hint_cost': row.get('hint_cost', 0)}
    if row['type'] == 'mcq':
        view['options'] = payload.get('options', [])
    elif row['type'] == 'output':
        view['code'] = payload.get('code', '')
        view['question_hint'] = payload.get('question', '')
    elif row['type'] in ('complete', 'fix'):
        view['starter'] = payload.get('buggy' if row['type'] == 'fix' else 'starter', '')
    elif row['type'] == 'order':
        items = payload.get('items', [])
        order = list(range(len(items)))
        secrets.SystemRandom().shuffle(order)
        view['items'] = items
        view['shuffled'] = order
    return view


def grade_challenge(challenge, submission):
    solution = json.loads(challenge.get('solution_json') or '{}')
    tests = json.loads(challenge.get('tests_json') or '[]')
    kind = challenge['type']
    if kind == 'mcq':
        answer = submission.get('answer')
        passed = isinstance(answer, (str, int)) and re.fullmatch(r'\d+', str(answer).strip()) is not None and int(answer) == solution.get('answer')
        return {'passed': bool(passed), 'results': []}
    if kind == 'output':
        norm = lambda value: re.sub(r'\s+', ' ', str(value or '').replace('\r\n', '\n').strip()).lower()
        return {'passed': 'answer' in submission and norm(submission['answer']) == norm(solution.get('answer')), 'results': []}
    if kind == 'order':
        try:
            order = submission.get('order')
            if isinstance(order, str):
                order = json.loads(order)
            passed = isinstance(order, list) and order == solution.get('order')
        except (ValueError, TypeError):
            passed = False
        return {'passed': bool(passed), 'results': []}
    source = str(submission.get('code') or '').replace('\r\n', '\n')
    normalized = '\n'.join(line.rstrip(' \t') for line in source.splitlines()).strip()
    results = []
    for test in tests:
        value = str(test.get('value', ''))
        try:
            if test.get('mode') == 'includes':
                passed = value in normalized
            elif test.get('mode') == 'excludes':
                passed = value not in normalized
            elif test.get('mode') == 'regex':
                passed = re.search(value, normalized, re.I if 'i' in test.get('flags', '') else 0) is not None
            elif test.get('mode') == 'exact':
                passed = re.sub(r'\s+', ' ', str(submission.get('code') or '').strip()).lower() == re.sub(r'\s+', ' ', value.strip()).lower()
            else:
                passed = False
        except re.error:
            passed = False
        results.append({'mode': test.get('mode'), 'value': value, 'passed': bool(passed)})
    return {'passed': bool(results) and all(item['passed'] for item in results), 'results': results}


def touch_streak(user_id):
    user = one('SELECT streak,longest_streak,last_active_date FROM users WHERE id=?', (user_id,))
    today = date.today().isoformat()
    if not user or user['last_active_date'] == today:
        return
    streak = (user['streak'] or 0) + 1 if user['last_active_date'] == (date.today() - timedelta(days=1)).isoformat() else 1
    execute('UPDATE users SET streak=?,longest_streak=?,last_active_date=? WHERE id=?', (streak, max(streak, user['longest_streak'] or 0), today, user_id))


def mastery(user_id):
    rows = all_rows('SELECT l.language,COUNT(*) AS total,SUM(CASE WHEN p.passed=1 THEN 1 ELSE 0 END) AS passed FROM lessons l LEFT JOIN progress p ON p.lesson_id=l.id AND p.user_id=? WHERE l.level_num BETWEEN 1 AND 400 GROUP BY l.language', (user_id,))
    return [{'language': r['language'], 'total': r['total'], 'passed': r['passed'] or 0, 'percent': round((r['passed'] or 0) * 100 / r['total']) if r['total'] else 0} for r in rows]


def notify(user_id, kind, title, body='', link=''):
    execute('INSERT INTO notifications(user_id,type,title,body,link) VALUES(?,?,?,?,?)', (user_id, kind, title, body, link))


def render_pdf(lines):
    cleaned = []
    for line in lines:
        text = str(line).encode('latin-1', 'replace').decode('latin-1')
        text = text.replace('\\', '\\\\').replace('(', '\\(').replace(')', '\\)')
        cleaned.append(text[:110])
    commands = ['BT', '/F1 11 Tf', '50 790 Td']
    for index, line in enumerate(cleaned[:55]):
        if index:
            commands.append('0 -13 Td')
        commands.append('(' + line + ') Tj')
    commands.append('ET')
    stream = ('\n'.join(commands)).encode('latin-1')
    objects = [
        b'<< /Type /Catalog /Pages 2 0 R >>',
        b'<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
        b'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
        b'<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
        b'<< /Length ' + str(len(stream)).encode() + b' >>\nstream\n' + stream + b'\nendstream'
    ]
    output = bytearray(b'%PDF-1.4\n')
    offsets = [0]
    for index, obj in enumerate(objects, 1):
        offsets.append(len(output))
        output.extend(str(index).encode() + b' 0 obj\n' + obj + b'\nendobj\n')
    xref = len(output)
    output.extend(('xref\n0 {}\n'.format(len(objects) + 1)).encode())
    output.extend(b'0000000000 65535 f \n')
    for offset in offsets[1:]:
        output.extend(('{:010d} 00000 n \n'.format(offset)).encode())
    output.extend(('trailer\n<< /Size {} /Root 1 0 R >>\nstartxref\n{}\n%%EOF'.format(len(objects) + 1, xref)).encode())
    return bytes(output)


def make_app(config=None):
    app = Flask(__name__)
    app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1, x_host=1)
    app.config.update(MAX_CONTENT_LENGTH=50 * 1024 * 1024, DATABASE=os.environ.get('CODEEDU_DATABASE', str(ROOT / 'instance' / 'codeedu.sqlite3')))
    if config:
        app.config.update(config)
    app.config['DATABASE'] = str(Path(app.config['DATABASE']).expanduser().resolve())
    app.config['UPLOAD_DIR'] = str(Path(app.config.get('UPLOAD_DIR', os.environ.get('CODEEDU_UPLOAD_DIR', Path(app.config['DATABASE']).parent / 'uploads'))).expanduser().resolve())

    @app.before_request
    def prepare_request():
        if request.path.startswith('/api/') or request.path.startswith('/files/'):
            init_database(app.config['DATABASE'])
            g.database = db_connect(app.config['DATABASE'])
            if request.method not in ('GET', 'HEAD', 'OPTIONS'):
                origin = request.headers.get('Origin')
                if origin:
                    expected = '{}://{}'.format(request.scheme, request.host)
                    if origin.rstrip('/') != expected.rstrip('/'):
                        raise ApiError(403, 'forbidden', 'Cross-origin request rejected')
                exempt = {'/api/v1/auth/login', '/api/v1/auth/register', '/api/v1/auth/refresh'}
                if request.path not in exempt:
                    cookie = request.cookies.get('csrf')
                    header = request.headers.get('X-CSRF-Token')
                    if not cookie or not header or not hmac.compare_digest(cookie, header):
                        raise ApiError(403, 'forbidden', 'Missing or invalid CSRF token. Refresh the page and try again.')
            limit = 30 if request.path.startswith('/api/v1/auth') else 600 if request.method in ('GET', 'HEAD') else 200
            ip = request.remote_addr or 'unknown'
            key = '{}:{}:{}'.format('auth' if request.path.startswith('/api/v1/auth') else request.method, ip, int(time.time() // 60))
            with RATE_LOCK:
                count = RATE_STATE.get(key, 0) + 1
                RATE_STATE[key] = count
                if len(RATE_STATE) > 10000:
                    for old in list(RATE_STATE)[:5000]:
                        RATE_STATE.pop(old, None)
            if count > limit:
                raise ApiError(429, 'rate_limited', 'Too many requests, slow down')
            if request.method in ('GET', 'HEAD') and request.path.startswith('/api/v1/') and not request.cookies.get('csrf'):
                g.issue_csrf = secrets.token_hex(16)

    @app.teardown_request
    def close_connection(error=None):
        database = g.pop('database', None)
        if database is not None:
            if error:
                database.rollback()
            database.close()

    @app.after_request
    def security_headers(response):
        response.headers['X-Content-Type-Options'] = 'nosniff'
        response.headers['Referrer-Policy'] = 'strict-origin-when-cross-origin'
        response.headers['Permissions-Policy'] = 'camera=(), microphone=(), geolocation=()'
        response.headers['X-Frame-Options'] = 'SAMEORIGIN'
        if not response.headers.get('Cache-Control'):
            response.headers['Cache-Control'] = 'private, no-store'
        if hasattr(g, 'issue_csrf'):
            response.set_cookie('csrf', g.issue_csrf, httponly=False, secure=request.is_secure, samesite='Strict', path='/')
        if request.method == 'OPTIONS':
            response.status_code = 204
        origin = request.headers.get('Origin')
        if origin and origin.rstrip('/') == '{}://{}'.format(request.scheme, request.host).rstrip('/'):
            response.headers['Access-Control-Allow-Origin'] = origin
            response.headers['Access-Control-Allow-Credentials'] = 'true'
            response.headers['Access-Control-Allow-Headers'] = 'Content-Type, Authorization, X-CSRF-Token'
            response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, PATCH, DELETE, OPTIONS'
            response.headers['Vary'] = 'Origin'
        return response

    @app.errorhandler(ApiError)
    def handle_api_error(error):
        message = 'Something went wrong. Please try again.' if error.status >= 500 else error.message
        return fail(error.status, error.code, message)

    @app.errorhandler(sqlite3.IntegrityError)
    def handle_integrity(error):
        text = str(error)
        if 'insufficient_coins' in text:
            return fail(409, 'conflict', 'Not enough coins. Complete more levels first.')
        if 'UNIQUE' in text or 'PRIMARY KEY' in text:
            return fail(409, 'conflict', 'This record already exists.')
        return fail(400, 'bad_request', 'The request conflicts with stored data.')

    @app.errorhandler(Exception)
    def handle_error(error):
        if isinstance(error, HTTPException):
            code = 'not_found' if error.code == 404 else 'method_not_allowed' if error.code == 405 else 'http_error'
            message = 'Not found' if error.code == 404 else 'Method not allowed' if error.code == 405 else error.description
            return fail(error.code or 500, code, message)
        if isinstance(error, sqlite3.Error):
            app.logger.exception('Database request failed')
            return fail(500, 'server_error', 'Something went wrong. Please try again.')
        app.logger.exception('Request failed')
        return fail(500, 'server_error', 'Something went wrong. Please try again.')

    @app.route('/api/v1/health', methods=['GET', 'HEAD', 'OPTIONS'])
    def health():
        if request.method == 'OPTIONS':
            return Response(status=204)
        return ok({'status': 'ok', 'service': 'code-edu-api', 'version': 'v1'})

    @app.post('/api/v1/auth/register')
    def register():
        body = json_body(12000)
        username = str(body.get('username', '')).strip()
        email = str(body.get('email', '')).strip().lower()
        password = body.get('password')
        if not re.fullmatch(r'[A-Za-z0-9_]{3,24}', username):
            raise ApiError(400, 'bad_request', 'Choose a username with 3 to 24 letters, numbers, or underscores')
        if username.lower() == 'yanis4life':
            raise ApiError(409, 'conflict', 'This username is reserved')
        if not re.fullmatch(r'[^\s@]+@[^\s@]+\.[^\s@]+', email):
            raise ApiError(400, 'bad_request', 'Enter a valid email address')
        if not isinstance(password, str) or not 8 <= len(password) <= 128:
            raise ApiError(400, 'bad_request', 'Password must contain 8 to 128 characters')
        if one('SELECT id FROM users WHERE username=? OR email=?', (username, email)):
            raise ApiError(409, 'conflict', 'Username or email already taken')
        user_id = str(uuid.uuid4())
        execute('INSERT INTO users(id,username,email,password_hash,role) VALUES(?,?,?,?,?)', (user_id, username, email, hash_password(password), 'user'))
        access_token, refresh_token = issue_session(user_id)
        user = user_row(user_id)
        wallet_row = one('SELECT coins,accent FROM wallets WHERE user_id=?', (user_id,)) or {'coins': 0, 'accent': 'lime'}
        payload = ok({'access_token': access_token, 'user': profile_view({**user, **wallet_row})}, 201)
        payload.set_cookie('refresh_token', refresh_token, max_age=7 * 86400, httponly=True, secure=request.is_secure, samesite='Strict', path='/api/v1/auth')
        return payload

    @app.post('/api/v1/auth/login')
    def login():
        body = json_body(12000)
        value = str(body.get('login', '')).strip().lower()
        password = body.get('password')
        if len(value) < 3 or not isinstance(password, str) or len(password) > 128:
            raise ApiError(400, 'bad_request', 'Enter your username or email and password')
        user = one('SELECT * FROM users WHERE username=? COLLATE NOCASE OR email=? COLLATE NOCASE LIMIT 1', (value, value))
        if not user or not verify_password(password, user['password_hash']):
            raise ApiError(401, 'unauthorized', 'Invalid credentials')
        if user['banned']:
            raise ApiError(403, 'forbidden', 'This account has been suspended')
        access_token, refresh_token = issue_session(user['id'])
        wallet_row = one('SELECT coins,accent FROM wallets WHERE user_id=?', (user['id'],)) or {'coins': 0, 'accent': 'lime'}
        payload = ok({'access_token': access_token, 'user': profile_view({**user, **wallet_row})})
        payload.set_cookie('refresh_token', refresh_token, max_age=7 * 86400, httponly=True, secure=request.is_secure, samesite='Strict', path='/api/v1/auth')
        return payload

    @app.post('/api/v1/auth/refresh')
    def refresh():
        presented = request.cookies.get('refresh_token')
        if not presented:
            raise ApiError(401, 'unauthorized', 'No session')
        token_hash = hashlib.sha256(presented.encode()).hexdigest()
        row = one('SELECT * FROM refresh_tokens WHERE token_hash=?', (token_hash,))
        try:
            expiry = datetime.fromisoformat(row['expires_at'].replace('Z', '+00:00')) if row else None
        except (ValueError, TypeError):
            expiry = None
        if not row or row['revoked'] or not expiry or expiry <= datetime.now(timezone.utc):
            raise ApiError(401, 'unauthorized', 'Session expired')
        user = one('SELECT id,banned FROM users WHERE id=?', (row['user_id'],))
        if not user or user['banned']:
            raise ApiError(401, 'unauthorized', 'Session expired')
        consumed = one('UPDATE refresh_tokens SET revoked=1 WHERE token_hash=? AND revoked=0 RETURNING user_id', (token_hash,))
        if not consumed:
            raise ApiError(401, 'unauthorized', 'Session expired')
        access_token, replacement = issue_session(user['id'])
        payload = ok({'access_token': access_token, 'user_id': user['id']})
        payload.set_cookie('refresh_token', replacement, max_age=7 * 86400, httponly=True, secure=request.is_secure, samesite='Strict', path='/api/v1/auth')
        return payload

    @app.post('/api/v1/auth/logout')
    def logout():
        presented = request.cookies.get('refresh_token')
        if presented:
            execute('UPDATE refresh_tokens SET revoked=1 WHERE token_hash=?', (hashlib.sha256(presented.encode()).hexdigest(),))
        payload = ok({'logged_out': True})
        payload.set_cookie('refresh_token', '', max_age=0, httponly=True, secure=request.is_secure, samesite='Strict', path='/api/v1/auth')
        return payload

    @app.get('/api/v1/auth/me')
    def auth_me():
        user = require_user()
        unread = one('SELECT COUNT(*) AS n FROM notifications WHERE user_id=? AND read_at IS NULL', (user['id'],))
        return ok({'user': {**profile_view(user), 'settings': json.loads(user.get('settings_json') or '{}')}, 'unread_notifications': unread['n'], 'mastery': mastery(user['id'])})

    @app.get('/api/v1/languages')
    def languages():
        user = require_user()
        rows = all_rows('SELECT language,COUNT(*) AS total,SUM(CASE WHEN p.passed=1 THEN 1 ELSE 0 END) AS passed FROM lessons l LEFT JOIN progress p ON p.lesson_id=l.id AND p.user_id=? WHERE l.level_num BETWEEN 1 AND 400 GROUP BY language', (user['id'],))
        by_language = {row['language']: row for row in rows}
        return ok({'languages': [{'slug': slug, 'name': LANG_META[slug][0], 'accent': LANG_META[slug][1], 'total_levels': (by_language.get(slug) or {}).get('total', 0), 'passed': (by_language.get(slug) or {}).get('passed') or 0} for slug in LANGUAGES]})

    @app.get('/api/v1/languages/<slug>/levels')
    def levels(slug):
        if slug not in LANGUAGES:
            raise ApiError(404, 'not_found', 'Unknown language')
        user = current_user()
        uid = user['id'] if user else ''
        rows = all_rows('SELECT l.id,l.level_num,l.title,l.difficulty,p.passed,p.attempts FROM lessons l LEFT JOIN progress p ON p.lesson_id=l.id AND p.user_id=? WHERE l.language=? AND l.level_num BETWEEN 1 AND 400 ORDER BY l.level_num', (uid, slug))
        passed_previous = True
        result = []
        for row in rows:
            unlocked = passed_previous if user else row['level_num'] == 1
            result.append({'id': row['id'], 'level_num': row['level_num'], 'title': row['title'], 'difficulty': row['difficulty'] or 'beginner', 'passed': bool(row['passed']), 'attempts': row['attempts'] or 0, 'unlocked': bool(unlocked)})
            passed_previous = bool(row['passed'])
        return ok({'language': slug, 'levels': result})

    @app.get('/api/v1/lessons/<int:lesson_id>')
    def get_lesson(lesson_id):
        user = require_user()
        lesson = one('SELECT * FROM lessons WHERE id=? AND level_num BETWEEN 1 AND 400', (lesson_id,))
        if not lesson:
            raise ApiError(404, 'not_found', 'Lesson not found')
        if not unlock_lesson(user, lesson):
            raise ApiError(403, 'forbidden', 'Complete the previous level first')
        challenge = one('SELECT * FROM challenges WHERE lesson_id=? ORDER BY id LIMIT 1', (lesson_id,))
        progress = one('SELECT passed,attempts,hints_used,completed_at FROM progress WHERE user_id=? AND lesson_id=?', (user['id'], lesson_id))
        return ok({'lesson': {'id': lesson['id'], 'language': lesson['language'], 'level_num': lesson['level_num'], 'title': lesson['title'], 'difficulty': lesson['difficulty'] or 'beginner', 'theory': lesson['theory'], 'example_code': lesson['example_code']}, 'challenge': public_challenge(challenge) if challenge else None, 'hint_available': bool(challenge and challenge['hint']), 'hint_revealed': bool(progress and progress['hints_used'] > 0), 'progress': ({'passed': bool(progress['passed']), 'attempts': progress['attempts'], 'completed_at': progress['completed_at']} if progress else None)})

    @app.get('/api/v1/daily')
    def daily():
        user = current_user()
        total = one('SELECT COUNT(*) AS n FROM challenges')['n']
        if not total:
            raise ApiError(503, 'unavailable', 'Curriculum not loaded')
        offset = int(time.time() // 86400) % total
        challenge = one('SELECT * FROM challenges ORDER BY id LIMIT 1 OFFSET ?', (offset,))
        lesson = one('SELECT id,language,title,level_num FROM lessons WHERE id=?', (challenge['lesson_id'],))
        done = one("SELECT 1 AS x FROM submissions WHERE user_id=? AND challenge_id=? AND date(created_at)=date('now')", (user['id'], challenge['id'])) if user else None
        return ok({'challenge': public_challenge(challenge), 'lesson': lesson, 'completed_today': bool(done), 'streak': user['streak'] if user else 0})

    @app.post('/api/v1/challenges/<int:challenge_id>/hint')
    def hint(challenge_id):
        user = require_user()
        challenge = one('SELECT * FROM challenges WHERE id=?', (challenge_id,))
        if not challenge or not challenge['hint']:
            raise ApiError(404, 'not_found', 'No hint available')
        lesson = one('SELECT * FROM lessons WHERE id=? AND level_num BETWEEN 1 AND 400', (challenge['lesson_id'],))
        if not lesson or not unlock_lesson(user, lesson):
            raise ApiError(403, 'forbidden', 'Complete the previous level first')
        one('INSERT INTO progress(user_id,lesson_id,hints_used) VALUES(?,?,1) ON CONFLICT(user_id,lesson_id) DO UPDATE SET hints_used=1 WHERE progress.hints_used=0 RETURNING lesson_id', (user['id'], lesson['id']))
        return ok({'hint': challenge['hint'], 'xp_spent': 0})

    @app.post('/api/v1/challenges/<int:challenge_id>/submit')
    def submit_challenge(challenge_id):
        user = require_user()
        body = json_body()
        challenge = one('SELECT * FROM challenges WHERE id=?', (challenge_id,))
        if not challenge:
            raise ApiError(404, 'not_found', 'Challenge not found')
        lesson = one('SELECT * FROM lessons WHERE id=? AND level_num BETWEEN 1 AND 400', (challenge['lesson_id'],))
        if not lesson or not unlock_lesson(user, lesson):
            raise ApiError(403, 'forbidden', 'Complete the previous level first')
        if len(str(body.get('code', ''))) > 50000 or len(str(body.get('answer', ''))) > 2000:
            raise ApiError(400, 'bad_request', 'Submission is too long')
        order = body.get('order')
        if isinstance(order, str):
            try:
                order = json.loads(order)
            except ValueError:
                raise ApiError(400, 'bad_request', 'order must be a JSON array')
        verdict = grade_challenge(challenge, {'answer': body.get('answer'), 'code': body.get('code'), 'order': order})
        submitted = json.dumps(order) if order is not None else str(body.get('answer', ''))
        execute('INSERT INTO submissions(user_id,challenge_id,code,answer,passed) VALUES(?,?,?,?,?)', (user['id'], challenge_id, str(body.get('code') or ''), submitted, int(verdict['passed'])))
        saved = one("INSERT INTO progress(user_id,lesson_id,attempts,passed,score,completed_at) VALUES(?,?,?,?,?,?) ON CONFLICT(user_id,lesson_id) DO UPDATE SET attempts=progress.attempts+1,passed=MAX(COALESCE(progress.passed,0),excluded.passed),score=CASE WHEN excluded.passed=1 THEN MAX(COALESCE(progress.score,0),excluded.score) ELSE COALESCE(progress.score,0) END,completed_at=CASE WHEN excluded.passed=1 AND progress.completed_at IS NULL THEN excluded.completed_at ELSE progress.completed_at END WHERE progress.passed=0 RETURNING attempts", (user['id'], lesson['id'], 1, int(verdict['passed']), challenge['xp_reward'] if verdict['passed'] else 0, datetime.now(timezone.utc).isoformat() if verdict['passed'] else None))
        first_try = bool(verdict['passed'] and saved and saved['attempts'] == 1)
        xp_awarded = 0
        leveled_up = False
        if verdict['passed'] and saved:
            xp_awarded = challenge['xp_reward'] + (10 if first_try else 0)
            updated_user = one('UPDATE users SET xp=MAX(0,xp+?) WHERE id=? RETURNING xp', (xp_awarded, user['id']))
            new_xp = updated_user['xp']
            new_level = level_from_xp(new_xp)
            execute('UPDATE users SET level=? WHERE id=?', (new_level, user['id']))
            touch_streak(user['id'])
            leveled_up = new_level > level_from_xp(max(0, new_xp - xp_awarded))
        next_lesson = one('SELECT id,level_num FROM lessons WHERE language=? AND level_num=?', (lesson['language'], lesson['level_num'] + 1))
        return ok({'passed': verdict['passed'], 'results': verdict['results'], 'xp_awarded': xp_awarded, 'coins_awarded': 20 if verdict['passed'] and saved else 0, 'first_try_bonus': 10 if first_try else 0, 'leveled_up': leveled_up, 'progress': level_progress(user['xp'] + xp_awarded), 'preview_eligible': lesson['language'] in ('html', 'css', 'javascript') and verdict['passed'], 'next_lesson_id': next_lesson['id'] if next_lesson else None})

    @app.get('/api/v1/dashboard')
    def dashboard():
        user = require_user()
        stats = level_progress(user['xp'])
        stats.update({'streak': user['streak'], 'longest_streak': user['longest_streak']})
        courses_rows = mastery(user['id'])
        by_language = {row['language']: row for row in courses_rows}
        courses = [{'language': slug, 'total_levels': (by_language.get(slug) or {}).get('total', 0), 'passed': (by_language.get(slug) or {}).get('passed', 0), 'percent': (by_language.get(slug) or {}).get('percent', 0)} for slug in LANGUAGES]
        cases = ' '.join("WHEN '{}' THEN {}".format(slug, index) for index, slug in enumerate(LANGUAGES))
        recommended = one('SELECT l.id,l.language,l.level_num,l.title FROM lessons l WHERE l.level_num BETWEEN 1 AND 400 AND NOT EXISTS(SELECT 1 FROM progress p WHERE p.lesson_id=l.id AND p.user_id=? AND p.passed=1) AND (l.level_num=1 OR EXISTS(SELECT 1 FROM progress pp JOIN lessons pl ON pl.id=pp.lesson_id WHERE pl.language=l.language AND pl.level_num=l.level_num-1 AND pp.user_id=? AND pp.passed=1)) ORDER BY CASE l.language {} END,l.level_num LIMIT 1'.format(cases), (user['id'], user['id']))
        rank = one('SELECT COUNT(*)+1 AS rank FROM users WHERE banned=0 AND xp>(SELECT xp FROM users WHERE id=?)', (user['id'],))
        completed = one("SELECT 1 AS x FROM submissions WHERE user_id=? AND passed=1 AND date(created_at)=date('now') LIMIT 1", (user['id'],))
        return ok({'stats': stats, 'rank': rank['rank'] if rank else None, 'courses': courses, 'recommended_lesson': recommended, 'daily_challenge_completed': bool(completed)})

    @app.get('/api/v1/skilltree')
    def skilltree():
        rows = mastery(require_user()['id'])
        for row in rows:
            row['tier'] = 'master' if row['percent'] >= 100 else 'adept' if row['percent'] >= 50 else 'apprentice' if row['percent'] >= 20 else 'novice'
        return ok({'languages': rows})

    @app.get('/api/v1/leaderboard')
    def leaderboard():
        user = current_user()
        scope = 'friends' if request.args.get('scope') == 'friends' else 'global'
        metric = 'streak' if request.args.get('metric') == 'streak' else 'xp'
        try:
            limit = min(100, max(1, int(request.args.get('limit', '50'))))
        except ValueError:
            limit = 50
        order = 'u.streak DESC' if metric == 'streak' else 'u.xp DESC'
        if scope == 'friends' and user:
            rows = all_rows('SELECT u.username,u.role,u.avatar_key,u.xp,u.level,u.streak FROM users u WHERE u.banned=0 AND u.id IN (SELECT CASE WHEN requester_id=? THEN addressee_id ELSE requester_id END FROM friendships WHERE status=? AND (requester_id=? OR addressee_id=?)) ORDER BY {} LIMIT ?'.format(order), (user['id'], 'accepted', user['id'], user['id'], limit))
        else:
            rows = all_rows('SELECT username,role,avatar_key,xp,level,streak FROM users WHERE banned=0 ORDER BY {} LIMIT ?'.format(order.replace('u.', '')), (limit,))
        entries = [{'rank': index + 1, 'username': row['username'], 'role': row['role'], 'avatar_url': '/files/' + row['avatar_key'] if row['avatar_key'] else None, 'xp': row['xp'], 'level': row['level'], 'streak': row['streak']} for index, row in enumerate(rows)]
        return ok({'scope': scope, 'metric': metric, 'entries': entries})

    @app.get('/api/v1/users/<username>')
    def get_profile(username):
        viewer = current_user()
        user = one('SELECT id,username,role,bio,avatar_key,xp,level,streak,longest_streak,created_at FROM users WHERE username=? COLLATE NOCASE AND banned=0', (username,))
        if not user:
            raise ApiError(404, 'not_found', 'User not found')
        achievements = all_rows('SELECT a.code,a.name,a.description,a.icon,ua.earned_at FROM user_achievements ua JOIN achievements a ON a.code=ua.achievement_code WHERE ua.user_id=? ORDER BY ua.earned_at DESC', (user['id'],))
        snippets = one('SELECT COUNT(*) AS n FROM snippets WHERE user_id=? AND is_public=1', (user['id'],))
        friends = one("SELECT COUNT(*) AS n FROM friendships WHERE status='accepted' AND (requester_id=? OR addressee_id=?)", (user['id'], user['id']))
        relation = one('SELECT id,status,requester_id FROM friendships WHERE (requester_id=? AND addressee_id=?) OR (requester_id=? AND addressee_id=?)', (viewer['id'], user['id'], user['id'], viewer['id'])) if viewer and viewer['id'] != user['id'] else None
        wallet_row = one('SELECT accent FROM wallets WHERE user_id=?', (user['id'],)) or {'accent': 'lime'}
        profile = {'id': user['id'], 'username': user['username'], 'role': user['role'], 'accent': wallet_row['accent'], 'bio': user['bio'] or '', 'avatar_url': '/files/' + user['avatar_key'] if user['avatar_key'] else None, **level_progress(user['xp']), 'streak': user['streak'], 'longest_streak': user['longest_streak'], 'created_at': user['created_at']}
        relation_view = {'id': relation['id'], 'status': relation['status'], 'direction': 'outgoing' if viewer and relation['requester_id'] == viewer['id'] else 'incoming'} if relation else None
        return ok({'profile': profile, 'achievements': achievements, 'public_snippets': snippets['n'], 'friends': friends['n'], 'viewer_relation': relation_view})

    @app.put('/api/v1/users/me')
    def update_me():
        user = require_user()
        body = json_body()
        if 'bio' in body:
            if not isinstance(body['bio'], str) or len(body['bio']) > 500:
                raise ApiError(400, 'bad_request', 'Bio must be 500 characters or fewer')
            sanitized = body['bio'].replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;').replace('"', '&quot;').replace("'", '&#39;')
            execute('UPDATE users SET bio=? WHERE id=?', (sanitized, user['id']))
        if 'theme' in body:
            if body['theme'] not in ('dark', 'light'):
                raise ApiError(400, 'bad_request', 'Theme must be dark or light')
            settings = json.loads(user.get('settings_json') or '{}')
            settings['theme'] = body['theme']
            execute('UPDATE users SET settings_json=? WHERE id=?', (json.dumps(settings), user['id']))
        return ok({'updated': True})

    @app.put('/api/v1/users/me/password')
    def change_password():
        user = require_user()
        body = json_body()
        current = body.get('current_password')
        replacement = body.get('new_password')
        row = one('SELECT password_hash FROM users WHERE id=?', (user['id'],))
        if not isinstance(current, str) or not verify_password(current, row['password_hash']):
            raise ApiError(401, 'unauthorized', 'Current password is incorrect')
        if not isinstance(replacement, str) or not 8 <= len(replacement) <= 128:
            raise ApiError(400, 'bad_request', 'Password must contain 8 to 128 characters')
        execute('UPDATE users SET password_hash=? WHERE id=?', (hash_password(replacement), user['id']))
        execute('UPDATE refresh_tokens SET revoked=1 WHERE user_id=?', (user['id'],))
        return ok({'changed': True})

    @app.delete('/api/v1/avatar')
    def delete_avatar():
        user = require_user()
        if user.get('avatar_key'):
            execute('UPDATE files SET deleted=1 WHERE key=?', (user['avatar_key'],))
            execute('UPDATE users SET avatar_key=NULL WHERE id=?', (user['id'],))
        return ok({'deleted': True})

    @app.get('/api/v1/shop')
    def shop():
        user = require_user()
        wallet = one('SELECT coins,accent FROM wallets WHERE user_id=?', (user['id'],)) or {'coins': 0, 'accent': 'lime'}
        items = all_rows('SELECT s.*,EXISTS(SELECT 1 FROM purchases p WHERE p.user_id=? AND p.item_id=s.id) AS owned FROM shop_items s ORDER BY price', (user['id'],))
        for item in items:
            resource = STORE_DATA['resources'].get(item['id'])
            if resource:
                item['category'] = resource.get('category')
                item['language'] = resource.get('language')
            elif item['id'].startswith('tool-'):
                item['category'] = 'tools'
                item['tool'] = item['id'][5:]
            else:
                item['category'] = 'workspace'
        return ok({**wallet, 'items': items})

    @app.post('/api/v1/shop/purchase')
    def shop_purchase():
        user = require_user()
        item_id = json_body(2048).get('item_id')
        if not isinstance(item_id, str):
            raise ApiError(400, 'bad_request', 'Choose a shop item')
        if not one('SELECT id FROM shop_items WHERE id=?', (item_id,)):
            raise ApiError(404, 'not_found', 'Item not found')
        try:
            execute('INSERT INTO purchases(user_id,item_id) VALUES(?,?) ON CONFLICT DO NOTHING', (user['id'], item_id))
        except sqlite3.IntegrityError as error:
            if 'insufficient_coins' in str(error):
                raise ApiError(409, 'conflict', 'Not enough coins. Complete more levels first.')
            raise
        return ok({'purchased': True, **(one('SELECT coins,accent FROM wallets WHERE user_id=?', (user['id'],)) or {'coins': 0, 'accent': 'lime'})})

    @app.post('/api/v1/shop/equip')
    def shop_equip():
        user = require_user()
        item_id = json_body(2048).get('item_id')
        item = {'accent': 'lime'} if item_id == 'default' else one("SELECT s.accent FROM purchases p JOIN shop_items s ON s.id=p.item_id WHERE p.user_id=? AND p.item_id=? AND s.id LIKE 'accent-%'", (user['id'], item_id or ''))
        if not item:
            raise ApiError(403, 'forbidden', 'Purchase this item first')
        execute('INSERT INTO wallets(user_id,accent) VALUES(?,?) ON CONFLICT(user_id) DO UPDATE SET accent=excluded.accent', (user['id'], item['accent']))
        return ok(one('SELECT coins,accent FROM wallets WHERE user_id=?', (user['id'],)))

    @app.get('/api/v1/shop/resources/<item_id>')
    def shop_resource(item_id):
        user = require_user()
        item = STORE_DATA['resources'].get(item_id)
        if not item:
            raise ApiError(404, 'not_found', 'Resource not found')
        if not one('SELECT 1 AS owned FROM purchases WHERE user_id=? AND item_id=?', (user['id'], item_id)):
            raise ApiError(403, 'forbidden', 'Purchase this resource first')
        response = Response(item['body'], mimetype='text/markdown')
        response.headers['Content-Disposition'] = 'attachment; filename="{}.md"'.format(item_id)
        response.headers['Cache-Control'] = 'private, no-store'
        return response

    @app.get('/api/v1/tools')
    def tools_list():
        user = require_user()
        owned = {row['item_id'] for row in all_rows("SELECT item_id FROM purchases WHERE user_id=? AND item_id LIKE 'tool-%'", (user['id'],))}
        tools = [
            {'id': 'tool-notebook', 'name': 'Private code notebook', 'description': 'Save up to 50 private notes with code, edit them across devices, and export your notes as Markdown.', 'price': 60, 'category': 'tools', 'tool': 'notebook'},
            {'id': 'tool-flashcards', 'name': 'Spaced review flashcards', 'description': 'Review 90 coding questions across nine languages, reveal explanations, and schedule your next review.', 'price': 40, 'category': 'tools', 'tool': 'flashcards'},
            {'id': 'tool-timer', 'name': 'Study focus timer', 'description': 'Set a study interval, pause and resume it, and track completed sessions on this device.', 'price': 20, 'category': 'tools', 'tool': 'timer'}
        ]
        for tool in tools:
            tool['owned'] = tool['id'] in owned
        return ok({'tools': tools})

    def require_tool(user_id, name):
        if not one('SELECT 1 FROM purchases WHERE user_id=? AND item_id=?', (user_id, 'tool-' + name)):
            raise ApiError(403, 'forbidden', 'Unlock this tool in the shop first')

    @app.get('/api/v1/tools/flashcards')
    def flashcards():
        require_tool(require_user()['id'], 'flashcards')
        return ok({'cards': STORE_DATA['flashcards']})

    @app.get('/api/v1/tools/notebook')
    def notes():
        user = require_user()
        require_tool(user['id'], 'notebook')
        return ok({'notes': all_rows('SELECT id,title,language,content,updated_at FROM study_notes WHERE user_id=? ORDER BY updated_at DESC,rowid DESC LIMIT 50', (user['id'],))})

    @app.post('/api/v1/tools/notebook')
    def save_note():
        user = require_user()
        require_tool(user['id'], 'notebook')
        body = json_body(60000)
        note_id = body.get('id')
        title = body.get('title')
        content = body.get('content', '')
        if not isinstance(note_id, str) or not re.fullmatch(r'[a-zA-Z0-9-]{16,64}', note_id):
            raise ApiError(400, 'bad_request', 'A valid note ID is required')
        if not isinstance(title, str) or not title.strip() or len(title) > 120:
            raise ApiError(400, 'bad_request', 'Give the note a title of 1 to 120 characters')
        if not isinstance(content, str) or len(content) > 12000:
            raise ApiError(400, 'bad_request', 'Notes can contain up to 12000 characters')
        language = body.get('language') if body.get('language') in LANGUAGES + ['text'] else 'text'
        count = one('SELECT COUNT(*) AS n FROM study_notes WHERE user_id=?', (user['id'],))['n']
        exists = one('SELECT 1 FROM study_notes WHERE user_id=? AND id=?', (user['id'], note_id))
        if count >= 50 and not exists:
            raise ApiError(409, 'conflict', 'Notebook is full. Export or remove a note before adding another.')
        execute('INSERT INTO study_notes(user_id,id,title,language,content) VALUES(?,?,?,?,?) ON CONFLICT(user_id,id) DO UPDATE SET title=excluded.title,language=excluded.language,content=excluded.content,updated_at=datetime(\'now\')', (user['id'], note_id, title.strip(), language, content))
        return ok({'saved': True, 'id': note_id})

    @app.delete('/api/v1/tools/notebook/<note_id>')
    def delete_note(note_id):
        user = require_user()
        require_tool(user['id'], 'notebook')
        execute('DELETE FROM study_notes WHERE user_id=? AND id=?', (user['id'], note_id))
        return ok({'deleted': True})

    def tutor_reply(message, history):
        test_provider = app.config.get('AI_REPLY')
        if callable(test_provider):
            return test_provider(message, history)
        endpoint = os.environ.get('AI_API_URL')
        if endpoint:
            messages = [{'role': 'system', 'content': 'You are CodeEdu, a patient coding tutor. Teach from first principles, explain mistakes, and give accurate runnable examples. Use plain text and fenced code blocks. Never claim to have run code. Do not use emojis.'}]
            messages.extend(history)
            messages.append({'role': 'user', 'content': message})
            payload = json.dumps({'model': os.environ.get('AI_MODEL', 'gpt-4o-mini'), 'messages': messages, 'max_tokens': 1800}).encode()
            headers = {'Content-Type': 'application/json'}
            if os.environ.get('AI_API_KEY'):
                headers['Authorization'] = 'Bearer ' + os.environ['AI_API_KEY']
            upstream = UrlRequest(endpoint, data=payload, headers=headers, method='POST')
            with urlopen(upstream, timeout=25) as result:
                data = json.loads(result.read(1048576))
            answer = data.get('choices', [{}])[0].get('message', {}).get('content')
        else:
            headers = {'User-Agent': 'ChatGPT/1.2027.000 (Android 15)', 'Accept': 'application/json', 'Content-Type': 'application/json', 'oai-client-type': 'android', 'oai-device-id': str(uuid.uuid4()), 'x-oai-convo-session-id': str(uuid.uuid4())}
            prepare = UrlRequest('https://android.chat.openai.com/backend-api/f/conversation/prepare', data=json.dumps({'action': 'next', 'model': 'gpt-5.6-sol'}).encode(), headers=headers, method='POST')
            try:
                with urlopen(prepare, timeout=5) as result:
                    conduit = json.loads(result.read(65536)).get('conduit_token')
                    if conduit:
                        headers['Conduit-Token'] = conduit
            except Exception:
                pass
            instruction = 'You are CodeEdu, a patient coding tutor. Teach from first principles, explain mistakes, and give accurate runnable examples. Use plain text and fenced code blocks. Never claim to have run code. Do not use emojis.'
            messages = [{'role': 'user', 'content': instruction}] + history + [{'role': 'user', 'content': message}]
            items = [{'id': str(uuid.uuid4()), 'author': {'role': item['role']}, 'content': {'content_type': 'text', 'parts': [item['content']]}} for item in messages]
            payload = json.dumps({'action': 'next', 'model': 'gpt-5.6-sol', 'parent_message_id': str(uuid.uuid4()), 'stream': True, 'messages': items}).encode()
            upstream = UrlRequest('https://android.chat.openai.com/backend-api/f/conversation', data=payload, headers=headers, method='POST')
            answer = ''
            with urlopen(upstream, timeout=25) as result:
                while True:
                    line = result.readline(1048576)
                    if not line:
                        break
                    if not line.startswith(b'data: '):
                        continue
                    raw = line[6:].strip()
                    if raw == b'[DONE]':
                        break
                    try:
                        event = json.loads(raw)
                        message_event = event.get('message', {})
                        if message_event.get('author', {}).get('role') == 'assistant':
                            parts = message_event.get('content', {}).get('parts', [])
                            text_parts = [part for part in parts if isinstance(part, str)]
                            if text_parts:
                                answer = '\n'.join(text_parts)
                    except (ValueError, TypeError):
                        continue
        if not isinstance(answer, str) or not answer.strip():
            raise RuntimeError('ai_empty_response')
        return answer[:24000]

    def expire_ai(user_id):
        execute("UPDATE ai_messages SET status='failed' WHERE user_id=? AND status='pending' AND created_at<datetime('now','-5 minutes')", (user_id,))

    @app.get('/api/v1/ai')
    def ai_history():
        user = require_user()
        expire_ai(user['id'])
        messages = all_rows("SELECT id,prompt,response,status,created_at FROM ai_messages WHERE user_id=? ORDER BY created_at DESC,rowid DESC LIMIT 30", (user['id'],))
        messages.reverse()
        wallet = one('SELECT coins,accent FROM wallets WHERE user_id=?', (user['id'],)) or {'coins': 0, 'accent': 'lime'}
        return ok({'messages': messages, 'cost': 10, 'currency': 'coins', **wallet})

    @app.post('/api/v1/ai')
    def ai_message():
        user = require_user()
        body = json_body(20000)
        message = body.get('message')
        message_id = body.get('id')
        if not isinstance(message, str) or not message.strip() or len(message) > 6000:
            raise ApiError(400, 'bad_request', 'Enter a message of 1 to 6000 characters')
        if not isinstance(message_id, str) or not re.fullmatch(r'[a-zA-Z0-9-]{16,64}', message_id):
            raise ApiError(400, 'bad_request', 'A valid message ID is required')
        prompt = message.strip()
        expire_ai(user['id'])
        previous = one('SELECT * FROM ai_messages WHERE user_id=? AND id=?', (user['id'], message_id))
        if previous:
            if previous['prompt'] != prompt:
                raise ApiError(409, 'conflict', 'Message ID already used')
            if previous['status'] != 'complete':
                raise ApiError(409, 'conflict', 'This message is still processing' if previous['status'] == 'pending' else 'This message failed and was refunded. Send again with a new ID.')
            wallet = one('SELECT coins,accent FROM wallets WHERE user_id=?', (user['id'],)) or {'coins': 0, 'accent': 'lime'}
            return ok({'id': message_id, 'response': previous['response'], **wallet})
        recent = one("SELECT COUNT(*) AS n FROM ai_messages WHERE user_id=? AND created_at>datetime('now','-1 minute')", (user['id'],))
        if recent['n'] >= 6:
            raise ApiError(429, 'rate_limited', 'Wait a minute before sending more messages')
        try:
            execute('INSERT INTO ai_messages(user_id,id,prompt) VALUES(?,?,?)', (user['id'], message_id, prompt))
        except sqlite3.IntegrityError as error:
            if 'insufficient_coins' in str(error):
                raise ApiError(409, 'conflict', 'You need 10 coins. Complete a level to earn more.')
            if 'UNIQUE' in str(error):
                raise ApiError(409, 'conflict', 'A message is already processing. Please wait.')
            raise
        history_rows = all_rows("SELECT prompt,response FROM ai_messages WHERE user_id=? AND status='complete' ORDER BY created_at DESC,rowid DESC LIMIT 5", (user['id'],))
        history_rows.reverse()
        history = []
        for row in history_rows:
            history.extend([{'role': 'user', 'content': row['prompt']}, {'role': 'assistant', 'content': row['response'][:4000]}])
        try:
            response_text = tutor_reply(prompt, history)
            saved = one("UPDATE ai_messages SET response=?,status='complete' WHERE user_id=? AND id=? AND status='pending' RETURNING id", (response_text, user['id'], message_id))
            if not saved:
                raise RuntimeError('ai_expired')
            wallet = one('SELECT coins,accent FROM wallets WHERE user_id=?', (user['id'],)) or {'coins': 0, 'accent': 'lime'}
            return ok({'id': message_id, 'response': response_text, **wallet})
        except Exception:
            execute("UPDATE ai_messages SET status='failed' WHERE user_id=? AND id=? AND status='pending'", (user['id'], message_id))
            return fail(503, 'ai_unavailable', 'AI could not reply. Your 10 coins have been refunded.')

    @app.post('/api/v1/friends/requests')
    def send_friend_request():
        user = require_user()
        username = str(json_body().get('username', '')).strip()
        target = one('SELECT id FROM users WHERE username=? COLLATE NOCASE AND banned=0', (username,))
        if not target:
            raise ApiError(404, 'not_found', 'User not found')
        if target['id'] == user['id']:
            raise ApiError(400, 'bad_request', 'You cannot befriend yourself')
        existing = one('SELECT * FROM friendships WHERE (requester_id=? AND addressee_id=?) OR (requester_id=? AND addressee_id=?)', (user['id'], target['id'], target['id'], user['id']))
        if existing:
            if existing['status'] == 'accepted':
                raise ApiError(409, 'conflict', 'Already friends')
            if existing['requester_id'] == user['id']:
                raise ApiError(409, 'conflict', 'Request already pending')
            execute("UPDATE friendships SET status='accepted' WHERE id=?", (existing['id'],))
            for uid in (existing['requester_id'], existing['addressee_id']):
                notify(uid, 'friend_accepted', 'You have a new friend connection', 'Say hi and compare progress.', '/friends')
            return ok({'status': 'accepted'})
        execute("INSERT INTO friendships(requester_id,addressee_id,status) VALUES(?,?,'pending')", (user['id'], target['id']))
        notify(target['id'], 'friend_request', '{} sent you a friend request'.format(user['username']), 'Open the friends page to respond.', '/friends')
        return ok({'status': 'pending'}, 201)

    @app.get('/api/v1/friends/requests')
    def friend_requests():
        user = require_user()
        incoming = all_rows("SELECT f.id,u.username,u.role,u.avatar_key,u.xp,f.created_at FROM friendships f JOIN users u ON u.id=f.requester_id WHERE f.addressee_id=? AND f.status='pending' ORDER BY f.created_at DESC", (user['id'],))
        outgoing = all_rows("SELECT f.id,u.username,u.role,u.avatar_key,u.xp,f.created_at FROM friendships f JOIN users u ON u.id=f.addressee_id WHERE f.requester_id=? AND f.status='pending' ORDER BY f.created_at DESC", (user['id'],))
        for rows in (incoming, outgoing):
            for row in rows:
                row['avatar_url'] = '/files/' + row.pop('avatar_key') if row.get('avatar_key') else None
        return ok({'incoming': incoming, 'outgoing': outgoing})

    @app.post('/api/v1/friends/requests/<int:request_id>/<action>')
    def respond_friend_request(request_id, action):
        user = require_user()
        if action not in ('accept', 'decline'):
            raise ApiError(400, 'bad_request', 'Unknown action')
        row = one("SELECT * FROM friendships WHERE id=? AND addressee_id=? AND status='pending'", (request_id, user['id']))
        if not row:
            raise ApiError(404, 'not_found', 'Request not found')
        if action == 'accept':
            execute("UPDATE friendships SET status='accepted' WHERE id=?", (request_id,))
            for uid in (row['requester_id'], row['addressee_id']):
                notify(uid, 'friend_accepted', 'You have a new friend connection', 'Say hi and compare progress.', '/friends')
            return ok({'status': 'accepted'})
        execute('DELETE FROM friendships WHERE id=?', (request_id,))
        return ok({'status': 'declined'})

    @app.get('/api/v1/friends')
    def friends():
        user = require_user()
        rows = all_rows("SELECT CASE WHEN f.requester_id=? THEN f.addressee_id ELSE f.requester_id END AS friend_id,u.username,u.role,u.avatar_key,u.level,u.streak,u.last_active_date FROM friendships f JOIN users u ON u.id=CASE WHEN f.requester_id=? THEN f.addressee_id ELSE f.requester_id END WHERE f.status='accepted' AND (f.requester_id=? OR f.addressee_id=?) ORDER BY u.username", (user['id'], user['id'], user['id'], user['id']))
        today = date.today().isoformat()
        return ok({'friends': [{'username': r['username'], 'role': r['role'], 'avatar_url': '/files/' + r['avatar_key'] if r['avatar_key'] else None, 'level': r['level'], 'streak': r['streak'], 'active_today': r['last_active_date'] == today} for r in rows]})

    @app.delete('/api/v1/friends/<username>')
    def remove_friend(username):
        user = require_user()
        target = one('SELECT id FROM users WHERE username=? COLLATE NOCASE', (username,))
        if not target:
            raise ApiError(404, 'not_found', 'User not found')
        execute("DELETE FROM friendships WHERE status IN ('accepted','pending') AND ((requester_id=? AND addressee_id=?) OR (requester_id=? AND addressee_id=?))", (user['id'], target['id'], target['id'], user['id']))
        return ok({'removed': True})

    @app.get('/api/v1/messages/threads')
    def message_threads():
        user = require_user()
        latest = all_rows('SELECT partner,MAX(id) AS last_id FROM (SELECT CASE WHEN sender_id=? THEN recipient_id ELSE sender_id END AS partner,id FROM messages WHERE sender_id=? OR recipient_id=?) GROUP BY partner', (user['id'], user['id'], user['id']))
        threads = []
        for item in latest:
            last = one('SELECT body,created_at,sender_id FROM messages WHERE id=?', (item['last_id'],))
            person = one('SELECT username,role,avatar_key FROM users WHERE id=?', (item['partner'],))
            unread = one('SELECT COUNT(*) AS n FROM messages WHERE sender_id=? AND recipient_id=? AND read_at IS NULL', (item['partner'], user['id']))
            if person:
                threads.append({'username': person['username'], 'role': person['role'], 'avatar_url': '/files/' + person['avatar_key'] if person['avatar_key'] else None, 'last_message': last['body'] or '(attachment)', 'last_at': last['created_at'], 'from_me': last['sender_id'] == user['id'], 'unread': unread['n']})
        threads.sort(key=lambda item: item['last_at'], reverse=True)
        return ok({'threads': threads})

    @app.get('/api/v1/messages/thread/<username>')
    def message_thread(username):
        user = require_user()
        other = one('SELECT id,username,role,avatar_key FROM users WHERE username=? COLLATE NOCASE AND banned=0', (username,))
        if not other:
            raise ApiError(404, 'not_found', 'User not found')
        execute("UPDATE messages SET read_at=datetime('now') WHERE sender_id=? AND recipient_id=? AND read_at IS NULL", (other['id'], user['id']))
        messages = all_rows('SELECT id,sender_id,body,attachment_key,attachment_name,created_at FROM messages WHERE (sender_id=? AND recipient_id=?) OR (sender_id=? AND recipient_id=?) ORDER BY created_at ASC LIMIT 200', (user['id'], other['id'], other['id'], user['id']))
        result = [{'id': m['id'], 'from_me': m['sender_id'] == user['id'], 'body': m['body'], 'attachment_url': '/files/' + m['attachment_key'] if m['attachment_key'] else None, 'attachment_name': m['attachment_name'], 'created_at': m['created_at']} for m in messages]
        return ok({'with': {'username': other['username'], 'role': other['role'], 'avatar_url': '/files/' + other['avatar_key'] if other['avatar_key'] else None}, 'messages': result})

    @app.post('/api/v1/messages')
    def send_message():
        user = require_user()
        body = json_body()
        recipient = one('SELECT id,banned FROM users WHERE username=? COLLATE NOCASE', (str(body.get('to', '')).strip(),))
        text = body.get('body')
        if not recipient:
            raise ApiError(404, 'not_found', 'Recipient not found')
        if recipient['banned']:
            raise ApiError(403, 'forbidden', 'Recipient is suspended')
        if recipient['id'] == user['id']:
            raise ApiError(400, 'bad_request', 'You cannot message yourself')
        if not isinstance(text, str) or not 1 <= len(text) <= 4000:
            raise ApiError(400, 'bad_request', 'Message must contain 1 to 4000 characters')
        attachment = body.get('attachment_key')
        attachment_name = None
        if attachment:
            file = one("SELECT key FROM files WHERE key=? AND user_id=? AND kind='attachment' AND deleted=0", (attachment, user['id']))
            if not file:
                raise ApiError(400, 'bad_request', 'Attachment not found or not owned by you')
            attachment_name = attachment.split('/')[-1]
        execute('INSERT INTO messages(sender_id,recipient_id,body,attachment_key,attachment_name) VALUES(?,?,?,?,?)', (user['id'], recipient['id'], text, attachment, attachment_name))
        notify(recipient['id'], 'message', 'New message from ' + user['username'], text[:140], '/messages')
        return ok({'sent': True})

    @app.get('/api/v1/snippets')
    def list_snippets():
        user = current_user()
        page = max(1, request.args.get('page', 1, type=int) or 1)
        conditions = []
        params = []
        if request.args.get('mine') == '1' and user:
            conditions.append('s.user_id=?')
            params.append(user['id'])
        else:
            conditions.append('s.is_public=1')
        if request.args.get('language'):
            conditions.append('s.language=?')
            params.append(request.args['language'])
        order = 'avg_rating DESC,s.rating_count DESC' if request.args.get('sort') == 'top' else 's.created_at DESC'
        rows = all_rows('SELECT s.id,s.title,s.language,LENGTH(s.content) AS size,s.created_at,u.username,u.role,u.avatar_key,CASE WHEN s.rating_count>0 THEN ROUND(s.rating_sum*1.0/s.rating_count,2) ELSE NULL END AS avg_rating,s.rating_count FROM snippets s JOIN users u ON u.id=s.user_id WHERE {} ORDER BY {} LIMIT 20 OFFSET ?'.format(' AND '.join(conditions), order), tuple(params + [(page - 1) * 20]))
        result = [{'id': r['id'], 'title': r['title'], 'language': r['language'], 'size': r['size'], 'author': r['username'], 'role': r['role'], 'author_avatar': '/files/' + r['avatar_key'] if r['avatar_key'] else None, 'avg_rating': r['avg_rating'], 'rating_count': r['rating_count'], 'created_at': r['created_at']} for r in rows]
        return ok({'page': page, 'snippets': result})

    @app.post('/api/v1/snippets')
    def create_snippet():
        user = require_user()
        body = json_body(10 * 1024 * 1024)
        title, language, content = body.get('title'), body.get('language'), body.get('content')
        if not isinstance(title, str) or not 3 <= len(title) <= 120 or not isinstance(language, str) or language not in LANGUAGES or not isinstance(content, str) or not content or len(content.encode()) > 10 * 1024 * 1024:
            raise ApiError(400, 'bad_request', 'Enter a title, language, and snippet content')
        is_public = bool(body.get('is_public', True))
        cursor = execute('INSERT INTO snippets(user_id,title,language,content,is_public) VALUES(?,?,?,?,?)', (user['id'], title.strip(), language, content, int(is_public)))
        snippet_id = cursor.lastrowid
        return ok({'id': snippet_id, 'mirrored_to_r2': False}, 201)

    @app.get('/api/v1/snippets/<int:snippet_id>')
    def get_snippet(snippet_id):
        user = current_user()
        snippet = one('SELECT * FROM snippets WHERE id=?', (snippet_id,))
        if not snippet:
            raise ApiError(404, 'not_found', 'Snippet not found')
        owned = bool(user and (snippet['user_id'] == user['id'] or user['role'] in ('admin', 'owner')))
        if not snippet['is_public'] and not owned:
            raise ApiError(403, 'forbidden', 'This snippet is private')
        author = one('SELECT username,role,avatar_key FROM users WHERE id=?', (snippet['user_id'],))
        rating = one('SELECT rating FROM snippet_ratings WHERE snippet_id=? AND user_id=?', (snippet_id, user['id'])) if user else None
        avg = round(snippet['rating_sum'] / snippet['rating_count'], 2) if snippet['rating_count'] else None
        return ok({'snippet': {'id': snippet_id, 'title': snippet['title'], 'language': snippet['language'], 'content': snippet['content'], 'is_public': bool(snippet['is_public']), 'avg_rating': avg, 'rating_count': snippet['rating_count'], 'created_at': snippet['created_at']}, 'author': {'username': author['username'], 'role': author['role'], 'avatar_url': '/files/' + author['avatar_key'] if author['avatar_key'] else None}, 'can_edit': owned, 'my_rating': rating['rating'] if rating else None})

    @app.put('/api/v1/snippets/<int:snippet_id>')
    def update_snippet(snippet_id):
        user = require_user()
        snippet = one('SELECT * FROM snippets WHERE id=?', (snippet_id,))
        if not snippet:
            raise ApiError(404, 'not_found', 'Snippet not found')
        if snippet['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'):
            raise ApiError(403, 'forbidden', 'Not allowed')
        body = json_body(10 * 1024 * 1024)
        title = body.get('title', snippet['title'])
        content = body.get('content', snippet['content'])
        language = body.get('language', snippet['language'])
        visibility = int(bool(body.get('is_public', snippet['is_public'])))
        if not isinstance(title, str) or not 3 <= len(title) <= 120 or not isinstance(content, str) or len(content.encode()) > 10 * 1024 * 1024 or language not in LANGUAGES:
            raise ApiError(400, 'bad_request', 'Invalid snippet fields')
        execute('UPDATE snippets SET title=?,content=?,language=?,is_public=? WHERE id=?', (title.strip(), content, language, visibility, snippet_id))
        return ok({'updated': True})

    @app.delete('/api/v1/snippets/<int:snippet_id>')
    def delete_snippet(snippet_id):
        user = require_user()
        snippet = one('SELECT * FROM snippets WHERE id=?', (snippet_id,))
        if not snippet:
            raise ApiError(404, 'not_found', 'Snippet not found')
        if snippet['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'):
            raise ApiError(403, 'forbidden', 'Not allowed')
        execute('DELETE FROM snippets WHERE id=?', (snippet_id,))
        return ok({'deleted': True})

    @app.get('/api/v1/snippets/<int:snippet_id>/comments')
    def snippet_comments(snippet_id):
        user = current_user()
        snippet = one('SELECT id,user_id,is_public FROM snippets WHERE id=?', (snippet_id,))
        if not snippet:
            raise ApiError(404, 'not_found', 'Snippet not found')
        if not snippet['is_public'] and (not user or (snippet['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'))):
            raise ApiError(403, 'forbidden', 'This snippet is private')
        rows = all_rows('SELECT sc.id,sc.body,sc.created_at,u.username,u.role,u.avatar_key FROM snippet_comments sc JOIN users u ON u.id=sc.user_id WHERE sc.snippet_id=? ORDER BY sc.created_at LIMIT 100', (snippet_id,))
        return ok({'comments': [{'id': r['id'], 'body': r['body'], 'created_at': r['created_at'], 'username': r['username'], 'role': r['role'], 'avatar_url': '/files/' + r['avatar_key'] if r['avatar_key'] else None} for r in rows]})

    @app.post('/api/v1/snippets/<int:snippet_id>/comments')
    def comment_snippet(snippet_id):
        user = require_user()
        body = json_body().get('body')
        snippet = one('SELECT id,user_id,title,is_public FROM snippets WHERE id=?', (snippet_id,))
        if not snippet:
            raise ApiError(404, 'not_found', 'Snippet not found')
        if not snippet['is_public'] and snippet['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'):
            raise ApiError(403, 'forbidden', 'This snippet is private')
        if not isinstance(body, str) or not 1 <= len(body) <= 2000:
            raise ApiError(400, 'bad_request', 'Comment must contain 1 to 2000 characters')
        execute('INSERT INTO snippet_comments(snippet_id,user_id,body) VALUES(?,?,?)', (snippet_id, user['id'], body))
        if snippet['user_id'] != user['id']:
            notify(snippet['user_id'], 'comment', '{} commented on {}'.format(user['username'], snippet['title']), body[:140], '/snippets')
        return ok({'commented': True}, 201)

    @app.post('/api/v1/snippets/<int:snippet_id>/rate')
    def rate_snippet(snippet_id):
        user = require_user()
        rating = json_body().get('rating')
        snippet = one('SELECT id,is_public FROM snippets WHERE id=?', (snippet_id,))
        if not snippet:
            raise ApiError(404, 'not_found', 'Snippet not found')
        if not snippet['is_public']:
            raise ApiError(403, 'forbidden', 'Cannot rate private snippets')
        if not isinstance(rating, int) or not 1 <= rating <= 5:
            raise ApiError(400, 'bad_request', 'Rating must be from 1 to 5')
        execute('INSERT INTO snippet_ratings(snippet_id,user_id,rating) VALUES(?,?,?) ON CONFLICT(snippet_id,user_id) DO UPDATE SET rating=excluded.rating', (snippet_id, user['id'], rating))
        execute('UPDATE snippets SET rating_sum=(SELECT COALESCE(SUM(rating),0) FROM snippet_ratings WHERE snippet_id=?),rating_count=(SELECT COUNT(*) FROM snippet_ratings WHERE snippet_id=?) WHERE id=?', (snippet_id, snippet_id, snippet_id))
        updated = one('SELECT rating_sum,rating_count FROM snippets WHERE id=?', (snippet_id,))
        return ok({'average': round(updated['rating_sum'] / updated['rating_count'], 2) if updated['rating_count'] else 0, 'count': updated['rating_count']})

    @app.get('/api/v1/projects')
    def list_projects():
        user = current_user()
        page = max(1, request.args.get('page', 1, type=int) or 1)
        mine = request.args.get('mine') == '1' and user
        conditions, params = [], []
        if mine:
            conditions.append('p.user_id=?')
            params.append(user['id'])
        else:
            conditions.append("p.visibility='public'")
        if request.args.get('lang'):
            conditions.append('p.language=?')
            params.append(request.args['lang'])
        rows = all_rows('SELECT p.id,p.title,p.description,p.language,p.visibility,p.file_size,p.file_name,p.stars,p.created_at,p.updated_at,u.username,u.role,u.avatar_key FROM projects p JOIN users u ON u.id=p.user_id WHERE {} ORDER BY p.created_at DESC LIMIT 20 OFFSET ?'.format(' AND '.join(conditions)), tuple(params + [(page - 1) * 20]))
        projects = [{'id': r['id'], 'title': r['title'], 'description': r['description'], 'language': r['language'], 'visibility': r['visibility'], 'file_size': r['file_size'], 'file_name': r['file_name'], 'stars': r['stars'], 'author': r['username'], 'role': r['role'], 'author_avatar': '/files/' + r['avatar_key'] if r['avatar_key'] else None, 'created_at': r['created_at'], 'updated_at': r['updated_at']} for r in rows]
        return ok({'page': page, 'projects': projects})

    @app.post('/api/v1/projects')
    def create_project():
        user = require_user()
        body = json_body()
        title = body.get('title')
        if not isinstance(title, str) or not 3 <= len(title) <= 120:
            raise ApiError(400, 'bad_request', 'Project title must contain 3 to 120 characters')
        visibility = body.get('visibility', 'public')
        repo = body.get('repo_url', '') or ''
        if visibility not in ('public', 'private') or repo and not re.match(r'^https://[^\s]+$', repo):
            raise ApiError(400, 'bad_request', 'Use a public or private project and an HTTPS repository URL')
        cursor = execute('INSERT INTO projects(user_id,title,description,language,visibility,repo_url) VALUES(?,?,?,?,?,?)', (user['id'], title.strip(), str(body.get('description', ''))[:2000], str(body.get('language', ''))[:30], visibility, repo))
        return ok({'project_id': cursor.lastrowid}, 201)

    @app.get('/api/v1/projects/<int:project_id>')
    def get_project(project_id):
        user = current_user()
        project = one('SELECT * FROM projects WHERE id=?', (project_id,))
        if not project:
            raise ApiError(404, 'not_found', 'Project not found')
        if project['visibility'] == 'private' and (not user or (project['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'))):
            raise ApiError(403, 'forbidden', 'This project is private')
        author = one('SELECT username,role,avatar_key FROM users WHERE id=?', (project['user_id'],))
        owns = bool(user and project['user_id'] == user['id'])
        view = {key: project[key] for key in ('id', 'title', 'description', 'language', 'visibility', 'file_size', 'file_name', 'repo_url', 'stars', 'created_at', 'updated_at')}
        view['file_key'] = project['file_key'] if owns else None
        return ok({'project': view, 'author': {'username': author['username'], 'role': author['role'], 'avatar_url': '/files/' + author['avatar_key'] if author['avatar_key'] else None}, 'can_edit': owns})

    @app.put('/api/v1/projects/<int:project_id>')
    def update_project(project_id):
        user = require_user()
        project = one('SELECT * FROM projects WHERE id=?', (project_id,))
        if not project:
            raise ApiError(404, 'not_found', 'Project not found')
        if project['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'):
            raise ApiError(403, 'forbidden', 'Not allowed')
        body = json_body()
        title = body.get('title', project['title'])
        description = body.get('description', project['description'])
        language = body.get('language', project['language'])
        visibility = body.get('visibility', project['visibility'])
        repo = body.get('repo_url', project['repo_url'])
        if not isinstance(title, str) or not 3 <= len(title) <= 120 or visibility not in ('public', 'private') or repo and not str(repo).startswith('https://'):
            raise ApiError(400, 'bad_request', 'Invalid project fields')
        execute("UPDATE projects SET title=?,description=?,language=?,visibility=?,repo_url=?,updated_at=datetime('now') WHERE id=?", (title, str(description)[:2000], str(language)[:30], visibility, repo, project_id))
        return ok({'updated': True})

    @app.delete('/api/v1/projects/<int:project_id>')
    def delete_project(project_id):
        user = require_user()
        project = one('SELECT * FROM projects WHERE id=?', (project_id,))
        if not project:
            raise ApiError(404, 'not_found', 'Project not found')
        if project['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'):
            raise ApiError(403, 'forbidden', 'Not allowed')
        if project['file_key']:
            file_path = Path(current_app.config['UPLOAD_DIR']) / project['file_key']
            file_path.unlink(missing_ok=True)
        execute('DELETE FROM projects WHERE id=?', (project_id,))
        return ok({'deleted': True})

    @app.post('/api/v1/projects/<int:project_id>/star')
    def star_project(project_id):
        user = require_user()
        project = one('SELECT id,visibility,stars FROM projects WHERE id=?', (project_id,))
        if not project:
            raise ApiError(404, 'not_found', 'Project not found')
        if project['visibility'] == 'private':
            raise ApiError(403, 'forbidden', 'Cannot star private projects')
        existing = one('SELECT 1 FROM project_stars WHERE project_id=? AND user_id=?', (project_id, user['id']))
        if existing:
            execute('DELETE FROM project_stars WHERE project_id=? AND user_id=?', (project_id, user['id']))
            execute('UPDATE projects SET stars=MAX(0,stars-1) WHERE id=?', (project_id,))
            return ok({'starred': False, 'stars': max(0, project['stars'] - 1)})
        execute('INSERT INTO project_stars(project_id,user_id) VALUES(?,?)', (project_id, user['id']))
        execute('UPDATE projects SET stars=stars+1 WHERE id=?', (project_id,))
        return ok({'starred': True, 'stars': project['stars'] + 1})

    def week_label():
        today = date.today()
        year, week, _ = today.isocalendar()
        return '{}-W{:02d}'.format(year, week)

    def ensure_weekly_contest():
        label = week_label()
        existing = one('SELECT id FROM contests WHERE week_label=?', (label,))
        if existing:
            return
        pool = [r['id'] for r in all_rows("SELECT id FROM challenges WHERE type IN ('mcq','output','order')")]
        if not pool:
            return
        picked = secrets.SystemRandom().sample(pool, min(5, len(pool)))
        now = datetime.now(timezone.utc)
        execute("INSERT OR IGNORE INTO contests(title,week_label,starts_at,ends_at,challenge_ids_json,status) VALUES(?,?,?,?,?,'open')", ('Weekly Contest ' + label, label, now.strftime('%Y-%m-%d %H:%M:%S'), (now + timedelta(days=7)).strftime('%Y-%m-%d %H:%M:%S'), json.dumps(picked)))

    @app.get('/api/v1/contests')
    def contests():
        return ok({'contests': all_rows('SELECT id,title,week_label,starts_at,ends_at,status FROM contests ORDER BY starts_at DESC LIMIT 20')})

    @app.get('/api/v1/contests/current')
    def current_contest():
        user = current_user()
        ensure_weekly_contest()
        contest = one("SELECT * FROM contests WHERE status='open' ORDER BY starts_at DESC LIMIT 1")
        if not contest:
            return ok({'contest': None, 'message': 'No open contest right now. New contests appear every Monday.'})
        try:
            ids = json.loads(contest['challenge_ids_json'])
        except ValueError:
            ids = []
        challenges = []
        for challenge_id in ids:
            row = one('SELECT ch.id,ch.type,ch.prompt,ch.payload_json,ch.xp_reward,l.language FROM challenges ch JOIN lessons l ON l.id=ch.lesson_id WHERE ch.id=?', (challenge_id,))
            if not row:
                continue
            payload = json.loads(row['payload_json'] or '{}')
            item = {'id': row['id'], 'language': row['language'], 'type': row['type'], 'prompt': row['prompt'], 'xp_value': row['xp_reward'] * 5}
            if row['type'] == 'mcq':
                item['options'] = payload.get('options')
            elif row['type'] == 'output':
                item['code'] = payload.get('code')
            elif row['type'] in ('complete', 'fix'):
                item['starter'] = payload.get('starter') or payload.get('buggy')
            elif row['type'] == 'order':
                item['items'] = payload.get('items')
            challenges.append(item)
        participation = one('SELECT score,answers_json,finished_at FROM contest_participants WHERE contest_id=? AND user_id=?', (contest['id'], user['id'])) if user else None
        answered = list(json.loads(participation['answers_json'] or '{}')) if participation else []
        return ok({'contest': {'id': contest['id'], 'title': contest['title'], 'week': contest['week_label'], 'starts_at': contest['starts_at'], 'ends_at': contest['ends_at'], 'challenge_count': len(challenges)}, 'challenges': challenges, 'participation': {'score': participation['score'], 'answered': answered, 'finished': bool(participation['finished_at'])} if participation else None, 'joined': bool(participation)})

    @app.post('/api/v1/contests/current/join')
    def join_contest():
        user = require_user()
        ensure_weekly_contest()
        contest = one("SELECT * FROM contests WHERE status='open' ORDER BY starts_at DESC LIMIT 1")
        if not contest:
            raise ApiError(404, 'not_found', 'No open contest')
        execute('INSERT OR IGNORE INTO contest_participants(contest_id,user_id) VALUES(?,?)', (contest['id'], user['id']))
        return ok({'joined': True})

    @app.post('/api/v1/contests/current/submit')
    def contest_answer():
        user = require_user()
        body = json_body()
        try:
            challenge_id = int(body.get('challenge_id'))
        except (TypeError, ValueError):
            raise ApiError(400, 'bad_request', 'Choose a contest challenge')
        contest = one("SELECT * FROM contests WHERE status='open' ORDER BY starts_at DESC LIMIT 1")
        if not contest:
            raise ApiError(404, 'not_found', 'No open contest')
        participation = one('SELECT * FROM contest_participants WHERE contest_id=? AND user_id=?', (contest['id'], user['id']))
        if not participation:
            raise ApiError(400, 'bad_request', 'Join the contest before submitting')
        if participation['finished_at']:
            raise ApiError(409, 'conflict', 'You already finished this contest')
        ids = json.loads(contest['challenge_ids_json'] or '[]')
        if challenge_id not in ids:
            raise ApiError(400, 'bad_request', 'Challenge not part of this contest')
        answers = json.loads(participation['answers_json'] or '{}')
        if answers.get(str(challenge_id), {}).get('correct'):
            raise ApiError(409, 'conflict', 'Already solved. One correct answer per challenge.')
        challenge = one('SELECT * FROM challenges WHERE id=?', (challenge_id,))
        if not challenge:
            raise ApiError(404, 'not_found', 'Challenge not found')
        order = body.get('order')
        if challenge['type'] == 'order' and not order:
            answer = str(body.get('answer', ''))
            if re.fullmatch(r'\d+(?:\s*,\s*\d+)*', answer.strip()):
                order = [int(value) for value in answer.split(',')]
        verdict = grade_challenge(challenge, {'answer': body.get('answer'), 'code': body.get('code'), 'order': order})
        if verdict['passed']:
            answers[str(challenge_id)] = {'correct': True}
        solved_ids = [int(key) for key, value in answers.items() if value.get('correct')]
        solved = len(solved_ids)
        all_solved = solved >= len(ids)
        xp_rows = all_rows('SELECT xp_reward FROM challenges WHERE id IN ({})'.format(','.join('?' for _ in solved_ids)), tuple(solved_ids)) if solved_ids else []
        score = sum(row['xp_reward'] * 5 for row in xp_rows)
        saved = one("UPDATE contest_participants SET answers_json=?,score=?,finished_at=CASE WHEN ? THEN datetime('now') ELSE finished_at END WHERE contest_id=? AND user_id=? AND answers_json=? AND finished_at IS NULL RETURNING score", (json.dumps(answers), score, int(all_solved), contest['id'], user['id'], participation['answers_json']))
        if not saved:
            raise ApiError(409, 'conflict', 'Contest changed. Reload before submitting.')
        return ok({'passed': verdict['passed'], 'results': verdict['results'], 'score': score, 'solved': solved, 'total': len(ids), 'finished': all_solved})

    @app.get('/api/v1/contests/<int:contest_id>/leaderboard')
    def contest_leaderboard(contest_id):
        contest = one('SELECT id,title,week_label FROM contests WHERE id=?', (contest_id,))
        if not contest:
            raise ApiError(404, 'not_found', 'Contest not found')
        rows = all_rows('SELECT cp.score,cp.finished_at,u.username,u.role,u.avatar_key,u.level FROM contest_participants cp JOIN users u ON u.id=cp.user_id WHERE cp.contest_id=? ORDER BY cp.score DESC,cp.finished_at LIMIT 100', (contest_id,))
        standings = [{'rank': i + 1, 'username': r['username'], 'role': r['role'], 'avatar_url': '/files/' + r['avatar_key'] if r['avatar_key'] else None, 'level': r['level'], 'score': r['score'], 'finished_at': r['finished_at']} for i, r in enumerate(rows)]
        return ok({'contest': contest, 'standings': standings})

    @app.get('/api/v1/search')
    def search():
        query_text = request.args.get('q', '').strip()[:100]
        kind = request.args.get('type', 'all')
        if len(query_text) < 2:
            return ok({'lessons': [], 'users': [], 'snippets': [], 'challenges': []})
        result = {}
        pattern = '%' + query_text + '%'
        if kind in ('all', 'lessons'):
            result['lessons'] = all_rows('SELECT id,title,language,level_num FROM lessons WHERE title LIKE ? OR theory LIKE ? LIMIT 10', (pattern, pattern))
        if kind in ('all', 'users'):
            rows = all_rows('SELECT username,role,avatar_key,xp FROM users WHERE banned=0 AND (username LIKE ? OR bio LIKE ?) LIMIT 10', (pattern, pattern))
            result['users'] = [{'username': r['username'], 'role': r['role'], 'avatar_url': '/files/' + r['avatar_key'] if r['avatar_key'] else None, 'xp': r['xp']} for r in rows]
        if kind in ('all', 'snippets'):
            result['snippets'] = all_rows('SELECT id,title,language FROM snippets WHERE is_public=1 AND (title LIKE ? OR content LIKE ?) LIMIT 10', (pattern, pattern))
        if kind in ('all', 'challenges'):
            result['challenges'] = all_rows('SELECT ch.id,ch.prompt,ch.type,l.language FROM challenges ch JOIN lessons l ON l.id=ch.lesson_id WHERE ch.prompt LIKE ? LIMIT 10', (pattern,))
        return ok(result)

    @app.get('/api/v1/admin/code-similarity')
    def code_similarity_report():
        user = require_admin()
        rate_key = 'code_similarity:{}:{}'.format(user['id'], int(time.time() // 60))
        with RATE_LOCK:
            rate_count = RATE_STATE.get(rate_key, 0) + 1
            RATE_STATE[rate_key] = rate_count
        if rate_count > 10:
            raise ApiError(429, 'rate_limited', 'Too many analysis requests, slow down')
        challenge_id = request.args.get('challenge_id', type=int)
        if not challenge_id:
            raise ApiError(400, 'bad_request', 'Choose a challenge')
        if not one('SELECT id FROM challenges WHERE id=?', (challenge_id,)):
            raise ApiError(404, 'not_found', 'Challenge not found')
        rows = all_rows('SELECT s.user_id,u.username,s.code FROM submissions s JOIN users u ON u.id=s.user_id WHERE s.challenge_id=? AND s.passed=1 AND length(trim(s.code)) BETWEEN 80 AND 50000 ORDER BY s.id DESC LIMIT 500', (challenge_id,))
        latest_by_user = {}
        for row in rows:
            latest_by_user.setdefault(row['user_id'], row)
        samples = list(latest_by_user.values())[:100]
        if len(samples) < 2:
            return ok({'challenge_id': challenge_id, 'submissions_checked': len(samples), 'matches': [], 'accelerator': 'none'})
        analyzer = current_app.config.get('CODE_SIMILARITY_ANALYZER', analyze_code_similarity)
        try:
            analysis = analyzer([row['code'] for row in samples])
        except Exception:
            raise ApiError(503, 'accelerator_unavailable', 'Code similarity analysis is temporarily unavailable')
        matches = []
        for pair in analysis.get('matches', []):
            left = pair.get('left')
            right = pair.get('right')
            score = pair.get('score')
            if not isinstance(left, int) or not isinstance(right, int) or left == right or not isinstance(score, (int, float)):
                continue
            if left < 0 or right < 0 or left >= len(samples) or right >= len(samples):
                continue
            matches.append({'users': [samples[left]['username'], samples[right]['username']], 'similarity': round(float(score), 4)})
        return ok({'challenge_id': challenge_id, 'submissions_checked': len(samples), 'matches': matches, 'accelerator': str(analysis.get('accelerator', 'unknown'))})

    @app.get('/api/v1/notifications')
    def notifications():
        user = require_user()
        since_id = max(0, request.args.get('since_id', 0, type=int) or 0)
        rows = all_rows('SELECT id,type,title,body,link,read_at,created_at FROM notifications WHERE user_id=? AND id>? ORDER BY id DESC LIMIT 50', (user['id'], since_id))
        unread = one('SELECT COUNT(*) AS n FROM notifications WHERE user_id=? AND read_at IS NULL', (user['id'],))['n']
        return ok({'notifications': rows, 'unread': unread})

    @app.post('/api/v1/notifications/read')
    def mark_notifications_read():
        user = require_user()
        execute("UPDATE notifications SET read_at=datetime('now') WHERE user_id=? AND read_at IS NULL", (user['id'],))
        return ok({'read': True})

    @app.get('/api/v1/events')
    def event_stream():
        user = require_user()
        since_id = max(0, request.args.get('since_id', 0, type=int) or 0)
        rows = all_rows('SELECT id,type,title,body,link,created_at FROM notifications WHERE user_id=? AND id>? ORDER BY id LIMIT 20', (user['id'], since_id))
        body = ': connected\n\n' + ''.join('event: notification\ndata: {}\n\n'.format(json.dumps(row)) for row in rows) + 'event: bye\ndata: {}\n\n'
        return Response(body, mimetype='text/event-stream', headers={'Cache-Control': 'no-cache', 'Connection': 'keep-alive'})

    def save_upload(user, kind, filename, mime, content, is_public=False):
        if not content:
            raise ApiError(400, 'bad_request', 'Empty file')
        key = '{}/{}.{}'.format(kind + 's' if not kind.endswith('s') else kind, uuid.uuid4().hex, secure_filename(filename).rsplit('.', 1)[-1].lower() if '.' in filename else 'bin')
        path = Path(current_app.config['UPLOAD_DIR']) / key
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(content)
        execute('INSERT INTO files(key,user_id,kind,original_name,mime_type,size,public) VALUES(?,?,?,?,?,?,?)', (key, user['id'], kind, filename[:255], mime[:120], len(content), int(is_public)))
        return key

    @app.post('/api/v1/uploads')
    def upload_file():
        user = require_user()
        kind = request.args.get('kind', 'attachment')
        if kind != 'attachment':
            raise ApiError(400, 'bad_request', 'Use the avatar endpoint for avatars')
        mime = request.content_type.split(';')[0] if request.content_type else ''
        allowed = {'application/pdf', 'text/plain', 'text/markdown', 'image/png', 'image/jpeg', 'image/webp', 'application/zip', 'application/gzip'}
        if mime not in allowed:
            raise ApiError(400, 'bad_request', 'Unsupported file type')
        content = request.get_data(cache=False)
        if len(content) > 20 * 1024 * 1024:
            raise ApiError(413, 'too_large', 'File exceeds the 20MB limit')
        filename = request.headers.get('X-Filename') or 'attachment.bin'
        key = save_upload(user, 'attachment', filename, mime, content)
        return ok({'key': key, 'url': '/files/' + key, 'size': len(content)})

    @app.post('/api/v1/avatar')
    def upload_avatar():
        user = require_user()
        mime = request.content_type.split(';')[0] if request.content_type else ''
        allowed = {'image/png': (b'\x89PNG\r\n\x1a\n', 'png'), 'image/jpeg': (b'\xff\xd8\xff', 'jpg'), 'image/webp': (b'RIFF', 'webp')}
        content = request.get_data(cache=False)
        if mime not in allowed or not content or len(content) > 5 * 1024 * 1024:
            raise ApiError(400, 'bad_request', 'Upload a PNG, JPEG, or WebP image under 5MB')
        magic, extension = allowed[mime]
        if not content.startswith(magic) or (mime == 'image/webp' and content[8:12] != b'WEBP'):
            raise ApiError(400, 'bad_request', 'Invalid image file')
        filename = request.headers.get('X-Filename') or 'avatar.' + extension
        key = save_upload(user, 'avatar', filename, mime, content, True)
        if user.get('avatar_key'):
            execute('UPDATE files SET deleted=1 WHERE key=?', (user['avatar_key'],))
        execute('UPDATE users SET avatar_key=? WHERE id=?', (key, user['id']))
        return ok({'avatar_url': '/files/' + key, 'key': key})

    @app.get('/files/<path:key>')
    def serve_file(key):
        user = current_user()
        meta = one('SELECT * FROM files WHERE key=? AND deleted=0', (key,))
        if not meta:
            raise ApiError(404, 'not_found', 'File not found')
        authorized = bool(meta['public'])
        if meta['kind'] == 'project':
            project = one('SELECT visibility FROM projects WHERE file_key=?', (key,))
            authorized = bool(project and project['visibility'] == 'public')
        signed = decode_jwt(request.args.get('token', ''), config_secret(current_app)) if request.args.get('token') else None
        if signed and signed.get('typ') == 'file' and signed.get('key') == key:
            authorized = True
        if user and (meta['user_id'] == user['id'] or user['role'] in ('admin', 'owner')):
            authorized = True
        if user and meta['kind'] == 'attachment':
            authorized = authorized or bool(one('SELECT id FROM messages WHERE attachment_key=? AND recipient_id=? LIMIT 1', (key, user['id'])))
        if not authorized:
            raise ApiError(403, 'forbidden', 'No access to this file')
        path = (Path(current_app.config['UPLOAD_DIR']) / key).resolve()
        try:
            path.relative_to(Path(current_app.config['UPLOAD_DIR']).resolve())
        except ValueError:
            raise ApiError(404, 'not_found', 'File not found')
        if not path.is_file():
            raise ApiError(404, 'not_found', 'File not found')
        disposition = 'inline' if meta['kind'] == 'avatar' else 'attachment'
        response = send_file(path, mimetype=meta['mime_type'] or 'application/octet-stream', as_attachment=disposition == 'attachment', download_name=meta['original_name'] or path.name)
        response.headers['Content-Security-Policy'] = "sandbox; default-src 'none'"
        response.headers['Cache-Control'] = 'public, max-age=86400' if meta['kind'] == 'avatar' and meta['public'] else 'private, no-store'
        return response

    @app.post('/api/v1/projects/<int:project_id>/upload')
    def upload_project(project_id):
        user = require_user()
        project = one('SELECT * FROM projects WHERE id=?', (project_id,))
        if not project:
            raise ApiError(404, 'not_found', 'Project not found')
        if project['user_id'] != user['id']:
            raise ApiError(403, 'forbidden', 'Not allowed')
        mime = request.content_type.split(';')[0] if request.content_type else ''
        allowed = {'application/zip', 'application/gzip', 'application/x-tar', 'application/x-gzip', 'application/x-bzip2'}
        content = request.get_data(cache=False)
        if mime not in allowed or not content:
            raise ApiError(400, 'bad_request', 'Please upload a compressed archive (zip, tar, gz)')
        if len(content) > 50 * 1024 * 1024:
            raise ApiError(413, 'too_large', 'File exceeds 50MB limit')
        filename = secure_filename(request.headers.get('X-Filename') or 'project-{}.zip'.format(project_id))
        if project['file_key']:
            execute('UPDATE files SET deleted=1 WHERE key=?', (project['file_key'],))
            (Path(current_app.config['UPLOAD_DIR']) / project['file_key']).unlink(missing_ok=True)
        key = save_upload(user, 'project', filename, mime, content, project['visibility'] == 'public')
        execute("UPDATE projects SET file_key=?,file_size=?,file_name=?,updated_at=datetime('now') WHERE id=?", (key, len(content), filename, project_id))
        return ok({'file_key': key, 'file_size': len(content), 'file_name': filename})

    @app.get('/api/v1/projects/<int:project_id>/download')
    def download_project(project_id):
        user = current_user()
        project = one('SELECT * FROM projects WHERE id=?', (project_id,))
        if not project:
            raise ApiError(404, 'not_found', 'Project not found')
        if not project['file_key']:
            raise ApiError(404, 'not_found', 'No file uploaded')
        if project['visibility'] == 'private' and (not user or (project['user_id'] != user['id'] and user['role'] not in ('admin', 'owner'))):
            raise ApiError(403, 'forbidden', 'This project is private')
        path = Path(current_app.config['UPLOAD_DIR']) / project['file_key']
        if not path.is_file():
            raise ApiError(404, 'not_found', 'File not found')
        return send_file(path, as_attachment=True, download_name=project['file_name'] or path.name)

    def load_duel(duel_id, user_id):
        row = one('SELECT * FROM duels WHERE id=? AND user_id=?', (duel_id, user_id))
        if not row:
            raise ApiError(404, 'not_found', 'Duel not found')
        try:
            row['rounds'] = json.loads(row.pop('rounds_json') or '[]')
        except ValueError:
            raise ApiError(500, 'server_error', 'Corrupt duel state')
        return row

    def finish_duel(duel):
        winner = 'user' if duel['user_score'] > duel['bot_score'] else 'bot' if duel['bot_score'] > duel['user_score'] else 'tie'
        execute("UPDATE duels SET rounds_json=?,status='finished',winner=?,xp_awarded=0,ended_at=datetime('now') WHERE id=? AND status='active'", (json.dumps(duel['rounds']), winner, duel['id']))
        duel['status'] = 'finished'
        duel['winner'] = winner
        duel['xp_awarded'] = 0

    def duel_view(duel):
        try:
            started = datetime.fromisoformat(duel['started_at'].replace('Z', '+00:00'))
            if started.tzinfo is None:
                started = started.replace(tzinfo=timezone.utc)
        except (ValueError, TypeError):
            started = datetime.now(timezone.utc)
        elapsed = int((datetime.now(timezone.utc) - started).total_seconds() * 1000)
        if duel['status'] == 'active' and elapsed > 300000:
            for round_data in duel['rounds']:
                if not round_data.get('botResolved'):
                    duel['bot_score'] += 120 if round_data['bot_correct'] else 25
                    round_data['botResolved'] = True
            finish_duel(duel)
        answered = sum(1 for item in duel['rounds'] if item['user_answer'] is not None)
        current = duel['rounds'][answered] if duel['status'] == 'active' and answered < len(duel['rounds']) else None
        history = []
        for item in duel['rounds']:
            value = {'prompt': item['prompt'], 'your_answer': item['user_answer'], 'correct': item['correct']}
            if item['user_answer'] is not None:
                value['answer'] = item['answer']
            history.append(value)
        current_view = None
        if current:
            current_view = {'index': answered, 'type': current['type'], 'prompt': current['prompt'], 'options': current.get('options'), 'code': current.get('code')}
        return {'id': duel['id'], 'opponent': duel['opponent_name'], 'language': duel['language'], 'status': duel['status'], 'winner': duel['winner'], 'user_score': duel['user_score'], 'bot_score': duel['bot_score'], 'xp_awarded': duel['xp_awarded'], 'total_rounds': len(duel['rounds']), 'answered_rounds': answered, 'time_limit_ms': 300000, 'remaining_ms': max(0, 300000 - elapsed), 'current_round': current_view, 'history': history}

    @app.post('/api/v1/duels')
    def create_duel():
        user = require_user()
        body = json_body()
        language = body.get('language')
        if language not in LANGUAGES:
            raise ApiError(400, 'bad_request', 'Choose a language')
        rows = all_rows("SELECT ch.* FROM challenges ch JOIN lessons l ON l.id=ch.lesson_id WHERE l.language=? AND ch.type IN ('mcq','output')", (language,))
        if not rows:
            rows = all_rows("SELECT * FROM challenges WHERE type IN ('mcq','output')")
        if not rows:
            raise ApiError(503, 'unavailable', 'No challenge pool')
        picked = secrets.SystemRandom().sample(rows, min(5, len(rows)))
        rounds = []
        for row in picked:
            payload = json.loads(row['payload_json'] or '{}')
            solution = json.loads(row['solution_json'] or '{}')
            rounds.append({'challenge_id': row['id'], 'type': row['type'], 'prompt': row['prompt'], 'options': payload.get('options') if row['type'] == 'mcq' else None, 'code': payload.get('code') if row['type'] == 'output' else None, 'answer': str(solution.get('answer', '')), 'bot_delay_ms': secrets.randbelow(14000) + 8000, 'bot_correct': secrets.randbelow(100) < 65, 'user_answer': None, 'correct': None})
        duel_id = str(uuid.uuid4())
        execute('INSERT INTO duels(id,user_id,opponent_name,language,rounds_json,state_json) VALUES(?,?,?,?,?,?)', (duel_id, user['id'], str(body.get('opponent') or 'BotBottington')[:30], language, json.dumps(rounds), '{}'))
        return ok({'duel_id': duel_id})

    @app.get('/api/v1/duels/history')
    def duel_history():
        user = require_user()
        return ok({'duels': all_rows('SELECT id,opponent_name,language,status,winner,user_score,bot_score,xp_awarded,started_at,ended_at FROM duels WHERE user_id=? ORDER BY started_at DESC LIMIT 25', (user['id'],))})

    @app.get('/api/v1/duels/<duel_id>')
    def get_duel(duel_id):
        user = require_user()
        duel = load_duel(duel_id, user['id'])
        return ok(duel_view(duel))

    @app.post('/api/v1/duels/<duel_id>/answer')
    def answer_duel(duel_id):
        user = require_user()
        answer = json_body().get('answer')
        if not isinstance(answer, str) or len(answer) > 200:
            raise ApiError(400, 'bad_request', 'Answer must contain up to 200 characters')
        duel = load_duel(duel_id, user['id'])
        if duel['status'] != 'active':
            raise ApiError(409, 'conflict', 'This duel is already finished')
        answered = sum(1 for item in duel['rounds'] if item['user_answer'] is not None)
        if answered >= len(duel['rounds']):
            raise ApiError(409, 'conflict', 'All rounds already played')
        try:
            started = datetime.fromisoformat(duel['started_at'].replace('Z', '+00:00'))
            if started.tzinfo is None:
                started = started.replace(tzinfo=timezone.utc)
        except (ValueError, TypeError):
            started = datetime.now(timezone.utc)
        elapsed = int((datetime.now(timezone.utc) - started).total_seconds() * 1000)
        if elapsed > 300000:
            duel_view(duel)
            raise ApiError(409, 'conflict', 'Time is up. Duel finished.')
        round_data = duel['rounds'][answered]
        if round_data['type'] == 'mcq':
            correct = answer.strip().isdigit() and int(answer) == int(round_data['answer'])
        else:
            correct = answer.strip().lower() == round_data['answer'].strip().lower()
        round_data['user_answer'] = answer
        round_data['correct'] = bool(correct)
        seconds = elapsed // 1000
        speed = max(0, 50 - min(50, max(0, seconds - 5))) if correct else 0
        duel['user_score'] += (100 + speed) if correct else 0
        if elapsed >= round_data['bot_delay_ms'] and not round_data.get('botResolved'):
            round_data['botResolved'] = True
            duel['bot_score'] += 120 + secrets.randbelow(20) if round_data['bot_correct'] else 25
        all_answered = all(item['user_answer'] is not None for item in duel['rounds'])
        if all_answered:
            for item in duel['rounds']:
                if not item.get('botResolved'):
                    duel['bot_score'] += 120 if item['bot_correct'] else 25
                    item['botResolved'] = True
        execute("UPDATE duels SET rounds_json=?,user_score=?,bot_score=? WHERE id=? AND status='active'", (json.dumps(duel['rounds']), duel['user_score'], duel['bot_score'], duel_id))
        if all_answered:
            finish_duel(duel)
        return ok(duel_view(duel))

    @app.get('/api/v1/export/<job_id>')
    def export_status(job_id):
        user = require_user()
        job = one('SELECT * FROM jobs WHERE id=?', (job_id,))
        if not job or job['type'] not in ('pdf_export', 'data_export'):
            raise ApiError(404, 'not_found', 'Export job not found')
        payload = json.loads(job['payload_json'] or '{}')
        if payload.get('userId') != user['id'] and user['role'] not in ('admin', 'owner'):
            raise ApiError(403, 'forbidden', 'Not allowed')
        if job['status'] != 'done':
            return ok({'status': job['status'], 'download_url': None})
        key = json.loads(job['result'] or '{}').get('file_key')
        token = encode_jwt({'key': key, 'typ': 'file'}, config_secret(current_app), 600)
        return ok({'status': 'done', 'download_url': '/files/' + quote(key, safe='/') + '?token=' + quote(token), 'expires_in': 600})

    @app.post('/api/v1/export/resume')
    def request_resume_export():
        user = require_user()
        progress = level_progress(user['xp'])
        passed = all_rows('SELECT l.language,COUNT(p.lesson_id) AS passed FROM lessons l LEFT JOIN progress p ON p.lesson_id=l.id AND p.user_id=? AND p.passed=1 GROUP BY l.language ORDER BY l.language', (user['id'],))
        lines = ['CodeEdu learning resume', 'Username: ' + user['username'], 'Generated: ' + datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M UTC'), 'Level: {}'.format(progress['level']), 'XP: {}'.format(user['xp']), 'Current streak: {}'.format(user['streak']), '', 'Language progress']
        lines.extend('{}: {} levels completed'.format(row['language'].title(), row['passed'] or 0) for row in passed)
        content = render_pdf(lines)
        key = save_upload(user, 'export', user['username'] + '-progress-resume.pdf', 'application/pdf', content, False)
        job_id = str(uuid.uuid4())
        execute("INSERT INTO jobs(id,type,payload_json,status,result) VALUES(?,?,?,'done',?)", (job_id, 'pdf_export', json.dumps({'userId': user['id']}), json.dumps({'file_key': key})))
        notify(user['id'], 'export', 'Your progress resume is ready', 'Download your learning progress resume.', '/profile')
        return ok({'job_id': job_id, 'queued': False, 'message': 'Your resume is ready.'})

    @app.route('/', methods=['GET'])
    def home_page():
        return send_from_directory(PUBLIC, 'index.html')

    @app.get('/<path:path>')
    def static_page(path):
        if path.startswith('api/'):
            raise ApiError(404, 'not_found', 'Not found')
        safe = Path(path)
        if safe.is_absolute() or '..' in safe.parts:
            raise ApiError(404, 'not_found', 'Not found')
        target = PUBLIC / safe
        if target.is_file():
            return send_from_directory(PUBLIC, str(safe))
        if not safe.suffix:
            page = PUBLIC / (str(safe) + '.html')
            if page.is_file():
                return send_from_directory(PUBLIC, str(safe) + '.html')
        not_found = PUBLIC / '404.html'
        if not_found.is_file():
            raise ApiError(404, 'not_found', 'Not found')
        response = send_from_directory(PUBLIC, '404.html')
        response.status_code = 404
        return response

    return app


app = make_app()

if __name__ == '__main__':
    app.run(host=os.environ.get('HOST', '127.0.0.1'), port=int(os.environ.get('PORT', '8000')))
