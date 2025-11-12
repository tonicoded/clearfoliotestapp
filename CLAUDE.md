# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ClearFolio is a SwiftUI iOS app that allows users to create beautiful one-page portfolios that are automatically published online. Users can design their portfolio entirely on their phone and get their own clearfolio.io/handle URL.

## Development Commands

### Building and Running
- **Build project**: `xcodebuild -project clearfolio.xcodeproj -scheme clearfolio build`
- **Run on simulator**: Open project in Xcode and use Cmd+R, or use `xcodebuild` with appropriate destination
- **Clean build**: `xcodebuild -project clearfolio.xcodeproj -scheme clearfolio clean`

### Testing
- **Run unit tests**: `xcodebuild test -project clearfolio.xcodeproj -scheme clearfolio -destination 'platform=iOS Simulator,name=iPhone 15'`
- **Run UI tests**: Tests are located in `clearfolioUITests/` using XCTest framework
- **Unit tests use Swift Testing framework** (not XCTest) - located in `clearfolioTests/`

## Project Structure

### Core App
- `clearfolio/clearfolioApp.swift` - Main app entry point with environment objects
- `clearfolio/ContentView.swift` - Root navigation controller handling auth/onboarding flow

### Models
- `Models/User.swift` - User profile data model with social links
- `Models/Project.swift` - Project data model with images and metadata
- `Models/Theme.swift` - Portfolio theme system with styling options
- `Models/Analytics.swift` - Portfolio analytics and view tracking

### Managers
- `Managers/AuthenticationManager.swift` - Sign in with Apple authentication
- `Managers/PortfolioManager.swift` - Portfolio data management and operations

### Services
- `Services/SupabaseService.swift` - Backend integration for data persistence

### Views
- `Views/WelcomeView.swift` - Authentication and onboarding entry point
- `Views/OnboardingFlow.swift` - Multi-step user setup (handle, profile, completion)
- `Views/MainTabView.swift` - Tab-based navigation for authenticated users
- `Views/HomeView.swift` - Portfolio overview with analytics and quick actions
- `Views/ProfileEditorView.swift` - Profile editing with image upload
- `Views/ProjectsView.swift` - Project listing and management
- `Views/ProjectEditorView.swift` - Project creation/editing with image gallery
- `Views/ThemesView.swift` - Theme selection with live preview
- `Views/SettingsView.swift` - Account management and portfolio publishing

## App Architecture

### Authentication Flow
1. Welcome screen with Sign in with Apple
2. Onboarding flow for new users (handle selection, profile setup)
3. Main app interface with tab navigation

### Core Features
- **Profile Management**: Name, title, bio, profile photo, social links
- **Project Management**: Title, description, cover image, gallery, project links
- **Theme System**: 4 built-in themes (Minimal, Modern, Dark, Creative)
- **Publishing**: Toggle between draft/published states
- **Sharing**: Native iOS share sheet for portfolio URLs
- **Analytics**: Basic view tracking (mocked in current implementation)

### Data Flow
- Environment objects (`AuthenticationManager`, `PortfolioManager`) provide shared state
- Async/await pattern for all network operations
- Supabase backend for authentication, database, and file storage
- Image uploads with progress tracking and compression

### Key Patterns
- MVVM architecture with ObservableObject managers
- SwiftUI navigation with sheets and NavigationView
- PhotosPicker integration for image selection
- Form-based editing interfaces
- Pull-to-refresh and loading states

## Backend Integration

### Supabase Setup Required
- Configure `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_ANON_KEY` in `SupabaseService.swift`
- Database tables: users, projects, analytics
- Storage buckets: profiles, projects/covers, projects/gallery
- Row Level Security for user data isolation

### API Operations
- User authentication via Apple ID
- CRUD operations for profiles and projects
- Image upload with automatic URL generation
- Analytics tracking (view counts, referrers)

## Technical Configuration

### Platform Support
- **iOS**: Minimum deployment target 26.1 (iOS 18+)
- **Primary target**: iPhone with potential iPad support
- **Authentication**: Sign in with Apple integration

### Development Settings
- **Swift Version**: 5.0 with async/await and actor isolation
- **Bundle ID**: com.anthony.clearfolio
- **Capabilities**: Sign in with Apple, Photo Library access

### Key Dependencies
- SwiftUI for UI framework
- AuthenticationServices for Apple Sign In
- PhotosUI for image picker
- Foundation for networking and data models

## Development Notes

### Image Handling
- Uses PhotosPicker for image selection
- JPEG compression (0.8 for covers, 0.7 for gallery)
- AsyncImage for remote image loading
- Upload progress tracking for user feedback

### Theme System
- Color hex string parsing with fallbacks
- Dynamic SwiftUI styling based on theme selection
- Live preview functionality
- Card styles: clean, rounded, shadow, outlined, glass

### Data Validation
- Handle availability checking (mocked)
- Form validation throughout editing flows
- Required fields enforcement before publishing