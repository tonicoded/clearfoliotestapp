import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var isSigningIn = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Modern gradient background
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color(.sRGB, red: 0.05, green: 0.05, blue: 0.1, opacity: 1), location: 0),
                        .init(color: Color(.sRGB, red: 0.02, green: 0.02, blue: 0.05, opacity: 1), location: 1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                // Floating glass orbs in background
                FloatingOrb(size: 120, opacity: 0.03, offset: CGSize(width: -100, height: -200))
                FloatingOrb(size: 80, opacity: 0.02, offset: CGSize(width: 150, height: -100))
                FloatingOrb(size: 200, opacity: 0.01, offset: CGSize(width: -50, height: 300))
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Main content
                    VStack(spacing: 48) {
                        // Hero text section
                        VStack(spacing: 24) {
                            Text("ClearFolio")
                                .font(.system(size: 48, weight: .ultraLight, design: .default))
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white, .white.opacity(0.8)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .tracking(2)
                            
                            VStack(spacing: 8) {
                                Text("The simplest way to")
                                    .font(.system(size: 18, weight: .light))
                                    .foregroundColor(.white.opacity(0.6))
                                
                                Text("showcase your work")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.white.opacity(0.9))
                            }
                        }
                        
                        // Glass card with benefits
                        VStack(spacing: 20) {
                            BenefitRow(icon: "iphone", text: "Design on mobile")
                            BenefitRow(icon: "globe", text: "Share instantly")  
                            BenefitRow(icon: "sparkles", text: "Beautiful themes")
                        }
                        .padding(24)
                        .background {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(.white.opacity(0.1), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal, 32)
                    }
                    
                    Spacer()
                    
                    // Sign in button section
                    VStack(spacing: 20) {
                        SignInWithAppleButton(.signIn) { request in
                            request.requestedScopes = [.fullName, .email]
                        } onCompletion: { result in
                            Task {
                                await handleSignInResult(result)
                            }
                        }
                        .signInWithAppleButtonStyle(.whiteOutline)
                        .frame(height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 24)
                        .disabled(isSigningIn)
                        .scaleEffect(isSigningIn ? 0.96 : 1.0)
                        .opacity(isSigningIn ? 0.7 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSigningIn)
                        .shadow(color: .white.opacity(0.1), radius: 10, x: 0, y: 4)
                        
                        Text("Secure sign in with Apple ID")
                            .font(.system(size: 14, weight: .light))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
                
                // Loading overlay
                if isSigningIn {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.2)
                        
                        Text("Signing in...")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    }
                    .padding(32)
                    .background {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.black.opacity(0.8))
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                    }
                }
            }
        }
        .alert("Sign In Error", isPresented: .constant(authManager.errorMessage != nil)) {
            Button("OK") {
                authManager.errorMessage = nil
            }
        } message: {
            Text(authManager.errorMessage ?? "")
        }
    }
    
    private func handleSignInResult(_ result: Result<ASAuthorization, Error>) async {
        await MainActor.run {
            isSigningIn = true
        }
        
        do {
            try await authManager.signInWithApple()
        } catch {
            print("Sign in failed: \(error)")
        }
        
        await MainActor.run {
            isSigningIn = false
        }
    }
}

// Custom components for the new design
struct FloatingOrb: View {
    let size: CGFloat
    let opacity: Double
    let offset: CGSize
    @State private var isAnimating = false
    
    var body: some View {
        Circle()
            .fill(.white.opacity(opacity))
            .frame(width: size, height: size)
            .blur(radius: size * 0.3)
            .offset(offset)
            .scaleEffect(isAnimating ? 1.2 : 0.8)
            .animation(
                .easeInOut(duration: Double.random(in: 3...6))
                .repeatForever(autoreverses: true),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
}

struct BenefitRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(.white.opacity(0.1))
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                )
            
            Text(text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
        }
    }
}

#Preview {
    WelcomeView()
        .environmentObject(AuthenticationManager())
}