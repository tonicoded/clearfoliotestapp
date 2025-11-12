import Foundation

struct Project: Codable, Identifiable {
    let id: UUID
    var title: String
    var description: String
    var coverImageURL: String?
    var galleryImageURLs: [String]
    var projectURL: String?
    var order: Int
    var isVisible: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        title: String = "",
        description: String = "",
        coverImageURL: String? = nil,
        galleryImageURLs: [String] = [],
        projectURL: String? = nil,
        order: Int = 0,
        isVisible: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.coverImageURL = coverImageURL
        self.galleryImageURLs = galleryImageURLs
        self.projectURL = projectURL
        self.order = order
        self.isVisible = isVisible
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    var hasImages: Bool {
        coverImageURL != nil || !galleryImageURLs.isEmpty
    }
    
    var allImageURLs: [String] {
        var urls: [String] = []
        if let coverURL = coverImageURL {
            urls.append(coverURL)
        }
        urls.append(contentsOf: galleryImageURLs)
        return urls
    }
}