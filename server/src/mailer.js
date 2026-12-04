import nodemailer from 'nodemailer';
import { config } from './config.js';

let transporter = null;

function getTransporter() {
  if (transporter) {
    return transporter;
  }
  if (!config.smtp.user || !config.smtp.pass) {
    throw new Error('未配置 SMTP_USER / SMTP_PASS');
  }
  transporter = nodemailer.createTransport({
    host: config.smtp.host,
    port: config.smtp.port,
    secure: config.smtp.secure,
    auth: { user: config.smtp.user, pass: config.smtp.pass },
  });
  return transporter;
}

export async function sendCode(email, code) {
  if (config.dryRun) {
    console.log('[mail-dry-run] ' + email + ' -> ' + code);
    return;
  }
  const html =
    '<div style="font-family:-apple-system,Segoe UI,Roboto,sans-serif;padding:24px">' +
    '<div style="font-size:13px;color:#64748b">西外课表</div>' +
    '<h2 style="margin:8px 0 16px;color:#0f172a;font-size:20px">登录验证码</h2>' +
    '<div style="font-size:32px;letter-spacing:8px;font-weight:700;color:#2563eb">' +
    code +
    '</div>' +
    '<p style="color:#64748b;font-size:12px;margin-top:16px">5 分钟内有效。如非本人操作请忽略本邮件。</p>' +
    '</div>';
  await getTransporter().sendMail({
    from: '"' + config.smtp.fromName + '" <' + config.smtp.user + '>',
    to: email,
    subject: '西外课表登录验证码',
    text: '你的验证码是 ' + code + '，5 分钟内有效。',
    html,
  });
}
