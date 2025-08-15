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
                Spacer()
                Text("\(Int(progress * 100))% (\(completed)/\(total))")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景进度条
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(NSColor.controlBackgroundColor))
                        .frame(height: 8)
                    
                    // 进度条
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressColor)
                        .frame(width: CGFloat(progress) * geometry.size.width, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(NSColor.separatorColor), lineWidth: 0.5)
        )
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
                Section(header: Text("任务信息")) {
                    TextField("任务标题", text: $title)
                    TextEditor(text: $description)
                        .frame(height: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color(NSColor.separatorColor), lineWidth: 0.5)
                        )
                }
                
                Section(header: Text("优先级")) {
                    Picker("优先级", selection: $priority) {
                        ForEach(Priority.allCases, id: \.self) { priority in
                            HStack {
                                Circle()
                                    .fill(priority.color)
                                    .frame(width: 10, height: 10)
                                Text(priority.displayName)
                            }
                            .tag(priority)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
            }
            .navigationTitle(task == nil ? "添加任务" : "编辑任务")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveTask()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .frame(minWidth: 400, minHeight: 300)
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
    
    var onEdit: () -> Void = {}
    
    var body: some View {
        HStack {
            // 拖拽图标
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.secondary)
                .padding(.trailing, 8)
                .opacity(0.5)
                .onDrag {
                    NSItemProvider(object: NSString(string: task.id?.uuidString ?? ""))
                }
            
            // 完成状态复选框
            Button(action: {
                task.isCompleted = !task.isCompleted
                saveContext()
            }) {
                Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                    .foregroundColor(task.isCompleted ? .green : .primary)
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(PlainButtonStyle())
            
            // 任务标题
            Text(task.title ?? "未命名任务")
                .strikethrough(task.isCompleted)
                .foregroundColor(task.isCompleted ? .secondary : .primary)
            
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
                .background(priorityEnum.color.opacity(0.2))
                .foregroundColor(priorityEnum.color)
                .cornerRadius(4)
            }
            
            // 编辑按钮
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(NSColor.separatorColor), lineWidth: 0.5)
        )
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
                    TaskRowView(task: task, onEdit: {
                        taskToEdit = task
                        isEditingTask = true
                    })
                }
                .onMove(perform: moveTasks)
            }
            .onDrop(of: [.text], delegate: ListDropDelegate(moveTasks: moveTasks))
            .listStyle(PlainListStyle())
        }
        .frame(minWidth: 400, minHeight: 300)
        .navigationTitle("iFlow")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    taskToEdit = nil
                    isEditingTask = true
                }) {
                    Label("添加任务", systemImage: "plus")
                }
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
    
    func performDrop(info: DropInfo) -> Bool {
        return true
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