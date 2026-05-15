# Self-OS · MVP 设计文档

**日期**：2026-05-15
**作者**：chen + Claude
**状态**：设计已对齐，待写实施计划

---

## 1. 项目定位

Self-OS 是一款 macOS 原生应用，作为个人提升与自动化管理终端。MVP 阶段聚焦三个模块：

- **Focus** — 每日 MIT（Most Important Tasks）清单
- **Glow Up** — 外观习惯打卡（防晒、护肤等用户自定义习惯）
- **Sparks** — 灵感快速捕捉

MVP 阶段数据全部存本地（SwiftData），架构预留云端同步接入点 —— 未来需要与 Android 客户端通过云服务器同步，Mac 始终保留完整数据副本。

## 2. 技术栈

- **语言 / 框架**：Swift 5.9+ / SwiftUI（macOS 14+）
- **持久化**：SwiftData
- **UI 规范**：Apple HIG，`.ultraThinMaterial` 毛玻璃、SF Pro、SF Symbols
- **形态**：完整主窗口 App + 状态栏快捷启动器（`MenuBarExtra(.menu)`）
- **Dock**：`LSUIElement = true`，不在 Dock 显示

## 3. 整体架构

```
SelfOS/
├─ App/
│   ├─ SelfOSApp.swift           // @main, WindowGroup + MenuBarExtra
│   └─ AppEnvironment.swift      // 依赖注入容器
├─ Models/                       // SwiftData @Model
│   ├─ MITTask.swift
│   ├─ Habit.swift
│   ├─ HabitCheckIn.swift
│   └─ Spark.swift
├─ Repositories/                 // Protocol + SwiftData 实现
│   ├─ MITRepository.swift
│   ├─ SwiftDataMITRepository.swift
│   ├─ HabitRepository.swift
│   ├─ SwiftDataHabitRepository.swift
│   ├─ SparkRepository.swift
│   └─ SwiftDataSparkRepository.swift
├─ Features/
│   ├─ Focus/        (FocusView + FocusViewModel)
│   ├─ GlowUp/       (GlowUpView + GlowUpViewModel + HabitSettingsView)
│   └─ Sparks/       (SparksView + SparksViewModel)
├─ Shared/
│   ├─ GlassPanel.swift
│   ├─ SegmentedHeader.swift
│   └─ DesignTokens.swift
└─ Resources/
    └─ Assets.xcassets
```

### 分层职责

- **View**：仅展示与用户输入，不直接读写 SwiftData
- **ViewModel**（`@Observable`）：持有 Repository 引用，处理业务逻辑
- **Repository**（protocol）：View 与数据源之间的唯一通道；MVP 实现为 SwiftData，未来加 Remote 实现时 View 零改动
- **Models**：纯 SwiftData `@Model`，预埋云同步元数据字段

## 4. 数据模型

所有模型预埋三个云同步字段：`uuid`（跨端唯一）、`updatedAt`（本地最后修改）、`syncedAt`（上次同步成功；nil = 未同步）。

### 4.1 MITTask

| 字段 | 类型 | 说明 |
|---|---|---|
| `uuid` | `UUID` | 跨端主键 |
| `title` | `String` | 任务内容 |
| `isDone` | `Bool` | 完成状态 |
| `dueDate` | `Date` | 归属日期（归一化到 00:00） |
| `order` | `Int` | 同日排序 |
| `createdAt` | `Date` | 创建时间 |
| `updatedAt` | `Date` | 最后修改 |
| `syncedAt` | `Date?` | 同步时间戳 |

**语义**：每日独立清单，每条 MIT 绑定具体 `dueDate`。今日清单只显示当日任务；未完成任务不自动滚动（需手动重建或未来添加"转到今日"操作）。

### 4.2 Habit

| 字段 | 类型 | 说明 |
|---|---|---|
| `uuid` | `UUID` | 主键 |
| `name` | `String` | 习惯名（"防晒"、"护肤"） |
| `iconSystemName` | `String` | SF Symbols 名 |
| `order` | `Int` | 列表排序 |
| `isArchived` | `Bool` | 软删除，保留历史打卡 |
| `createdAt` / `updatedAt` / `syncedAt` | | 同步元数据 |

### 4.3 HabitCheckIn

| 字段 | 类型 | 说明 |
|---|---|---|
| `uuid` | `UUID` | 主键 |
| `habitUUID` | `UUID` | 外键关联 Habit.uuid |
| `date` | `Date` | 打卡日期（归一化到 00:00） |
| `isDone` | `Bool` | 当日完成态 |
| `updatedAt` / `syncedAt` | | 同步元数据 |

**唯一性**：`(habitUUID, date)` 应当唯一（Repository 层保证）。

### 4.4 Spark

| 字段 | 类型 | 说明 |
|---|---|---|
| `uuid` | `UUID` | 主键 |
| `content` | `String` | 文本内容 |
| `createdAt` | `Date` | 记录时间（也用作排序） |
| `updatedAt` / `syncedAt` | | 同步元数据 |

### 4.5 关键决策

1. **日期归一化**：所有"按日"字段存当日 `00:00:00`，统一通过 `Calendar.current.startOfDay(for:)`。
2. **HabitCheckIn 用 `habitUUID` 而非 `@Relationship`**：扁平外键便于跨端同步序列化；Repository 层手动 join。
3. **Habit 软删除**：归档而非物理删除，保留历史打卡数据。

## 5. Repository 协议

```swift
protocol MITRepository {
    func tasks(on date: Date) -> [MITTask]
    func add(title: String, on date: Date) throws
    func toggleDone(_ task: MITTask) throws
    func delete(_ task: MITTask) throws
    func reorder(_ tasks: [MITTask]) throws
}

protocol HabitRepository {
    func activeHabits() -> [Habit]
    func addHabit(name: String, icon: String) throws
    func archive(_ habit: Habit) throws
    func checkIns(on date: Date) -> [HabitCheckIn]
    func toggleCheckIn(habit: Habit, on date: Date) throws
}

protocol SparkRepository {
    func recent(limit: Int) -> [Spark]
    func add(content: String) throws
    func delete(_ spark: Spark) throws
}
```

### 协议约定

- 所有写操作必须在内部更新 `updatedAt = .now`，并将 `syncedAt = nil`
- ViewModel 通过构造器注入 Repository
- 未来 `RemoteXxxRepository` 或装饰器 `SyncingXxxRepository` 实现同协议，View / ViewModel 零改动

## 6. UI 设计

### 6.1 主窗口

- 默认 480 × 640，可调整 420×560 ~ 600×800
- `.hiddenTitleBar` + `.fullSizeContentView`
- 根视图 `.ultraThinMaterial` 背景 + 顶部轻渐变高光
- 窗口自然圆角；内层卡片 16pt 圆角
- 关闭按钮：隐藏窗口而非退出 App（监听 `NSWindow.willCloseNotification`）

### 6.2 布局

```
┌─────────────────────────────────────┐
│  Self-OS                  2026/5/15 │  Header
│  ┌───────────────────────────────┐  │
│  │  Focus │  Glow Up │  Sparks   │  │  SegmentedHeader
│  └───────────────────────────────┘  │
│  ┌───────────────────────────────┐  │
│  │     当前 tab 内容（GlassPanel）│  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
```

### 6.3 共享组件

- **`GlassPanel`**：`.ultraThinMaterial` + 16pt 圆角 + 0.5pt 8% 白边 + 阴影
- **`SegmentedHeader`**：自绘三选一，选中态为玻璃胶囊；切换用 `.spring(response: 0.35, dampingFraction: 0.8)`
- **`DesignTokens`**：颜色 / 字号 / 圆角 / 间距常量集中管理

### 6.4 各模块 UI

**Focus**：顶部"今日 N 项 / 已完成 M 项" → 中部 `LazyVStack` 任务列表（自绘圆形复选框 + 完成态删除线 + hover 删除按钮）→ 底部内联输入框（⏎ 添加）。

**Glow Up**：顶部当日打卡进度 → 习惯列表（图标 + 名称 + 大号 Toggle）→ 右上设置图标弹 sheet 管理习惯（增删改、改图标、排序）。

**Sparks**：顶部多行输入框（`TextEditor`，3 行高，⌘⏎ 保存）→ 下方最近 20 条卡片（内容截断 + 相对时间 + hover 删除）。

### 6.5 MenuBarExtra

```swift
MenuBarExtra("Self-OS", systemImage: "sparkle") {
    Button("打开 Self-OS") { showMainWindow() }
    Divider()
    Button("退出") { NSApp.terminate(nil) }
}
.menuBarExtraStyle(.menu)
```

## 7. MVP 范围

### 本轮交付

- 项目骨架（Xcode 工程、目录结构、`Info.plist`/`LSUIElement`）
- 主窗口 + MenuBar 启动器
- 三个模块的核心交互：添加、勾选 / 切换、删除
- SwiftData 持久化 + Repository 抽象层
- `.ultraThinMaterial` 玻璃 UI + DesignTokens
- Habit 管理 sheet（增删改、改图标）

### 明确不做（YAGNI）

- 任务 / 灵感的编辑（仅删除重建）
- 拖拽排序（用 `createdAt` 或 `order` 默认排序）
- 历史日期回顾、连续打卡天数 / 完成率统计
- 多语言、主题切换
- 任何云端 / 同步实现（仅在 schema 上预埋字段）
- 单元测试 / UI 测试（依赖 Repository 抽象，未来补）

## 8. 后续云端接入路径（非本轮）

1. 新增 `Sync/SyncEngine.swift`，订阅 Repository 写操作
2. 新增 `Remote*Repository` 或装饰器 `SyncingXxxRepository`
3. 通过 `AppEnvironment` 切换注入实现
4. View / ViewModel 零改动

## 9. 风险与待定

- **Xcode 项目文件生成**：`.xcodeproj` 是二进制 plist，由 Claude 直接生成有风险。实施计划中会优先尝试 `xcodegen` 或要求用户在 Xcode 中手动创建项目骨架，Claude 仅生成 Swift 源码。
- **关闭主窗口的"隐藏而非退出"**：SwiftUI `WindowGroup` 原生不支持，需要 `NSApp.setActivationPolicy(.accessory)` + 监听 `NSWindow` 通知，实施计划中详细列方案。
