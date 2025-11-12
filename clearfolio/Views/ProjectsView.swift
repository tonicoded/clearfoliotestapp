import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var portfolioManager: PortfolioManager
    @State private var showingProjectEditor = false
    @State private var editingProject: Project?
    
    var body: some View {
        NavigationView {
            Group {
                if portfolioManager.projects.isEmpty {
                    emptyState
                } else {
                    projectsList
                }
            }
            .navigationTitle("Projects")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingProjectEditor = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingProjectEditor) {
                ProjectEditorView()
            }
            .sheet(item: $editingProject) { project in
                ProjectEditorView(project: project)
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                Text("No Projects Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Add your first project to start building your portfolio")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: { showingProjectEditor = true }) {
                Text("Add Project")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color.black)
                    .cornerRadius(25)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
    
    private var projectsList: some View {
        List {
            ForEach(portfolioManager.projects) { project in
                ProjectCard(project: project) {
                    editingProject = project
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowSeparator(.hidden)
            }
            .onDelete(perform: deleteProjects)
            .onMove(perform: moveProjects)
        }
        .listStyle(PlainListStyle())
    }
    
    private func deleteProjects(at offsets: IndexSet) {
        for index in offsets {
            let project = portfolioManager.projects[index]
            Task {
                try? await portfolioManager.deleteProject(project)
            }
        }
    }
    
    private func moveProjects(from source: IndexSet, to destination: Int) {
        var reorderedProjects = portfolioManager.projects
        reorderedProjects.move(fromOffsets: source, toOffset: destination)
        
        Task {
            try? await portfolioManager.reorderProjects(reorderedProjects)
        }
    }
}

struct ProjectCard: View {
    let project: Project
    let onEdit: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let coverImageURL = project.coverImageURL,
               let url = URL(string: coverImageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .overlay(
                            ProgressView()
                        )
                }
                .frame(height: 180)
                .clipped()
                .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(project.title)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if let projectURL = project.projectURL, !projectURL.isEmpty {
                        Image(systemName: "link")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Text(project.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                
                HStack {
                    if !project.galleryImageURLs.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "photo.on.rectangle.angled")
                                .font(.caption)
                            Text("\(project.galleryImageURLs.count) photos")
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: onEdit) {
                        Text("Edit")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .onTapGesture {
            onEdit()
        }
    }
}

#Preview {
    ProjectsView()
        .environmentObject(PortfolioManager())
}