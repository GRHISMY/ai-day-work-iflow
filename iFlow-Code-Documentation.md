# iFlow 任务管理应用 - 代码文档总结

## 项目概述

iFlow 是一个基于 SwiftUI 和 Core Data 的 macOS 任务管理应用，具有现代化的用户界面和丰富的功能特性。该应用允许用户创建、编辑、删除任务，设置任务优先级，跟踪任务完成状态，并提供了直观的进度可视化展示。

## 核心技术栈

- **SwiftUI**: 用于构建声明式用户界面
- **Core Data**: 用于本地数据持久化存储
- **AppKit**: 用于实现窗口置顶和状态栏功能
- **Combine**: 用于数据绑定和响应式编程

## 项目结构

```
iFlow/
├── ContentView.swift          # 主视图和核心功能实现
├── new_ai_day_workApp.swift   # 应用入口和全局功能
├── Persistence.swift          # Core Data 持久化控制器
├── new_ai_day_work.xcdatamodeld  # Core Data 数据模型
└── Assets.xcassets            # 应用图标和资源文件
```

## 核心组件详解

### 1. 数据模型

#### TaskItem (Core Data Entity)
- `id`: UUID - 任务唯一标识符
- `title`: String - 任务标题
- `taskDescription`: String? - 任务描述（可选）
- `priority`: String - 任务优先级（高/中/低）
- `isCompleted`: Bool - 任务完成状态
- `createdAt`: Date - 任务创建时间
- `order`: Int16 - 任务排序索引

#### Priority 枚举
```swift
enum Priority: String, CaseIterable {
    case high = "高"
    case medium = "中"
    case low = "低"
}
```

### 2. 核心视图组件

#### TaskProgressView - 进度展示视图
显示任务完成进度的可视化组件，根据完成率使用不同颜色：
- 0-30%: 红色
- 31-70%: 黄色
- 71-100%: 绿色

#### TaskRowView - 任务行视图
单个任务的展示和交互组件，包含：
- 拖拽手柄图标
- 完成状态切换复选框
- 任务标题（完成时显示删除线）
- 优先级标签（彩色显示）
- 编辑按钮

#### TaskEditView - 任务编辑视图
任务创建和编辑的模态视图，功能包括：
- 任务标题和描述输入
- 优先级选择（分段控制器）
- 数据验证（标题不能为空）

### 3. 主视图 (ContentView)

主视图整合了所有核心功能：
- 顶部进度条展示整体完成情况
- "添加任务"按钮
- 可拖拽排序的任务列表
- 任务行的编辑功能

#### 关键功能实现

**拖拽排序**:
```swift
List {
    ForEach(tasks) { task in
        TaskRowView(task: task)
    }
    .onMove(perform: moveTasks)
}
```

**任务移动处理**:
```swift
private func moveTasks(from source: IndexSet, to destination: Int) {
    var taskArray = Array(tasks)
    taskArray.move(fromOffsets: source, toOffset: destination)
    
    // 更新所有任务的order属性
    for (index, task) in taskArray.enumerated() {
        task.order = Int16(index)
    }
    
    try? viewContext.save()
}
```

### 4. 应用入口 (new_ai_day_workApp)

#### 窗口置顶功能
通过修改 NSWindow 的 level 属性实现：
```swift
private func toggleAlwaysOnTop() {
    guard let window = NSApp.mainWindow ?? NSApp.keyWindow else { return }
    let isCurrentlyOnTop = window.level == .floating
    window.level = isCurrentlyOnTop ? .normal : .floating
}
```

#### 状态栏集成
使用 NSStatusBar 创建系统状态栏图标和菜单：
- 进度信息显示
- 快速添加任务
- 打开主窗口
- 退出应用

## 功能特性

### 1. 任务管理
- ✅ 创建新任务
- ✅ 编辑现有任务
- ✅ 删除任务
- ✅ 标记任务完成/未完成

### 2. 优先级系统
- 高优先级（红色）
- 中优先级（黄色）
- 低优先级（绿色）

### 3. 进度跟踪
- 实时进度计算
- 可视化进度条
- 数字化进度显示

### 4. 用户界面
- 深色模式/浅色模式自动适配
- 直观的拖拽排序
- 响应式布局设计
- 系统原生外观

### 5. 系统集成
- 窗口置顶功能（⌘⇧T）
- 状态栏快速访问
- 键盘快捷键支持

## 数据持久化

使用 Core Data 进行本地数据存储：
- 自动创建 SQLite 数据库
- 对象关系映射 (ORM)
- 数据变更自动保存
- 支持数据迁移

## 用户体验设计

1. **直观的操作流程**
   - 添加、编辑、删除任务操作简单直观
   - 拖拽排序提供自然的交互体验

2. **视觉反馈**
   - 不同优先级使用不同颜色标识
   - 完成任务时显示删除线效果
   - 进度条颜色随完成率变化

3. **便捷功能**
   - 状态栏快速访问
   - 窗口置顶便于多任务处理
   - 键盘快捷键提升操作效率

## 代码质量保证

1. **错误处理**
   - Core Data 操作异常捕获
   - 优雅的错误信息输出

2. **性能优化**
   - 合理使用 SwiftUI 状态管理
   - 避免不必要的视图重绘
   - 列表懒加载显示

3. **代码结构**
   - 清晰的模块划分
   - 统一的命名规范
   - 详细的代码注释

## 编译与部署

项目可直接在 Xcode 中编译运行，支持 macOS 12.1 及以上版本。应用使用沙盒机制确保系统安全，具有良好的稳定性和性能表现。

## 未来扩展建议

1. **云同步功能** - 集成 iCloud 或其他云服务
2. **任务分类** - 支持项目和标签管理
3. **提醒功能** - 集成系统通知
4. **数据分析** - 提供任务完成统计图表
5. **导入导出** - 支持数据备份和迁移

---
*文档版本: 1.0*
*最后更新: 2025年8月14日*