export default [
['Lending library database', 'Model books and loans with foreign keys. Use a partial unique index to prevent a book from having two active loans while preserving its returned-loan history.', `PRAGMA foreign_keys = ON;
CREATE TABLE books (id INTEGER PRIMARY KEY, title TEXT NOT NULL);
CREATE TABLE loans (id INTEGER PRIMARY KEY, book_id INTEGER NOT NULL REFERENCES books(id), borrower TEXT NOT NULL, returned_at TEXT);
CREATE UNIQUE INDEX active_loan ON loans(book_id) WHERE returned_at IS NULL;
INSERT INTO books VALUES (1, 'Database basics'), (2, 'Query plans');
INSERT INTO loans(book_id, borrower) VALUES (1, 'Ada');
SELECT b.title FROM books b LEFT JOIN loans l ON l.book_id = b.id AND l.returned_at IS NULL WHERE l.id IS NULL;`, ['PRAGMA foreign_keys = ON;', 'REFERENCES books(id)', 'CREATE UNIQUE INDEX active_loan', 'INSERT INTO loans', 'LEFT JOIN loans']],
['Inventory reservation transaction', 'Store nonnegative stock behind a CHECK constraint. Reserve a quantity with a conditional update inside a transaction and inspect the affected rows to distinguish success from insufficient stock.', `CREATE TABLE stock (sku TEXT PRIMARY KEY, quantity INTEGER NOT NULL CHECK(quantity >= 0));
INSERT INTO stock VALUES ('keyboard', 10), ('mouse', 5);
BEGIN IMMEDIATE;
UPDATE stock SET quantity = quantity - 3 WHERE sku = 'keyboard' AND quantity >= 3;
SELECT changes() AS reserved;
COMMIT;
SELECT sku, quantity FROM stock ORDER BY sku;`, ['CHECK(quantity >= 0)', 'BEGIN IMMEDIATE;', 'AND quantity >= 3;', 'SELECT changes()', 'COMMIT;']],
['Sales analytics report', 'Separate orders from order lines. Aggregate the line totals per order first, then calculate customer totals. Grouping at the right level avoids double-counting when an order has several products.', `CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER NOT NULL REFERENCES customers(id));
CREATE TABLE lines (order_id INTEGER NOT NULL REFERENCES orders(id), cents INTEGER NOT NULL, quantity INTEGER NOT NULL);
INSERT INTO customers VALUES (1, 'Ada'), (2, 'Grace');
INSERT INTO orders VALUES (10, 1), (11, 1), (12, 2);
INSERT INTO lines VALUES (10, 1000, 2), (10, 500, 1), (11, 300, 1), (12, 900, 1);
WITH order_totals AS (SELECT order_id, SUM(cents * quantity) AS total FROM lines GROUP BY order_id)
SELECT c.name, COUNT(o.id) AS orders, SUM(t.total) AS cents FROM customers c JOIN orders o ON o.customer_id = c.id JOIN order_totals t ON t.order_id = o.id GROUP BY c.id, c.name ORDER BY cents DESC;`, ['CREATE TABLE customers', 'quantity INTEGER NOT NULL', 'SUM(cents * quantity)', 'GROUP BY order_id', 'GROUP BY c.id, c.name']],
['Friendship graph', 'Represent an undirected relationship once using a canonical pair order. CHECK constraints reject self-links, uniqueness blocks duplicates, and a UNION query finds both sides of a friendship.', `CREATE TABLE people (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE friendships (low_id INTEGER NOT NULL REFERENCES people(id), high_id INTEGER NOT NULL REFERENCES people(id), CHECK(low_id < high_id), PRIMARY KEY(low_id, high_id));
INSERT INTO people VALUES (1, 'Ada'), (2, 'Grace'), (3, 'Linus');
INSERT INTO friendships VALUES (1, 2), (1, 3);
WITH neighbors AS (SELECT high_id AS id FROM friendships WHERE low_id = 1 UNION SELECT low_id AS id FROM friendships WHERE high_id = 1)
SELECT p.name FROM people p JOIN neighbors n ON n.id = p.id ORDER BY p.name;`, ['CHECK(low_id < high_id)', 'PRIMARY KEY(low_id, high_id)', 'SELECT high_id AS id', 'UNION SELECT low_id AS id', 'JOIN neighbors']],
['Booking conflict detector', 'Use half-open time intervals so one booking can end exactly when the next begins. Detect overlaps with start-before-end and end-after-start predicates rather than comparing only start times.', `CREATE TABLE bookings (id INTEGER PRIMARY KEY, room TEXT NOT NULL, starts_at TEXT NOT NULL, ends_at TEXT NOT NULL, CHECK(starts_at < ends_at));
CREATE INDEX booking_room_time ON bookings(room, starts_at, ends_at);
INSERT INTO bookings VALUES (1, 'A', '2026-01-01 09:00', '2026-01-01 10:00');
SELECT COUNT(*) AS conflicts FROM bookings WHERE room = 'A' AND starts_at < '2026-01-01 10:30' AND ends_at > '2026-01-01 09:30';
INSERT INTO bookings(room, starts_at, ends_at) SELECT 'A', '2026-01-01 10:00', '2026-01-01 11:00' WHERE NOT EXISTS (SELECT 1 FROM bookings WHERE room = 'A' AND starts_at < '2026-01-01 11:00' AND ends_at > '2026-01-01 10:00');
SELECT COUNT(*) AS accepted FROM bookings;`, ['CHECK(starts_at < ends_at)', 'CREATE INDEX booking_room_time', "starts_at < '2026-01-01 10:30'", "ends_at > '2026-01-01 09:30'", 'WHERE NOT EXISTS']],
['Double-entry ledger report', 'Store integer-cent ledger entries and require every journal to balance to zero. A report groups entries by journal and identifies incomplete or unbalanced transfers.', `CREATE TABLE accounts (id INTEGER PRIMARY KEY, name TEXT NOT NULL);
CREATE TABLE entries (id INTEGER PRIMARY KEY, journal_id TEXT NOT NULL, account_id INTEGER NOT NULL REFERENCES accounts(id), cents INTEGER NOT NULL CHECK(cents != 0));
INSERT INTO accounts VALUES (1, 'Cash'), (2, 'Revenue');
BEGIN;
INSERT INTO entries(journal_id, account_id, cents) VALUES ('sale-1', 1, 1500), ('sale-1', 2, -1500);
COMMIT;
SELECT journal_id, SUM(cents) AS balance FROM entries GROUP BY journal_id HAVING SUM(cents) != 0;
SELECT a.name, COALESCE(SUM(e.cents), 0) AS balance FROM accounts a LEFT JOIN entries e ON e.account_id = a.id GROUP BY a.id, a.name;`, ['CHECK(cents != 0)', 'BEGIN;', "('sale-1', 2, -1500)", 'HAVING SUM(cents) != 0', 'COALESCE(SUM(e.cents), 0)']],
['Audit trail with triggers', 'Use a trigger to capture old and new values when a record changes. Store only the fields needed for the audit and demonstrate that an ordinary application update produces the audit row automatically.', `CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT NOT NULL, price_cents INTEGER NOT NULL CHECK(price_cents >= 0));
CREATE TABLE price_audit (id INTEGER PRIMARY KEY, product_id INTEGER NOT NULL, old_cents INTEGER NOT NULL, new_cents INTEGER NOT NULL, changed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TRIGGER record_price AFTER UPDATE OF price_cents ON products WHEN OLD.price_cents != NEW.price_cents BEGIN INSERT INTO price_audit(product_id, old_cents, new_cents) VALUES (NEW.id, OLD.price_cents, NEW.price_cents); END;
INSERT INTO products VALUES (1, 'Notebook', 500);
UPDATE products SET price_cents = 650 WHERE id = 1;
SELECT product_id, old_cents, new_cents FROM price_audit;`, ['DEFAULT CURRENT_TIMESTAMP', 'AFTER UPDATE OF price_cents', 'WHEN OLD.price_cents != NEW.price_cents', 'VALUES (NEW.id, OLD.price_cents, NEW.price_cents)', 'UPDATE products SET']],
['Search index with FTS5', 'Create a full-text index and query it with MATCH. Use a joined content table for metadata, rank results by BM25, and keep ordinary identifier lookup separate from full-text search.', `CREATE TABLE articles (id INTEGER PRIMARY KEY, title TEXT NOT NULL, body TEXT NOT NULL);
CREATE VIRTUAL TABLE article_search USING fts5(title, body, content='articles', content_rowid='id');
INSERT INTO articles VALUES (1, 'Learning SQL', 'Queries and indexes'), (2, 'Web forms', 'Semantic HTML');
INSERT INTO article_search(rowid, title, body) SELECT id, title, body FROM articles;
SELECT a.id, a.title, bm25(article_search) AS rank FROM article_search JOIN articles a ON a.id = article_search.rowid WHERE article_search MATCH 'SQL' ORDER BY rank;
SELECT id, title FROM articles WHERE id = 2;`, ['CREATE VIRTUAL TABLE article_search', "content_rowid='id'", 'SELECT id, title, body FROM articles', 'bm25(article_search)', "MATCH 'SQL'"]],
['Event stream and current state', 'Model append-only events with monotonically increasing identifiers. Use a window function to select the newest event for each entity and compute the current state without overwriting event history.', `CREATE TABLE events (id INTEGER PRIMARY KEY, entity_id INTEGER NOT NULL, state TEXT NOT NULL CHECK(state IN ('open','done')), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
INSERT INTO events(entity_id, state) VALUES (1, 'open'), (2, 'open'), (1, 'done');
WITH ranked AS (SELECT entity_id, state, ROW_NUMBER() OVER (PARTITION BY entity_id ORDER BY id DESC) AS position FROM events)
SELECT entity_id, state FROM ranked WHERE position = 1 ORDER BY entity_id;
SELECT entity_id, COUNT(*) AS revisions FROM events GROUP BY entity_id;`, ["CHECK(state IN ('open','done'))", 'INSERT INTO events', 'ROW_NUMBER() OVER', 'PARTITION BY entity_id ORDER BY id DESC', 'WHERE position = 1']],
['Project management database', 'Combine users, projects and tasks using foreign keys and useful indexes. Produce a project summary that includes projects with no tasks and distinguishes completed tasks from all tasks.', `PRAGMA foreign_keys = ON;
CREATE TABLE users (id INTEGER PRIMARY KEY, username TEXT NOT NULL UNIQUE);
CREATE TABLE projects (id INTEGER PRIMARY KEY, owner_id INTEGER NOT NULL REFERENCES users(id), title TEXT NOT NULL);
CREATE TABLE tasks (id INTEGER PRIMARY KEY, project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE, title TEXT NOT NULL, done INTEGER NOT NULL DEFAULT 0 CHECK(done IN (0,1)));
CREATE INDEX task_project ON tasks(project_id, done);
INSERT INTO users VALUES (1, 'Ada');
INSERT INTO projects VALUES (1, 1, 'Learning app'), (2, 1, 'Next project');
INSERT INTO tasks(project_id, title, done) VALUES (1, 'Schema', 1), (1, 'Interface', 0);
SELECT p.id, p.title, COUNT(t.id) AS total, COALESCE(SUM(t.done), 0) AS completed FROM projects p LEFT JOIN tasks t ON t.project_id = p.id WHERE p.owner_id = 1 GROUP BY p.id, p.title ORDER BY p.id;
PRAGMA foreign_key_check;`, ['username TEXT NOT NULL UNIQUE', 'ON DELETE CASCADE', 'CREATE INDEX task_project', 'COUNT(t.id) AS total', 'LEFT JOIN tasks']]
];
