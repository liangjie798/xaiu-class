import 'dotenv/config';

function required(name) {
  const value = process.env[name];
  if (!value) {
    throw new Error('缺少环境变量 ' + name);
  }
  return value;
}

export const config = {
  port: Number(process.env.PORT || 8080),
  dbPath: process.env.DB_PATH || './data/app.db',
  jwtSecret: required('JWT_SECRET'),
  tokenTtlDays: Number(process.env.TOKEN_TTL_DAYS || 30),
  smtp: {
    host: process.env.SMTP_HOST || 'smtp.qq.com',
    port: Number(process.env.SMTP_PORT || 465),
    secure: (process.env.SMTP_SECURE || 'true') === 'true',
    user: process.env.SMTP_USER || '',
    pass: process.env.SMTP_PASS || '',
    fromName: process.env.MAIL_FROM_NAME || '西外课表',
  },
  dryRun: (process.env.MAIL_DRY_RUN || 'false') === 'true',
  restrictEdu: (process.env.RESTRICT_EDU_EMAIL || 'false') === 'true',
  codeTtlSeconds: 300,
  resendCooldownSeconds: 60,
};
