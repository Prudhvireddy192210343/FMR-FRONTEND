import SwiftUI

struct TreatmentPlanActionsView: View {
    @Environment(\.dismiss) var dismiss
    let caseItem: Case
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Top Bar
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.appPrimaryText)
                        .frame(width: 44, height: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("Treatment Plan Actions")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.appPrimaryText)
                
                Spacer()
                
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.appCardBackground)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Module 1: Smile Transformation
                    ActionCard(
                        title: "Smile Transformation",
                        buttonText: "Status",
                        imageName: "after_smile",
                        destination: AnyView(SmileTransformationView(caseItem: caseItem))
                    )
                    
                    // Module 3: Summary
                    ActionCard(
                        title: "Summary",
                        buttonText: "View",
                        imageName: "arch_map",
                        destination: AnyView(CaseSummaryReportView(caseItem: caseItem))
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }
        }
        .background(Color(red: 248/255, green: 250/255, blue: 252/255))
        .navigationBarHidden(true)
    }
}


private struct ActionCard: View {
    let title: String
    let buttonText: String
    let imageName: String
    let destination: AnyView
    
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(alignment: .leading, spacing: 16) {
                // Hero area for card at the top
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    .background(Color.white)
                    .cornerRadius(12)
                    .clipped()
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.black.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)

                // Title and Action Button moved below the image
                HStack {
                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.appPrimaryText)
                    
                    Spacer()
                    
                    Text(buttonText)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.blue))
                }
            }
            .padding(.bottom, 24)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        TreatmentPlanActionsView(caseItem: Case.sampleCases[0])
    }
}
