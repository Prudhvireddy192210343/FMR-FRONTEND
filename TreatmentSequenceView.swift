import SwiftUI

struct TreatmentSequenceView: View {
    @Environment(\.dismiss) var dismiss
    let caseItem: Case
    
    var sequences: [TreatmentPhase] {
        switch caseItem.complaintType {
        case .pain:
            return [
                TreatmentPhase(title: "Phase 1: Emergency Care", description: "Immediate management of pain, pulpal involvement, and acute infections.", status: "Priority 1", isLocked: false, icon: "bolt.fill", color: .red),
                TreatmentPhase(title: "Phase 2: Disease Control", description: "Periodontal stabilization, caries excavation, and stabilizing oral health.", status: "Required", isLocked: true, icon: "shield.fill", color: .orange),
                TreatmentPhase(title: "Phase 3: Interim Restoration", description: "Temporary crowns or fillings to maintain function during healing.", status: "Planned", isLocked: true, icon: "hourglass", color: .blue),
                TreatmentPhase(title: "Phase 4: Definitive Plan", description: "Final endodontic and restorative completion of the affected area.", status: "Final Stage", isLocked: true, icon: "checkmark.seal.fill", color: .green)
            ]
            
        case .wornTeeth:
            return [
                TreatmentPhase(title: "Phase 1: Diagnostic Workup", description: "Facebow transfer, articulated models, and digital VDO analysis.", status: "Active", isLocked: false, icon: "doc.text.magnifyingglass", color: .blue),
                TreatmentPhase(title: "Phase 2: Occlusal Splint", description: "Stabilizing the TMJ and testing the proposed new vertical dimension.", status: "Upcoming", isLocked: true, icon: "mouth.fill", color: .purple),
                TreatmentPhase(title: "Phase 3: Vertical Restoration", description: "Segmental or full arch buildup to restore lost tooth structure.", status: "Required", isLocked: true, icon: "arrow.up.and.down.square", color: .orange),
                TreatmentPhase(title: "Phase 4: Definitive FMR", description: "Precision ceramic restorations for long-term wear resistance.", status: "Final Phase", isLocked: true, icon: "sparkles", color: .green)
            ]
            
        case .poorEsthetics:
            return [
                TreatmentPhase(title: "Phase 1: Digital Smile Design", description: "2D/3D smile analysis and facial harmony assessment.", status: "Brainstorming", isLocked: false, icon: "camera.fill", color: .blue),
                TreatmentPhase(title: "Phase 2: Mock-up & Trial", description: "Intraoral preview of the proposed smile for patient approval.", status: "Pending", isLocked: true, icon: "face.smiling.fill", color: .blue),
                TreatmentPhase(title: "Phase 3: Esthetic Prep", description: "Minimally invasive preparation for veneers or crowns.", status: "Required", isLocked: true, icon: "wand.and.stars", color: .orange),
                TreatmentPhase(title: "Phase 4: Final Bonding", description: "Final seat and cementation of definitive esthetic units.", status: "Completion", isLocked: true, icon: "heart.fill", color: .red)
            ]
            
        case .difficultyChewing:
            return [
                TreatmentPhase(title: "Phase 1: Functional Analysis", description: "Identifying interference in centric and eccentric movements.", status: "Diagnosis", isLocked: false, icon: "waveform.path.ecg", color: .blue),
                TreatmentPhase(title: "Phase 2: Surgical/Implant", description: "Restoring posterior support through implants or bridges.", status: "Surgical", isLocked: true, icon: "plus.app.fill", color: .red),
                TreatmentPhase(title: "Phase 3: Occlusal Balance", description: "Harmonizing the bite to ensure even force distribution.", status: "Required", isLocked: true, icon: "scale.3d", color: .orange),
                TreatmentPhase(title: "Phase 4: Functional Finish", description: "Completion of full-mouth functional rehabilitation.", status: "Ready", isLocked: true, icon: "hand.thumbsup.fill", color: .green)
            ]
        }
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
                        .foregroundColor(.appPrimaryText)
                        .frame(width: 44, height: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("Treatment Sequence")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.appPrimaryText)
                
                Spacer()
                
                Color.clear.frame(width: 44, height: 44)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.appCardBackground)
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(0..<sequences.count, id: \.self) { index in
                        HStack(alignment: .top, spacing: 20) {
                            // Timeline Icon & Line
                            VStack(spacing: 0) {
                                ZStack {
                                    Circle()
                                        .fill(sequences[index].isLocked ? Color.gray.opacity(0.1) : sequences[index].color.opacity(0.1))
                                        .frame(width: 44, height: 44)
                                    
                                    Image(systemName: sequences[index].icon)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(sequences[index].isLocked ? Color.gray : sequences[index].color)
                                }
                                
                                if index < sequences.count - 1 {
                                    Rectangle()
                                        .fill(Color.appBorder.opacity(0.5))
                                        .frame(width: 2, height: 60)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(sequences[index].title)
                                        .font(.system(size: 19, weight: .bold))
                                        .foregroundColor(.appPrimaryText)
                                    
                                    Spacer()
                                    
                                    Text(sequences[index].status)
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(sequences[index].isLocked ? .gray : sequences[index].color)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(sequences[index].isLocked ? Color.gray.opacity(0.1) : sequences[index].color.opacity(0.1))
                                        .cornerRadius(6)
                                }
                                
                                Text(sequences[index].description)
                                    .font(.system(size: 15, weight: .regular))
                                    .foregroundColor(.appSecondaryText)
                                    .lineLimit(3)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.top, 4)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .padding(.vertical, 30)
            }
            
            Spacer()
        }
        .background(Color.appBackground)
        .navigationBarHidden(true)
    }
}

struct TreatmentPhase: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let status: String
    let isLocked: Bool
    let icon: String
    let color: Color
}

private struct TabItem: View {
    let icon: String
    let title: String
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: isSelected ? .bold : .regular))
                .foregroundColor(isSelected 
                                 ? Color(red: 37/255, green: 99/255, blue: 235/255) 
                                 : Color(red: 76/255, green: 102/255, blue: 154/255))

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected 
                                 ? Color(red: 37/255, green: 99/255, blue: 235/255) 
                                 : Color(red: 76/255, green: 102/255, blue: 154/255))
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

#Preview {
    TreatmentSequenceView(caseItem: Case.sampleCases[0])
}
