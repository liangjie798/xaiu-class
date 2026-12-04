import crypto from 'node:crypto';
import express from 'express';
import rateLimit from 'express-rate-limit';
import jwt from 'jsonwebtoken';
import { config } from './config.js';
import { db } from './db.js';
import { sendCode } from './mailer.js';

const app = express();
app.set('trust proxy', 1);
app.use(express.json({ limit: '256kb' }));

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const hashCode = (code) => crypto.createHash('sha256').update(code).digest('hex');

const codeLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  limit: 20,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: '请求过于频繁，请稍后再试' },
});

const loginLimiter = rateLimit({
  windowMs: 10 * 60 * 1000,
  limit: 30,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: '尝试次数过多，请稍后再试' },
});

function authRequired(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';
  try {
    req.user = jwt.verify(token, config.jwtSecret);
    next();
  } catch {
    res.status(401).json({ error: '登录已过期，请重新登录' });
  }
}

app.get('/api/health', (req, res) => {
  res.json({ ok: true, time: Date.now() });
});

app.post('/api/auth/email/code', codeLimiter, async (req, res) => {
  const email = String(req.body?.email || '').trim().toLowerCase();
  if (!emailPattern.test(email)) {
    return res.status(400).json({ error: '邮箱格式不正确' });
  }
  if (config.restrictEdu && !email.endsWith('@xaiu.edu.cn')) {
    return res.status(400).json({ error: '请使用学校邮箱' });
  }
  const now = Date.now();
  const last = db
    .prepare('SELECT created_at FROM email_codes WHERE email = ? ORDER BY id DESC LIMIT 1')
    .get(email);
  if (last && now - last.created_at < config.resendCooldownSeconds * 1000) {
    return res.status(429).json({ error: '发送太频繁，请稍后再试' });
  }
  const todayCount = db
    .prepare('SELECT COUNT(*) AS n FROM email_codes WHERE email = ? AND created_at > ?')
    .get(email, now - 24 * 60 * 60 * 1000).n;
  if (todayCount >= 10) {
    return res.status(429).json({ error: '今天发送次数已达上限' });
  }

  const code = String(crypto.randomInt(0, 1000000)).padStart(6, '0');
  db.prepare(
    'INSERT INTO email_codes (email, code_hash, expire_at, created_at) VALUES (?, ?, ?, ?)',
  ).run(email, hashCode(code), now + config.codeTtlSeconds * 1000, now);
  db.prepare('DELETE FROM email_codes WHERE expire_at < ?').run(now - 24 * 60 * 60 * 1000);

  try {
    await sendCode(email, code);
    res.json({ ok: true, ttl: config.codeTtlSeconds, cooldown: config.resendCooldownSeconds });
  } catch (error) {
    console.error('send mail failed', error);
    res.status(502).json({ error: '邮件发送失败，请稍后再试' });
  }
});

app.post('/api/auth/email/login', loginLimiter, (req, res) => {
  const email = String(req.body?.email || '').trim().toLowerCase();
  const code = String(req.body?.code || '').trim();
  if (!emailPattern.test(email) || !/^\d{6}$/.test(code)) {
    return res.status(400).json({ error: '邮箱或验证码格式不正确' });
  }
  const now = Date.now();
  const row = db
    .prepare(
      'SELECT id, code_hash, expire_at, attempts FROM email_codes WHERE email = ? AND used = 0 ORDER BY id DESC LIMIT 1',
    )
    .get(email);
  if (!row || row.expire_at < now) {
    return res.status(400).json({ error: '验证码已过期，请重新获取' });
  }
  if (row.attempts >= 5) {
    return res.status(429).json({ error: '尝试次数过多，请重新获取验证码' });
  }
  if (row.code_hash !== hashCode(code)) {
    db.prepare('UPDATE email_codes SET attempts = attempts + 1 WHERE id = ?').run(row.id);
    return res.status(400).json({ error: '验证码不正确' });
  }
  db.prepare('UPDATE email_codes SET used = 1 WHERE id = ?').run(row.id);

  let user = db.prepare('SELECT id, email, created_at FROM users WHERE email = ?').get(email);
  if (!user) {
    const info = db
      .prepare('INSERT INTO users (email, created_at) VALUES (?, ?)')
      .run(email, now);
    user = { id: info.lastInsertRowid, email, created_at: now };
  }
  const token = jwt.sign({ uid: user.id, email: user.email }, config.jwtSecret, {
    expiresIn: config.tokenTtlDays + 'd',
  });
  res.json({
    token,
    user: { id: user.id, email: user.email, createdAt: user.created_at },
  });
});

app.get('/api/me', authRequired, (req, res) => {
  const user = db
    .prepare('SELECT id, email, created_at FROM users WHERE id = ?')
    .get(req.user.uid);
  if (!user) {
    return res.status(404).json({ error: '用户不存在' });
  }
  res.json({ user: { id: user.id, email: user.email, createdAt: user.created_at } });
});

app.delete('/api/me', authRequired, (req, res) => {
  const uid = req.user.uid;
  db.prepare('DELETE FROM timetables WHERE user_id = ?').run(uid);
  db.prepare('DELETE FROM users WHERE id = ?').run(uid);
  res.json({ ok: true });
});

app.get('/api/timetable', authRequired, (req, res) => {
  const row = db
    .prepare('SELECT payload, version, updated_at FROM timetables WHERE user_id = ?')
    .get(req.user.uid);
  res.json({
    payload: row ? JSON.parse(row.payload) : null,
    version: row ? row.version : 0,
    updatedAt: row ? row.updated_at : null,
  });
});

app.put('/api/timetable', authRequired, (req, res) => {
  const payload = req.body?.payload;
  const baseVersion = Number(req.body?.version || 0);
  if (!payload || typeof payload !== 'object') {
    return res.status(400).json({ error: '缺少课表数据' });
  }
  const now = Date.now();
  const current = db
    .prepare('SELECT version FROM timetables WHERE user_id = ?')
    .get(req.user.uid);
  if (current && baseVersion !== current.version) {
    return res.status(409).json({ error: '课表已在其他设备更新', version: current.version });
  }
  const nextVersion = (current ? current.version : 0) + 1;
  db.prepare(
    'INSERT INTO timetables (user_id, payload, version, updated_at) VALUES (?, ?, ?, ?) ' +
      'ON CONFLICT(user_id) DO UPDATE SET payload = excluded.payload, version = excluded.version, updated_at = excluded.updated_at',
  ).run(req.user.uid, JSON.stringify(payload), nextVersion, now);
  res.json({ ok: true, version: nextVersion, updatedAt: now });
});

app.use((req, res) => res.status(404).json({ error: '接口不存在' }));

app.listen(config.port, () => {
  console.log('xaiu-class-api listening on ' + config.port);
});
