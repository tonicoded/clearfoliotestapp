import Foundation

struct User: Codable, Identifiable {
    let id: UUID
    var handle: String
    var name: String
    var title: String
    var bio: String
    var profileImageURL: String?
    var socialLinks: [SocialLink]
    var selectedThemeID: String
    var isPublished: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        handle: String = "",
        name: String = "",
        title: String = "",
        bio: String = "",
        profileImageURL: String? = nil,
        socialLinks: [SocialLink] = [],
        selectedThemeID: String = "default",
        isPublished: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.handle = handle
        self.name = name
        self.title = title
        self.bio = bio
        self.profileImageURL = profileImageURL
        self.socialLinks = socialLinks
        self.selectedThemeID = selectedThemeID
        self.isPublished = isPublished
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

struct SocialLink: Codable, Identifiable {
    let id: UUID
    var platform: SocialPlatform
    var url: String
    
    init(id: UUID = UUID(), platform: SocialPlatform, url: String) {
        self.id = id
        self.platform = platform
        self.url = url
    }
}

enum SocialPlatform: String, CaseIterable, Codable {
    case github = "github"
    case linkedin = "linkedin"
    case instagram = "instagram"
    case twitter = "twitter"
    case website = "website"
    case behance = "behance"
    case dribbble = "dribbble"
    case youtube = "youtube"
    
    var displayName: String {
        switch self {
        case .github: return "GitHub"
        case .linkedin: return "LinkedIn"
        case .instagram: return "Instagram"
        case .twitter: return "Twitter"
        case .website: return "Website"
        case .behance: return "Behance"
        case .dribbble: return "Dribbble"
        case .youtube: return "YouTube"
        }
    }
    
    var iconName: String {
        switch self {
        case .github: return "github"
        case .linkedin: return "linkedin"
        case .instagram: return "camera"
        case .twitter: return "twitter"
        case .website: return "link"
        case .behance: return "behance"
        case .dribbble: return "dribbble"
        case .youtube: return "play.rectangle"
        }
    }
}