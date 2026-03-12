import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var fullName = ""
    @State private var selectedSpecialty = "Select specialty"
    @State private var yearsOfExperience = ""
    @State private var clinicName = ""
    @State private var showPhotoPicker = false
    @State private var showUpdateSuccess = false
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var profileImage: Image? = nil
    @State private var profileImageUrl = ""
    @State private var profileId: Int? = nil
    @State private var isLoading = false

    private let specialties = [
        "Select specialty",
        "Prosthodontist",
        "Orthodontist",
        "Periodontist",
        "Endodontist",
        "Oral Surgeon",
        "General Dentist"
    ]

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

                Text("Edit Profile")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.appPrimaryText)
                    .frame(maxWidth: .infinity)

                // Right spacing
                Color.clear
                    .frame(width: 44, height: 44)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 6)
            .background(Color.appCardBackground)

            ZStack {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // MARK: - Avatar
                        VStack(spacing: 14) {
                            PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                                ZStack(alignment: .bottomTrailing) {
                                    Group {
                                        if let profileImage = profileImage {
                                            profileImage
                                                .resizable()
                                                .scaledToFill()
                                        } else {
                                            AsyncImage(url: URL(string: profileImageUrl.isEmpty ? "https://lh3.googleusercontent.com/aida-public/AB6AXuAIBCLjd2d9Qz3kGT0Y0XMWR5jheo3V3IVd9ZMO3GU0xp9QPDdtOXZB3b24lsDYOX0qOVnBrF96PHGkxopMvPoXfh9ZT9KKjhFHr8iUHf2kMd_aU7mLnLRlxeNMRq2goWUzdA3a5BPpf9uFSYG5LW8JN3FnNT_WvyZ40C7yDncRheXAAp6gZArDihfZG5r7sTADi9k_vTaTnuwF9vUl3vI2SJT60Q2aUvq5vpjbw8IJXG_qQdzlWMejiLyU-0Yl_ICnJ-eX4MBFaIQ" : profileImageUrl)) { image in
                                                image.resizable().scaledToFill()
                                            } placeholder: {
                                                Color.gray.opacity(0.15)
                                            }
                                        }
                                    }
                                    .frame(width: 128, height: 128)
                                    .clipShape(Circle())
                                    
                                    Image(systemName: "camera.fill")
                                        .foregroundColor(.white)
                                        .padding(8)
                                        .background(Color.blue)
                                        .clipShape(Circle())
                                        .offset(x: -4, y: -4)
                                }
                            }
                            .buttonStyle(.plain)
                            .onChange(of: selectedItem) { newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) {
                                        profileImage = Image(uiImage: uiImage)
                                    }
                                }
                            }

                            Text("Update your clinic details")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.appSecondaryText)
                        }
                        .padding(.top, 20)
                        .padding(.bottom, 20)

                        // MARK: - Fields
                        fieldText(title: "Full Name", placeholder: "Dr. Name", text: $fullName)
                        specialtyPicker()
                        fieldText(title: "Years of Experience", placeholder: "e.g. 10", text: $yearsOfExperience, keyboard: .numberPad)
                        fieldText(title: "Clinic Name", placeholder: "Your Clinic", text: $clinicName)

                        // MARK: - Save Button
                        Button {
                            updateProfile()
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .tint(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.blue)
                                    .cornerRadius(12)
                            } else {
                                Text("Save Changes")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 56)
                                    .background(Color.blue)
                                    .cornerRadius(12)
                                    .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                            }
                        }
                        .disabled(isLoading)
                        .padding(.horizontal, 16)
                        .padding(.top, 30)
                        .padding(.bottom, 40)
                    }
                }

                if showUpdateSuccess {
                    VStack {
                        Spacer()
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.white)
                            Text("Profile Updated Successfully")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.green))
                        .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
                }
            }
            .background(Color.appBackground)
        }
        .navigationBarHidden(true)
        .onAppear {
            loadProfile()
        }
    }

    private func loadProfile() {
        Task {
            do {
                let profile = try await APIService.shared.getProfile()
                await MainActor.run {
                    self.fullName = profile.fullName
                    self.selectedSpecialty = profile.selectedSpecialty
                    self.yearsOfExperience = profile.yearsOfExperience ?? ""
                    self.clinicName = profile.clinicName ?? ""
                    self.profileImageUrl = profile.profileImageUrl ?? ""
                    self.profileId = profile.id
                    
                    // Update Repository
                    CaseRepository.shared.currentDoctorName = profile.fullName
                    CaseRepository.shared.currentDoctorSpecialty = profile.selectedSpecialty
                    CaseRepository.shared.currentDoctorId = String(profile.id ?? 0)
                }
            } catch {
                print("Could not load doctor profile: \(error)")
            }
        }
    }

    private func updateProfile() {
        isLoading = true
        Task {
            do {
                let profileToUpdate = DoctorProfile(
                    id: profileId,
                    fullName: fullName,
                    selectedSpecialty: selectedSpecialty,
                    yearsOfExperience: yearsOfExperience.isEmpty ? nil : yearsOfExperience,
                    clinicName: clinicName.isEmpty ? nil : clinicName,
                    profileImageUrl: profileImageUrl.isEmpty ? nil : profileImageUrl
                )
                _ = try await APIService.shared.updateProfile(profileToUpdate)
                await MainActor.run {
                    isLoading = false
                    
                    // Update Repository
                    CaseRepository.shared.currentDoctorName = profileToUpdate.fullName
                    CaseRepository.shared.currentDoctorSpecialty = profileToUpdate.selectedSpecialty
                    CaseRepository.shared.currentDoctorId = String(profileToUpdate.id ?? 0)

                    withAnimation {
                        showUpdateSuccess = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            showUpdateSuccess = false
                            dismiss()
                        }
                    }
                }
            } catch {
                await MainActor.run { isLoading = false }
                print("Failed to update profile: \(error)")
            }
        }
    }

    private func fieldText(title: String, placeholder: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.appPrimaryText)
            TextField("", text: text, prompt: Text(placeholder).foregroundColor(.appSecondaryText.opacity(0.5)))
                .keyboardType(keyboard)
                .textInputAutocapitalization(.words)
                .padding(.horizontal, 15)
                .frame(height: 56)
                .background(Color.appCardBackground)
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.appBorder, lineWidth: 1))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func specialtyPicker() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Specialty")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.appPrimaryText)
            Menu {
                ForEach(specialties, id: \.self) { item in
                    Button(item) { selectedSpecialty = item }
                }
            } label: {
                HStack {
                    Text(selectedSpecialty)
                        .foregroundColor(selectedSpecialty == "Select specialty" ? .appSecondaryText.opacity(0.5) : .appPrimaryText)
                        .font(.system(size: 16, weight: .regular))
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.appSecondaryText)
                }
                .padding(.horizontal, 15)
                .frame(height: 56)
                .background(Color.appCardBackground)
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.appBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}
