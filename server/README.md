# xaiu-class-api

课表应用的账号与云同步服务：邮箱验证码登录、JWT 会话、课表快照同步。

## 本地运行

    cd server
    cp .env.example .env      # 填写 JWT_SECRET 与 SMTP
    npm install
    npm start

调试时不发真邮件，把 .env 里改成 MAIL_DRY_RUN=true，验证码会打印在控制台。

## 接口

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | /api/health | 健康检查 |
| POST | /api/auth/email/code | 发送验证码 |
| POST | /api/auth/email/login | 验证码换 JWT |
| GET | /api/me | 当前用户 |
| DELETE | /api/me | 注销并删除数据 |
| GET | /api/timetable | 拉取课表快照 |
| PUT | /api/timetable | 上传课表快照（version 乐观锁） |

## 部署（Ubuntu + Nginx）

    sudo apt update && sudo apt install -y nginx
    curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
    sudo apt install -y nodejs
    sudo mkdir -p /opt/xaiu-class && sudo chown $USER /opt/xaiu-class
    cd /opt/xaiu-class && git clone 你的仓库 .
    cd server && npm ci --omit=dev
    cp .env.example .env && vi .env
    sudo cp deploy/xaiu-class-api.service /etc/systemd/system/
    sudo systemctl enable --now xaiu-class-api

Nginx 反代示例见 deploy/nginx.conf，证书可用 certbot 申请。

## 线上配置（lht574.cn）

- 接口对外地址：https://lht574.cn/api/（Nginx 反代到 127.0.0.1:8080）
- 邮件：阿里云 DirectMail，发信地址 noreply@mail.lht574.cn，SMTP 主机 smtpdm.aliyun.com
- 详细步骤见仓库 docs/email-setup.md

## 安全要点

- .env 不要提交，JWT_SECRET 至少 32 位随机
- 邮箱授权码泄露后立刻在邮箱后台重置
- 只对外开放 80/443，8080 仅本机
- 建议开启 ufw 与 fail2ban
