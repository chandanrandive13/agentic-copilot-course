#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

node - "$SCRIPT_DIR/app.db" "$SCRIPT_DIR/seed-test-data.sql" <<'NODE'
const fs = require('node:fs');
const Database = require('better-sqlite3');

const [dbPath, sqlPath] = process.argv.slice(2);
const sql = fs.readFileSync(sqlPath, 'utf8');
const db = new Database(dbPath);

try {
  db.pragma('foreign_keys = ON');
  db.transaction(() => db.exec(sql))();
  const counts = db.prepare(`
    SELECT
      (SELECT COUNT(*) FROM users) AS users,
      (SELECT COUNT(*) FROM tasks) AS tasks
  `).get();
  console.log(`Seeded ${counts.users} users and ${counts.tasks} tasks in ${dbPath}`);
} finally {
  db.close();
}
NODE
