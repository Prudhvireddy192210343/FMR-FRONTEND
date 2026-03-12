import SwiftUI

struct SmileTransformationView: View {
    @Environment(\.dismiss) var dismiss
    let caseItem: Case
    
    @State private var selectedResultType: ResultType = .provisional
    
    enum ResultType: String, CaseIterable {
        case provisional = "Provisional"
        case final = "Final"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Header
            HStack {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                        Text("Back")
                            .font(.system(size: 17, weight: .medium))
                    }
                    .foregroundColor(.black)
                }
                
                Spacer()
                
                Text("Smile Transformation")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.black)
                
                Spacer()
                
                // For centering
                Image(systemName: "chevron.left")
                    .opacity(0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 30) {
                    
                    // Before Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Before")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(red: 0.1, green: 0.1, blue: 0.2))
                        
                        Image("smile_before_face")
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 400)
                            .cornerRadius(12)
                            .clipped()
                    }
                    
                    // After Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("After")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(red: 0.1, green: 0.1, blue: 0.2))
                        
                        Image("smile_after_face")
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 400)
                            .cornerRadius(12)
                            .clipped()
                    }
                    
                    // Result Type Selector
                    HStack(spacing: 0) {
                        ForEach(ResultType.allCases, id: \.self) { type in
                            Button {
                                withAnimation {
                                    selectedResultType = type
                                }
                            } label: {
                                Text(type.rawValue)
                                    .font(.system(size: 14, weight: .medium))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 40)
                                    .background(selectedResultType == type ? Color.white : Color.clear)
                                    .foregroundColor(selectedResultType == type ? Color(red: 0.2, green: 0.4, blue: 0.8) : Color.gray)
                                    .cornerRadius(8)
                                    .padding(4)
                            }
                        }
                    }
                    .background(Color(white: 0.95))
                    .cornerRadius(12)
                    .padding(.top, 10)
                }
                .padding(20)
                .padding(.bottom, 40)
            }
            
        }
        .background(Color(red: 0.97, green: 0.98, blue: 0.99))
        .navigationBarHidden(true)
    }
}

#Preview {
    SmileTransformationView(caseItem: Case.sampleCases[0])
}
