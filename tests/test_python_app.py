import json
import sqlite3
import os
import tempfile
import unittest
from contextlib import closing
from unittest.mock import patch

from app import make_app


class PythonAppTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory()
        cls.database = os.path.join(cls.temp_dir.name, 'codeedu.sqlite3')
        cls.ai_environment = patch.dict(os.environ, {'AI_API_URL': 'http://127.0.0.1:1/v1/chat/completions'})
        cls.ai_environment.start()
        cls.app = make_app({'TESTING': True, 'DATABASE': cls.database, 'UPLOAD_DIR': os.path.join(cls.temp_dir.name, 'uploads')})
        cls.client = cls.app.test_client()
        cls.client.get('/api/v1/health')
        response = cls.client.post('/api/v1/auth/register', json={'username': 'student_one', 'email': 'student@example.test', 'password': 'correct-horse-44'})
        if response.status_code != 201:
            raise AssertionError(response.get_data(as_text=True))
        cls.user = response.json['data']['user']
        cls.token = response.json['data']['access_token']

    @classmethod
    def tearDownClass(cls):
        cls.ai_environment.stop()
        cls.temp_dir.cleanup()

    def csrf_header(self):
        cookie = self.client.get_cookie('csrf')
        return {'X-CSRF-Token': cookie.value if cookie else ''}

    def authenticated(self):
        return {'Authorization': 'Bearer ' + self.token, **self.csrf_header()}

    def test_shared_host_serves_frontend_and_health(self):
        home = self.client.get('/')
        self.assertEqual(home.status_code, 200)
        self.assertIn(b'CodeEdu', home.data)
        home.close()
        health = self.client.get('/api/v1/health')
        self.assertEqual(health.json['data']['status'], 'ok')

    def test_login_and_session_profile(self):
        response = self.client.post('/api/v1/auth/login', json={'login': 'STUDENT_ONE', 'password': 'correct-horse-44'})
        self.assertEqual(response.status_code, 200)
        token = response.json['data']['access_token']
        profile = self.client.get('/api/v1/auth/me', headers={'Authorization': 'Bearer ' + token})
        self.assertEqual(profile.status_code, 200)
        self.assertEqual(profile.json['data']['user']['username'], 'student_one')
        self.assertEqual(profile.json['data']['user']['role'], 'user')
        refreshed = self.client.post('/api/v1/auth/refresh')
        self.assertEqual(refreshed.status_code, 200)
        self.assertTrue(refreshed.json['data']['access_token'])

    def test_lesson_completion_awards_xp_and_coins(self):
        response = self.client.post('/api/v1/challenges/1/submit', headers=self.authenticated(), json={'answer': '0'})
        self.assertEqual(response.status_code, 200, response.get_data(as_text=True))
        result = response.json['data']
        self.assertTrue(result['passed'])
        self.assertEqual(result['coins_awarded'], 20)
        self.assertEqual(result['xp_awarded'], 20)
        dashboard = self.client.get('/api/v1/dashboard', headers={'Authorization': 'Bearer ' + self.token})
        self.assertEqual(dashboard.status_code, 200)
        self.assertEqual(dashboard.json['data']['stats']['xp'], 20)
        with closing(sqlite3.connect(self.database)) as db:
            wallet = db.execute('SELECT coins FROM wallets WHERE user_id=?', (self.user['id'],)).fetchone()[0]
        self.assertEqual(wallet, 40)

    def test_failed_ai_reply_refunds_coins(self):
        with closing(sqlite3.connect(self.database)) as db:
            db.execute('INSERT INTO wallets(user_id,coins) VALUES(?,20) ON CONFLICT(user_id) DO UPDATE SET coins=20', (self.user['id'],))
            db.commit()
        response = self.client.post('/api/v1/ai', headers=self.authenticated(), json={'id': 'message-000000000001', 'message': 'Explain a for loop'})
        self.assertEqual(response.status_code, 503)
        self.assertIn('refunded', response.json['error']['message'])
        history = self.client.get('/api/v1/ai', headers={'Authorization': 'Bearer ' + self.token})
        self.assertEqual(history.status_code, 200)
        self.assertEqual(history.json['data']['messages'][0]['status'], 'failed')
        self.assertEqual(history.json['data']['coins'], 20)

    def test_resume_export_creates_a_signed_pdf(self):
        created = self.client.post('/api/v1/export/resume', headers=self.authenticated())
        self.assertEqual(created.status_code, 200, created.get_data(as_text=True))
        job_id = created.json['data']['job_id']
        status = self.client.get('/api/v1/export/' + job_id, headers={'Authorization': 'Bearer ' + self.token})
        self.assertEqual(status.json['data']['status'], 'done')
        download = self.client.get(status.json['data']['download_url'])
        self.assertEqual(download.status_code, 200)
        self.assertTrue(download.data.startswith(b'%PDF-1.4'))
        download.close()

    def test_csrf_protects_authenticated_writes(self):
        response = self.client.post('/api/v1/shop/equip', headers={'Authorization': 'Bearer ' + self.token}, json={'item_id': 'default'})
        self.assertEqual(response.status_code, 403)

    def test_code_similarity_report_is_admin_only_and_omits_source(self):
        with closing(sqlite3.connect(self.database)) as db:
            challenge_id = db.execute('SELECT id FROM challenges ORDER BY id LIMIT 1').fetchone()[0]
        url = '/api/v1/admin/code-similarity?challenge_id={}'.format(challenge_id)
        self.assertEqual(self.client.get(url).status_code, 401)
        self.assertEqual(self.client.get(url, headers={'Authorization': 'Bearer ' + self.token}).status_code, 403)
        second = self.client.post('/api/v1/auth/register', json={'username': 'student_two', 'email': 'student-two@example.test', 'password': 'correct-horse-55'})
        self.assertEqual(second.status_code, 201, second.get_data(as_text=True))
        source = 'function sum(values) {\n  let total = 0;\n  for (const value of values) {\n    total += value;\n  }\n  return total;\n}\n'
        with closing(sqlite3.connect(self.database)) as db:
            db.execute("UPDATE users SET role='admin' WHERE id=?", (self.user['id'],))
            db.execute('INSERT INTO submissions(user_id,challenge_id,code,answer,passed) VALUES(?,?,?,?,1)', (self.user['id'], challenge_id, source, ''))
            db.execute('INSERT INTO submissions(user_id,challenge_id,code,answer,passed) VALUES(?,?,?,?,1)', (second.json['data']['user']['id'], challenge_id, source, ''))
            db.commit()
        try:
            report = self.client.get(url, headers={'Authorization': 'Bearer ' + self.token})
            self.assertEqual(report.status_code, 200, report.get_data(as_text=True))
            self.assertEqual(report.json['data']['accelerator'], 'cpu')
            self.assertEqual(report.json['data']['submissions_checked'], 2)
            self.assertEqual(set(report.json['data']['matches'][0]['users']), {'student_one', 'student_two'})
            self.assertNotIn('function sum', report.get_data(as_text=True))
        finally:
            with closing(sqlite3.connect(self.database)) as db:
                db.execute("UPDATE users SET role='user' WHERE id=?", (self.user['id'],))
                db.commit()


if __name__ == '__main__':
    unittest.main()
