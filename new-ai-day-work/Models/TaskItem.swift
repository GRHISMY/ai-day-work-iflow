//
//  TaskItem.swift
//  new-ai-day-work
//
//  Created by Claude on 2025/8/14.
//

import Foundation
import CoreData

@objc(TaskItem)
public class TaskItem: NSManagedObject {
    
}

extension TaskItem {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskItem> {
        return NSFetchRequest<TaskItem>(entityName: "TaskItem")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var taskDescription: String?
    @NSManaged public var priority: String
    @NSManaged public var isCompleted: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var order: Int16
    
}