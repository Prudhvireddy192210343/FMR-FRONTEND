import SwiftUI

// MARK: - Settings Screen
struct SettingsView: View {

    @Environment(\.dismiss) private var dismiss
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("selectedLanguageName") private var selectedLanguageName = "English"
    @AppStorage("userEmail") private var userEmail = ""
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @State private var doctorName: String = "Doctor"

    var body: some View {
        VStack(spacing: 0) {
            

            // MARK: - Header
            HStack {
                Text("Settings")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appPrimaryText)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 20)
            .background(Color.appCardBackground)

            List {
                Section {
                    NavigationLink(destination: DoctorProfileView()) {
                        HStack(spacing: 16) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.blue)
                                .frame(width: 32)
                            Text("Profile")
                                .font(.system(size: 20))
                        }
                    }
                    
                    NavigationLink(destination: CreateNewPasswordView(email: userEmail)) {
                        HStack(spacing: 16) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.gray)
                                .frame(width: 32)
                            Text("Password & Security")
                                .font(.system(size: 20))
                        }
                    }
                    
                    NavigationLink(destination: NotificationsView()) {
                        HStack(spacing: 16) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.orange)
                                .frame(width: 32)
                            Text("Notifications")
                                .font(.system(size: 20))
                        }
                    }


                }
                
                Section {
                    Toggle(isOn: $isDarkMode) {
                        HStack(spacing: 16) {
                            Image(systemName: isDarkMode ? "moon.stars.fill" : "sun.max.fill")
                                .font(.system(size: 26))
                                .foregroundColor(isDarkMode ? .purple : .orange)
                                .frame(width: 32)
                            Text("Dark Mode")
                                .font(.system(size: 20))
                        }
                    }
                }
                
                Section {
                    Button(role: .destructive) {
                        isLoggedIn = false
                    } label: {
                        HStack(spacing: 16) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 26))
                                .frame(width: 32)
                            Text("Log Out")
                                .font(.system(size: 20))
                        }
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
        }
        .background(Color.appBackground.ignoresSafeArea())
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .navigationBarHidden(true)
        .onAppear {
            Task {
                if let profile = try? await APIService.shared.getProfile() {
                    doctorName = profile.fullName
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}

