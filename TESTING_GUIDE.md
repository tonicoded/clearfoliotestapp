# ClearFolio Testing Guide

## Quick Setup Checklist

### 1. Open in Xcode
- Open `clearfolio.xcodeproj` in Xcode
- Make sure you select the clearfolio scheme
- Choose iOS Simulator (iPhone 15 recommended)

### 2. Required Capabilities
In Xcode project settings, you need to add:
- **Sign in with Apple** capability
- **Photo Library Usage** permission

To add these:
1. Select the clearfolio project in Navigator
2. Go to Signing & Capabilities
3. Click "+ Capability" and add "Sign in with Apple"
4. Go to Info.plist and add `NSPhotoLibraryUsageDescription` with value: "We need access to your photos to upload project images"

### 3. Mock Mode is Enabled
The app is currently running in mock mode, so you can test without setting up Supabase:
- Authentication will work with fake data
- All database operations return mock data
- Image uploads return mock URLs

### 4. Test Flow

#### Welcome Screen
- Should show ClearFolio branding
- "Sign in with Apple" button should be visible
- Tap to proceed (works in simulator with mock data)

#### Onboarding Flow
1. **Welcome Step** - Tap "Get Started"
2. **Handle Step** - Enter any handle (validation is mocked)
3. **Profile Step** - Fill in name, title, bio
4. **Completion Step** - Tap "Create Portfolio"

#### Main App
After onboarding, you should see:
- **Home Tab**: Portfolio overview with mock analytics
- **Projects Tab**: Sample projects (Weather App, Task Manager)
- **Themes Tab**: 4 theme options with preview
- **Settings Tab**: Profile management and publish controls

### 5. Features to Test

#### ✅ Working Features (Mock Mode)
- Sign in flow
- Onboarding complete flow
- All navigation between tabs
- Theme selection and preview
- Profile editing (except image upload)
- Project viewing
- Settings screens

#### ⚠️ Limited Features (Mock Mode)
- Image uploads (shows progress but uses mock URLs)
- Real authentication (uses mock Apple Sign In)
- Live analytics (shows fake numbers)

#### ❌ Requires Supabase Setup
- Real data persistence
- Actual image storage
- Cross-device sync
- Published portfolio viewing

### 6. Common Issues & Solutions

#### Build Errors
- **Missing capabilities**: Add Sign in with Apple capability
- **Import errors**: Make sure all imports are correct
- **Deployment target**: Ensure iOS 18+ is selected

#### Runtime Issues
- **Photo picker not working**: Add photo library usage description
- **Navigation issues**: Check that all views are properly connected
- **Sign in crashes**: Mock mode should prevent this

### 7. Next Steps

When you're ready to connect real Supabase:

1. **Follow SUPABASE_SETUP.md** to create database tables
2. **Change mock mode**: In `SupabaseService.swift`, set `isMockMode = false`
3. **Set up Apple Developer account** for real Sign in with Apple
4. **Test with real data**

## Debugging Tips

### Xcode Console
Watch for these messages:
- `Sign in failed:` - Apple Sign In issues
- `Failed to save profile:` - Database connection issues
- `Failed to upload image:` - Storage issues

### Quick Fixes
- If app crashes on launch: Check Info.plist permissions
- If navigation broken: Verify all views are properly implemented
- If themes don't work: Check color parsing in Theme.swift

## Mock Data Available

The app includes realistic mock data:
- **User**: Test User (iOS Developer)
- **Projects**: Weather App, Task Manager
- **Analytics**: 142 views, 89 visitors
- **Themes**: Minimal, Modern, Dark, Creative

This lets you test the complete UI flow before setting up the backend!