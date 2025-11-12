import Foundation

struct PortfolioAnalytics: Codable {
    let userID: UUID
    var totalViews: Int
    var uniqueVisitors: Int
    var topProjects: [ProjectAnalytics]
    var referrers: [Referrer]
    var viewsThisWeek: Int
    var viewsThisMonth: Int
    var lastViewedAt: Date?
    var updatedAt: Date
    
    init(
        userID: UUID,
        totalViews: Int = 0,
        uniqueVisitors: Int = 0,
        topProjects: [ProjectAnalytics] = [],
        referrers: [Referrer] = [],
        viewsThisWeek: Int = 0,
        viewsThisMonth: Int = 0,
        lastViewedAt: Date? = nil,
        updatedAt: Date = Date()
    ) {
        self.userID = userID
        self.totalViews = totalViews
        self.uniqueVisitors = uniqueVisitors
        self.topProjects = topProjects
        self.referrers = referrers
        self.viewsThisWeek = viewsThisWeek
        self.viewsThisMonth = viewsThisMonth
        self.lastViewedAt = lastViewedAt
        self.updatedAt = updatedAt
    }
}

struct ProjectAnalytics: Codable, Identifiable {
    let id: UUID
    let projectID: UUID
    var views: Int
    var clicks: Int
    var lastViewedAt: Date?
    
    init(
        id: UUID = UUID(),
        projectID: UUID,
        views: Int = 0,
        clicks: Int = 0,
        lastViewedAt: Date? = nil
    ) {
        self.id = id
        self.projectID = projectID
        self.views = views
        self.clicks = clicks
        self.lastViewedAt = lastViewedAt
    }
}

struct Referrer: Codable, Identifiable {
    let id: UUID
    var source: String
    var views: Int
    var lastReferredAt: Date
    
    init(
        id: UUID = UUID(),
        source: String,
        views: Int = 1,
        lastReferredAt: Date = Date()
    ) {
        self.id = id
        self.source = source
        self.views = views
        self.lastReferredAt = lastReferredAt
    }
    
    var displaySource: String {
        if source.contains("instagram") { return "Instagram" }
        if source.contains("twitter") { return "Twitter" }
        if source.contains("linkedin") { return "LinkedIn" }
        if source.contains("github") { return "GitHub" }
        if source.isEmpty || source == "direct" { return "Direct" }
        return source.capitalized
    }
}