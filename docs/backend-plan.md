# 账号、云同步与付费：技术方案（草案）

> 状态：方案待确认。**没有营业执照时，微信登录与微信/支付宝支付都无法开通**，
> 本文把可以先行落地和必须等资质的部分分开写。

## 1. 目标与边界

| 目标 | 说明 |
| --- | --- |
| 账号 | 邮箱验证码登录（可先做），微信登录（需开放平台企业主体，后做） |
| 云同步 | 换手机自动拉回课表；本地优先，弱网可用 |
| 付费 | 全部高级功能，按年订阅（1 元/年） |
| 合规 | 个人信息最小化、境内存储、可注销删除 |

不做的：代登录学校教务、代签到、成绩修改。

## 2. 架构

    Flutter App
      ├── 本地优先：SharedPreferences / 后续 Drift
      ├── 登录：邮箱验证码 → JWT
      └── 同步：增量推送课表快照（JSON）
            │ HTTPS
    API 服务（阿里云 ECS，2C4G 起步）
      ├── Node.js / Go，单进程 + Nginx
      ├── PostgreSQL（或 MySQL）单库
      ├── Redis（验证码、限流、会话）
      └── 阿里云邮件推送 / 短信（验证码）
    OSS + CDN
      ├── APK 与 latest.json（更新源）
      └── 可选：课表备份

## 3. 数据表（最小集）

| 表 | 关键字段 |
| --- | --- |
| users | id, email, wechat_openid, nickname, created_at, status |
| email_codes | email, code_hash, expire_at, used |
| devices | id, user_id, name, last_seen_at |
| timetables | id, user_id, semester_json, courses_json, version, updated_at |
| plans | user_id, plan, expire_at, source, created_at |
| orders | id, user_id, channel, amount_cents, status, out_trade_no, paid_at |
| audit_logs | id, user_id, action, ip, created_at |

- 课表按「用户 + 学期」存 JSON，单条约 3–8 KB。
- 订单金额用「分」存整数，避免浮点。
- plans.expire_at 为权益到期的唯一判定依据。

## 4. API 草案

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| POST | /api/auth/email/code | 发送邮箱验证码（每邮箱 1 次/60s，每日 10 次） |
| POST | /api/auth/email/login | 验证码换 JWT（30 天，可刷新） |
| POST | /api/auth/wechat | 微信 code 换登录（待资质） |
| GET | /api/me | 用户信息 + 权益到期时间 |
| GET | /api/timetable | 拉取课表快照 |
| PUT | /api/timetable | 上传课表快照（version 乐观锁） |
| POST | /api/orders | 创建订单，返回支付参数 |
| POST | /api/pay/wechat/notify | 微信回调（验签 + 幂等） |
| POST | /api/pay/alipay/notify | 支付宝回调（验签 + 幂等） |
| DELETE | /api/me | 注销并删除数据 |

## 5. 付费与权益

- 未付费：可看课表、可手动录入；导入课表与云同步提示开通。
- 已付费：plans.expire_at 大于当前时间时放行。
- 到期：保留数据只读 30 天，之后可手动导出。
- 支付前必须展示：价格、有效期、虚拟商品不支持退款、客服方式。

## 6. 支付前置条件（硬门槛）

| 项目 | 微信支付 | 支付宝 |
| --- | --- | --- |
| 主体 | 企业/个体工商户营业执照 | 同左 |
| 账户 | 对公账户（个体可对私） | 同左 |
| 平台 | 微信开放平台认证（300 元/年）+ 移动应用审核 | 支付宝开放平台企业账号 |
| 产品 | APP 支付签约 | APP 支付签约 |
| 其他 | 域名 ICP 备案、HTTPS 回调、隐私政策、退款规则 | 同左 |

**结论：没有营业执照，支付代码不写。** 建议先线上办理个体工商户（多数地区 1–3 个工作日）。

## 7. 容量与成本（阿里云参考）

| 配置 | DAU | 年成本 |
| --- | --- | --- |
| 2C2G 轻量 | 1–2 千 | 100–300 元 |
| 2C4G 轻量 | 3–5 千 | 300–600 元 |
| 4C8G + 云数据库 | 1–2 万 | 1500–3000 元 |

2.8 万学生、20% DAU 约 5600，峰值 20–30 QPS，2C4G 起步足够；开学季加 Redis 与限流。

## 8. 实施顺序

1. 启动动画 + OSS 更新源（不依赖资质，已做）
2. 邮箱登录 + 课表云同步（需服务器与域名备案）
3. 微信登录（需营业执照）
4. 支付与订单（需营业执照 + 商户号）
