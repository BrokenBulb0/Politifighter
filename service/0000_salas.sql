CREATE TABLE matches (
  id TEXT PRIMARY KEY,
  rules TEXT NOT NULL,
  until_ms INTEGER NOT NULL,
  stage INTEGER NOT NULL,
  key0 TEXT NOT NULL,
  key1 TEXT,
  pick0 INTEGER NOT NULL,
  pick1 INTEGER,
  assist0 INTEGER NOT NULL,
  assist1 INTEGER,
  n0 INTEGER NOT NULL DEFAULT 0,
  n1 INTEGER NOT NULL DEFAULT 0,
  tail0 TEXT NOT NULL DEFAULT '[]',
  tail1 TEXT NOT NULL DEFAULT '[]',
  signal0 TEXT,
  signal1 TEXT
);
--> statement-breakpoint
CREATE INDEX expire_matches ON matches (until_ms);
