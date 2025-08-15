//
//  new_ai_day_workApp.swift
//  new-ai-day-work
//
//  Created by 慧誉 on 2025/8/14.
//

import SwiftUI
import CoreData

@main
struct new_ai_day_workApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var statusItemController = StatusItemController()
    @State private var isCoreDataReady = false

    var body: some Scene {
        WindowGroup {
            if isCoreDataReady {
                ContentView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                    .onAppear {
                        // 设置窗口默认尺寸，使高度大于宽度
                        if let window = NSApp.mainWindow ?? NSApp.keyWindow {
                            let frame = NSRect(x: window.frame.origin.x, 
                                             y: window.frame.origin.y, 
                                             width: 350, 
                                             height: 550)
                            window.setFrame(frame, display: true, animate: true)
                        }
                    }
            } else {
                ProgressView("正在初始化数据...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear {
                        // 检查CoreData是否准备就绪
                        checkCoreDataReadiness()
                    }
            }
        }
        .commands {
            CommandGroup(after: .windowSize) {
                Button("窗口置顶") {
                    toggleAlwaysOnTop()
                }
                .keyboardShortcut("t", modifiers: [.command, .shift])
            }
        }
        .onChange(of: ScenePhase.active) { _ in
            // 应用启动时创建状态栏图标
        }
    }
    
    private func checkCoreDataReadiness() {
        // 检查CoreData存储是否已加载
        if PersistenceController.isStoreLoaded {
            isCoreDataReady = true
        } else {
            // 等待存储加载完成
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                checkCoreDataReadiness()
            }
        }
    }
    
    private func toggleAlwaysOnTop() {
        guard let window = NSApp.mainWindow ?? NSApp.keyWindow else { return }
        let isCurrentlyOnTop = window.level == .floating
        window.level = isCurrentlyOnTop ? .normal : .floating
    }
}

// MARK: - Status Item Controller
class StatusItemController: NSObject, ObservableObject {
    private var statusItem: NSStatusItem?
    private var menu: NSMenu?
    
    override init() {
        super.init()
        // 延迟创建状态栏图标，确保CoreData已初始化
        DispatchQueue.main.async {
            self.createStatusItem()
        }
    }
    
    private func createStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        
        if let button = statusItem?.button {
            button.title = "✅"
            button.action = #selector(statusBarButtonClicked)
            button.target = self
        }
    }
    
    @objc private func statusBarButtonClicked() {
        constructMenu()
        statusItem?.menu?.delegate = self
        statusItem?.button?.performClick(nil)
    }
    
    private func constructMenu() {
        let menu = NSMenu()
        
        // 进度条
        let progressItem = NSMenuItem(title: "进度: 0%", action: nil, keyEquivalent: "")
        menu.addItem(progressItem)
        
        // 分隔符
        menu.addItem(NSMenuItem.separator())
        
        // 快速添加任务
        let addItem = NSMenuItem(title: "快速添加任务", action: #selector(addTaskClicked), keyEquivalent: "")
        addItem.target = self
        menu.addItem(addItem)
        
        // 打开主窗口
        let openItem = NSMenuItem(title: "打开主窗口", action: #selector(openMainWindowClicked), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)
        
        // 分隔符
        menu.addItem(NSMenuItem.separator())
        
        // 退出
        let quitItem = NSMenuItem(title: "退出 iFlow", action: #selector(quitClicked), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem?.menu = menu
        self.menu = menu
    }
    
    @objc private func addTaskClicked() {
        // 快速添加任务功能
        print("Quick add task clicked")
    }
    
    @objc private func openMainWindowClicked() {
        // 打开主窗口功能
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc private func quitClicked() {
        NSApp.terminate(self)
    }
}

// MARK: - NSMenuDelegate
extension StatusItemController: NSMenuDelegate {
    func menuWillOpen(_ menu: NSMenu) {
        // 菜单打开时可以更新进度信息
        print("Status bar menu opened")
    }
}
