# 阿里云 OSS 建桶与配置（安装包国内加速）

> 目标：把 APK 与 latest.json 放到 OSS，App 更新时从阿里云下载，不再走 GitHub。
> 全部在控制台完成，预计 15 分钟。

## 零、你当前这个桶的状态（2026-12-04）

| 项 | 当前值 | 需要改成 |
| --- | --- | --- |
| Bucket | xaiu-class-release | 保持 |
| 地域 | 西南1（成都） | 保持，Endpoint 为 oss-cn-chengdu.aliyuncs.com |
| 读写权限 | 私有 | **公共读**（否则下载 403） |
| 版本控制 | 开通 | 可关（不影响使用，只多占存储） |
| Bucket 域名 | xaiu-class-release.oss-cn-chengdu.aliyuncs.com | 保持 |

改成公共读的路径：Bucket 概览 → 「基础设置」区块 → 读写权限右侧「设置」→ 选择「公共读」→ 勾选确认。

> 公共读只暴露这个桶里的安装包和 latest.json，不要往里放用户数据、密钥或日志。

## 一、创建 Bucket

1. 登录阿里云控制台，搜索「对象存储 OSS」进入。
2. 左侧「Bucket 列表」→ 右上角「创建 Bucket」。
3. 按下表填写：

| 配置项 | 建议值 | 说明 |
| --- | --- | --- |
| Bucket 名称 | xaiu-class-release（全局唯一，可加数字） | 小写字母、数字、短横线 |
| 地域 | 华东1（杭州） | 离用户近即可 |
| 存储冗余 | 本地冗余 LRS | 便宜够用 |
| 读写权限 | 公共读 | 下载地址才能直接访问 |
| 版本控制 | 不开 | 不需要 |
| 服务端加密 | 不加密 | 安装包无敏感信息 |

4. 创建后在「概览」页记下 Bucket 域名，例如：

    https://xaiu-class-release.oss-cn-chengdu.aliyuncs.com

## 二、上传文件

在 Bucket 里新建目录 app/，上传三个安装包：

    app/xaiu-class-0.7.2-arm64-v8a.apk
    app/xaiu-class-0.7.2-armeabi-v7a.apk
    app/xaiu-class-0.7.2-x86_64.apk

再在 Bucket 根目录上传 latest.json：

    {
      "version": "0.7.2",
      "notes": "修复版本号显示；开屏后进入登录页",
      "url": "https://xaiu-class-release.oss-cn-chengdu.aliyuncs.com/app/xaiu-class-0.7.2-arm64-v8a.apk",
      "page_url": "https://lht574.cn/Xaiuclass/"
    }

url 必须填公网可访问的完整地址，App 会直接下载它。

## 三、验证

用浏览器分别打开 latest.json 和 APK 地址：

- latest.json 返回 JSON 文本
- APK 开始下载

若返回 AccessDenied，回到 Bucket「读写权限」改成公共读。

## 四、创建只用于上传的 RAM 子账号（推荐）

不要用主账号 AK 跑上传脚本。

1. 控制台搜索「RAM 访问控制」→ 用户 → 创建用户。
2. 登录名称 xaiu-class-uploader，访问方式只勾「OpenAPI 调用访问」。
3. 保存 AccessKey ID / Secret（只显示一次）。
4. 新建自定义策略，内容如下（把 bucket 名换成你的）：

    {
      "Version": "1",
      "Statement": [
        {
          "Effect": "Allow",
          "Action": ["oss:PutObject", "oss:GetObject"],
          "Resource": ["acs:oss:*:*:xaiu-class-release/*"]
        },
        {
          "Effect": "Allow",
          "Action": ["oss:ListObjects"],
          "Resource": ["acs:oss:*:*:xaiu-class-release"]
        }
      ]
    }

5. 把策略授权给该用户。

## 五、用 ossutil 上传

1. 下载 ossutil（Windows x64），阿里云 OSS 控制台「常用工具」里有链接。
2. 配置：

    ossutil config
    # 输入 AccessKey ID、Secret、Endpoint：
    # oss-cn-chengdu.aliyuncs.com

3. 上传：

    ossutil cp dist/xaiu-class-v0.7.2-arm64-v8a-release.apk oss://xaiu-class-release/app/xaiu-class-0.7.2-arm64-v8a.apk -f
    ossutil cp latest.json oss://xaiu-class-release/latest.json -f

4. 若绑了 CDN，去控制台刷新 latest.json 缓存。

## 六、接入 App

在 app/lib/core/config/app_config.dart 填入：

    static const String updateManifestUrl =
        'https://xaiu-class-release.oss-cn-chengdu.aliyuncs.com/latest.json';

重新打包后，客户端优先读 OSS，失败再回退 GitHub。

## 七、可选：绑定自定义域名

1. Bucket → 域名管理 → 绑定自定义域名，如 dl.lht574.cn。
2. 到域名解析添加 CNAME 指向 Bucket 域名。
3. 大陆地域绑定自定义域名需要域名已备案，否则只能用 aliyuncs.com 默认地址。

## 常见问题

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 403 AccessDenied | Bucket 非公共读 / 路径不一致 | 检查权限与大小写 |
| 下载的是旧版本 | CDN 或浏览器缓存 | 链接加 ?v=版本号 |
| App 提示检查更新失败 | latest.json 格式或证书问题 | 浏览器打开确认是 JSON |
| 上传 403 | RAM 策略缺少 PutObject | 检查 Resource 是否带斜杠星号 |
