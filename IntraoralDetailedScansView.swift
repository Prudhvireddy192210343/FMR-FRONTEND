import SwiftUI

struct IntraoralDetailedScansView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedIntraoralCategory = "Frontal"
    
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
                
                Text("Intraoral Scan")
                    .font(.system(size: 18, weight: .semibold))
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
            
            Divider()
                .overlay(Color(red: 231/255, green: 235/255, blue: 243/255))
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Select View to Upload")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255))
                        .padding(.top, 8)
                    
                    // Filter Tabs (Navigation Links)
                    HStack(spacing: 0) {
                        ForEach(["Frontal", "Occlusal", "Buccal"], id: \.self) { cat in
                            NavigationLink(destination: IntraoralUploadsListView(category: cat)) {
                                Text(cat)
                                    .font(.system(size: 14, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 40)
                                    .background(Color.white)
                                    .foregroundColor(Color(red: 76/255, green: 102/255, blue: 154/255))
                                    .cornerRadius(8)
                                    .padding(4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .background(Color(red: 231/255, green: 235/255, blue: 243/255))
                    .cornerRadius(10)
                    
                    // Dental Arch Map Card
                    NavigationLink(destination: IntraoralUploadsListView(category: "Frontal")) {
                        VStack(alignment: .leading, spacing: 12) {
                            Image("arch_map")
                                .resizable()
                                .scaledToFill()
                                .frame(height: 180)
                                .frame(maxWidth: .infinity)
                                .cornerRadius(12)
                                .clipped()
                                .overlay(
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.2))
                                            .frame(width: 60, height: 60)
                                        Image(systemName: "plus")
                                            .font(.system(size: 30, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Dental Arch Map").font(.system(size: 18, weight: .bold)).foregroundColor(Color(red: 17/255, green: 24/255, blue: 39/255))
                                Text("Tap to navigate").font(.system(size: 14, weight: .medium)).foregroundColor(Color(red: 76/255, green: 102/255, blue: 154/255))
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 20) {
                        ScanGridItemMini(title: "Upper Occlusal", imageName: "intraoral_upper", status: "Verified", isOptimal: false)
                        ScanGridItemMini(title: "Frontal View", imageName: "intraoral_frontal", status: "Warning", isOptimal: false, showRetake: true)
                        ScanGridItemMini(title: "Lower Occlusal", imageName: "intraoral_lower", status: "Verified", isOptimal: true)
                        ScanGridItemMini(title: "Right Buccal", imageName: "intraoral_buccal", status: "Verified", isOptimal: true, isEmpty: false)
                    }
                }
                .padding(16)
            }
            
            Spacer()
            
            // MARK: - Navigation Button
            NavigationLink(destination: CaseSubmissionReviewView()) {
                Text("Continue")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color(red: 0/255, green: 122/255, blue: 255/255)))
            }
            .padding(16)
        }
        .background(Color(red: 248/255, green: 249/255, blue: 252/255))
        .navigationBarHidden(true)
    }
}

private struct ScanGridItemMini: View {
    let title: String
    let imageName: String
    let status: String
    let isOptimal: Bool
    var showRetake: Bool = false
    var isEmpty: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                if isEmpty { 
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 243/255, green: 244/255, blue: 246/255))
                        .frame(height: 140) 
                    
                    VStack(spacing: 6) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 24))
                            .foregroundColor(Color(red: 156/255, green: 163/255, blue: 175/255))
                        Text("Pending")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(red: 156/255, green: 163/255, blue: 175/255))
                    }
                }
                else {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 140)
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .clipped()
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 14, weight: .bold))
                if !status.isEmpty { Text(status).font(.system(size: 13, weight: .medium)).foregroundColor(Color(red: 76/255, green: 102/255, blue: 154/255)) }
                if isOptimal { Text("Verified - Optimal").font(.system(size: 12, weight: .medium)).foregroundColor(Color(red: 156/255, green: 163/255, blue: 175/255)) }
                if showRetake { Text("Retake").font(.system(size: 13, weight: .medium)).foregroundColor(.blue) }
            }
        }
    }
}
