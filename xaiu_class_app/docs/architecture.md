# 架构说明（v0.1）

## 1. 分层与依赖方向

    界面（features/）
       │  只读 provider、发事件
       ▼
    状态（providers/）        Riverpod Notifier / Provider
       │  编排：调用领域函数与仓储
       ├──────────────┐
       ▼              ▼
    领域（xaiu_core）   数据（data/local）
       │              │
       └── 纯 Dart ────┘  SharedPreferences

规则：

- 依赖只能向下。`xaiu_core` 不允许出现 `package:flutter`。
- 界面层不出现 `if (week > totalWeeks)` 这类判断，统一走 `SemesterClock`。
- 数据层只负责「存/取」，不负责「算」。

## 2. 一次「看课表」的数据流

1. `main()` 读取 SharedPreferences，覆盖 `sharedPreferencesProvider`。
2. `semesterProvider` 读学期；`coursesProvider` 读全部课程。
3. `activeCoursesProvider` 按 `semesterId` 过滤。
4. `weekBlocksProvider(week)` 对每天调用 `layoutDay()`，得到带列号的 `CourseBlock`。
5. `TimetableGrid` 用 `leftFactor / widthFactor` 乘像素宽度，只做渲染。

## 3. 关键设计取舍

| 问题 | 选择 | 原因 |
| --- | --- | --- |
| 周次怎么算 | 学期第一周周一 + 7 天 | 教务的「第几周」只有相对含义，必须锚定日期 |
| 冲突课程怎么画 | 领域层给出 colIndex/colCount | 布局是业务规则，不是 UI 细节；单测可覆盖 |
| 单双周存什么 | 直接存具体周次集合，另存展示标记 | 判定用集合最可靠，标记只影响文案 |
| 作息表 | 数据化 + 版本字段 | 学校会改作息（2025 年确实改过） |
| 存储 | v0.1 用 SharedPreferences 存 JSON | 课程量小；接口隔离，后续换 Drift 成本低 |
| 时间 | 所有推算函数显式接收 now | 可测试；避免「今天」在测试里漂移 |

## 4. 扩展点

| 要加的功能 | 改哪里 | 不用改哪里 |
| --- | --- | --- |
| 正方登录与课表抓取 | 新增 `data/sources/zf/`，实现 `EduRepository`；课程写入 `coursesProvider` | 界面、布局、时钟 |
| 文件导入 | 新增 `data/sources/file/` 解析器，产出 `List<Course>` | 同上 |
| 换成 Drift | 重写 `prefs_*_repository.dart` 两个实现 | Provider 与界面 |
| 桌面小组件 | 读 `todayCoursesProvider`，导出 JSON 给原生 | 领域层 |
| 上课提醒 | 监听课表变化重排通知 | 领域层 |

## 5. 测试策略

- 领域层：周次解析、节次解析、重叠布局、学期时钟、序列化、指纹、作息切换，共 7 个测试文件。
- 界面层：v0.1 依赖 `flutter analyze` 与手工验收，另有 3 个 widget 冒烟测试（引导页、课表渲染、下一节课），覆盖「prefs → provider → 组件」整条链路。
- 数据层：序列化往返已在领域层覆盖；仓储只做 JSON 编解码透传。

## 6. 为什么没有用 freezed / go_router / drift

- v0.1 只有 6 个页面，`Navigator` + 有状态 Shell 够用，引入路由框架反而增加心智负担。
- 实体手写 `copyWith` / `toJson` 约 100 行，换来零代码生成、零构建步骤。
- SharedPreferences 存 JSON 在这个数据量下完全够用；等 v0.2 接入教务（课程条目变多、需要查询）再上 Drift。

原则：**先让依赖数量与问题规模匹配，再谈扩展性。**
