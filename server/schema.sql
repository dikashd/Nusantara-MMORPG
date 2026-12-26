-- Skema Mystic Nusa MMORPG (MVP)
-- Dev: SQLite (node:sqlite). Portabel ke PostgreSQL:
--   INTEGER PRIMARY KEY AUTOINCREMENT -> BIGINT GENERATED ALWAYS AS IDENTITY
--   TEXT timestamp ISO-8601          -> TIMESTAMPTZ
--   REAL                             -> DOUBLE PRECISION
-- Kolom *_enc menyimpan ciphertext AES-256-GCM (format: iv.tag.data, base64url).

CREATE TABLE IF NOT EXISTS users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  username      TEXT NOT NULL UNIQUE,
  email_enc     TEXT NOT NULL,
  password_hash TEXT NOT NULL,          -- scrypt: salt:hash (hex)
  created_at    TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS characters (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name       TEXT NOT NULL UNIQUE,
  class      TEXT NOT NULL CHECK (class IN ('pendekar','dukun','pemburu')),
  level      INTEGER NOT NULL DEFAULT 1,
  xp         INTEGER NOT NULL DEFAULT 0,
  hp         INTEGER NOT NULL DEFAULT 100,
  max_hp     INTEGER NOT NULL DEFAULT 100,
  mp         INTEGER NOT NULL DEFAULT 50,
  max_mp     INTEGER NOT NULL DEFAULT 50,
  gold       INTEGER NOT NULL DEFAULT 0,
  potions    INTEGER NOT NULL DEFAULT 1,
  pos_x      REAL NOT NULL DEFAULT 800,
  pos_y      REAL NOT NULL DEFAULT 600,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_characters_user ON characters(user_id);

-- Status quest per karakter: stage + counter objektif ikut tersimpan
-- (bukan hanya "selesai") supaya quest tidak rusak saat relog.
CREATE TABLE IF NOT EXISTS quest_states (
  character_id INTEGER NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  quest_id     TEXT NOT NULL,
  stage        INTEGER NOT NULL DEFAULT 0,
  progress     INTEGER NOT NULL DEFAULT 0,
  status       TEXT NOT NULL DEFAULT 'available'
               CHECK (status IN ('available','active','ready','done')),
  updated_at   TEXT NOT NULL,
  PRIMARY KEY (character_id, quest_id)
);
