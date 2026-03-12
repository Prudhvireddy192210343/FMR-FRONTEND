import SwiftUI

struct PredictiveDiagnosticsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedTab") var selectedTab: Int = 0
    let caseItem: Case
    
    @State private var aiResult: Case.AIResult?
    @State private var isAnalyzing: Bool = false
    @State private var analysisError: String?
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Top Bar
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(red: 26/255, green: 32/255, blue: 44/255))
                        .frame(width: 44, height: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("Review Case")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 26/255, green: 32/255, blue: 44/255))
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .background(Color.white)
            
            Divider()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    
                    /*
                    if let error = analysisError {
                        HStack {
                            Image(systemName: "exclamationmark.octagon")
                            Text(error)
                                .font(.system(size: 14))
                        }
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }
                    */
                    
                    // MARK: - Critical Status Card
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color(red: 255/255, green: 247/255, blue: 237/255))
                                .frame(width: 56, height: 56)
                            
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(aiResult != nil ? (aiResult!.stage > 2 ? .red : .orange) : .orange)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("CRITICAL STATUS")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.orange)
                            
                            Text("Overall Risk: \(getRiskLevel())")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red: 26/255, green: 32/255, blue: 44/255))
                            
                            Text(getRiskDescription())
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.orange.opacity(0.2), lineWidth: 1)
                            .background(Color.white)
                    )
                    .cornerRadius(16)
                    
                    // MARK: - AI Predicted Condition Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 8) {
                            Image(systemName: "cpu.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                            Text("AI PREDICTED CONDITION")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        
                        if isAnalyzing {
                            Text("Analyzing dental data...")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(.white)
                        } else {
                            Text(aiResult?.imageClass ?? getPredictedCondition())
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                                .lineSpacing(4)
                        }
                        
                        HStack(spacing: 8) {
                            if let result = aiResult {
                                TagView(text: "Stage \(result.stage)")
                                TagView(text: "Prognosis \(result.prognosis)")
                                TagView(text: result.imageClass)
                            } else {
                                ForEach(getPredictedTags(), id: \.self) { tag in
                                    TagView(text: tag)
                                }
                            }
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [isAnalyzing ? Color.gray : Color.blue, isAnalyzing ? Color.gray.opacity(0.8) : Color.blue.opacity(0.8)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    // MARK: - Diagnostic Modules Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("DIAGNOSTIC MODULES")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red: 100/255, green: 116/255, blue: 139/255))
                            .padding(.top, 8)
                        
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
                            DiagnosticModuleCard(
                                icon: "skull.fill",
                                title: "TMJ & Muscle",
                                status: getTMJStatus(),
                                statusColor: getTMJColor(),
                                imageURL: "intraoral_upper"
                            )
                            
                            DiagnosticModuleCard(
                                icon: "square.grid.2x2.fill",
                                title: "Occlusal Stability",
                                status: caseItem.complaintType == .difficultyChewing ? "Discrepancies" : "Adequate",
                                statusColor: caseItem.complaintType == .difficultyChewing ? .orange : .green,
                                imageURL: "intraoral_buccal"
                            )
                            
                            DiagnosticModuleCard(
                                icon: nil,
                                title: "VDO Analysis",
                                status: caseItem.complaintType == .wornTeeth ? "Severe Loss" : "Maintained",
                                statusColor: caseItem.complaintType == .wornTeeth ? .red : .green,
                                imageURL: "intraoral_frontal",
                                showTag: true
                            )
                            
                            DiagnosticModuleCard(
                                icon: "mouth.fill",
                                title: "Structural Integ.",
                                status: caseItem.complaintType == .wornTeeth ? "Compromised" : "Stable Levels",
                                statusColor: caseItem.complaintType == .wornTeeth ? .orange : .green,
                                imageURL: "intraoral_lower"
                            )
                        }
                    }
                    
                    VStack(spacing: 12) {
                        // Submit Button
                        NavigationLink(destination: ConstraintBasedPlanningView(caseItem: caseItem)) {
                            HStack {
                                Image(systemName: "checkmark.seal.fill")
                                Text("Submit for Case Finalization")
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.blue)
                            .cornerRadius(12)
                            .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                        
                        // View Sequencing Logic Button
                        NavigationLink(destination: TreatmentSequenceView(caseItem: caseItem)) {
                            HStack {
                                Image(systemName: "square.2.layers.3d")
                                Text("View Sequencing Logic")
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.blue.opacity(0.1), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 12)
                }
                .padding(20)
                .padding(.bottom, 20)
            }
            .background(Color(red: 248/255, green: 250/255, blue: 252/255))
        }
        .navigationBarHidden(true)
        .onAppear {
            if aiResult == nil {
                performAIAnalysis()
            }
        }
    }

    private func performAIAnalysis() {
        guard !isAnalyzing else { return }
        isAnalyzing = true
        analysisError = nil
        
        Task {
            do {
                // Use available image for analysis
                let sampleImage = UIImage(named: "intraoral_frontal")?.jpegData(compressionQuality: 0.8) ?? Data()
                let features = caseItem.clinicalFeatures ?? Case.ClinicalFeatures()
                
                let result = try await APIService.shared.predict(image: sampleImage, features: features)
                
                await MainActor.run {
                    self.aiResult = result
                    self.isAnalyzing = false
                }
            } catch {
                await MainActor.run {
                    self.analysisError = error.localizedDescription
                    self.isAnalyzing = false
                }
            }
        }
    }

    private func getRiskLevel() -> String {
        if let result = aiResult {
            if result.stage >= 3 { return "High" }
            if result.stage >= 2 { return "Moderate" }
            return "Low"
        }
        return caseItem.complaintType == .pain || caseItem.complaintType == .wornTeeth ? "High" : "Moderate"
    }
    
    private func getRiskDescription() -> String {
        if let result = aiResult {
            return "AI detected \(result.imageClass) condition. Stage \(result.stage) requires targeted treatment."
        }
        return caseItem.complaintType == .wornTeeth ? "Complex multidisciplinary case detected." : "Standard restorative case with specific constraints."
    }
    
    private func getTMJStatus() -> String {
        if let result = aiResult, result.prognosis > 2 {
            return "Compromised"
        }
        return caseItem.complaintType == .pain ? "Elevated Risk" : "Stable"
    }
    
    private func getTMJColor() -> Color {
        if let result = aiResult, result.prognosis > 2 {
            return .red
        }
        return caseItem.complaintType == .pain ? .red : .green
    }

    private func getPredictedCondition() -> String {
        switch caseItem.complaintType {
        case .wornTeeth:
            return "Severe Attrition with Secondary TMJ Disorder"
        case .pain:
            return "Myofascial Pain Syndrome with Occlusal Discrepancies"
        case .poorEsthetics:
            return "Generalized Microdontia or Gingival Hyperplasia"
        case .difficultyChewing:
            return "Posterior Collapse with Functional Interference"
        }
    }

    private func getPredictedTags() -> [String] {
        switch caseItem.complaintType {
        case .wornTeeth:
            return ["VDO Depleted", "Parafunction", "Class II Div 1"]
        case .pain:
            return ["Masticatory Strain", "Muscle Splinting", "Night Guard Required"]
        case .poorEsthetics:
            return ["Smile Line Analysis", "Golden Proportion", "Esthetic Recontouring"]
        case .difficultyChewing:
            return ["Stable Centric", "Vertical Misfit", "Bilateral Balance"]
        }
    }
}

private struct TagView: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.2))
            .cornerRadius(20)
    }
}

private struct DiagnosticModuleCard: View {
    let icon: String?
    let title: String
    let status: String
    let statusColor: Color
    let imageURL: String?
    var secondImageURL: String? = nil
    var showTag: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 241/255, green: 245/255, blue: 249/255))
                    .frame(height: 120)
                
                if let img = imageURL {
                    HStack(spacing: 2) {
                        Image(img)
                            .resizable()
                            .scaledToFill()
                            .frame(width: secondImageURL != nil ? (120/2) - 10 : 100, height: 100)
                            .clipped()
                        
                        if let img2 = secondImageURL {
                            Image(img2)
                                .resizable()
                                .scaledToFill()
                                .frame(width: (120/2) - 10, height: 100)
                                .clipped()
                        }
                    }
                    .cornerRadius(8)
                    .overlay(
                        Group {
                            if showTag {
                                Text("-4mm")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(4)
                                    .background(Color.red)
                                    .cornerRadius(4)
                                    .padding(4)
                            }
                        },
                        alignment: .topTrailing
                    )
                } else if let iconName = icon {
                    Image(systemName: iconName)
                        .font(.system(size: 32))
                        .foregroundColor(Color(red: 148/255, green: 163/255, blue: 184/255))
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red: 26/255, green: 32/255, blue: 44/255))
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 8, height: 8)
                    Text(status)
                        .font(.system(size: 12))
                        .foregroundColor(statusColor)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}

private struct BottomNavItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? Color.blue : Color(red: 76/255, green: 86/255, blue: 102/255))
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? Color.blue : Color(red: 76/255, green: 86/255, blue: 102/255))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color(red: 241/255, green: 245/255, blue: 249/255) : Color.clear)
            .clipShape(Capsule())
            .padding(.horizontal, 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PredictiveDiagnosticsView(caseItem: Case.sampleCases[0])
}
