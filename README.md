---
title: CodeEdu
sdk: gradio
sdk_version: 5.44.1
python_version: "3.12"
app_file: hf_space.py
---

# CodeEdu

CodeEdu teaches nine programming languages through 400 lessons each: JavaScript, Python, HTML, CSS, SQL, PHP, Java, Kotlin and XML. The Flask application and static website run together in this Hugging Face Space. Gradio supplies the private ZeroGPU callback used by CodeEdu's administrator source-similarity report. The app does not run a local AI model.

## Hugging Face Space setup

1. Log in to Hugging Face with `hf auth login`.
2. Create a private Storage Bucket, for example `hf buckets create codeedu-storage --private`.
3. In the Space settings, attach that bucket as a read-write volume at `/data`.
4. Select ZeroGPU as the Space hardware and restart the Space.
5. Upload this repository as a Gradio Space.

The app stores its SQLite database at `/data/codeedu.sqlite3` and profile images, message attachments, resume exports, and public or private project archives under `/data/uploads`. Keep the bucket private: CodeEdu serves files through its authenticated `/files` and project-download routes, which enforce each file's database visibility and owner permissions. The Space uses one application process for SQLite access.

The Space serves the existing site at `/` and its API under `/api/v1`. The `/gpu` route hosts the authenticated internal Gradio callback. Administrators can request a similarity report for successful source-code submissions with `GET /api/v1/admin/code-similarity?challenge_id=<id>`. It compares token-shingle matrices with PyTorch on the allocated GPU and returns matching account names and similarity scores, without returning source text. Access to the report is restricted to administrator and owner accounts.

The tutor uses a configured remote provider through `AI_API_URL`, `AI_API_KEY`, and `AI_MODEL`; no local model is loaded. Set those values in the Space's Secrets when enabling the tutor. Set `JWT_SECRET` to a random value of at least 32 characters in Space Secrets so account sessions remain valid across restarts. The app creates a signing secret beside the database only when `JWT_SECRET` is unset.

## Local development

Use Python 3.12 or newer. Install the dependencies and start the app:

```sh
python -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
python init_db.py
python app.py
```

Open `http://127.0.0.1:8000`. Local development uses `CODEEDU_DATABASE` and `CODEEDU_UPLOAD_DIR` when set; otherwise the database and uploads are stored under `instance/`. The first database setup applies the SQLite schema and lesson seed. Completing a level awards XP and 20 coins once.

## Shared hosting

The Flask app also supports Passenger and compatible WSGI hosts through `passenger_wsgi.py`. Install `requirements.txt`, set persistent `CODEEDU_DATABASE` and `CODEEDU_UPLOAD_DIR` paths, and keep `public/`, `schema/`, and `python_data/` alongside `app.py`. The app's normal routes use CPU similarity analysis unless a GPU analyzer is configured.

## Moving existing Cloudflare data

The Python app uses SQLite rather than Cloudflare D1. If you already have a read-only D1 SQL export, import it into a new SQLite file:

```sh
python scripts/import_sqlite_dump.py codeedu-d1-export.sql instance/codeedu.sqlite3
```

The import script refuses to overwrite an existing database. Point `CODEEDU_DATABASE` at the imported file and initialize the app once so its additive schema and current lesson seed are applied. Keep exports and database files outside the public web directory.

## Verification

Run the application and asset checks with:

```sh
python -m unittest tests.test_python_app tests.test_code_similarity -v
python -m compileall -q app.py code_similarity.py hf_space.py init_db.py passenger_wsgi.py scripts/import_sqlite_dump.py
node scripts/check.mjs
```

The GitHub verification workflow runs the Python tests, compiles the deployed app modules, and checks browser JavaScript syntax. The responsive browser suite is available with `python tests/browser.py` when Chromium and ChromeDriver are installed.

## Learning economy and accounts

XP tracks lesson progress. The shop accepts coins for language resources, a private code notebook, flashcards, a focus timer, and workspace accents. OWNER and ADMIN roles appear as badges before account names. Registration always creates an ordinary user; administrator roles must be assigned through a trusted database administration process.
