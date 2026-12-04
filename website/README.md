# 官网（部署到 lht574.cn/Xaiuclass/）

纯静态站点，无构建步骤。对外路径是 /Xaiuclass/，服务器目录放 /var/www/Xaiuclass。

## 本地预览

    cd website
    python -m http.server 8080

打开 http://127.0.0.1:8080

## 部署

    # 本机
    scp -r website/* root@8.137.86.65:/var/www/Xaiuclass/

    # 服务器
    sudo mkdir -p /var/www/Xaiuclass
    sudo cp /var/www/Xaiuclass/deploy/nginx-site.conf /etc/nginx/sites-available/lht574
    sudo ln -sf /etc/nginx/sites-available/lht574 /etc/nginx/sites-enabled/
    sudo nginx -t && sudo systemctl reload nginx

访问 http://lht574.cn/Xaiuclass/

## HTTPS

域名解析到 8.137.86.65 后：

    sudo apt install -y certbot python3-certbot-nginx
    sudo certbot --nginx -d lht574.cn -d www.lht574.cn

## 注意

- 大陆服务器绑定域名需要 ICP 备案。
- 下载按钮当前指向 GitHub Releases；OSS 配好后改 index.html 里的链接。
- 页脚备案号是占位符，备案下来后替换。
