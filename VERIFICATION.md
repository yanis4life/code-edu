# Verification

CodeEdu runs as a Python Flask application with SQLite and static browser assets. The Hugging Face Space mounts that app into a Gradio ZeroGPU host and uses a private bucket volume for persistent state and uploads.

## Local checks

Install the web runtime, then run the API and database checks:

```sh
python -m pip install -r requirements.txt
python -m compileall -q app.py code_similarity.py hf_space.py init_db.py passenger_wsgi.py scripts/import_sqlite_dump.py
python -m unittest tests.test_python_app tests.test_code_similarity -v
node scripts/check.mjs
```

Run responsive account and lesson flows when Chromium and ChromeDriver are available:

```sh
python tests/browser.py
```

The browser suite starts an isolated SQLite database with test accounts and credentials. It does not connect to or modify any hosted database. Reports and screenshots are saved under `test-results/`.

## GitHub Actions

The verification workflow checks Python compilation, the Python API and similarity tests, browser JavaScript syntax, and responsive browser flows. It does not publish the application. The Space build and live ZeroGPU callback still require a Hugging Face account and an attached bucket.

## Database safety

`schema/seed.sql` applies the course content additively and preserves existing progress and submissions. The SQLite import utility refuses to overwrite an existing database. Keep production database files, uploads, signing secrets, and any exported D1 dump outside `public/`. The Space mounts its private bucket at `/data`; the file routes enforce public/private visibility before reading from the bucket-backed upload path.
