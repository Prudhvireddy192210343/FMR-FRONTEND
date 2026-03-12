import SwiftUI

struct IntraoralUploadsListView: View {
    @Environment(\.dismiss) var dismiss
    let category: String
    
    @State private var items: [UploadItem] = []
    @State private var pickerConfig: PickerConfig?
    
    struct UploadItem: Identifiable {
        let id = UUID()
        var status: String
        let title: String
        let description: String
        let imageName: String
        var selectedImage: UIImage? = nil
    }
    
    struct PickerConfig: Identifiable {
        let id = UUID()
        let sourceType: UIImagePickerController.SourceType
        let itemIndex: Int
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
                }
                .buttonStyle(.plain)
                
                Text("\(category) Uploads")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            
            Divider()
                .background(Color(red: 231/255, green: 235/255, blue: 243/255))
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Capture and upload \(category.lowercased()) photos to document the patient's treatment journey. Ensure clear, well-lit images.")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255))
                    
                    VStack(spacing: 32) {
                        ForEach(Array(items.enumerated()), id: \.1.id) { index, item in
                            UploadListRow(
                                item: item,
                                onCapture: {
                                    pickerConfig = PickerConfig(sourceType: .camera, itemIndex: index)
                                },
                                onUpload: {
                                    pickerConfig = PickerConfig(sourceType: .photoLibrary, itemIndex: index)
                                }
                            )
                        }
                    }
                }
                .padding(16)
            }
            
            Spacer()
        }
        .background(Color(red: 248/255, green: 249/255, blue: 252/255))
        .navigationBarHidden(true)
        .onAppear {
            setupItems()
        }
        .sheet(item: $pickerConfig) { config in
            ImagePicker(sourceType: config.sourceType, selectedImage: Binding(
                get: { items[config.itemIndex].selectedImage },
                set: { newImage in
                    if let img = newImage {
                        items[config.itemIndex].selectedImage = img
                        items[config.itemIndex].status = "Uploaded"
                    }
                }
            ))
        }
    }
    
    private func setupItems() {
        if !items.isEmpty { return }
        
        if category == "Frontal" {
            items = [
                UploadItem(status: "Uploaded", title: "Frontal View", description: "Capture the patient's teeth from the front, ensuring the midline is centered.", imageName: "intraoral_frontal"),
                UploadItem(status: "Uploaded", title: "Frontal Smile", description: "Capture the frontal view while the patient is smiling naturally.", imageName: "intraoral_frontal")
            ]
        } else if category == "Occlusal" {
            items = [
                UploadItem(status: "Uploaded", title: "Upper Arch", description: "Capture the upper arch from an occlusal view, showing all teeth clearly.", imageName: "intraoral_upper"),
                UploadItem(status: "Uploaded", title: "Lower Arch", description: "Capture the lower arch from an occlusal view, showing all teeth clearly.", imageName: "intraoral_lower")
            ]
        } else {
            items = [
                UploadItem(status: "Uploaded", title: "Right Buccal", description: "View of the right posterior teeth in occlusion.", imageName: "intraoral_buccal"),
                UploadItem(status: "Uploaded", title: "Left Buccal", description: "View of the left posterior teeth in occlusion.", imageName: "intraoral_buccal")
            ]
        }
    }
}

private struct UploadListRow: View {
    let item: IntraoralUploadsListView.UploadItem
    let onCapture: () -> Void
    let onUpload: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.status)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(item.status == "Uploaded" ? Color.green : Color(red: 107/255, green: 114/255, blue: 128/255))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(item.status == "Uploaded" ? Color.green.opacity(0.1) : Color.gray.opacity(0.1))
                        .cornerRadius(6)
                    
                    Text(item.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 13/255, green: 18/255, blue: 27/255))
                    
                    Text(item.description)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color(red: 107/255, green: 114/255, blue: 128/255))
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(2)
                }
                
                Spacer()
                
                ZStack {
                    if let uiImage = item.selectedImage {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(item.imageName)
                            .resizable()
                            .scaledToFill()
                    }
                }
                .frame(width: 120, height: 100)
                .cornerRadius(12)
                .clipped()
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(red: 231/255, green: 235/255, blue: 243/255), lineWidth: 1))
            }
            
            HStack(spacing: 12) {
                Button(action: onUpload) {
                    HStack {
                        Image(systemName: "photo.on.rectangle")
                        Text("Upload")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red: 37/255, green: 99/255, blue: 235/255))
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(RoundedRectangle(cornerRadius: 8).stroke(Color(red: 37/255, green: 99/255, blue: 235/255), lineWidth: 1))
                }
                .buttonStyle(.plain)
                
                Button(action: onCapture) {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("Capture")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(red: 37/255, green: 99/255, blue: 235/255)))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 5)
    }
}

// Reuse the ImagePicker defined in ImagePicker.swift

#Preview {
    NavigationStack {
        IntraoralUploadsListView(category: "Frontal")
    }
}
