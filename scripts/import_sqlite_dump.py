import argparse
import sqlite3
from pathlib import Path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('dump', type=Path)
    parser.add_argument('database', type=Path)
    args = parser.parse_args()
    source = args.dump.expanduser().resolve()
    target = args.database.expanduser().resolve()
    if not source.is_file():
        parser.error('SQL dump does not exist')
    if target.exists():
        parser.error('Target database already exists; choose a new path to protect existing data')
    target.parent.mkdir(parents=True, exist_ok=True)
    connection = sqlite3.connect(str(target))
    try:
        connection.executescript(source.read_text())
        check = connection.execute('PRAGMA integrity_check').fetchone()[0]
        if check != 'ok':
            raise RuntimeError('SQLite integrity check failed: {}'.format(check))
    except Exception:
        connection.close()
        target.unlink(missing_ok=True)
        raise
    connection.close()
    print('Imported SQL dump into {}'.format(target))


if __name__ == '__main__':
    main()
