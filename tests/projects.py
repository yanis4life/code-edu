import json
from contextlib import closing
from pathlib import Path
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PROJECTS = json.loads(subprocess.check_output(['node', 'scripts/export-projects.mjs'], cwd=ROOT, text=True))

class ProjectTests(unittest.TestCase):
    def test_python_projects(self):
        for project in PROJECTS['python']:
            with self.subTest(project=project['title']), tempfile.TemporaryDirectory(prefix='codedu-python-') as directory:
                path = Path(directory) / 'main.py'
                path.write_text(project['code'])
                result = subprocess.run([sys.executable, str(path)], cwd=directory, capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertTrue(result.stdout or 'OK' in result.stderr)

    def test_javascript_projects(self):
        for project in PROJECTS['javascript']:
            with self.subTest(project=project['title']), tempfile.TemporaryDirectory(prefix='codedu-js-') as directory:
                path = Path(directory) / 'main.mjs'
                path.write_text(project['code'])
                result = subprocess.run(['node', str(path)], cwd=directory, capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertTrue(result.stdout.strip())

    def test_sql_projects(self):
        for project in PROJECTS['sql']:
            with self.subTest(project=project['title']), closing(sqlite3.connect(':memory:')) as database:
                database.execute('PRAGMA foreign_keys = ON')
                database.executescript(project['code'])
                self.assertEqual(database.execute('PRAGMA integrity_check').fetchone()[0], 'ok')
                self.assertEqual(database.execute('PRAGMA foreign_key_check').fetchall(), [])

    def test_xml_projects(self):
        for project in PROJECTS['xml']:
            with self.subTest(project=project['title']):
                ET.fromstring(project['code'])
        try:
            from lxml import etree
        except ImportError:
            return
        for project in PROJECTS['xml']:
            with self.subTest(validation=project['title']):
                root = etree.fromstring(project['code'].encode())
                if root.tag.endswith('}schema'):
                    etree.XMLSchema(root)
                elif root.tag.endswith('}stylesheet'):
                    transform = etree.XSLT(root)
                    source = b'<catalog><book><title>Code</title><price>12.50</price></book></catalog>'
                    transform(etree.fromstring(source))

    @unittest.skipUnless(shutil.which('php'), 'PHP runtime unavailable')
    def test_php_projects(self):
        for project in PROJECTS['php']:
            with self.subTest(project=project['title']), tempfile.TemporaryDirectory(prefix='codedu-php-') as directory:
                path = Path(directory) / 'main.php'
                path.write_text(project['code'])
                result = subprocess.run(['php', str(path)], cwd=directory, capture_output=True, text=True, timeout=15)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertTrue(result.stdout.strip())

    @unittest.skipUnless(shutil.which('javac'), 'Java compiler unavailable')
    def test_java_projects(self):
        for project in PROJECTS['java']:
            with self.subTest(project=project['title']), tempfile.TemporaryDirectory(prefix='codedu-java-') as directory:
                path = Path(directory) / 'Main.java'
                path.write_text(project['code'])
                result = subprocess.run(['javac', str(path)], cwd=directory, capture_output=True, text=True, timeout=30)
                self.assertEqual(result.returncode, 0, result.stderr)
                result = subprocess.run(['java', '-cp', directory, 'Main'], cwd=directory, capture_output=True, text=True, timeout=15)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertTrue(result.stdout.strip())

    @unittest.skipUnless(shutil.which('kotlinc'), 'Kotlin compiler unavailable')
    def test_kotlin_projects(self):
        for project in PROJECTS['kotlin']:
            with self.subTest(project=project['title']), tempfile.TemporaryDirectory(prefix='codedu-kotlin-') as directory:
                path = Path(directory) / 'Main.kt'
                path.write_text(project['code'])
                result = subprocess.run(['kotlinc', str(path), '-include-runtime', '-d', 'app.jar'], cwd=directory, capture_output=True, text=True, timeout=90)
                self.assertEqual(result.returncode, 0, result.stderr)
                result = subprocess.run(['java', '-jar', 'app.jar'], cwd=directory, capture_output=True, text=True, timeout=15)
                self.assertEqual(result.returncode, 0, result.stderr)

if __name__ == '__main__':
    unittest.main(verbosity=2)
