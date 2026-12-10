export default [
['CLI calculator', 'Parse operands separately from operators, reject division by zero, and expose a pure calculation function that a command-line interface can call.', `import operator

def calculate(left, symbol, right):
    operations = {'+': operator.add, '-': operator.sub, '*': operator.mul, '/': operator.truediv}
    if symbol not in operations:
        raise ValueError('Unknown operator')
    if symbol == '/' and right == 0:
        raise ValueError('Division by zero')
    return operations[symbol](left, right)

print(calculate(12, '*', 3))`, ['operations =', 'if symbol not in operations:', "if symbol == '/' and right == 0:", 'return operations[symbol]', 'print(calculate']],
['Expense tracker with CSV export', 'Use Decimal for currency, validate rows, aggregate categories, and export a report through the CSV module so delimiters are quoted correctly.', `import csv
import io
from decimal import Decimal
from collections import defaultdict

def report(expenses):
    totals = defaultdict(Decimal)
    for category, amount in expenses:
        value = Decimal(amount)
        if value < 0:
            raise ValueError('Negative expense')
        totals[category] += value
    output = io.StringIO(newline='')
    writer = csv.writer(output)
    writer.writerow(['category', 'amount'])
    writer.writerows(sorted(totals.items()))
    return output.getvalue()

print(report([('travel', '12.50'), ('food', '4.20'), ('travel', '2.50')]), end='')`, ['totals = defaultdict', 'value = Decimal', 'if value < 0:', 'writer.writerows', 'return output.getvalue']],
['Safe file organizer', 'Build an organizer inside a temporary directory. Classify files by suffix, skip directories, create destination folders, and refuse to overwrite existing names.', `from pathlib import Path
from tempfile import TemporaryDirectory

def organize(root):
    moved = []
    for source in sorted(root.iterdir()):
        if not source.is_file():
            continue
        category = source.suffix.lstrip('.').lower() or 'other'
        folder = root / category
        folder.mkdir(exist_ok=True)
        destination = folder / source.name
        if destination.exists():
            raise FileExistsError(destination)
        source.rename(destination)
        moved.append(destination.relative_to(root).as_posix())
    return moved

with TemporaryDirectory() as directory:
    root = Path(directory)
    (root / 'notes.txt').write_text('Hello', encoding='utf-8')
    print(organize(root))`, ['if not source.is_file():', 'category = source.suffix', 'folder.mkdir', 'if destination.exists():', 'source.rename']],
['CSV data profiler', 'Read named columns with DictReader, reject missing fields and invalid scores, and calculate count, minimum, maximum and average with an explicit empty-input rule.', `import csv
import io
from statistics import mean

def profile(text):
    reader = csv.DictReader(io.StringIO(text))
    if reader.fieldnames != ['name', 'score']:
        raise ValueError('Expected name and score columns')
    values = [float(row['score']) for row in reader]
    if not values:
        return {'count': 0, 'average': None}
    return {'count': len(values), 'minimum': min(values), 'maximum': max(values), 'average': mean(values)}

print(profile('name,score\\nAda,90\\nLinus,70\\n'))`, ['reader = csv.DictReader', "if reader.fieldnames != ['name', 'score']:", 'values =', 'if not values:', 'return {\'count\': len']],
['SQLite lending library', 'Use foreign keys and parameterized statements for a lending library. Only available books can be checked out, and the affected-row count decides whether a checkout succeeded.', `import sqlite3

def checkout(connection, book_id):
    with connection:
        result = connection.execute('UPDATE books SET available = 0 WHERE id = ? AND available = 1', (book_id,))
        if result.rowcount != 1:
            raise ValueError('Book unavailable')

connection = sqlite3.connect(':memory:')
connection.execute('PRAGMA foreign_keys = ON')
connection.execute('CREATE TABLE books (id INTEGER PRIMARY KEY, title TEXT NOT NULL, available INTEGER NOT NULL CHECK(available IN (0,1)))')
connection.execute('INSERT INTO books VALUES (?, ?, ?)', (1, 'Programming notes', 1))
connection.commit()
checkout(connection, 1)
print(connection.execute('SELECT title, available FROM books').fetchall())
connection.close()`, ['with connection:', "result = connection.execute('UPDATE", 'if result.rowcount != 1:', "connection.execute('PRAGMA foreign_keys", 'checkout(connection, 1)']],
['Streaming log analyzer', 'Parse log records with a named regular expression, count status codes, ignore malformed records deliberately, and stream lines instead of loading a large file at once.', `import re
from collections import Counter

PATTERN = re.compile(r'^(?P<method>GET|POST) (?P<path>/\\S*) (?P<status>\\d{3})$')

def summarize(lines):
    counts = Counter()
    rejected = 0
    for line in lines:
        match = PATTERN.fullmatch(line.strip())
        if match is None:
            rejected += 1
            continue
        counts[int(match['status'])] += 1
    return dict(sorted(counts.items())), rejected

print(summarize(iter(['GET / 200', 'POST /tasks 201', 'GET /missing 404', 'broken'])))`, ['PATTERN = re.compile', 'match = PATTERN.fullmatch', 'if match is None:', "counts[int(match['status'])]", 'return dict(sorted']],
['HTTP response decoder', 'Separate transport from JSON validation. Build a real urllib Request, validate the HTTP result and content type, then reject a response whose JSON shape does not satisfy the application contract.', `import json
from urllib.request import Request

def decode_response(status, content_type, body):
    if status != 200:
        raise ValueError(f'Unexpected HTTP status: {status}')
    if content_type.split(';')[0] != 'application/json':
        raise ValueError('Expected JSON')
    payload = json.loads(body)
    if not isinstance(payload, dict) or not isinstance(payload.get('items'), list):
        raise ValueError('Invalid response shape')
    return payload['items']

request = Request('https://api.example.test/items', headers={'Accept': 'application/json'})
items = decode_response(200, 'application/json; charset=utf-8', b'{"items":[{"id":1}]}')
print(request.get_method(), len(items))`, ['if status != 200:', "if content_type.split(';')[0]", 'payload = json.loads', 'if not isinstance(payload, dict)', "return payload['items']"]],
['Static site generator', 'Generate escaped HTML from a content collection. Keep filenames restricted to simple slugs, create pages in a temporary output directory, and build an index that links to every generated page.', `from pathlib import Path
from tempfile import TemporaryDirectory
from html import escape
import re

def build_site(pages, output):
    output.mkdir(parents=True, exist_ok=True)
    links = []
    for page in pages:
        slug = page['slug']
        if not re.fullmatch(r'[a-z0-9-]+', slug):
            raise ValueError('Invalid slug')
        title = escape(page['title'])
        body = escape(page['body'])
        document = f'<!doctype html><html lang="en"><title>{title}</title><main><h1>{title}</h1><p>{body}</p></main></html>'
        (output / f'{slug}.html').write_text(document, encoding='utf-8')
        links.append(f'<li><a href="{slug}.html">{title}</a></li>')
    (output / 'index.html').write_text('<!doctype html><html lang="en"><title>Pages</title><ul>' + ''.join(links) + '</ul></html>', encoding='utf-8')

with TemporaryDirectory() as directory:
    build_site([{'slug': 'hello', 'title': 'Hello', 'body': '<Coding>'}], Path(directory))
    print(sorted(path.name for path in Path(directory).iterdir()))`, ['output.mkdir', "if not re.fullmatch(r'[a-z0-9-]+', slug):", "title = escape", "(output / f'{slug}.html').write_text", "(output / 'index.html').write_text"]],
['Verified backup archive', 'Create a ZIP backup of a directory and record SHA-256 checksums in a manifest. Use relative archive names so local filesystem paths are not exposed. Validate the archive before declaring success.', `from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZIP_DEFLATED
import hashlib
import json

def backup(source, target):
    manifest = {}
    with ZipFile(target, 'w', ZIP_DEFLATED) as archive:
        for path in sorted(source.rglob('*')):
            if not path.is_file():
                continue
            name = path.relative_to(source).as_posix()
            data = path.read_bytes()
            manifest[name] = hashlib.sha256(data).hexdigest()
            archive.writestr(name, data)
        archive.writestr('manifest.json', json.dumps(manifest, sort_keys=True))
    with ZipFile(target) as archive:
        if archive.testzip() is not None:
            raise ValueError('Corrupt backup')
    return len(manifest)

with TemporaryDirectory() as directory:
    root = Path(directory)
    source = root / 'source'
    source.mkdir()
    (source / 'notes.txt').write_text('My notes', encoding='utf-8')
    print(backup(source, root / 'backup.zip'))`, ["with ZipFile(target, 'w'", 'name = path.relative_to', 'manifest[name] = hashlib.sha256', "archive.writestr('manifest.json'", 'if archive.testzip() is not None:']],
['Testable task application', 'Combine a dataclass, a repository and a service layer in a task application. Return copies from reads, reject invalid state transitions, and test completion and validation using unittest.', `from dataclasses import dataclass, replace
import unittest

@dataclass(frozen=True)
class Task:
    id: int
    title: str
    done: bool = False

class TaskService:
    def __init__(self):
        self.tasks = {}
        self.next_id = 1
    def add(self, title):
        if not title.strip():
            raise ValueError('Title required')
        task = Task(self.next_id, title.strip())
        self.tasks[task.id] = task
        self.next_id += 1
        return task
    def complete(self, task_id):
        task = self.tasks[task_id]
        self.tasks[task_id] = replace(task, done=True)
        return self.tasks[task_id]

class TaskTests(unittest.TestCase):
    def test_completion(self):
        service = TaskService()
        task = service.add('Learn testing')
        self.assertTrue(service.complete(task.id).done)
        self.assertFalse(task.done)
    def test_empty_title(self):
        with self.assertRaises(ValueError):
            TaskService().add(' ')

if __name__ == '__main__':
    unittest.main()`, ['@dataclass(frozen=True)', 'if not title.strip():', 'self.next_id += 1', 'self.tasks[task_id] = replace', 'with self.assertRaises(ValueError):']]
];
