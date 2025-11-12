import SwiftUI

struct OnboardingFlow: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var portfolioManager: PortfolioManager
    @State private var currentStep = 0
    @State private var userProfile = User()
    @State private var isLoading = false
    
    private let totalSteps = 4
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack {
                    ProgressBar(currentStep: currentStep, totalSteps: totalSteps)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    switch currentStep {
                    case 0:
                        WelcomeStep(nextAction: nextStep)
                    case 1:
                        HandleStep(userProfile: $userProfile, nextAction: nextStep)
                    case 2:
                        ProfileStep(userProfile: $userProfile, nextAction: nextStep)
                    case 3:
                        CompletionStep(userProfile: $userProfile, finishAction: finishOnboarding)
                    default:
                        EmptyView()
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
            .overlay(
                Group {
                    if isLoading {
                        LoadingOverlay()
                    }
                }
            )
        }
    }
    
    private func nextStep() {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep += 1
        }
    }
    
    private func finishOnboarding() {
        Task {
            isLoading = true
            
            do {
                let userID = authManager.currentUser?.id ?? UUID()
                let newUser = User(
                    id: userID,
                    handle: userProfile.handle,
                    name: userProfile.name,
                    title: userProfile.title,
                    bio: userProfile.bio,
                    profileImageURL: userProfile.profileImageURL,
                    socialLinks: userProfile.socialLinks,
                    selectedThemeID: userProfile.selectedThemeID,
                    isPublished: userProfile.isPublished,
                    createdAt: Date(),
                    updatedAt: Date()
                )
                try await portfolioManager.updateProfile(newUser)
                await portfolioManager.loadUserPortfolio(userID: userID)
            } catch {
                print("Failed to complete onboarding: \(error)")
            }
            
            isLoading = false
        }
    }
}

struct ProgressBar: View {
    let currentStep: Int
    let totalSteps: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalSteps, id: \.self) { step in
                Rectangle()
                    .fill(step <= currentStep ? Color.black : Color.gray.opacity(0.3))
                    .frame(height: 4)
                    .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 2))
    }
}

struct WelcomeStep: View {
    let nextAction: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "sparkles")
                    .font(.system(size: 80))
                    .foregroundColor(.black)
                
                Text("Welcome to ClearFolio!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("Let's set up your portfolio in just a few steps. You'll have a beautiful website ready in minutes.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
            
            Button(action: nextAction) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.black)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }
}

struct HandleStep: View {
    @Binding var userProfile: User
    let nextAction: () -> Void
    @State private var handleText = ""
    @State private var isCheckingAvailability = false
    @State private var isAvailable: Bool? = nil
    
    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 16) {
                Text("Choose your handle")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("This will be your portfolio URL:\nclearfolio.io/yourhandle")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal)
            
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("clearfolio.io/")
                            .foregroundColor(.secondary)
                        
                        TextField("yourhandle", text: $handleText)
                            .textFieldStyle(PlainTextFieldStyle())
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    if let isAvailable = isAvailable {
                        HStack {
                            Image(systemName: isAvailable ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(isAvailable ? .green : .red)
                            
                            Text(isAvailable ? "Handle is available!" : "Handle is taken")
                                .font(.caption)
                                .foregroundColor(isAvailable ? .green : .red)
                        }
                    }
                }
                .padding(.horizontal, 32)
                
                Text("Use letters, numbers, and dashes only")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: {
                userProfile.handle = handleText
                nextAction()
            }) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(isValidHandle ? Color.black : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(!isValidHandle)
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
        .onChange(of: handleText) { _, newValue in
            checkHandleAvailability(newValue)
        }
    }
    
    private var isValidHandle: Bool {
        !handleText.isEmpty && 
        handleText.count >= 3 && 
        handleText.count <= 30 &&
        handleText.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" } &&
        (isAvailable == true)
    }
    
    private func checkHandleAvailability(_ handle: String) {
        guard !handle.isEmpty, handle.count >= 3 else {
            isAvailable = nil
            return
        }
        
        isCheckingAvailability = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isAvailable = !["admin", "api", "www", "test"].contains(handle.lowercased())
            isCheckingAvailability = false
        }
    }
}

struct ProfileStep: View {
    @Binding var userProfile: User
    let nextAction: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 16) {
                Text("Tell us about yourself")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("This information will appear on your portfolio")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Full Name")
                        .font(.headline)
                    
                    TextField("John Doe", text: $userProfile.name)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Title/Role")
                        .font(.headline)
                    
                    TextField("iOS Developer", text: $userProfile.title)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Bio")
                        .font(.headline)
                    
                    TextField("Tell people what you do...", text: $userProfile.bio, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .lineLimit(3...6)
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            Button(action: nextAction) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(isValidProfile ? Color.black : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(!isValidProfile)
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }
    
    private var isValidProfile: Bool {
        !userProfile.name.isEmpty && 
        !userProfile.title.isEmpty && 
        !userProfile.bio.isEmpty
    }
}

struct CompletionStep: View {
    @Binding var userProfile: User
    let finishAction: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)
                
                Text("You're all set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your portfolio will be available at:")
                    .font(.body)
                    .foregroundColor(.secondary)
                
                Text("clearfolio.io/\(userProfile.handle)")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            }
            
            Spacer()
            
            Button(action: finishAction) {
                Text("Create Portfolio")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.black)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }
}

struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.5)
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                
                Text("Creating your portfolio...")
                    .foregroundColor(.white)
                    .font(.headline)
            }
            .padding(32)
            .background(Color.black.opacity(0.8))
            .cornerRadius(16)
        }
    }
}

#Preview {
    OnboardingFlow()
        .environmentObject(AuthenticationManager())
        .environmentObject(PortfolioManager())
}