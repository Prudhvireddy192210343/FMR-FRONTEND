import SwiftUI

struct ClinicianLoginView: View {

    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false

    // ✅ Navigation trigger
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @AppStorage("userEmail") private var userEmail = ""
    @AppStorage("selectedTab") private var selectedTab = 0

    // ✅ optional error text
    @State private var errorText: String? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {



                // Logos at top (Corners)
                HStack {
                    Image("saveetha_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                    
                    Spacer()
                    
                    Image("sse_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 80)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)

                // Title
                Text("Clinician Login")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.top, 20)

                // Logo Card
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.05, green: 0.18, blue: 0.25),
                            Color(red: 0.02, green: 0.10, blue: 0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    Image("app_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140)
                }
                .frame(height: 200)
                .cornerRadius(18)
                .padding(.horizontal)

                // Welcome
                VStack(spacing: 6) {
                    Text("Welcome Back")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.appPrimaryText)

                    Text("Sign in to access rehabilitation plans")
                        .font(.subheadline)
                        .foregroundColor(.appSecondaryText)
                }

                // ✅ error message
                if let errorText {
                    Text(errorText)
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                // Email
                HStack {
                    TextField("Enter professional email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)

                    Image(systemName: "envelope")
                        .foregroundColor(.appSecondaryText)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(14)

                // Password
                HStack {
                    if showPassword {
                        TextField("Enter your password", text: $password)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                    } else {
                        SecureField("Enter your password", text: $password)
                    }

                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundColor(.appSecondaryText)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(14)

                // Forgot Password → Navigate to ForgotPasswordView
                NavigationLink {
                    ForgotPasswordView()
                } label: {
                    Text("Forgot Password?")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundColor(.blue)
                        .font(.system(size: 14, weight: .medium))
                }
                .buttonStyle(.plain)

                // ✅ Login → DoctorHomeView
                Button {
                    errorText = nil

                    let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
                    let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

                    guard !trimmedEmail.isEmpty else {
                        errorText = "Please enter your email."
                        return
                    }

                    guard !trimmedPassword.isEmpty else {
                        errorText = "Please enter your password."
                        return
                    }

                    Task {
                        do {
                            _ = try await APIService.shared.login(email: trimmedEmail, password: trimmedPassword)
                            await MainActor.run {
                                userEmail = trimmedEmail
                                selectedTab = 0
                                isLoggedIn = true
                            }
                        } catch {
                            await MainActor.run {
                                errorText = "Login failed. Please check your credentials."
                            }
                        }
                    }

                } label: {
                    Text("Login")
                        .frame(maxWidth: .infinity, minHeight: 55)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .font(.headline)
                        .cornerRadius(16)
                }
                .buttonStyle(.plain)

                Text("OR")
                    .foregroundColor(.appSecondaryText)
                    .font(.footnote.bold())

                // Sign Up → SignUpView
                NavigationLink {
                    SignUpView()
                } label: {
                    HStack {
                        Image(systemName: "person")
                        Text("Sign Up")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity, minHeight: 55)
                    .background(Color(.systemGray6))
                    .foregroundColor(.appPrimaryText)
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.appBorder, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)

                // Powered by text
                Text("Powered by SIMATS Engineering")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.appBackground)
        .navigationBarHidden(true)
    }
}

#Preview {
    NavigationStack {
        ClinicianLoginView()
    }
}
