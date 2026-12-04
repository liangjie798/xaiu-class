# 阿里云邮件推送（DirectMail）接入

> 个人 QQ 邮箱发验证码到网易邮箱容易进垃圾箱，也有发信限额。
> 生产环境建议用 DirectMail 加自己的发信域名。

## 一、准备

- 域名：lht574.cn（建议用子域发信，如 mail.lht574.cn）
- 域名已完成 ICP 备案更稳妥
- 服务器能访问 smtpdm.aliyun.com 的 465 端口

## 二、控制台配置

1. 登录阿里云，搜索「邮件推送 DirectMail」，开通服务。
2. 「发信域名」→ 新建域名：mail.lht574.cn。
3. 按提示到 DNS 添加记录：

| 类型 | 主机记录 | 作用 |
| --- | --- | --- |
| TXT | mail | 域名所有权验证 |
| TXT | mail | SPF：v=spf1 include:spf.aliyun.com -all |
| CNAME | aliyun-cn-hangzhou._domainkey.mail | DKIM 签名 |

4. 回控制台点「验证」，全部通过后状态为「可用」。
5. 「发信地址」→ 新建 noreply@mail.lht574.cn，发信类型选「触发邮件」。
6. 为该地址设置 SMTP 密码（不是登录密码），记录下来。
7. 可选：建一个 verify 邮件标签方便统计。

## 三、服务器 .env

    SMTP_HOST=smtpdm.aliyun.com
    SMTP_PORT=465
    SMTP_SECURE=true
    SMTP_USER=noreply@mail.lht574.cn
    SMTP_PASS=发信地址的SMTP密码
    MAIL_FROM_NAME=西外课表
    MAIL_DRY_RUN=false

改完执行：

    sudo systemctl restart xaiu-class-api

## 四、验证

    curl -X POST https://lht574.cn/api/auth/email/code -H "Content-Type: application/json" -d "{\"email\":\"你的邮箱@163.com\"}"

检查收件箱和垃圾箱；DirectMail 控制台「发送记录」能看到投递状态与退信原因。

## 五、注意事项

- 新域名有预热期，前几天日发送量建议控制在 200 封以内。
- 退信率、投诉率高会被限制发信；验证码只发给主动请求的用户。
- 正文不要放大段链接，容易被判垃圾邮件。
- 免费额度以控制台为准，超出按量计费。
