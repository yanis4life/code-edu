import os
from pathlib import Path

from app import init_database


database = os.environ.get('CODEEDU_DATABASE', str(Path(__file__).resolve().parent / 'instance' / 'codeedu.sqlite3'))
init_database(database)
print('Initialized CodeEdu database at {}'.format(Path(database).expanduser().resolve()))
