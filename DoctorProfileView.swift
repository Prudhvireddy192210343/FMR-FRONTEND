import SwiftUI

struct DoctorProfileView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var profile: DoctorProfile? = nil
    @State private var isLoading = true

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Top Bar
            HStack {
                Button { dismiss() } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .medium))
                        Text("Back")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.appPrimaryText)
                    .frame(height: 44)
                }
                .buttonStyle(.plain)

                Text("Doctor Profile")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.appPrimaryText)
                    .frame(maxWidth: .infinity)

                NavigationLink(destination: EditProfileView()) {
                    Text("Edit")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .background(Color.appCardBackground)

            ScrollView(showsIndicators: false) {
                if isLoading {
                    ProgressView()
                        .padding(.top, 100)
                } else if let profile = profile {
                    VStack(spacing: 0) {

                        // MARK: - Avatar + Greeting
                        VStack(spacing: 16) {
                            ZStack(alignment: .bottomTrailing) {
                                AsyncImage(url: URL(string: profile.profileImageUrl ?? "https://lh3.googleusercontent.com/aida-public/AB6AXuAIBCLjd2d9Qz3kGT0Y0XMWR5jheo3V3IVd9ZMO3GU0xp9QPDdtOXZB3b24lsDYOX0qOVnBrF96PHGkxopMvPoXfh9ZT9KKjhFHr8iUHf2kMd_aU7mLnLRlxeNMRq2goWUzdA3a5BPpf9uFSYG5LW8JN3FnNT_WvyZ40C7yDncRheXAAp6gZArDihfZG5r7sTADi9k_vTaTnuwF9vUl3vI2SJT60Q2aUvq5vpjbw8IJXG_qQdzlWMejiLyU-0Yl_ICnJ-eX4MBFaIQ")) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    Color.gray.opacity(0.15)
                                }
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.appBorder, lineWidth: 2))
                            }
                            
                            VStack(spacing: 4) {
                                Text(profile.fullName)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.appPrimaryText)
                                
                                Text(profile.selectedSpecialty)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 30)

                        // MARK: - Information List
                        VStack(alignment: .leading, spacing: 20) {
                            infoRow(title: "Experience", value: "\(profile.yearsOfExperience ?? "0") Years", icon: "briefcase.fill")
                            infoRow(title: "Clinic", value: profile.clinicName ?? "Not Set", icon: "building.2.fill")
                            infoRow(title: "Status", value: "Verified Specialist", icon: "checkmark.seal.fill", color: .green)
                        }
                        .padding(24)
                        .background(Color.appCardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal, 16)
                        
                        // MARK: - Description
                        VStack(alignment: .leading, spacing: 12) {
                            Text("About My Practice")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.appPrimaryText)
                            
                            Text("Dedicated to providing advanced AI-assisted dental care at \(profile.clinicName ?? "the clinic"). Specializing in \(profile.selectedSpecialty) with \(profile.yearsOfExperience ?? "0") years of expertise.")
                                .font(.system(size: 15))
                                .foregroundColor(.appSecondaryText)
                                .lineSpacing(4)
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.appCardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        Spacer(minLength: 40)
                    }
                } else {
                    Text("Failed to load profile details")
                        .foregroundColor(.appSecondaryText)
                        .padding(.top, 100)
                }
            }
            .background(Color.appBackground)
        }
        .background(Color.appBackground)
        .navigationBarHidden(true)
        .onAppear {
            loadProfile()
        }
    }

    private func loadProfile() {
        isLoading = true
        Task {
            do {
                let fetchedProfile = try await APIService.shared.getProfile()
                await MainActor.run {
                    self.profile = fetchedProfile
                    self.isLoading = false
                    
                    // Update Repository
                    CaseRepository.shared.currentDoctorName = fetchedProfile.fullName
                    CaseRepository.shared.currentDoctorSpecialty = fetchedProfile.selectedSpecialty
                    CaseRepository.shared.currentDoctorId = String(fetchedProfile.id ?? 0)
                }
            } catch {
                print("Could not load doctor profile: \(error)")
                await MainActor.run { self.isLoading = false }
            }
        }
    }

    private func infoRow(title: String, value: String, icon: String, color: Color = .blue) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(color.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 18))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(.appSecondaryText)
                Text(value)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.appPrimaryText)
            }
            Spacer()
        }
    }
}

#Preview {
    NavigationStack {
        DoctorProfileView()
    }
}



