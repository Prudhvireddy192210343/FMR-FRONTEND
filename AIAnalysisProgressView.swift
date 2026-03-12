import SwiftUI

struct AIAnalysisProgressView: View {
    @Environment(\.dismiss) var dismiss
    let caseItem: Case
    @State private var progress: CGFloat = 0.0
    @State private var navigateToNext = false
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Top Bar
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.appPrimaryText)
                        .frame(width: 44, height: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("AI Analysis")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appPrimaryText)
                
                Spacer()
                
                // Color.clear to balance back button
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 20)
            
            Spacer()
            
            VStack(spacing: 32) {
                // Image container
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(red: 44/255, green: 54/255, blue: 57/255))
                        .frame(maxWidth: .infinity)
                        .aspectRatio(3/4, contentMode: .fit)
                        .clipped()
                    
                    // We use an SF symbol as a placeholder for the wireframe face
                    Image(systemName: "face.dashed")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(Color.white.opacity(0.3))
                        .frame(width: 150, height: 150)
                }
                .padding(.horizontal, 24)
                
                Text("Analyzing facial proportions & occlusion...")
                    .font(.system(size: 16))
                    .foregroundColor(.appPrimaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            Spacer()
            
            // Progress Bar
            VStack(alignment: .trailing, spacing: 12) {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 14))
                    .foregroundColor(.appPrimaryText)
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(red: 200/255, green: 204/255, blue: 212/255))
                            .frame(height: 8)
                        
                        Capsule()
                            .fill(Color.blue)
                            .frame(width: geometry.size.width * progress, height: 8)
                    }
                }
                .frame(height: 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 60)
        }
        .background(Color(red: 248/255, green: 249/255, blue: 252/255))
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $navigateToNext) {
            NavigationStack {
                PredictiveDiagnosticsView(caseItem: caseItem)
            }
        }
        .onAppear {
            simulateProgress()
        }
    }
    
    private func simulateProgress() {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            withAnimation(.linear(duration: 0.1)) {
                if progress < 1.0 {
                    progress += 0.015
                } else {
                    timer.invalidate()
                    progress = 1.0
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        navigateToNext = true
                    }
                }
            }
        }
    }
}

#Preview {
    AIAnalysisProgressView(caseItem: Case.sampleCases[0])
}
