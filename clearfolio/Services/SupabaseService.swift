import Foundation
import Combine

class SupabaseService: ObservableObject {
    static let shared = SupabaseService()
    
    private let baseURL = "https://yrnnklsvaridyeynifys.supabase.co"
    private let apiKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlybm5rbHN2YXJpZHlleW5pZnlzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI4OTY2OTYsImV4cCI6MjA3ODQ3MjY5Nn0.rPZQROo9_DISXsmfcae0TKosojEDZwRIlEWUSSh9Jbs"
    private var authToken: String?
    
    // For testing purposes - enable mock mode
    private let isMockMode = false
    
    private init() {}
    
    private func makeRequest<T: Codable>(
        url: URL,
        method: HTTPMethod,
        body: Data? = nil,
        responseType: T.Type
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        
        if let authToken = authToken {
            request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw SupabaseError.invalidResponse
        }
        
        guard 200...299 ~= httpResponse.statusCode else {
            throw SupabaseError.httpError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try decoder.decode(responseType, from: data)
    }
    
    func getCurrentUser() async throws -> User? {
        // For now, return nil - auth will be handled by Apple Sign In flow
        return nil
    }
    
    func signInWithApple(
        identityToken: Data,
        authorizationCode: Data,
        fullName: PersonNameComponents?,
        email: String?
    ) async throws -> User {
        if isMockMode {
            // Create a mock user for testing
            try await Task.sleep(nanoseconds: 1_000_000_000) // Simulate network delay
            
            let mockUser = User(
                id: UUID(),
                handle: "",
                name: fullName?.givenName ?? "Test User",
                title: "",
                bio: "",
                profileImageURL: nil,
                socialLinks: [],
                selectedThemeID: "minimal",
                isPublished: false,
                createdAt: Date(),
                updatedAt: Date()
            )
            
            authToken = "mock_token_123"
            return mockUser
        }
        
        let url = URL(string: "\(baseURL)/auth/v1/token")!
        
        let requestBody = AppleAuthRequest(
            identityToken: String(data: identityToken, encoding: .utf8) ?? "",
            authorizationCode: String(data: authorizationCode, encoding: .utf8) ?? "",
            fullName: fullName,
            email: email
        )
        
        let bodyData = try JSONEncoder().encode(requestBody)
        let response = try await makeRequest(url: url, method: .POST, body: bodyData, responseType: AuthResponse.self)
        
        authToken = response.accessToken
        return response.user
    }
    
    func signOut() async throws {
        let url = URL(string: "\(baseURL)/auth/v1/logout")!
        let _: EmptyResponse = try await makeRequest(url: url, method: .POST, responseType: EmptyResponse.self)
        authToken = nil
    }
    
    func deleteAccount() async throws {
        let url = URL(string: "\(baseURL)/auth/v1/user")!
        let _: EmptyResponse = try await makeRequest(url: url, method: .DELETE, responseType: EmptyResponse.self)
        authToken = nil
    }
    
    func getUserProfile(userID: UUID) async throws -> User {
        if isMockMode {
            try await Task.sleep(nanoseconds: 500_000_000)
            
            return User(
                id: userID,
                handle: "testuser",
                name: "Test User",
                title: "iOS Developer",
                bio: "Building amazing apps with Swift",
                profileImageURL: nil,
                socialLinks: [
                    SocialLink(platform: .github, url: "https://github.com/testuser")
                ],
                selectedThemeID: "minimal",
                isPublished: false,
                createdAt: Date(),
                updatedAt: Date()
            )
        }
        
        let url = URL(string: "\(baseURL)/rest/v1/users?id=eq.\(userID)")!
        let profiles: [User] = try await makeRequest(url: url, method: .GET, responseType: [User].self)
        
        guard let profile = profiles.first else {
            throw SupabaseError.notFound
        }
        
        return profile
    }
    
    func updateUserProfile(_ user: User) async throws -> User {
        if isMockMode {
            try await Task.sleep(nanoseconds: 500_000_000)
            return user
        }
        
        let url = URL(string: "\(baseURL)/rest/v1/users?id=eq.\(user.id)")!
        let bodyData = try JSONEncoder().encode(user)
        let updatedUsers: [User] = try await makeRequest(url: url, method: .PATCH, body: bodyData, responseType: [User].self)
        
        guard let updatedUser = updatedUsers.first else {
            throw SupabaseError.updateFailed
        }
        
        return updatedUser
    }
    
    func getUserProjects(userID: UUID) async throws -> [Project] {
        if isMockMode {
            try await Task.sleep(nanoseconds: 500_000_000)
            
            return [
                Project(
                    id: UUID(),
                    title: "Weather App",
                    description: "A beautiful weather app built with SwiftUI",
                    coverImageURL: nil,
                    galleryImageURLs: [],
                    projectURL: "https://github.com/testuser/weather-app",
                    order: 0,
                    isVisible: true,
                    createdAt: Date(),
                    updatedAt: Date()
                ),
                Project(
                    id: UUID(),
                    title: "Task Manager",
                    description: "Simple and elegant task management app",
                    coverImageURL: nil,
                    galleryImageURLs: [],
                    projectURL: nil,
                    order: 1,
                    isVisible: true,
                    createdAt: Date(),
                    updatedAt: Date()
                )
            ]
        }
        
        let url = URL(string: "\(baseURL)/rest/v1/projects?user_id=eq.\(userID)&order=order.asc")!
        return try await makeRequest(url: url, method: .GET, responseType: [Project].self)
    }
    
    func addProject(_ project: Project) async throws -> Project {
        if isMockMode {
            try await Task.sleep(nanoseconds: 500_000_000)
            return project
        }
        
        let url = URL(string: "\(baseURL)/rest/v1/projects")!
        let bodyData = try JSONEncoder().encode(project)
        let newProjects: [Project] = try await makeRequest(url: url, method: .POST, body: bodyData, responseType: [Project].self)
        
        guard let newProject = newProjects.first else {
            throw SupabaseError.createFailed
        }
        
        return newProject
    }
    
    func updateProject(_ project: Project) async throws -> Project {
        if isMockMode {
            try await Task.sleep(nanoseconds: 500_000_000)
            return project
        }
        
        let url = URL(string: "\(baseURL)/rest/v1/projects?id=eq.\(project.id)")!
        let bodyData = try JSONEncoder().encode(project)
        let updatedProjects: [Project] = try await makeRequest(url: url, method: .PATCH, body: bodyData, responseType: [Project].self)
        
        guard let updatedProject = updatedProjects.first else {
            throw SupabaseError.updateFailed
        }
        
        return updatedProject
    }
    
    func deleteProject(_ projectID: UUID) async throws {
        if isMockMode {
            try await Task.sleep(nanoseconds: 500_000_000)
            return
        }
        
        let url = URL(string: "\(baseURL)/rest/v1/projects?id=eq.\(projectID)")!
        let _: EmptyResponse = try await makeRequest(url: url, method: .DELETE, responseType: EmptyResponse.self)
    }
    
    func reorderProjects(_ projects: [Project]) async throws -> [Project] {
        var reorderedProjects: [Project] = []
        
        for (index, project) in projects.enumerated() {
            var updatedProject = project
            updatedProject.order = index
            let updated = try await updateProject(updatedProject)
            reorderedProjects.append(updated)
        }
        
        return reorderedProjects
    }
    
    func getUserAnalytics(userID: UUID) async throws -> PortfolioAnalytics {
        if isMockMode {
            try await Task.sleep(nanoseconds: 500_000_000)
            
            return PortfolioAnalytics(
                userID: userID,
                totalViews: 142,
                uniqueVisitors: 89,
                topProjects: [],
                referrers: [],
                viewsThisWeek: 23,
                viewsThisMonth: 67,
                lastViewedAt: Date(),
                updatedAt: Date()
            )
        }
        
        let url = URL(string: "\(baseURL)/rest/v1/analytics?user_id=eq.\(userID)")!
        let analytics: [PortfolioAnalytics] = try await makeRequest(url: url, method: .GET, responseType: [PortfolioAnalytics].self)
        
        return analytics.first ?? PortfolioAnalytics(userID: userID)
    }
    
    func uploadImage(_ imageData: Data, type: ImageUploadType) async throws -> String {
        if isMockMode {
            try await Task.sleep(nanoseconds: 1_500_000_000) // Longer delay to simulate upload
            return "https://example.com/mock-image-url.jpg"
        }
        
        let fileName = "\(UUID().uuidString).jpg"
        let url = URL(string: "\(baseURL)/storage/v1/object/\(type.path)/\(fileName)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        
        if let authToken = authToken {
            request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        }
        
        request.httpBody = imageData
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw SupabaseError.uploadFailed
        }
        
        return "\(baseURL)/storage/v1/object/public/\(type.path)/\(fileName)"
    }
}

private struct AppleAuthRequest: Codable {
    let identityToken: String
    let authorizationCode: String
    let fullName: PersonNameComponents?
    let email: String?
}

private struct AuthResponse: Codable {
    let accessToken: String
    let user: User
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case user
    }
}

private struct EmptyResponse: Codable {}

private enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PATCH = "PATCH"
    case DELETE = "DELETE"
}

enum SupabaseError: LocalizedError {
    case invalidResponse
    case httpError(Int)
    case notFound
    case createFailed
    case updateFailed
    case uploadFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .notFound:
            return "Resource not found"
        case .createFailed:
            return "Failed to create resource"
        case .updateFailed:
            return "Failed to update resource"
        case .uploadFailed:
            return "Failed to upload file"
        }
    }
}