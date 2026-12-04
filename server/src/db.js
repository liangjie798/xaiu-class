import fs from 'node:fs';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import { config } from './config.js';

fs.mkdirSync(path.dirname(config.dbPath), { recursive: true });

export const db = new DatabaseSync(config.dbPath);
db.exec('PRAGMA journal_mode = WAL');
db.exec(
  [
    'CREATE TABLE IF NOT EXISTS users (',
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,',
    '  email TEXT NOT NULL UNIQUE,',
    '  created_at INTEGER NOT NULL,',
    '  disabled INTEGER NOT NULL DEFAULT 0',
    ');',
    'CREATE TABLE IF NOT EXISTS email_codes (',
    '  id INTEGER PRIMARY KEY AUTOINCREMENT,',
    '  email TEXT NOT NULL,',
    '  code_hash TEXT NOT NULL,',
    '  expire_at INTEGER NOT NULL,',
    '  used INTEGER NOT NULL DEFAULT 0,',
    '  attempts INTEGER NOT NULL DEFAULT 0,',
    '  created_at INTEGER NOT NULL',
    ');',
    'CREATE INDEX IF NOT EXISTS idx_codes_email ON email_codes(email, created_at);',
    'CREATE TABLE IF NOT EXISTS timetables (',
    '  user_id INTEGER PRIMARY KEY,',
    '  payload TEXT NOT NULL,',
    '  version INTEGER NOT NULL DEFAULT 1,',
    '  updated_at INTEGER NOT NULL',
    ');',
  ].join('\n')
);
