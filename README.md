# CodeEdu

Live application: https://code-edu.kakarott.workers.dev

CodeEdu teaches nine programming languages through 400 lessons each: JavaScript, Python, HTML, CSS, SQL, PHP, Java, Kotlin and XML. Courses start with fundamentals, include focused practice, and end with 50 checkpoints across ten projects per language.

The application uses vanilla browser JavaScript and Cloudflare Workers, D1, R2, Queues and KV. Python deployments use uv and the workers-py CLI. Four Python Workers support PDF generation, image inspection, code analysis and analytics.

## Development

Use Node 22.13 or newer. Node 22 and 24 are verified in GitHub Actions. Install the declared tooling with npm install, then run npm run dev. Cloudflare bindings and secrets are configured through Wrangler. Local configuration files and credentials must remain untracked.

Set JWT_SECRET to a random value of at least 32 characters. Registration always creates ordinary users. Grant administrator roles through an authenticated database administration process; an unverified registration email never grants privileges.

## Learning economy and study tools

Completing a level awards XP and 20 coins once. XP tracks lesson progress. The shop charges coins for 27 downloadable language resources, a private cross-device code notebook, 90 flashcards, a focus timer, and profile workspace accents. Each AI tutor response costs 10 coins; failed responses are refunded. The AI tutor lives at `/ai`.

The first existing yanis4life account is assigned OWNER rank during the additive economy migration. OWNER and ADMIN badges precede account names, and both ranks can use administrator tools. Registration always creates an ordinary user.

## Verification

Run npm run check for JavaScript syntax, npm run curriculum to regenerate the curriculum, and npm test for security and database regressions. Run npm run test:projects with Python 3.12 or newer to execute the project examples in available runtimes. Java projects use Java 17, PHP projects use PHP 8, and Kotlin compilation runs when kotlinc is installed. Run npm run test:browser with Chromium and ChromeDriver to verify the responsive UI and account flows.

Browser checks use an isolated SQLite database with a yanis4life fixture and test-only credentials. They do not modify production accounts. Reports and screenshots are saved under test-results.

## Publishing

The Verify and publish Worker workflow verifies Node compatibility, project execution, Python services and browser flows. A manual run with publish enabled installs the declared deployment tooling, audits dependencies, verifies the bundle and resource access, updates the curriculum, deploys the Python services, publishes the main Worker and checks the public routes.

GitHub Actions uses CLOUDFLARE_API_TOKEN and CLOUDFLARE_ACCOUNT_ID repository secrets. Values are never stored in generated source or reports. Pushes to security-design-worker publish only after all verification jobs pass. Pull requests run verification without publishing.

The curriculum seed updates records by language and title, retains progress and submissions, and preserves existing challenge IDs. Superseded lessons remain stored outside the active level range. Do not replace it with a delete-and-reinsert seed.

The security-design-worker branch contains this Worker application. The remote main branch currently hosts a different Pages application and is maintained separately.

See VERIFICATION.md for test coverage and DESIGN.md for the interface system.

Publishing provisions dedicated code-edu-worker resources. The existing Pages database is not migrated or overwritten. Resource identifiers in the deployment configuration are resolved in CI through the authenticated Cloudflare account.
