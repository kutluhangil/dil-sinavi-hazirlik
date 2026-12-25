// Everything the server keeps: one small SQLite file.
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { existsSync, mkdirSync, readdirSync, renameSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

const DAY = 86400e3;
export const SESSION_DAYS = 400, BACKUP_DAYS = 14;
const hash = (text) => createHash('sha256').update(text).digest('hex'), mail = (email) => hash(email.trim().toLowerCase());

export class Store {
  constructor(file, now = Date.now) {
    this.now = now;
    this.db = new DatabaseSync(file);
    this.db.exec(`
      PRAGMA journal_mode = WAL; PRAGMA foreign_keys = ON; PRAGMA secure_delete = ON; PRAGMA busy_timeout = 5000;
      CREATE TABLE IF NOT EXISTS users (id TEXT PRIMARY KEY, provider TEXT NOT NULL, subject TEXT NOT NULL, email_hash TEXT, created_at INTEGER NOT NULL, UNIQUE (provider, subject)) STRICT;
      CREATE TABLE IF NOT EXISTS sessions (hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users ON DELETE CASCADE, used_at INTEGER NOT NULL) STRICT;
      CREATE INDEX IF NOT EXISTS sessions_user ON sessions (user_id);
      CREATE TABLE IF NOT EXISTS copies (user_id TEXT PRIMARY KEY REFERENCES users ON DELETE CASCADE, version INTEGER NOT NULL, data BLOB NOT NULL, at INTEGER NOT NULL) STRICT;
      CREATE TABLE IF NOT EXISTS reports (user_id TEXT NOT NULL REFERENCES users ON DELETE CASCADE, word_id INTEGER NOT NULL, reason TEXT NOT NULL, at INTEGER NOT NULL, PRIMARY KEY (user_id, word_id)) STRICT;`);
    this.kept = new Map();
  }

  #sql(text) {
    if (!this.kept.has(text)) this.kept.set(text, this.db.prepare(text));
    return this.kept.get(text);
  }

  /** The e-mail address only passes through to the phone. Its digest stays, to find the account of somebody who asks by mail to delete it. */
  signIn({ provider, subject, email }) {
    const { id } = this.#sql('INSERT INTO users VALUES (?, ?, ?, ?, ?) ON CONFLICT (provider, subject) DO UPDATE SET email_hash = coalesce(excluded.email_hash, email_hash) RETURNING id').get(randomUUID(), provider, subject, email && mail(email), this.now());
    const token = randomBytes(32).toString('base64url');
    this.#sql('INSERT INTO sessions VALUES (?, ?, ?)').run(hash(token), id, this.now());
    return { token, user: { id, provider, email } };
  }

  /** The user of a session, or undefined. The time of use is kept by the day only. */
  user(token) {
    const key = hash(token), row = this.#sql('SELECT u.id, u.provider, u.subject, s.used_at FROM sessions s JOIN users u ON u.id = s.user_id WHERE s.hash = ?').get(key);
    if (!row || row.used_at < this.now() - SESSION_DAYS * DAY) return undefined;
    if (row.used_at < this.now() - DAY) this.#sql('UPDATE sessions SET used_at = ? WHERE hash = ?').run(this.now(), key);
    return row;
  }

  signOut(token) {
    this.#sql('DELETE FROM sessions WHERE hash = ?').run(hash(token));
  }

  copy(userId) {
    return this.#sql('SELECT version, data FROM copies WHERE user_id = ?').get(userId);
  }

  /** The new version, or undefined when somebody else wrote after [seen]. 0 stands for "there was none". */
  putCopy(userId, seen, data) {
    const row = seen === 0
      ? this.#sql('INSERT INTO copies VALUES (?, 1, ?, ?) ON CONFLICT DO NOTHING RETURNING version').get(userId, data, this.now())
      : this.#sql('UPDATE copies SET version = version + 1, data = ?, at = ? WHERE user_id = ? AND version = ? RETURNING version').get(data, this.now(), userId, seen);
    return row?.version;
  }

  report(userId, wordId, reason) {
    this.#sql('INSERT INTO reports VALUES (?, ?, ?, ?) ON CONFLICT DO UPDATE SET reason = excluded.reason, at = excluded.at').run(userId, wordId, reason, this.now());
  }

  byEmail(email) {
    return this.#sql('SELECT id, provider, created_at FROM users WHERE email_hash = ?').all(mail(email));
  }

  /** Sessions, copy and reports go with the user. */
  deleteUser(userId) {
    this.#sql('DELETE FROM users WHERE id = ?').run(userId);
    this.db.exec('PRAGMA wal_checkpoint(TRUNCATE)');
  }

  /** Once a day: ended sessions go, today's backup is written, old backups are removed. */
  tidy(dir) {
    this.#sql('DELETE FROM sessions WHERE used_at < ?').run(this.now() - SESSION_DAYS * DAY);
    if (!dir) return;
    mkdirSync(dir, { recursive: true });
    const name = (at) => `hesaplar-${new Date(at).toISOString().slice(0, 10)}.sqlite`, file = join(dir, name(this.now()));
    if (!existsSync(file)) {
      rmSync(`${file}.part`, { force: true });
      this.db.prepare('VACUUM INTO ?').run(`${file}.part`);
      renameSync(`${file}.part`, file);
    }
    const oldest = name(this.now() - (BACKUP_DAYS - 1) * DAY);
    for (const f of readdirSync(dir)) if (/^hesaplar-\d{4}-\d\d-\d\d\.sqlite$/.test(f) && f < oldest) rmSync(join(dir, f));
  }

  close() {
    this.db.close();
  }
}
