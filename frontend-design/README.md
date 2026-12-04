# 西外课表 · 前端页面概念图

基于现有「西外课表 / XAIU Class」项目的产品语境与配色，重新绘制的 **4 个移动端页面 + 1 张设计总览图**。

> 这些是 HTML/CSS 绘制的概念稿，不是 Flutter 应用的真实运行截图。页面中的课程、日期和教室均为演示数据；「非官方应用」的定位、示例课程与本地存储提示保留自项目原有设定。

![四屏总览](output/00-overview.png)

## 图片清单

| 文件 | 尺寸 | 页面说明 |
| --- | --- | --- |
| [00-overview.png](output/00-overview.png) | 3600 × 2250 | 四屏设计总览，适合汇报/展示 |
| [01-today.png](output/01-today.png) | 1170 × 2532 | 今日：下一节课主卡 + 今日课程时间线 |
| [02-timetable.png](output/02-timetable.png) | 1170 × 2532 | 周课表：7 天 × 10 节网格、当前日高亮 |
| [03-add-course.png](output/03-add-course.png) | 1170 × 2532 | 添加课程：基本信息、星期/节次、周次选择 |
| [04-course-detail.png](output/04-course-detail.png) | 1170 × 2532 | 课程详情：底部抽屉、时间与来源信息 |

单屏图片以 390 × 844 的逻辑尺寸设计，按 3 倍分辨率导出。

## 设计说明

- **视觉方向**：轻量、安静、以信息为先。主色使用项目既有的蓝色 #1F6FEB，搭配低饱和课程色板，避免把课表做成高噪音的「彩色格子」。
- **今日页**：用一张深蓝渐变主卡回答「下一节课是什么」，下方时间线区分已结束 / 下一节 / 单周课程，并保留「查看周课表」入口。
- **周课表**：7 天 × 10 节固定网格，当前教学日浅蓝高亮；课程块以浅底深字呈现，兼顾大屏小字与 12 色课程区分。
- **添加课程**：把「星期、节次、周次」拆成三段可扫读的表单；周次用 16 格进度条表达，当前第 14 周单独标记。
- **课程详情**：底部抽屉保留上下文，突出时间、地点、教师、来源；示例课程有明确的数据来源提示。

完整设计变量可直接查看 [styles/base.css](styles/base.css) 与各页面内的局部样式。

## 目录结构

    frontend-design/
    ├── overview.html               # 总览展示页（2400 × 1500）
    ├── screens/
    │   ├── today.html              # 今日
    │   ├── timetable.html          # 周课表
    │   ├── add-course.html         # 添加课程
    │   └── course-detail.html      # 课程详情
    ├── styles/
    │   └── base.css                # 共享设计变量、状态栏、底部导航
    ├── output/                     # 导出的 PNG
    ├── render.ps1                  # 一键重新渲染（Chrome 无头模式）
    └── README.md

## 重新渲染

需要本机安装 Google Chrome 或 Microsoft Edge，不需要 Node.js。

    powershell -ExecutionPolicy Bypass -File .\render.ps1

默认导出 3 倍单屏图与 1.5 倍总览图；也可以手动指定：

    powershell -ExecutionPolicy Bypass -File .\render.ps1 -ScreenScale 2 -BoardScale 1

## 使用边界

- 本项目为非官方课表工具概念，与西安外事学院无隶属关系。
- 页面中的「2026–2027 学年」「第 14 周」「12 月 7 日」等是按同一场景对齐的演示数据。
- 可自由用于本项目的设计讨论与汇报；正式应用请以教务系统数据和实际品牌规范为准。
