import SwiftUI

struct NotificationsView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var notificationRepo = NotificationRepository.shared
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Top Bar
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                        .frame(width: 44, height: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("Notifications")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                
                Spacer()
                
                if !notificationRepo.notifications.isEmpty {
                    Button {
                        withAnimation {
                            notificationRepo.clearAll()
                        }
                    } label: {
                        Text("Clear All")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.blue)
                    }
                } else {
                    Color.clear.frame(width: 44, height: 44)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            
            if notificationRepo.notifications.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "bell.slash")
                        .font(.system(size: 64))
                        .foregroundColor(.gray.opacity(0.3))
                    Text("No new notifications")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 1) {
                        ForEach(notificationRepo.notifications) { notification in
                            NotificationRow(
                                title: notification.title,
                                message: notification.message,
                                time: notification.timeAgo,
                                isNew: notification.isNew
                            )
                        }
                    }
                }
            }
        }
        .background(Color(red: 248/255, green: 249/255, blue: 252/255))
        .navigationBarHidden(true)
        .onAppear {
            notificationRepo.markAllAsRead()
        }
    }
}

private struct NotificationRow: View {
    let title: String
    let message: String
    let time: String
    let isNew: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Circle()
                .fill(isNew ? Color.blue : Color.gray.opacity(0.3))
                .frame(width: 8, height: 8)
                .padding(.top, 6)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                
                Text(message)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 76/255, green: 102/255, blue: 154/255))
                
                Text(time)
                    .font(.system(size: 12))
                    .foregroundColor(Color.gray)
                    .padding(.top, 2)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white)
    }
}

#Preview {
    NotificationsView()
}
