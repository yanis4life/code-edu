import os
import sqlite3
import tempfile
import sys
from pathlib import Path
from werkzeug.serving import make_server


root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root))
from app import make_app, init_database, hash_password

temporary = Path(tempfile.mkdtemp(prefix='codeedu-python-browser-'))
database = temporary / 'codeedu.sqlite3'
init_database(database)
connection = sqlite3.connect(database)
password_hash = hash_password('Test-password-123')
for username, role in [('yanis4life', 'owner'), ('other', 'user'), ('admin', 'admin')]:
    connection.execute('INSERT INTO users(id,username,email,password_hash,role) VALUES(?,?,?,?,?)', (username, username, username + '@example.test', password_hash, role))
connection.execute('INSERT INTO wallets(user_id,coins) VALUES(?,?)', ('yanis4life', 200))
connection.commit()
connection.close()
app = make_app({'DATABASE': str(database), 'UPLOAD_DIR': str(temporary / 'uploads'), 'TESTING': True, 'AI_REPLY': lambda message, history: 'A loop repeats a block while its condition allows it.\n\n```javascript\nconsole.log(42);\n```'})
server = make_server('127.0.0.1', int(os.environ.get('TEST_PORT', '8787')), app, threaded=True)
server.serve_forever()
