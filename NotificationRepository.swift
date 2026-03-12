import Foundation
import SwiftUI

struct AppNotification: Identifiable, Codable {
    let id: UUID
    let title: String
    let message: String
    let timestamp: Date
    var isNew: Bool
    
    init(id: UUID = UUID(), title: String, message: String, timestamp: Date = Date(), isNew: Bool = true) {
        self.id = id
        self.title = title
        self.message = message
        self.timestamp = timestamp
        self.isNew = isNew
    }
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

class NotificationRepository: ObservableObject {
    static let shared = NotificationRepository()
    
    private let notificationsKey = "fmr_persistent_notifications"
    
    @Published var notifications: [AppNotification] = []
    
    private init() {
        loadNotifications()
    }
    
    func saveNotifications() {
        // Handled by API
    }
    
    func loadNotifications() {
        Task {
            do {
                let fetched = try await APIService.shared.getNotifications()
                await MainActor.run {
                    self.notifications = fetched
                }
            } catch {
                print("Failed to fetch notifications: \(error)")
                await MainActor.run {
                    if self.notifications.isEmpty {
                        // Default sample notifications if none exist
                        self.notifications = [
                            AppNotification(title: "New Case Assigned", message: "A new patient case (ID: 2024001) has been assigned to you.", timestamp: Date().addingTimeInterval(-7200)),
                            AppNotification(title: "Plan Approved", message: "Your treatment plan for Raju has been approved by the clinical director.", timestamp: Date().addingTimeInterval(-18000)),
                            AppNotification(title: "Scan Uploaded", message: "Intraoral scans for Ethan Harper have been successfully uploaded.", timestamp: Date().addingTimeInterval(-86400), isNew: false)
                        ]
                    }
                }
            }
        }
    }
    
    func addNotification(title: String, message: String) {
        let newNotification = AppNotification(title: title, message: message)
        objectWillChange.send()
        
        Task {
            do {
                let saved = try await APIService.shared.createNotification(newNotification)
                await MainActor.run {
                    notifications.insert(saved, at: 0)
                }
            } catch {
                print("Failed to save notification: \(error)")
                await MainActor.run {
                    notifications.insert(newNotification, at: 0)
                }
            }
        }
    }
    
    func clearAll() {
        objectWillChange.send()
        notifications.removeAll()
        Task {
            do {
                try await APIService.shared.clearNotifications()
            } catch {
                print("Failed to clear notifications on backend: \(error)")
            }
        }
    }
    
    func markAllAsRead() {
        objectWillChange.send()
        for i in 0..<notifications.count {
            notifications[i].isNew = false
        }
        saveNotifications()
    }
    
    var unreadCount: Int {
        notifications.filter { $0.isNew }.count
    }
}
