import SwiftUI

struct PortfolioTheme: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let primaryColor: String
    let secondaryColor: String
    let backgroundColor: String
    let textColor: String
    let cardStyle: CardStyle
    let typography: Typography
    let spacing: Spacing
    let isNew: Bool
    let isPremium: Bool
    
    enum CardStyle: String, Codable, CaseIterable {
        case clean = "clean"
        case rounded = "rounded"
        case shadow = "shadow"
        case outlined = "outlined"
        case glass = "glass"
        
        var cornerRadius: CGFloat {
            switch self {
            case .clean: return 0
            case .rounded: return 12
            case .shadow: return 8
            case .outlined: return 8
            case .glass: return 16
            }
        }
        
        var shadowRadius: CGFloat {
            switch self {
            case .clean: return 0
            case .rounded: return 0
            case .shadow: return 8
            case .outlined: return 0
            case .glass: return 4
            }
        }
    }
    
    struct Typography: Codable {
        let headerFont: String
        let bodyFont: String
        let headerSize: CGFloat
        let bodySize: CGFloat
        let lineSpacing: CGFloat
        
        static let `default` = Typography(
            headerFont: "SF Pro Display",
            bodyFont: "SF Pro Text",
            headerSize: 24,
            bodySize: 16,
            lineSpacing: 1.2
        )
    }
    
    struct Spacing: Codable {
        let small: CGFloat
        let medium: CGFloat
        let large: CGFloat
        let extraLarge: CGFloat
        
        static let `default` = Spacing(
            small: 8,
            medium: 16,
            large: 24,
            extraLarge: 32
        )
    }
}

extension PortfolioTheme {
    static let defaultThemes: [PortfolioTheme] = [
        PortfolioTheme(
            id: "minimal",
            name: "Minimal",
            description: "Clean and simple",
            primaryColor: "#000000",
            secondaryColor: "#6B7280",
            backgroundColor: "#FFFFFF",
            textColor: "#111827",
            cardStyle: .clean,
            typography: .default,
            spacing: .default,
            isNew: false,
            isPremium: false
        ),
        PortfolioTheme(
            id: "modern",
            name: "Modern",
            description: "Rounded corners and subtle shadows",
            primaryColor: "#3B82F6",
            secondaryColor: "#6366F1",
            backgroundColor: "#F8FAFC",
            textColor: "#1E293B",
            cardStyle: .rounded,
            typography: .default,
            spacing: .default,
            isNew: false,
            isPremium: false
        ),
        PortfolioTheme(
            id: "dark",
            name: "Dark",
            description: "Dark theme with accent colors",
            primaryColor: "#F59E0B",
            secondaryColor: "#EF4444",
            backgroundColor: "#0F172A",
            textColor: "#F1F5F9",
            cardStyle: .glass,
            typography: .default,
            spacing: .default,
            isNew: false,
            isPremium: false
        ),
        PortfolioTheme(
            id: "creative",
            name: "Creative",
            description: "Bold colors and modern styling",
            primaryColor: "#EC4899",
            secondaryColor: "#8B5CF6",
            backgroundColor: "#FEFEFE",
            textColor: "#1F2937",
            cardStyle: .shadow,
            typography: .default,
            spacing: .default,
            isNew: true,
            isPremium: false
        )
    ]
}

extension PortfolioTheme {
    var primarySwiftUIColor: Color {
        Color(hex: primaryColor) ?? .blue
    }
    
    var secondarySwiftUIColor: Color {
        Color(hex: secondaryColor) ?? .gray
    }
    
    var backgroundSwiftUIColor: Color {
        Color(hex: backgroundColor) ?? .white
    }
    
    var textSwiftUIColor: Color {
        Color(hex: textColor) ?? .black
    }
}

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}