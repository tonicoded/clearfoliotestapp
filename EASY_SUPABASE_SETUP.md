# ✅ Easy ClearFolio Supabase Setup

Good news! Your storage buckets are already created:
- ✅ **profiles** bucket - Ready for profile images
- ✅ **projects** bucket - Ready for project images

Now you just need to create the database tables.

## 📋 Quick Setup Steps

### 1. Go to Your Supabase Dashboard
Visit: https://app.supabase.com/project/yrnnklsvaridyeynifys

### 2. Go to SQL Editor
- Click on "SQL Editor" in the left sidebar
- Click "New Query" button

### 3. Copy & Paste This SQL (All at Once)
```sql
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    handle TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    bio TEXT NOT NULL,
    profile_image_url TEXT,
    social_links JSONB DEFAULT '[]'::jsonb,
    selected_theme_id TEXT DEFAULT 'minimal',
    is_published BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create projects table
CREATE TABLE IF NOT EXISTS projects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    cover_image_url TEXT,
    gallery_image_urls TEXT[] DEFAULT '{}',
    project_url TEXT,
    "order" INTEGER DEFAULT 0,
    is_visible BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create analytics table
CREATE TABLE IF NOT EXISTS analytics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    total_views INTEGER DEFAULT 0,
    unique_visitors INTEGER DEFAULT 0,
    views_this_week INTEGER DEFAULT 0,
    views_this_month INTEGER DEFAULT 0,
    top_projects JSONB DEFAULT '[]'::jsonb,
    referrers JSONB DEFAULT '[]'::jsonb,
    last_viewed_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE analytics ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for users table
CREATE POLICY "Users can view own data" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own data" ON users
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own data" ON users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Allow public read for published portfolios
CREATE POLICY "Anyone can view published users" ON users
    FOR SELECT USING (is_published = true);

-- Create RLS policies for projects table
CREATE POLICY "Users can view own projects" ON projects
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own projects" ON projects
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own projects" ON projects
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own projects" ON projects
    FOR DELETE USING (auth.uid() = user_id);

-- Allow public read for published portfolios
CREATE POLICY "Anyone can view published projects" ON projects
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM users 
            WHERE users.id = projects.user_id 
            AND users.is_published = true
        )
    );

-- Create RLS policies for analytics table
CREATE POLICY "Users can view own analytics" ON analytics
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own analytics" ON analytics
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own analytics" ON analytics
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own analytics" ON analytics
    FOR DELETE USING (auth.uid() = user_id);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS users_handle_idx ON users(handle);
CREATE INDEX IF NOT EXISTS projects_user_id_idx ON projects(user_id);
CREATE INDEX IF NOT EXISTS projects_order_idx ON projects("order");
CREATE INDEX IF NOT EXISTS analytics_user_id_idx ON analytics(user_id);
```

### 4. Click "Run" Button
- The query should execute successfully
- You should see "Success. No rows returned" message

### 5. Enable Apple Sign In (Authentication)
- Go to "Authentication" → "Providers" in Supabase
- Enable "Apple" provider
- You can configure this later with your Apple Developer account

## 🚀 Test Your App

### Option 1: Test with Mock Data (Recommended First)
Your app is currently in mock mode, so you can test everything immediately:

1. Open `clearfolio.xcodeproj` in Xcode
2. Build and run (Cmd+R)
3. Go through the onboarding flow
4. Test all features with mock data

### Option 2: Test with Real Supabase
Once the tables are created:

1. In `SupabaseService.swift`, change: `private let isMockMode = false`
2. Build and run the app
3. Test with real data persistence

## ✅ What's Working

- ✅ **Storage buckets** - profiles, projects (created by script)
- ✅ **Database tables** - users, projects, analytics (after manual SQL)
- ✅ **App code** - All Swift code is ready and error-free
- ✅ **Mock mode** - Test full app flow without backend

## 🔧 Troubleshooting

### If SQL fails:
- Make sure you're in the correct project
- Try running smaller chunks of SQL
- Check the error message in Supabase

### If app build fails:
- Clean build folder (Cmd+Shift+K)
- Make sure iOS deployment target is 18.0+
- Restart Xcode

Your app is now fully ready to go! 🎉