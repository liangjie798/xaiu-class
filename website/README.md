# 官网

纯静态站点，无构建步骤，直接由 Nginx 托管。

## 本地预览

    cd website
    python -m http.server 8080

然后打开 http://127.0.0.1:8080

## 部署到你的服务器（8.137.86.65）

    # 本机执行（把文件传上去）
    scp -r website/* root@8.137.86.65:/var/www/xaiu-class/

    # 服务器执行
    sudo apt install -y nginx
    sudo mkdir -p /var/www/xaiu-class
    sudo cp /var/www/xaiu-class/deploy/nginx-site.conf /etc/nginx/sites-available/xaiu-class
    sudo ln -sf /etc/nginx/sites-available/xaiu-class /etc/nginx/sites-enabled/
    sudo nginx -t && sudo systemctl reload nginx

## 注意事项

- 国内服务器绑定域名需要 **ICP 备案**，未备案前只能用 IP 访问。
- 上线 HTTPS：域名解析到服务器后执行 `certbot --nginx`。
- 下载按钮现在指向 GitHub Releases，迁到 OSS 后改 index.html 里的链接即可。
- 页脚的备案号是占位符，备案下来后替换。
