import Foundation
import SwiftUI
import Combine

@MainActor
class PortfolioManager: ObservableObject {
    @Published var userProfile: User?
    @Published var projects: [Project] = []
    @Published var selectedTheme: PortfolioTheme = PortfolioTheme.defaultThemes[0]
    @Published var analytics: PortfolioAnalytics?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        loadDefaultTheme()
    }
    
    private func loadDefaultTheme() {
        selectedTheme = PortfolioTheme.defaultThemes.first { $0.id == "minimal" } ?? PortfolioTheme.defaultThemes[0]
    }
    
    func loadUserPortfolio(userID: UUID) async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let profileTask = supabaseService.getUserProfile(userID: userID)
            async let projectsTask = supabaseService.getUserProjects(userID: userID)
            async let analyticsTask = supabaseService.getUserAnalytics(userID: userID)
            
            let (profile, userProjects, userAnalytics) = try await (profileTask, projectsTask, analyticsTask)
            
            await MainActor.run {
                self.userProfile = profile
                self.projects = userProjects.sorted { $0.order < $1.order }
                self.analytics = userAnalytics
                
                self.selectedTheme = PortfolioTheme.defaultThemes.first { $0.id == profile.selectedThemeID } ?? PortfolioTheme.defaultThemes[0]
                
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
    
    func updateProfile(_ profile: User) async throws {
        isLoading = true
        
        do {
            let updatedProfile = try await supabaseService.updateUserProfile(profile)
            await MainActor.run {
                self.userProfile = updatedProfile
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func addProject(_ project: Project) async throws {
        isLoading = true
        
        do {
            let newProject = try await supabaseService.addProject(project)
            await MainActor.run {
                self.projects.append(newProject)
                self.projects.sort { $0.order < $1.order }
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func updateProject(_ project: Project) async throws {
        isLoading = true
        
        do {
            let updatedProject = try await supabaseService.updateProject(project)
            await MainActor.run {
                if let index = self.projects.firstIndex(where: { $0.id == project.id }) {
                    self.projects[index] = updatedProject
                }
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func deleteProject(_ project: Project) async throws {
        isLoading = true
        
        do {
            try await supabaseService.deleteProject(project.id)
            await MainActor.run {
                self.projects.removeAll { $0.id == project.id }
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func reorderProjects(_ projects: [Project]) async throws {
        isLoading = true
        
        do {
            let reorderedProjects = try await supabaseService.reorderProjects(projects)
            await MainActor.run {
                self.projects = reorderedProjects.sorted { $0.order < $1.order }
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func updateTheme(_ theme: PortfolioTheme) async throws {
        guard var profile = userProfile else { return }
        
        isLoading = true
        
        do {
            profile.selectedThemeID = theme.id
            let updatedProfile = try await supabaseService.updateUserProfile(profile)
            
            await MainActor.run {
                self.userProfile = updatedProfile
                self.selectedTheme = theme
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func publishPortfolio() async throws {
        guard var profile = userProfile else { return }
        
        isLoading = true
        
        do {
            profile.isPublished = true
            let updatedProfile = try await supabaseService.updateUserProfile(profile)
            
            await MainActor.run {
                self.userProfile = updatedProfile
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func unpublishPortfolio() async throws {
        guard var profile = userProfile else { return }
        
        isLoading = true
        
        do {
            profile.isPublished = false
            let updatedProfile = try await supabaseService.updateUserProfile(profile)
            
            await MainActor.run {
                self.userProfile = updatedProfile
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func uploadImage(_ imageData: Data, type: ImageUploadType) async throws -> String {
        isLoading = true
        
        do {
            let imageURL = try await supabaseService.uploadImage(imageData, type: type)
            await MainActor.run {
                self.isLoading = false
            }
            return imageURL
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    var portfolioURL: String {
        guard let profile = userProfile else { return "" }
        return "https://clearfolio.io/\(profile.handle)"
    }
    
    var isPortfolioComplete: Bool {
        guard let profile = userProfile else { return false }
        return !profile.name.isEmpty &&
               !profile.title.isEmpty &&
               !profile.bio.isEmpty &&
               !profile.handle.isEmpty &&
               !projects.isEmpty
    }
}

enum ImageUploadType {
    case profileImage
    case projectCover
    case projectGallery
    
    var path: String {
        switch self {
        case .profileImage:
            return "profiles"
        case .projectCover:
            return "projects/covers"
        case .projectGallery:
            return "projects/gallery"
        }
    }
}