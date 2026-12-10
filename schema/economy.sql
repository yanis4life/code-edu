CREATE TABLE IF NOT EXISTS wallets (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  coins INTEGER NOT NULL DEFAULT 0 CHECK (coins >= 0),
  accent TEXT NOT NULL DEFAULT 'lime'
);
CREATE TABLE IF NOT EXISTS lesson_coin_awards (
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, lesson_id)
);
CREATE TRIGGER IF NOT EXISTS lesson_coin_credit AFTER INSERT ON lesson_coin_awards BEGIN
  INSERT INTO wallets (user_id, coins) VALUES (NEW.user_id, 20)
  ON CONFLICT(user_id) DO UPDATE SET coins = coins + 20;
END;
CREATE TRIGGER IF NOT EXISTS lesson_coins_insert AFTER INSERT ON progress WHEN NEW.passed = 1 BEGIN
  INSERT OR IGNORE INTO lesson_coin_awards VALUES (NEW.user_id, NEW.lesson_id);
END;
CREATE TRIGGER IF NOT EXISTS lesson_coins_update AFTER UPDATE OF passed ON progress WHEN NEW.passed = 1 AND OLD.passed = 0 BEGIN
  INSERT OR IGNORE INTO lesson_coin_awards VALUES (NEW.user_id, NEW.lesson_id);
END;
INSERT OR IGNORE INTO lesson_coin_awards SELECT user_id, lesson_id FROM progress WHERE passed = 1;
CREATE TABLE IF NOT EXISTS shop_items (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  price INTEGER NOT NULL CHECK (price > 0),
  accent TEXT NOT NULL
);
INSERT OR IGNORE INTO shop_items VALUES
  ('accent-amber', 'Amber workspace', 'A warm amber accent for your workspace and profile.', 40, 'amber'),
  ('accent-cyan', 'Cyan workspace', 'A clear cyan accent for your workspace and profile.', 60, 'cyan'),
  ('accent-rose', 'Rose workspace', 'A soft rose accent for your workspace and profile.', 80, 'rose');
CREATE TABLE IF NOT EXISTS purchases (
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  item_id TEXT NOT NULL REFERENCES shop_items(id),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, item_id)
);
CREATE TRIGGER IF NOT EXISTS purchase_debit AFTER INSERT ON purchases BEGIN
  SELECT CASE WHEN COALESCE((SELECT coins FROM wallets WHERE user_id = NEW.user_id), 0) < (SELECT price FROM shop_items WHERE id = NEW.item_id) THEN RAISE(ABORT, 'insufficient_coins') END;
  UPDATE wallets SET coins = coins - (SELECT price FROM shop_items WHERE id = NEW.item_id) WHERE user_id = NEW.user_id;
END;
CREATE TABLE IF NOT EXISTS ai_messages (
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  id TEXT NOT NULL,
  prompt TEXT NOT NULL,
  response TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'complete', 'failed')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, id)
);
CREATE UNIQUE INDEX IF NOT EXISTS ai_one_pending ON ai_messages(user_id) WHERE status = 'pending';
CREATE TRIGGER IF NOT EXISTS ai_debit AFTER INSERT ON ai_messages BEGIN
  SELECT CASE WHEN COALESCE((SELECT coins FROM wallets WHERE user_id = NEW.user_id), 0) < 10 THEN RAISE(ABORT, 'insufficient_coins') END;
  UPDATE wallets SET coins = coins - 10 WHERE user_id = NEW.user_id;
END;
CREATE TRIGGER IF NOT EXISTS ai_refund AFTER UPDATE OF status ON ai_messages WHEN NEW.status = 'failed' AND OLD.status = 'pending' BEGIN
  UPDATE wallets SET coins = coins + 10 WHERE user_id = NEW.user_id;
END;
CREATE TABLE IF NOT EXISTS study_notes (
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  id TEXT NOT NULL,
  title TEXT NOT NULL,
  language TEXT NOT NULL,
  content TEXT NOT NULL,
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, id)
);

CREATE TABLE IF NOT EXISTS owner_setup (
  id INTEGER PRIMARY KEY CHECK (id = 1)
);
CREATE TABLE IF NOT EXISTS owner_assignments (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE
);
INSERT OR IGNORE INTO owner_assignments (user_id)
SELECT id FROM users WHERE username = 'yanis4life'
AND NOT EXISTS (SELECT 1 FROM owner_setup WHERE id = 1) LIMIT 1;
INSERT OR IGNORE INTO owner_setup (id) VALUES (1);
UPDATE users SET role = 'owner' WHERE id IN (SELECT user_id FROM owner_assignments);
