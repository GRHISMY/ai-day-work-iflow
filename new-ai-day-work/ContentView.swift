//
//  ContentView.swift
//  new-ai-day-work
//
//  Created by 慧誉 on 2025/8/14.
//

import SwiftUI
import CoreData

// MARK: - Priority Enum
enum Priority: String, CaseIterable {
    case high = "高"
    case medium = "中"
    case low = "低"
    
    var displayName: String {
        return self.rawValue
    }
    
    var color: Color {
        switch self {
        case .high:
            return Color(red: 255/255, green: 82/255, blue: 82/255)  // 红色
        case .medium:
            return Color(red: 255/255, green: 215/255, blue: 64/255)  // 黄色
        case .low:
            return Color(red: 105/255, green: 240/255, blue: 174/255)  // 绿色
        }
    }
}

// MARK: - 科技风格扩展
extension View {
    /// 应用科技风格的背景渐变
    func techStyleBackground() -> some View {
        self.background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.1),  // 深黑灰色
                    Color(red: 0.15, green: 0.15, blue: 0.15), // 中等灰
                    Color(red: 0.2, green: 0.2, blue: 0.2)   // 浅灰
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    /// 应用科技风格的边框
    func techStyleBorder() -> some View {
        self.overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.gray.opacity(0.5),
                            Color.gray.opacity(0.3),
                            Color.gray.opacity(0.5)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
    
    /// 应用科技风格的按钮样式
    func techStyleButton() -> some View {
        self
            .foregroundColor(.white)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.3, green: 0.3, blue: 0.3),
                        Color(red: 0.2, green: 0.2, blue: 0.2)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(6)
    }
}

// MARK: - TaskProgressView
struct TaskProgressView: View {
    let progress: Double
    let completed: Int
    let total: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("进度:")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Text("\(Int(progress * 100))% (\(completed)/\(total))")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景进度条
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.black.opacity(0.3))
                        .frame(height: 8)
                    
                    // 进度条
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressColorTechStyle)
                        .frame(width: CGFloat(progress) * geometry.size.width, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .techStyleBackground()
        .cornerRadius(8)
        .techStyleBorder()
    }
    
    private var progressColor: Color {
        switch progress {
        case 0..<0.31:
            return Color(red: 255/255, green: 82/255, blue: 82/255)  // 红色
        case 0.31..<0.71:
            return Color(red: 255/255, green: 215/255, blue: 64/255)  // 黄色
        default:
            return Color(red: 105/255, green: 240/255, blue: 174/255)  // 绿色
        }
    }
    
    private var progressColorTechStyle: Color {
        switch progress {
        case 0..<0.31:
            return Color(red: 0.8, green: 0.2, blue: 0.2)  // 深红色
        case 0.31..<0.71:
            return Color(red: 0.8, green: 0.7, blue: 0.1)  // 深黄色
        default:
            return Color(red: 0.2, green: 0.7, blue: 0.4)  // 深绿色
        }
    }
}

// MARK: - TaskEditView
struct TaskEditView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var description = ""
    @State private var priority = Priority.medium
    
    var task: TaskItem?
    var onSave: (() -> Void)?
    
    init(task: TaskItem?, onSave: (() -> Void)?) {
        self.task = task
        self.onSave = onSave
        
        if let task = task {
            _title = State(initialValue: task.title ?? "")
            _description = State(initialValue: task.taskDescription ?? "")
            _priority = State(initialValue: Priority(rawValue: task.priority ?? "中") ?? .medium)
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("任务信息").foregroundColor(.white)) {
                    TextField("任务标题", text: $title)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(4)
                    TextEditor(text: $description)
                        .frame(height: 120)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                        )
                        .padding(4)
                }
                
                Section(header: Text("优先级").foregroundColor(.white)) {
                    Picker("优先级", selection: $priority) {
                        ForEach(Priority.allCases, id: \.self) { priority in
                            HStack {
                                Circle()
                                    .fill(priority.color)
                                    .frame(width: 10, height: 10)
                                Text(priority.displayName)
                                    .foregroundColor(.white)
                            }
                            .tag(priority)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(4)
                }
            }
            .navigationTitle(task == nil ? "添加任务" : "编辑任务")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .techStyleButton()
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveTask()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .techStyleButton()
                }
            }
            .frame(minWidth: 350, minHeight: 500)  // 调整为竖向长边
            .techStyleBackground()
        }
    }
    
    private func saveTask() {
        withAnimation {
            if let existingTask = task {
                // 更新现有任务
                existingTask.title = title
                existingTask.taskDescription = description.isEmpty ? nil : description
                existingTask.priority = priority.rawValue
            } else {
                // 创建新任务
                let newTask = TaskItem(context: viewContext)
                newTask.id = UUID()
                newTask.title = title
                newTask.taskDescription = description.isEmpty ? nil : description
                newTask.priority = priority.rawValue
                newTask.isCompleted = false
                newTask.createdAt = Date().timeIntervalSince1970
                newTask.order = 0  // 简化处理，实际应用中需要正确设置顺序
            }
            
            do {
                try viewContext.save()
                onSave?()
                presentationMode.wrappedValue.dismiss()
            } catch {
                print("Error saving task: \(error)")
            }
        }
    }
}

// MARK: - TaskRowView
struct TaskRowView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var task: TaskItem
    var isDragged: Bool = false
    var onDragStart: (() -> Void)? = nil
    
    @State private var isHovered = false
    
    var onEdit: () -> Void = {}
    
    var body: some View {
        HStack {
            // 拖拽图标
            Image(systemName: "line.3.horizontal")
                .foregroundColor(isHovered ? .white : .gray)
                .padding(.trailing, 8)
                .opacity(isDragged ? 1.0 : (isHovered ? 1.0 : 0.7))
                .onDrag {
                    onDragStart?()
                    return NSItemProvider(object: NSString(string: task.id?.uuidString ?? ""))
                }
            
            // 完成状态复选框
            Button(action: {
                task.isCompleted = !task.isCompleted
                saveContext()
            }) {
                Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                    .foregroundColor(task.isCompleted ? .green : (isHovered ? .white : .gray))
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(PlainButtonStyle())
            
            // 任务标题
            Text(task.title ?? "未命名任务")
                .strikethrough(task.isCompleted)
                .foregroundColor(task.isCompleted ? .gray : (isHovered ? .white : .white))
            
            Spacer()
            
            // 优先级标签
            if let priorityEnum = Priority(rawValue: task.priority ?? "中") {
                HStack {
                    Circle()
                        .fill(priorityEnum.color)
                        .frame(width: 8, height: 8)
                    Text(priorityEnum.displayName)
                        .font(.caption)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(priorityEnum.color.opacity(isHovered ? 0.5 : 0.3))
                .foregroundColor(.white)
                .cornerRadius(4)
            }
            
            // 编辑按钮
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundColor(isHovered ? .white : .gray)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(isDragged ? Color.clear : (isHovered ? Color.black.opacity(0.3) : Color.black.opacity(0.2)))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isHovered ? Color.gray.opacity(0.6) : Color.gray.opacity(0.3), lineWidth: 1)
        )
        .opacity(isDragged ? 0.0 : 1.0)  // 被拖拽时在列表中消失
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isHovered)
    }
    
    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
}

// MARK: - ContentView
struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \TaskItem.createdAt, ascending: false)],
        animation: .default)
    private var tasks: FetchedResults<TaskItem>
    
    @State private var isEditingTask = false
    @State private var taskToEdit: TaskItem?
    @State private var draggedTask: TaskItem?
    
    var body: some View {
        VStack(spacing: 0) {
            // 顶部进度条
            TaskProgressView(
                progress: completionProgress,
                completed: completedTasksCount,
                total: tasks.count
            )
            .padding()
            
            // 添加任务按钮
            HStack {
                Button(action: {
                    taskToEdit = nil
                    isEditingTask = true
                }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("添加任务")
                    }
                }
                .techStyleButton()
                .onHover { hovering in
                    if hovering {
                        // 悬停时的视觉反馈可以在这里添加
                    }
                }
                .sheet(isPresented: $isEditingTask) {
                    TaskEditView(task: taskToEdit) {
                        // 保存后的回调
                    }
                    .environment(\.managedObjectContext, viewContext)
                }
                
                Spacer()
            }
            .padding(.horizontal)
            .padding(.bottom, 10)
            
            // 任务列表
            List {
                ForEach(tasks.sorted { $0.order < $1.order }, id: \.id) { task in
                    TaskRowView(
                        task: task,
                        isDragged: task.id == draggedTask?.id,
                        onDragStart: {
                            draggedTask = task
                        },
                        onEdit: {
                            taskToEdit = task
                            isEditingTask = true
                        }
                    )
                }
                .onMove(perform: moveTasks)
            }
            .onDrop(of: [.text], delegate: ListDropDelegate(moveTasks: moveTasks, draggedTask: $draggedTask))
            .listStyle(PlainListStyle())
            .background(Color.black.opacity(0.1))
            
            // 拖拽时的浮动预览
            if let draggedTask = draggedTask {
                TaskRowView(task: draggedTask, isDragged: true)
                    .opacity(0.8)
                    .zIndex(1)
                    .padding(.horizontal)
                    .padding(.vertical, 4)
            }
        }
        .frame(minWidth: 400, minHeight: 300)
        .techStyleBackground()
        .navigationTitle("iFlow")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    taskToEdit = nil
                    isEditingTask = true
                }) {
                    Label("添加任务", systemImage: "plus")
                }
                .techStyleButton()
            }
        }
    }
    
    private var completionProgress: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(completedTasksCount) / Double(tasks.count)
    }
    
    private var completedTasksCount: Int {
        tasks.filter { $0.isCompleted }.count
    }
    
    private func deleteTasks(offsets: IndexSet) {
        withAnimation {
            offsets.map { tasks[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting tasks: \(error)")
            }
        }
    }
    
    private func moveTasks(from source: IndexSet, to destination: Int) {
        // 确保在主线程中执行
        DispatchQueue.main.async {
            // 创建任务数组副本
            var taskArray = self.tasks.sorted { $0.order < $1.order }
            
            // 移动任务
            taskArray.move(fromOffsets: source, toOffset: destination)
            
            // 更新所有任务的order属性
            for (index, task) in taskArray.enumerated() {
                task.order = Int16(index)
            }
            
            // 保存更改
            do {
                try self.viewContext.save()
            } catch {
                print("Error moving tasks: \(error)")
            }
        }
    }
}

// MARK: - ListDropDelegate
struct ListDropDelegate: DropDelegate {
    let moveTasks: (IndexSet, Int) -> Void
    @Binding var draggedTask: TaskItem?
    
    func performDrop(info: DropInfo) -> Bool {
        // 拖拽结束时清除draggedTask状态
        DispatchQueue.main.async {
            self.draggedTask = nil
        }
        return true
    }
    
    func dropEntered(info: DropInfo) {
        // 拖拽进入时可以添加视觉反馈
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
}

// MARK: - Preview Provider
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}