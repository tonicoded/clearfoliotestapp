import SwiftUI
import PhotosUI

struct ProfileEditorView: View {
    @EnvironmentObject var portfolioManager: PortfolioManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var editedProfile: User
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var isUploading = false
    @State private var showingAddSocialLink = false
    @State private var newSocialLink = SocialLink(platform: .github, url: "")
    
    init() {
        _editedProfile = State(initialValue: User())
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    profileImageSection
                }
                
                Section("Basic Information") {
                    TextField("Full Name", text: $editedProfile.name)
                    TextField("Title/Role", text: $editedProfile.title)
                    TextField("Bio", text: $editedProfile.bio, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Portfolio URL") {
                    HStack {
                        Text("clearfolio.io/")
                            .foregroundColor(.secondary)
                        TextField("handle", text: $editedProfile.handle)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                }
                
                Section("Social Links") {
                    ForEach(editedProfile.socialLinks) { socialLink in
                        SocialLinkRow(socialLink: socialLink) {
                            removeSocialLink(socialLink)
                        }
                    }
                    
                    Button(action: { showingAddSocialLink = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Social Link")
                        }
                        .foregroundColor(.blue)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValidProfile || isUploading)
                }
            }
            .onAppear {
                if let profile = portfolioManager.userProfile {
                    editedProfile = profile
                }
            }
            .sheet(isPresented: $showingAddSocialLink) {
                AddSocialLinkView(socialLink: $newSocialLink) { link in
                    editedProfile.socialLinks.append(link)
                    newSocialLink = SocialLink(platform: .github, url: "")
                }
            }
            .onChange(of: selectedPhoto) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        profileImage = image
                        await uploadProfileImage(data)
                    }
                }
            }
        }
    }
    
    private var profileImageSection: some View {
        HStack {
            Spacer()
            
            VStack(spacing: 16) {
                if let profileImage = profileImage {
                    Image(uiImage: profileImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                } else if let imageURL = editedProfile.profileImageURL,
                         let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Circle()
                            .fill(Color(.systemGray5))
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                            )
                    }
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color(.systemGray5))
                        .frame(width: 120, height: 120)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                        )
                }
                
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Text(isUploading ? "Uploading..." : "Change Photo")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                .disabled(isUploading)
            }
            
            Spacer()
        }
    }
    
    private var isValidProfile: Bool {
        !editedProfile.name.isEmpty &&
        !editedProfile.title.isEmpty &&
        !editedProfile.bio.isEmpty &&
        !editedProfile.handle.isEmpty
    }
    
    private func uploadProfileImage(_ data: Data) async {
        isUploading = true
        
        do {
            let imageURL = try await portfolioManager.uploadImage(data, type: .profileImage)
            await MainActor.run {
                editedProfile.profileImageURL = imageURL
                isUploading = false
            }
        } catch {
            await MainActor.run {
                isUploading = false
            }
        }
    }
    
    private func saveProfile() {
        Task {
            do {
                try await portfolioManager.updateProfile(editedProfile)
                await MainActor.run {
                    dismiss()
                }
            } catch {
                print("Failed to save profile: \(error)")
            }
        }
    }
    
    private func removeSocialLink(_ socialLink: SocialLink) {
        editedProfile.socialLinks.removeAll { $0.id == socialLink.id }
    }
}

struct SocialLinkRow: View {
    let socialLink: SocialLink
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: socialLink.platform.iconName)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(socialLink.platform.displayName)
                    .font(.headline)
                
                Text(socialLink.url)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.red)
            }
        }
    }
}

struct AddSocialLinkView: View {
    @Binding var socialLink: SocialLink
    let onAdd: (SocialLink) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Platform") {
                    Picker("Platform", selection: $socialLink.platform) {
                        ForEach(SocialPlatform.allCases, id: \.self) { platform in
                            HStack {
                                Image(systemName: platform.iconName)
                                Text(platform.displayName)
                            }
                            .tag(platform)
                        }
                    }
                }
                
                Section("URL") {
                    TextField("Enter URL", text: $socialLink.url)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .keyboardType(.URL)
                }
            }
            .navigationTitle("Add Social Link")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        onAdd(socialLink)
                        dismiss()
                    }
                    .disabled(!isValidURL)
                }
            }
        }
    }
    
    private var isValidURL: Bool {
        !socialLink.url.isEmpty && socialLink.url.contains(".")
    }
}

#Preview {
    ProfileEditorView()
        .environmentObject(PortfolioManager())
}