# 西外课表 · XAIU Class

为西安外事学院学生做的移动端课表，Flutter 实现，本地优先、非官方。

> 非官方应用，与西安外事学院无隶属关系；课表、作息与校历请以教务系统为准。

## 仓库内容

| 目录 | 说明 |
| --- | --- |
| [xaiu_class_app/](xaiu_class_app/) | 应用工程：纯 Dart 领域层 + Flutter 应用，含单测与构建说明 |
| [docs/](docs/) | 可行性分析报告、开发文档 |
| [frontend-design/](frontend-design/) | 界面概念稿（HTML 原型 + 渲染图） |

## 界面

| 今日 | 课表 |
| --- | --- |
| ![今日](frontend-design/output/01-today.png) | ![课表](frontend-design/output/02-timetable.png) |

| 添加课程 | 课程详情 |
| --- | --- |
| ![添加](frontend-design/output/03-add-course.png) | ![详情](frontend-design/output/04-course-detail.png) |

## 功能（v0.5.0）

- 今日：下一节课 Hero 卡、带状态点的时间轴、当日结束提示
- 课表：7×10 网格、周次切换、冲突课程并排、今天高亮、冬夏作息自动切换
- 详情：时间块、四格信息、来源标签；手动课程可删除
- 录入：手动添加（全学期/单周/双周/自定义周次）
- 教务导入：内置 WebView 打开教务 → 自己登录 → 「识别导课」（先调课表 JSON，失败再解析 HTML），预览后覆盖/追加，导入前自动备份
- 我的：学期设置、作息锁定、主题、清除示例课程、清空数据
- 网络：教务域名解析失败时自动走公共 DNS 兜底（HTTPS 校验证书不变）
- 动效：Tab 交叉淡入、路由右滑淡入、课表换周滑动
- 更新：启动时检查 GitHub Release，可在应用内下载新版本并唤起安装器

## 架构要点

- `packages/xaiu_core/`：纯 Dart 领域层，不依赖 Flutter，可 `dart test`
- 周次、节次、重叠布局、学期时钟全在领域层，界面只做渲染
- 存储抽象为 Repository 接口，当前用 SharedPreferences，可换 Drift

## 快速开始

    cd xaiu_class_app/app
    flutter pub get
    flutter run

构建安装包：

    flutter build apk --release --split-per-abi

> Android 工具链需要 JDK 17+；国内网络建议设置
> `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`、
> `PUB_HOSTED_URL=https://pub.flutter-io.cn`。

## 隐私

没有服务器。学号密码只在登录时使用，不保存、不上传；课表存在本机，
「我的 → 清空全部数据」可随时删除。

## 许可

个人学习项目，代码可参考；学校名称与标识归学校所有。
## 发版

    powershell -ExecutionPolicy Bypass -File scripts/release.ps1 -Version 0.4.0 -Notes "更新说明"

脚本会：构建三个 ABI 的 APK → 清空 dist 只保留当前版本 → 创建 GitHub Release 并上传 → 只保留最近 2 个 Release。
需要 Windows 凭据管理器里已有 GitHub 令牌（执行过一次 git push 即可）。
