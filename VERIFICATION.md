The Worker uses JavaScript ES modules, Cloudflare D1, R2, KV, rate-limit bindings and Queues. Four Python services provide PDF, image, code-analysis and analytics functions. The interface uses static HTML, CSS and browser JavaScript.

Verification targets Node 22 and 24, Python 3.12 or newer, Java 17, PHP 8 and Kotlin on the JVM when its compiler is available. Tests use Node's built-in test runner and SQLite, Python unittest, a real Chromium browser and ChromeDriver. No application dependency was added for testing.

Run npm run check, npm run curriculum, npm test, npm run test:projects and npm run test:browser. The browser test uses an isolated database and a local fixture named yanis4life. Its password is test data. It does not access a production user's password or reset a production account. Screenshots and browser reports are written to test-results.

The curriculum has 400 lessons and challenges per language. The last 50 lessons in each course are checkpoints across ten complete projects. Earlier lessons combine foundations, existing topic explanations and focused implementation, reconstruction and repair exercises. Code-pattern grading verifies required constructs; it does not execute unrestricted learner programs on the server. Project verification executes JavaScript, Python, SQL, PHP and Java examples where their runtimes are available, validates XML documents, and compiles Kotlin when available.

The seed matches existing lessons by language and title, updates them without deleting progress, and preserves challenge identifiers. Superseded lessons retain their records outside the active 1–400 level range. Deployment applies the schema and the generated curriculum explicitly. Pull requests run verification without changing production; the deployment branch publishes only after its verification jobs pass.

Security regression tests cover administrator impersonation during registration, JWT expiration and missing signing keys, refresh replay and banned users, CSRF and origin rejection, private snippets, direct file privacy, attachment recipients, bounded bodies, unsafe repository URLs, upload MIME restrictions, concurrent XP and hint claims, duel ownership and duplicate writes, native rate limiting and contest scoring.

The working checkout predates a different application now on GitHub main. Changes are isolated on security-design-worker. Publishing this Worker must not replace that main branch or its Pages application.

Hosted verification passed on Node 22 and 24, Chromium, Java, PHP, Python, SQL, XML and Kotlin. The original shared D1 database has an incompatible schema, so the Worker provisions its own database, bucket, cache and queues. Its curriculum migration applies only to that dedicated database.

Published application: https://code-edu.kakarott.workers.dev. The dedicated curriculum was imported into D1 and all four Python services were published. Local production smoke verification checks API health, security headers, 400 levels for each of nine languages, authentication rejection and cross-origin write rejection. Initial post-publication route propagation returned 404; the smoke script now permits up to 60 seconds for route availability.

Latest local checks: 37 Node security and curriculum tests, 24 browser checks, 7 Python service regression tests, and syntax validation of 105 JavaScript entrypoints and inline scripts. Hosted project execution includes all ten Kotlin projects as well as JavaScript, Python, PHP, Java, SQL and XML. Concurrent ratings and expired duel rewards have additional regression coverage.

Final hosted run: https://github.com/yanis4life/code-edu/actions/runs/48611685496. Node 22, Node 24, browser, project execution and deployment jobs all succeeded for commit ea3808e. The deployment smoke test verified the live curriculum, API protections, all four service health endpoints and a binary image request. Live Chromium checks passed for the homepage and first-code exercise at 1440, 1024, 768, 390 and 320 pixels. Live PDF, analytics and code-analysis requests also passed.
