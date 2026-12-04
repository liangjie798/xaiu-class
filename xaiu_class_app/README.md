# 西外课表 v0.1（Android 优先）

> 非官方应用。所有数据只存在本机，没有服务器。

一个为西安外事学院学生做的课表工具。v0.1 先把「看得见的课表」这件事做扎实：
周课表、今日课程、下一节课、手动录入、冬夏作息切换。教务抓取放在 v0.2。

## 这一版有什么

| 能力 | 说明 |
| --- | --- |
| 今日 | 日期、教学周、下一节课倒计时、今日课程时间轴 |
| 周课表 | 7 列 × 10—12 节网格，左右切换周次，冲突课程自动并排 |
| 课程详情 | 教师、教室、节次时间、周次、数据来源；手动课程可删除 |
| 手动录入 | 全学期 / 单周 / 双周 / 自定义周次（支持 1-8,10-16） |
| 作息 | 内置冬季（10 节）、夏季（1—4 节已确认）两套；按日期自动切换，可手动锁定 |
| 学期 | 自行设定第 1 教学周周一与总周数，所有周次据此推导 |
| 外观 | 浅色 / 深色 / 跟随系统 |
| 数据 | 示例课程可一键清除，支持清空全部数据并重新引导 |
| 测试 | 领域层 40+ 个单元测试，不依赖 Flutter |

## 还没做（按开发文档的节奏）

| 版本 | 内容 |
| --- | --- |
| v0.2 | ~~正方 V9 登录与课表抓取~~ 已实现（见「教务导入」）；变更检测待做 |
| v0.3 | 桌面小组件、上课提醒、导出图片/ICS |
| v1.0 | 考试安排、成绩与绩点、文件导入兜底 |

> 为什么 v0.1 不直接做登录？因为登录链路（是否强制 CAS、有无验证码、字段名）
> 必须实测确认，先做 UI 与领域层可以让后续接入只改数据层，不动界面。

## 目录结构

    xaiu_class_app/
    ├── app/                          Flutter 应用（Android 优先，代码双端通用）
    │   ├── lib/
    │   │   ├── main.dart             入口：初始化 SharedPreferences 后注入 ProviderScope
    │   │   ├── app.dart              MaterialApp + 首启闸门 RootGate
    │   │   ├── core/                 主题、通用组件、日期文案
    │   │   ├── data/                 本地存储实现、示例数据
    │   │   ├── providers/            Riverpod：基础设施、设置、学期、课程、课表派生
    │   │   └── features/             按页面切分：今日、课表、详情、手动添加、设置、引导
    │   └── test/                     （界面测试预留）
    └── packages/xaiu_core/           纯 Dart 领域层
        ├── lib/src/model/            课程、学期、作息、课块
        ├── lib/src/parser/           周次 / 节次解析
        ├── lib/src/layout/           重叠课程布局
        ├── lib/src/clock/            学期时钟（第几周、下一节课）
        └── test/                     单元测试

## 架构约定（不是口号，是依赖方向）

1. **领域层不依赖 Flutter**。`xaiu_core` 只 import Dart 核心库，因此能脱离模拟器跑单测。
2. **界面不做业务判断**。课表怎么排（重叠几列）、今天第几周、下一节课是谁，全部来自 `xaiu_core`。
3. **状态层只做编排**。Provider 负责「读仓储 → 装进 AsyncValue → 通知界面」，不写解析逻辑。
4. **存储可替换**。`CourseRepository` / `SemesterRepository` 是接口，v0.1 用 SharedPreferences，
   以后换 Drift 只需改 `data/local`。
5. **页面按功能切分**，每个页面一个目录，私有小组件留在同目录，不建「大而全」的 widgets 文件夹。

更细的说明见 [docs/architecture.md](docs/architecture.md)。

## 验证结果（本机实测）

| 检查 | 命令 | 结果 |
| --- | --- | --- |
| 领域层单测 | ‵dart test‵（packages/xaiu_core） | **46 passed** |
| 静态分析 | ‵flutter analyze‵（app） | **No issues found** |
| 界面冒烟测试 | ‵flutter test‵（app） | **3 passed**（引导页、课表渲染、下一节课） |
| Android 构建 | flutter build apk --debug / --release | **成功**：debug 148.7 MB，release 分包 15.6–19 MB，见 dist/ |

> Android 工程已生成（AGP 9.3.1 / Gradle 9.5 / compileSdk 36），并预置了腾讯 Gradle 镜像与
> 阿里云 Maven 镜像（‵android/settings.gradle.kts‵、‵android/build.gradle.kts‵、‵gradle-wrapper.properties‵），
> 校园网环境下能少踩很多「下载超时」的坑。构建需要 JDK 17+。

> 说明：Flutter 3.47 起把 Material 拆成独立的 ‵material_ui‵ 包，‵package:flutter/material.dart‵
> 会报 ‵deprecated_member_use‵。本项目保留旧导入以兼容 3.24+，在对应 import 上加了
> 精确的 ‵// ignore‵ 注释并写明原因，因此分析结果仍是 0 issue。

## 运行

需要 Flutter 3.24 以上（本项目在 Flutter 3.50.1 / Dart 3.14 上验证）。
构建 APK 还需要 **JDK 17 或 21** 与 Android SDK（platform 36、build-tools 36），
因为生成的 Android 工程使用 AGP 9.3.1 + Gradle 9.5。

    cd app
    flutter create --platforms=android --org cn.xaiu --project-name xaiu_class .
    flutter pub get
    flutter run

说明：仓库里只提交了跨平台的 Dart 代码与配置，`android/` 平台目录用 `flutter create`
补齐；该命令不会覆盖已有的 `lib/` 与 `pubspec.yaml`。

## 测试

    cd packages/xaiu_core
    dart pub get
    dart test

## 数据与隐私

- 学号、课表、成绩：v0.1 根本没有联网能力，全部落在本机 SharedPreferences。
- 没有第三方统计、广告、崩溃上报 SDK。
- 「我的 → 清空全部数据」会删除课程、学期与偏好，并回到首启引导。

## 已知限制

- 没有接入真实教务数据；示例课程标注为「示例」，不冒充真实课表。
- 夏季作息第 5 节之后的时间学校尚未公布，界面会提示「待更新」，不猜时间。
- 平板/横屏未专门适配，课表支持横向滚动。
- 桌面小组件、通知未实现。

## 安装到手机

    adb install -r dist/xaiu_class-v0.2.0-arm64-v8a-release.apk

也可以把 dist 里的 apk 传到手机（数据线、微信文件传输均可）后点击安装，
首次需允许「安装未知来源应用」。

| 文件 | 适用场景 |
| --- | --- |
| xaiu_class-v0.2.0-arm64-v8a-release.apk | 近几年的安卓手机（首选，17.7 MB） |
| xaiu_class-v0.2.0-armeabi-v7a-release.apk | 老机型 / 32 位（15.6 MB） |
| xaiu_class-v0.2.0-x86_64-release.apk | 模拟器（19 MB） |
| xaiu_class-v0.2.0-debug.apk | 调试用，体积大（148.7 MB） |

> release 包沿用 Flutter 模板的 debug 签名，只适合自测安装；要上架应用商店必须换正式签名。

## 本机 Flutter 环境

命令不在 PATH 里时，CMD 会报「'flutter' 不是内部或外部命令」。当前机器已配置：

| 项 | 值 |
| --- | --- |
| Flutter | %LOCALAPPDATA%\dsh-tools\flutter（3.50.1 / Dart 3.14） |
| JDK | %LOCALAPPDATA%\dsh-tools\jdk21 |
| Android SDK | %LOCALAPPDATA%\dsh-tools\android-sdk |
| 用户 PATH | 已追加 %LOCALAPPDATA%\dsh-tools\flutter\bin |
| FLUTTER_STORAGE_BASE_URL | https://storage.flutter-io.cn（否则引擎构件下载会卡死） |
| PUB_HOSTED_URL | https://pub.flutter-io.cn |

改完 PATH 要**重新打开终端**才生效。不想重开可以临时设置：

    set PATH=%LOCALAPPDATA%\dsh-tools\flutter\bin;%PATH%

或者直接用绝对路径：

    "%LOCALAPPDATA%\dsh-tools\flutter\bin\flutter.bat" pub get

## 教务导入（v0.2 新增）

入口：今日页右上角「+」→ 教务导入。

流程：

1. 输入学号与密码，选择学年学期（默认按当前日期推算）。
2. App 先取登录页的 csrftoken，再取公钥，用 RSA/PKCS#1 v1.5 加密密码后提交。
3. 登录成功后调用课表接口（xnm/xqm/kzlx），解析 kbList。
4. 进入预览页，确认课程数量与字段后，选择「覆盖导入」或「追加导入」。
5. 会话立即销毁，密码不落盘。

可能失败的情况（都会给出中文提示）：

| 情况 | 提示 | 处理建议 |
| --- | --- | --- |
| 学校强制统一身份认证 | 提示 CAS 未支持 | 改用「手动录入」 |
| 需要验证码 | 提示验证码暂不支持 | 浏览器先登录一次再试，或手动录入 |
| 密码错误 / 账号锁定 | 学号或密码不正确 | 核对后重试 |
| 校外网络不通 | 连接超时，可能需要校园网 | 切校园网或等能访问时再试 |

## 本次界面改版要点

| 页面 | 改动 |
| --- | --- |
| 今日 | 下一节课 Hero 卡（渐变、房间/教师、倒计时）、时间轴（时间列 + 连线 + 状态点） |
| 课表 | 周次卡片（本周标记、起止日期）、今天高亮列、课程块左侧色条、空周末提示 |
| 详情 | 底部卡片：课程名首字图标、时间块、四格信息、示例课程标签 |
| 添加 | 三段式：基本信息 / 时间安排（星期胶囊 + 节次 + 时间区间）/ 周次（分段控件 + 圆点） |
| 我的 | 编号小节、行式配置、渐变主按钮 |
