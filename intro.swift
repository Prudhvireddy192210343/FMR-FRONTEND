import SwiftUI

struct IntroView: View {
    @State private var goToSplash1 = false
    @State private var opacity: Double = 0.0
    @State private var progress: CGFloat = 0.0
    @State private var breathingScale: CGFloat = 1.0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(red: 0.1, green: 0.11, blue: 0.13)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top Text
                    Text("SYSTEM CORE ACTIVE")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    Spacer()
                    
                    // Central Image
                    ZStack {
                        Image("tooth_ai")
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(16)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 20)
                    }
                    .scaleEffect(breathingScale)
                    
                    Spacer()
                    
                    // Texts below image
                    VStack(spacing: 14) {
                        Text("DENTAPLAN AI")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                            .tracking(1)
                        
                        Text("ADVANCED DIGITAL PROSTHETICS")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.bottom, 40)
                    
                    // Status and Progress bar
                    VStack(alignment: .leading, spacing: 12) {
                        Text("STATUS: INITIALIZING SYSTEM...")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.white.opacity(0.3))
                                    .frame(height: 6)
                                
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.white)
                                    .frame(width: geometry.size.width * progress, height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                    
                    // Footer
                    Text("HIPAA COMPLIANT ARCHITECTURE")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.gray)
                        .padding(.bottom, 20)
                }
                .opacity(opacity)
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.8)) {
                    opacity = 1.0
                }
                
                withAnimation(.easeInOut(duration: 2.5)) {
                    progress = 1.0
                }
                
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    breathingScale = 1.02
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                    goToSplash1 = true
                }
            }
            .navigationDestination(isPresented: $goToSplash1) {
                SplashOneView()
            }
        }
    }
}

// MARK: - Preview
#Preview {
    IntroView()
}

