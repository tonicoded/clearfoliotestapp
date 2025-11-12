import SwiftUI
import PhotosUI

struct ProjectEditorView: View {
    @EnvironmentObject var portfolioManager: PortfolioManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var project: Project
    @State private var selectedCoverPhoto: PhotosPickerItem?
    @State private var selectedGalleryPhotos: [PhotosPickerItem] = []
    @State private var coverImage: UIImage?
    @State private var galleryImages: [UIImage] = []
    @State private var isUploading = false
    @State private var uploadProgress: Double = 0
    
    private let isEditing: Bool
    
    init(project: Project? = nil) {
        if let project = project {
            _project = State(initialValue: project)
            isEditing = true
        } else {
            _project = State(initialValue: Project())
            isEditing = false
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Basic Information") {
                    TextField("Project Title", text: $project.title)
                    
                    TextField("Description", text: $project.description, axis: .vertical)
                        .lineLimit(3...8)
                }
                
                Section("Cover Image") {
                    if let coverImage = coverImage {
                        Image(uiImage: coverImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 200)
                            .clipped()
                            .cornerRadius(12)
                    } else if let coverImageURL = project.coverImageURL,
                             let url = URL(string: coverImageURL) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            Rectangle()
                                .fill(Color(.systemGray5))
                                .overlay(ProgressView())
                        }
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(12)
                    }
                    
                    PhotosPicker(selection: $selectedCoverPhoto, matching: .images) {
                        HStack {
                            Image(systemName: "photo")
                            Text(project.coverImageURL != nil ? "Change Cover Image" : "Add Cover Image")
                        }
                        .foregroundColor(.blue)
                    }
                    .disabled(isUploading)
                }
                
                Section("Gallery Images") {
                    if !galleryImages.isEmpty || !project.galleryImageURLs.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(galleryImages.indices, id: \.self) { index in
                                    Image(uiImage: galleryImages[index])
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 120, height: 120)
                                        .clipped()
                                        .cornerRadius(8)
                                        .overlay(
                                            Button(action: {
                                                galleryImages.remove(at: index)
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.white)
                                                    .background(Circle().fill(Color.black.opacity(0.6)))
                                            },
                                            alignment: .topTrailing
                                        )
                                }
                                
                                ForEach(project.galleryImageURLs, id: \.self) { imageURL in
                                    AsyncImage(url: URL(string: imageURL)) { image in
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                    } placeholder: {
                                        Rectangle()
                                            .fill(Color(.systemGray5))
                                            .overlay(ProgressView())
                                    }
                                    .frame(width: 120, height: 120)
                                    .clipped()
                                    .cornerRadius(8)
                                    .overlay(
                                        Button(action: {
                                            project.galleryImageURLs.removeAll { $0 == imageURL }
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.white)
                                                .background(Circle().fill(Color.black.opacity(0.6)))
                                        },
                                        alignment: .topTrailing
                                    )
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                    
                    PhotosPicker(selection: $selectedGalleryPhotos, 
                               maxSelectionCount: 10,
                               matching: .images) {
                        HStack {
                            Image(systemName: "photo.on.rectangle.angled")
                            Text("Add Gallery Images")
                        }
                        .foregroundColor(.blue)
                    }
                    .disabled(isUploading)
                }
                
                Section("Project Link") {
                    TextField("https://...", text: Binding(
                        get: { project.projectURL ?? "" },
                        set: { project.projectURL = $0.isEmpty ? nil : $0 }
                    ))
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .keyboardType(.URL)
                    
                    Text("Optional: Link to your project, repository, or website")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if isUploading {
                    Section {
                        VStack(spacing: 8) {
                            ProgressView(value: uploadProgress)
                            Text("Uploading images... \(Int(uploadProgress * 100))%")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Project" : "New Project")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Update" : "Add") {
                        saveProject()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValidProject || isUploading)
                }
            }
            .onChange(of: selectedCoverPhoto) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run {
                            coverImage = image
                        }
                    }
                }
            }
            .onChange(of: selectedGalleryPhotos) { _, newItems in
                Task {
                    var newImages: [UIImage] = []
                    for item in newItems {
                        if let data = try? await item.loadTransferable(type: Data.self),
                           let image = UIImage(data: data) {
                            newImages.append(image)
                        }
                    }
                    await MainActor.run {
                        galleryImages.append(contentsOf: newImages)
                        selectedGalleryPhotos.removeAll()
                    }
                }
            }
        }
    }
    
    private var isValidProject: Bool {
        !project.title.isEmpty && !project.description.isEmpty
    }
    
    private func saveProject() {
        Task {
            isUploading = true
            uploadProgress = 0
            
            do {
                if let coverImage = coverImage {
                    let imageData = coverImage.jpegData(compressionQuality: 0.8) ?? Data()
                    let coverURL = try await portfolioManager.uploadImage(imageData, type: .projectCover)
                    project.coverImageURL = coverURL
                    uploadProgress = 0.3
                }
                
                if !galleryImages.isEmpty {
                    var galleryURLs: [String] = []
                    for (index, image) in galleryImages.enumerated() {
                        let imageData = image.jpegData(compressionQuality: 0.7) ?? Data()
                        let imageURL = try await portfolioManager.uploadImage(imageData, type: .projectGallery)
                        galleryURLs.append(imageURL)
                        
                        let progress = 0.3 + (0.6 * Double(index + 1) / Double(galleryImages.count))
                        await MainActor.run {
                            uploadProgress = progress
                        }
                    }
                    project.galleryImageURLs.append(contentsOf: galleryURLs)
                }
                
                uploadProgress = 0.9
                
                if isEditing {
                    try await portfolioManager.updateProject(project)
                } else {
                    project.order = portfolioManager.projects.count
                    try await portfolioManager.addProject(project)
                }
                
                await MainActor.run {
                    uploadProgress = 1.0
                    isUploading = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isUploading = false
                    uploadProgress = 0
                }
                print("Failed to save project: \(error)")
            }
        }
    }
}

#Preview {
    ProjectEditorView()
        .environmentObject(PortfolioManager())
}