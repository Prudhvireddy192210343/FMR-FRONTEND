import SwiftUI
import PhotosUI

struct ExtraoralPhotographyView: View {
    @Environment(\.dismiss) var dismiss
    @State private var frontImage: UIImage?
    @State private var smileImage: UIImage?
    @State private var profileImage: UIImage?
    
    @State private var pickerConfig: PickerConfig?
    
    enum Category {
        case front, smile, profile
    }
    
    struct PickerConfig: Identifiable {
        let id = UUID()
        let sourceType: UIImagePickerController.SourceType
        let category: Category
    }
    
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
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("Extraoral Photography")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                
                Spacer()
                
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                    .frame(width: 44, height: 44, alignment: .trailing)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 32) {
                    // MARK: - Patient Records Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Patient Records")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                        
                        Text("Align the patient's face with the guides to capture the required perspectives.")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                    }
                    .padding(.top, 8)
                    
                    // MARK: - Required Perspectives
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Required Perspectives")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                        
                        VStack(spacing: 28) {
                            // Front at Rest
                            PhotographyCard(
                                title: "Front at Rest",
                                image: frontImage,
                                placeholderURL: "https://cdni.iconscout.com/illustration/premium/thumb/man-portrait-illustration-download-in-svg-png-gif-file-formats--person-profile-male-user-avatar-people-avatars-pack-illustrations-4043236.png",
                                onCapture: {
                                    pickerConfig = PickerConfig(sourceType: .camera, category: .front)
                                },
                                onUpload: {
                                    pickerConfig = PickerConfig(sourceType: .photoLibrary, category: .front)
                                }
                            )
                            
                            // Smile
                            PhotographyCard(
                                title: "Smile",
                                image: smileImage,
                                placeholderURL: "",
                                onCapture: {
                                    pickerConfig = PickerConfig(sourceType: .camera, category: .smile)
                                },
                                onUpload: {
                                    pickerConfig = PickerConfig(sourceType: .photoLibrary, category: .smile)
                                }
                            )
                            
                            // Profile
                            PhotographyCard(
                                title: "Profile",
                                image: profileImage,
                                placeholderURL: "https://cdni.iconscout.com/illustration/premium/thumb/side-view-of-man-portrait-illustration-download-in-svg-png-gif-file-formats--person-profile-male-user-avatar-people-avatars-pack-illustrations-4043239.png",
                                onCapture: {
                                    pickerConfig = PickerConfig(sourceType: .camera, category: .profile)
                                },
                                onUpload: {
                                    pickerConfig = PickerConfig(sourceType: .photoLibrary, category: .profile)
                                }
                            )
                        }
                    }
                    
                    // MARK: - Continue Button
                    NavigationLink(destination: IntraoralDetailedScansView()) {
                        Text("Continue")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(red: 37/255, green: 99/255, blue: 235/255))
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                    
                    Text("HIPAA and GDPR compliant")
                        .font(.system(size: 12))
                        .foregroundColor(Color(red: 156/255, green: 163/255, blue: 175/255))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 32)
                }
                .padding(16)
            }
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .sheet(item: $pickerConfig) { config in
            ImagePicker(sourceType: config.sourceType, selectedImage: Binding(
                get: {
                    switch config.category {
                    case .front: return frontImage
                    case .smile: return smileImage
                    case .profile: return profileImage
                    }
                },
                set: { image in
                    switch config.category {
                    case .front: frontImage = image
                    case .smile: smileImage = image
                    case .profile: profileImage = image
                    }
                }
            ))
        }
    }
}

// MARK: - Photography Card Component (Matching design)
private struct PhotographyCard: View {
    let title: String
    let image: UIImage?
    let placeholderURL: String
    let onCapture: () -> Void
    let onUpload: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Diagram/Image Area
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 243/255, green: 244/255, blue: 246/255))
                    .frame(height: 220)
                
                if let uiImage = image {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    if title == "Smile" {
                        Color(red: 240/255, green: 216/255, blue: 181/255) // Peach background
                            .frame(height: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            
                        GeometryReader { geo in
                            Path { path in
                                path.move(to: CGPoint(x: geo.size.width * 0.3, y: geo.size.height * 0.55))
                                path.addQuadCurve(to: CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.55), control: CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.8))
                            }
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            
                            Capsule().fill(Color.white).frame(width: 8, height: 20)
                                .position(x: geo.size.width * 0.42, y: geo.size.height * 0.4)
                            Capsule().fill(Color.white).frame(width: 8, height: 20)
                                .position(x: geo.size.width * 0.58, y: geo.size.height * 0.4)
                        }
                        .frame(height: 220)
                    } else if !placeholderURL.isEmpty {
                        AsyncImage(url: URL(string: placeholderURL)) { image in
                            image.resizable()
                                .scaledToFill()
                                .frame(height: 220)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } placeholder: {
                            ProgressView()
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .clipped()
            
            VStack(alignment: .leading, spacing: 4) {
                if image != nil {
                    Text("Completed")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255))
                }
                
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                
                HStack(spacing: 12) {
                    Spacer()
                    
                    Button(action: onUpload) {
                        HStack(spacing: 4) {
                            Image(systemName: "photo.on.rectangle")
                            Text("Upload")
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red: 37/255, green: 99/255, blue: 235/255))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(red: 37/255, green: 99/255, blue: 235/255), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: onCapture) {
                        HStack(spacing: 4) {
                            Image(systemName: "camera.fill")
                            Text(image != nil ? "Retake" : "Capture")
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(red: 37/255, green: 99/255, blue: 235/255))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
