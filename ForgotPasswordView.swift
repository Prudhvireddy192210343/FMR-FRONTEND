import SwiftUI

struct ForgotPasswordView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var emailOrPhone = ""
    @State private var navigateToReset = false
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showError = false

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {

                    Image("forgot_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .padding(.horizontal, 20)
                        .padding(.top, 10)

                    Text("Forgot Password")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)

                    Text("Enter your email or phone to verify your account and reset your password.")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)

                    TextField("Email or Mobile Number", text: $emailOrPhone)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .padding()
                        .frame(height: 55)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal, 20)

                    Button {
                        handleVerifyEmail()
                    } label: {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Verify Email")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.blue)
                                .cornerRadius(12)
                        }
                    }
                    .disabled(emailOrPhone.isEmpty || isLoading)
                    .padding(.horizontal, 20)
                    .buttonStyle(.plain)

                    Button { dismiss() } label: {
                        Text("Back to Login")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .underline()
                    }
                    .buttonStyle(.plain)

                    Spacer().frame(height: 30)
                }
            }
        }
        .background(Color.white.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $navigateToReset) {
            CreateNewPasswordView(email: emailOrPhone)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func handleVerifyEmail() {
        guard !emailOrPhone.isEmpty else { return }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                _ = try await APIService.shared.checkEmail(email: emailOrPhone)
                await MainActor.run {
                    isLoading = false
                    navigateToReset = true
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}
