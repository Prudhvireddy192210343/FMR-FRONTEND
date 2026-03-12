import Foundation

// MARK: - Case Model
struct Case: Identifiable, Codable {
    let id: String
    var patientName: String
    var patientId: String
    var patientImageUrl: String?
    var chiefComplaint: String
    var complaintType: ComplaintType
    var additionalDetails: String
    var medicalHistory: String
    var status: CaseStatus
    var createdDate: Date
    var lastUpdated: Date
    var doctorId: String
    var doctorName: String
    var clinicalFeatures: ClinicalFeatures?
    var lastAIResult: AIResult?
    
    struct ClinicalFeatures: Codable {
        var age: Double = 30
        var missingTeethCount: Double = 0
        var periodontalSeverity: Double = 1
        var boneLossPercentage: Double = 0
        var cariesRisk: Double = 1
        var pulpalInvolvement: Double = 0
        var occlusalStability: Double = 1
        var verticalDimensionLoss: Double = 0
        var tmjDisorder: Double = 0
        var systemicRisk: Double = 0
        var implantIndicated: Double = 0
        var estheticDemand: Double = 1
        
        func toDictionary() -> [String: Double] {
            return [
                "F001_Age": age,
                "F002_Missing_Teeth_Count": missingTeethCount,
                "F003_Periodontal_Severity": periodontalSeverity,
                "F004_Bone_Loss_Percentage": boneLossPercentage,
                "F005_Caries_Risk": cariesRisk,
                "F006_Pulpal_Involvement": pulpalInvolvement,
                "F007_Occlusal_Stability": occlusalStability,
                "F008_Vertical_Dimension_Loss": verticalDimensionLoss,
                "F009_TMJ_Disorder": tmjDisorder,
                "F010_Systemic_Risk": systemicRisk,
                "F011_Implant_Indicated": implantIndicated,
                "F012_Esthetic_Demand": estheticDemand
            ]
        }
    }
    
    struct AIResult: Codable {
        var imageClass: String
        var stage: Int
        var prognosis: Int
        
        enum CodingKeys: String, CodingKey {
            case imageClass = "image_class"
            case stage
            case prognosis
        }
    }
    
    enum ComplaintType: String, Codable, CaseIterable {
        case pain = "Pain"
        case wornTeeth = "Worn Teeth"
        case poorEsthetics = "Poor Esthetics"
        case difficultyChewing = "Difficulty Chewing"
        
        var icon: String {
            switch self {
            case .pain: return "Pain"
            case .wornTeeth: return "Worn Teeth"
            case .poorEsthetics: return "Poor Esthetics"
            case .difficultyChewing: return "Difficulty Chewing"
            }
        }
        
        var apiValue: String {
             switch self {
                case .pain: return "pain"
                case .wornTeeth: return "worn_teeth"
                case .poorEsthetics: return "poor_esthetics"
                case .difficultyChewing: return "difficulty_chewing"
             }
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            let rawString = try container.decode(String.self)
            switch rawString.lowercased() {
                case "pain": self = .pain
                case "worn_teeth": self = .wornTeeth
                case "poor_esthetics": self = .poorEsthetics
                case "difficulty_chewing": self = .difficultyChewing
                default: self = .pain
            }
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(self.apiValue)
        }
    }
    
    enum CaseStatus: String, Codable {
        case active = "Active"
        case pending = "Pending Approval"
        case completed = "Completed"
        case archived = "Archived"
        
        var color: String {
            switch self {
            case .active: return "#07883b" // green
            case .pending: return "#f59e0b" // amber
            case .completed: return "#3b82f6" // blue
            case .archived: return "#6b7280" // gray
            }
        }
        
        var apiValue: String {
            switch self {
                case .active: return "active"
                case .pending: return "pending"
                case .completed: return "completed"
                case .archived: return "archived"
            }
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            let rawString = try container.decode(String.self)
            switch rawString.lowercased() {
                case "active": self = .active
                case "pending": self = .pending
                case "completed": self = .completed
                case "archived": self = .archived
                default: self = .active
            }
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(self.apiValue)
        }
    }
}

// MARK: - Sample Data
extension Case {
    static let sampleCases: [Case] = [
        Case(
            id: "2024001",
            patientName: "Mahi",
            patientId: "2024001",
            patientImageUrl: "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200&h=200&fit=crop",
            chiefComplaint: "Chief Complaint: Toothache",
            complaintType: .pain,
            additionalDetails: "Sharp pain in lower right molar, sensitivity to cold",
            medicalHistory: "No known allergies",
            status: .active,
            createdDate: Date().addingTimeInterval(-86400 * 5),
            lastUpdated: Date().addingTimeInterval(-3600),
            doctorId: "DR001",
            doctorName: "Dr. Tanu"
        ),
        Case(
            id: "2024002",
            patientName: "Prudhvi",
            patientId: "2024002",
            patientImageUrl: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&h=200&fit=crop",
            chiefComplaint: "Chief Complaint: Missing tooth",
            complaintType: .poorEsthetics,
            additionalDetails: "Missing upper front tooth after accident",
            medicalHistory: "Diabetic",
            status: .active,
            createdDate: Date().addingTimeInterval(-86400 * 3),
            lastUpdated: Date().addingTimeInterval(-7200),
            doctorId: "DR001",
            doctorName: "Dr. Tanu"
        ),
        Case(
            id: "2024003",
            patientName: "Raju",
            patientId: "2024003",
            patientImageUrl: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&h=200&fit=crop",
            chiefComplaint: "Chief Complaint: Discomfort",
            complaintType: .difficultyChewing,
            additionalDetails: "Difficulty chewing on left side",
            medicalHistory: "None",
            status: .pending,
            createdDate: Date().addingTimeInterval(-86400 * 2),
            lastUpdated: Date().addingTimeInterval(-1800),
            doctorId: "DR001",
            doctorName: "Dr. Tanu"
        )
    ]
}

// MARK: - Case Repository
class CaseRepository: ObservableObject {
    static let shared = CaseRepository()
    
    private let casesKey = "fmr_persistent_cases"
    
    @Published var cases: [Case] = []
    
    // Draft case for new submission flow
    @Published var draftPatientName: String = ""
    @Published var draftPatientAge: String = ""
    @Published var draftPatientGender: String = "Male"
    @Published var draftChiefComplaint: String = ""
    @Published var draftAdditionalDetails: String = ""
    
    // Doctor Info
    @Published var currentDoctorName: String = "Doctor"
    @Published var currentDoctorSpecialty: String = "Dentist"
    @Published var currentDoctorId: String = "DR001"
    
    private init() {
        loadCases()
    }
    
    func saveCases() {
        // Saved automatically via API now
    }
    
    func loadCases() {
        Task {
            do {
                let fetched = try await APIService.shared.getCases()
                await MainActor.run {
                    self.cases = fetched
                }
            } catch {
                print("Failed to load cases from backend: \(error)")
                await MainActor.run {
                    if self.cases.isEmpty {
                        self.cases = Case.sampleCases
                    }
                }
            }
        }
    }
    
    func addCase(fromDraft: Bool = true) {
        let gender = draftPatientGender.isEmpty ? "Male" : draftPatientGender
        let imageUrl = getImageUrl(for: gender)
        
        let newCase = Case(
            id: String(Int.random(in: 1000...9999)),
            patientName: draftPatientName.isEmpty ? "New Patient" : draftPatientName,
            patientId: String(Int.random(in: 2024004...2025000)),
            patientImageUrl: imageUrl,
            chiefComplaint: draftChiefComplaint.isEmpty ? "Chief Complaint: Evaluation" : "Chief Complaint: \(draftChiefComplaint)",
            complaintType: .poorEsthetics, 
            additionalDetails: draftAdditionalDetails,
            medicalHistory: "Age: \(draftPatientAge), Gender: \(draftPatientGender)",
            status: .active,
            createdDate: Date(),
            lastUpdated: Date(),
            doctorId: currentDoctorId,
            doctorName: currentDoctorName
        )
        
        Task {
            do {
                let savedCase = try await APIService.shared.createCase(newCase)
                await MainActor.run {
                    cases.insert(savedCase, at: 0)
                }
            } catch {
                print("Failed to save case to backend: \(error)")
                await MainActor.run {
                    cases.insert(newCase, at: 0)
                }
            }
        }
        
        // Add Notification
        NotificationRepository.shared.addNotification(
            title: "New Case Added",
            message: "Patient \(newCase.patientName) has been successfully registered (ID: \(newCase.patientId))."
        )
        
        // Reset draft
        draftPatientName = ""
        draftPatientAge = ""
        draftPatientGender = "Male"
        draftChiefComplaint = ""
        draftAdditionalDetails = ""
    }
    
    func getImageUrl(for gender: String) -> String {
        if gender.lowercased() == "female" {
            return [
                "https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&h=200&fit=crop",
                "https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&h=200&fit=crop",
                "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&h=200&fit=crop"
            ].randomElement()!
        } else {
            return [
                "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200&h=200&fit=crop",
                "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&h=200&fit=crop",
                "https://images.unsplash.com/photo-1530268729831-4b0b9e170218?w=200&h=200&fit=crop",
                "https://images.unsplash.com/photo-1552058544-f2b08422138a?w=200&h=200&fit=crop"
            ].randomElement()!
        }
    }
    
    func deleteCase(at offsets: IndexSet) {
        let casesToDelete = offsets.map { cases[$0] }
        cases.remove(atOffsets: offsets)
        
        for caseItem in casesToDelete {
            Task {
                do {
                    try await APIService.shared.deleteCase(id: caseItem.id)
                } catch {
                    print("Failed to delete case from backend: \(error)")
                }
            }
        }
    }
    
    func deleteCase(id: String) {
        cases.removeAll { $0.id == id }
        Task {
            do {
                try await APIService.shared.deleteCase(id: id)
            } catch {
                print("Failed to delete case from backend: \(error)")
            }
        }
    }
    
    func updateStatus(id: String, newStatus: Case.CaseStatus) {
        if let index = cases.firstIndex(where: { $0.id == id }) {
            let oldStatus = cases[index].status
            cases[index].status = newStatus
            cases[index].lastUpdated = Date()
            
            let updatedCase = cases[index]
            Task {
                do {
                    _ = try await APIService.shared.updateCase(updatedCase)
                } catch {
                    print("Failed to update case on backend: \(error)")
                }
            }
            
            // Trigger notifications for significant status changes
            if newStatus == .completed && oldStatus != .completed {
                NotificationRepository.shared.addNotification(
                    title: "Treatment Success",
                    message: "The treatment for \(cases[index].patientName) has been successfully finalized and marked as completed."
                )
            } else if newStatus == .active && oldStatus == .pending {
                NotificationRepository.shared.addNotification(
                    title: "Case Activated",
                    message: "The pending case for \(cases[index].patientName) is now Active."
                )
            }
        }
    }
    
    // Statistics
    var activeCount: Int { cases.filter { $0.status == .active }.count }
    var pendingCount: Int { cases.filter { $0.status == .pending }.count }
    var completedCount: Int { cases.filter { $0.status == .completed }.count }
}
