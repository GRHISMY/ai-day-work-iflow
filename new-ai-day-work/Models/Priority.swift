//
//  Priority.swift
//  new-ai-day-work
//
//  Created by Claude on 2025/8/14.
//

import Foundation

enum Priority: String, CaseIterable {
    case high = "高"
    case medium = "中"
    case low = "低"
    
    var displayName: String {
        return self.rawValue
    }
    
    var color: String {
        switch self {
        case .high:
            return "#FF5252"  // 红色
        case .medium:
            return "#FFD740"  // 黄色
        case .low:
            return "#69F0AE"  // 绿色
        }
    }
}