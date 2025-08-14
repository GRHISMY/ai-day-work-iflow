//
//  new_ai_day_workApp.swift
//  new-ai-day-work
//
//  Created by 慧誉 on 2025/8/14.
//

import SwiftUI

@main
struct new_ai_day_workApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
