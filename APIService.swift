import Foundation

struct EmptyResponse: Decodable {}

class APIService {
    static let shared = APIService()
    private let baseURL = "http://172.25.86.207:8000"
    
    public let decoder: JSONDecoder = {
        let dec = JSONDecoder()
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        dec.dateDecodingStrategy = .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            // Try different formats to accommodate Python datetime outputs
            let formats = [
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSS",
                "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSS",
                "yyyy-MM-dd'T'HH:mm:ssZ",
                "yyyy-MM-dd'T'HH:mm:ss"
            ]
            
            for format in formats {
                formatter.dateFormat = format
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode date string \(dateString)")
        }
        return dec
    }()
    
    public let encoder: JSONEncoder = {
        let enc = JSONEncoder()
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        enc.dateEncodingStrategy = .formatted(formatter)
        return enc
    }()
    
    // MARK: - Generic Request Helper
    private func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        responseType: T.Type
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let body = body {
            request.httpBody = body
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            let backendError = try? JSONSerialization.jsonObject(with: data) as? [String: String]
            let errorMessage = backendError?["error"] ?? "Server Error"
            print("HTTP Error Response (\( (response as? HTTPURLResponse)?.statusCode ?? 0 )): \(errorMessage)")
            throw NSError(domain: "APIService", code: (response as? HTTPURLResponse)?.statusCode ?? 500, userInfo: [NSLocalizedDescriptionKey: errorMessage])
        }
        
        if T.self == EmptyResponse.self {
            return EmptyResponse() as! T
        }
        
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            // The original request snippet included SwiftUI @State variables and view modifiers
            // which are not applicable in this APIService class context.
            // The error handling logic below assumes these variables would be managed by a calling view.
            // To maintain syntactic correctness within this class, we'll just re-throw the error
            // after logging it, as the variables errorMessage and showError are not defined here.
            print("Decoding Error in \(endpoint): \(error)")
            throw error
        }
    }
    
    // MARK: - Auth
    func login(email: String, password: String) async throws -> [String: String] {
        let body = try JSONSerialization.data(withJSONObject: ["email": email, "password": password])
        return try await request(endpoint: "/login", method: "POST", body: body, responseType: [String: String].self)
    }
    
    func register(name: String, email: String, password: String, mobile: String, role: String, specialty: String, yearsOfExperience: String, clinicName: String) async throws -> RegistrationResponse {
        let body = try JSONSerialization.data(withJSONObject: [
            "name": name, 
            "email": email, 
            "password": password, 
            "mobile": mobile, 
            "role": role,
            "specialty": specialty,
            "yearsOfExperience": yearsOfExperience,
            "clinicName": clinicName
        ])
        
        return try await request(endpoint: "/register", method: "POST", body: body, responseType: RegistrationResponse.self)
    }

    func checkEmail(email: String) async throws -> EmptyResponse {
        let body = try JSONSerialization.data(withJSONObject: ["email": email])
        return try await request(endpoint: "/check-email", method: "POST", body: body, responseType: EmptyResponse.self)
    }

    func resetPassword(email: String, newPassword: String) async throws -> EmptyResponse {
        let body = try JSONSerialization.data(withJSONObject: ["email": email, "new_password": newPassword])
        return try await request(endpoint: "/reset-password", method: "POST", body: body, responseType: EmptyResponse.self)
    }
    
    // MARK: - Cases
    func getCases() async throws -> [Case] {
        return try await request(endpoint: "/cases", method: "GET", responseType: [Case].self)
    }
    
    func createCase(_ patientCase: Case) async throws -> Case {
        let body = try encoder.encode(patientCase)
        return try await request(endpoint: "/cases", method: "POST", body: body, responseType: Case.self)
    }
    
    func updateCase(_ patientCase: Case) async throws -> Case {
        let body = try encoder.encode(patientCase)
        return try await request(endpoint: "/cases/\(patientCase.id)", method: "PUT", body: body, responseType: Case.self)
    }
    
    func deleteCase(id: String) async throws {
        _ = try await request(endpoint: "/cases/\(id)", method: "DELETE", responseType: EmptyResponse.self)
    }
    
    // MARK: - Notifications
    func getNotifications() async throws -> [AppNotification] {
        return try await request(endpoint: "/notifications", method: "GET", responseType: [AppNotification].self)
    }
    
    func createNotification(_ notification: AppNotification) async throws -> AppNotification {
        let body = try encoder.encode(notification)
        return try await request(endpoint: "/notifications", method: "POST", body: body, responseType: AppNotification.self)
    }
    
    func clearNotifications() async throws {
        _ = try await request(endpoint: "/notifications", method: "DELETE", responseType: EmptyResponse.self)
    }
    
    // MARK: - Profile
    private var currentUserEmail: String {
        UserDefaults.standard.string(forKey: "userEmail") ?? ""
    }
    
    func getProfile() async throws -> DoctorProfile {
        let qs = "?email=\(currentUserEmail)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return try await request(endpoint: "/profile\(qs)", method: "GET", responseType: DoctorProfile.self)
    }
    
    func updateProfile(_ profile: DoctorProfile) async throws -> DoctorProfile {
        let qs = "?email=\(currentUserEmail)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let body = try encoder.encode(profile)
        return try await request(endpoint: "/profile\(qs)", method: "PUT", body: body, responseType: DoctorProfile.self)
    }
    
    // MARK: - AI Prediction
    func predict(image: Data, features: Case.ClinicalFeatures) async throws -> Case.AIResult {
        let url = URL(string: "\(baseURL)/predict")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(image)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add features JSON
        let featuresDict = features.toDictionary()
        let featuresData = try JSONSerialization.data(withJSONObject: featuresDict)
        let featuresString = String(data: featuresData, encoding: .utf8)!
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"features\"\r\n\r\n".data(using: .utf8)!)
        body.append(featuresString.data(using: .utf8)!)
        body.append("\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            let errorMsg = String(data: data, encoding: .utf8) ?? "Unknown AI Error"
            print("AI Prediction Error: \(errorMsg)")
            throw NSError(domain: "APIService.AI", code: 500, userInfo: [NSLocalizedDescriptionKey: errorMsg])
        }
        
        return try decoder.decode(Case.AIResult.self, from: data)
    }
}

// MARK: - Doctor Profile Model
struct DoctorProfile: Identifiable, Codable {
    var id: Int? = nil
    var fullName: String
    var selectedSpecialty: String
    var yearsOfExperience: String?
    var clinicName: String?
    var profileImageUrl: String?
}

struct RegistrationResponse: Codable {
    let id: Int?
    let message: String?
    let error: String?
}
