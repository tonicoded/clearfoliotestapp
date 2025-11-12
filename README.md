# ClearFolio

> Beautiful iOS portfolio app with SwiftUI and Supabase backend

ClearFolio allows users to create beautiful one-page portfolios entirely on mobile that are automatically published online at clearfolio.io URLs.

## Features

- 🎨 **Modern iOS Design** - Ultra-clean interface with glass effects and animations
- 📱 **Mobile-First** - Design your entire portfolio on your phone
- 🔒 **Sign in with Apple** - Secure authentication with Apple ID
- ☁️ **Real-time Sync** - Powered by Supabase backend
- 🌐 **Instant Publishing** - Get your own clearfolio.io/handle URL
- 🎨 **Beautiful Themes** - Choose from professionally designed templates
- 📊 **Analytics** - Track portfolio views and engagement

## Tech Stack

- **iOS**: SwiftUI with iOS 18+ deployment target
- **Backend**: Supabase (PostgreSQL, Storage, Auth)
- **Architecture**: MVVM with async/await
- **Authentication**: Sign in with Apple
- **UI**: Modern iOS design with glassmorphism effects

## Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 18.0+ deployment target
- Supabase account

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/[USERNAME]/clearfolio.git
   cd clearfolio
   ```

2. **Configure Supabase**
   - The database is already set up with the provided SQL schema
   - Update credentials in `SupabaseService.swift` if needed

3. **Apple Developer Setup**
   - Enable "Sign in with Apple" capability in your Apple Developer account
   - Configure the app's bundle identifier

4. **Build and Run**
   - Open `clearfolio.xcodeproj` in Xcode
   - Select your target device/simulator
   - Build and run the app

## Database Setup

The Supabase database has been configured with:

- **Users table** - User profiles and portfolio data
- **Projects table** - Portfolio projects with images and descriptions  
- **Analytics table** - Portfolio view tracking and metrics
- **Storage buckets** - Profile images and project galleries
- **Row Level Security (RLS)** - Secure data access policies

## Architecture

### Models
- `User` - User profile with handle, name, bio, social links
- `Project` - Portfolio projects with images and descriptions
- `Theme` - Portfolio themes and customization
- `Analytics` - View tracking and portfolio metrics

### Managers
- `AuthenticationManager` - Apple Sign In and session management
- `PortfolioManager` - Portfolio data management and sync

### Services  
- `SupabaseService` - Backend API integration with real-time sync

### Views
- Modern welcome screen with glass effects
- Onboarding flow for new users
- Project editor with image upload
- Theme selection and customization
- Analytics dashboard

## Deployment

### iOS App Store
1. Archive the app in Xcode
2. Upload to App Store Connect
3. Submit for review

### Web Frontend (Next.js)
The companion web app for viewing portfolios at clearfolio.io URLs:

```bash
cd web
npm install
npm run build
vercel deploy
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

---

🤖 Generated with [Claude Code](https://claude.ai/code)# clearfoliotestapp
