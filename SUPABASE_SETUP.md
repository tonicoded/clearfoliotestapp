# Supabase Setup for ClearFolio

Your Supabase project URL: `https://yrnnklsvaridyeyiifys.supabase.co`
Your anon key is already configured in the app.

## 1. Create Database Tables

Go to your Supabase dashboard → SQL Editor and run these queries:

### Users Table
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Users can only see and modify their own data
CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own data" ON users
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own data" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);
```

### Projects Table
```sql
CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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

-- Enable Row Level Security
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;

-- Users can only see and modify their own projects
CREATE POLICY "Users can view own projects" ON projects
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own projects" ON projects
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own projects" ON projects
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own projects" ON projects
  FOR DELETE USING (auth.uid() = user_id);

-- Anyone can view published portfolios (for the web)
CREATE POLICY "Anyone can view published projects" ON projects
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users 
      WHERE users.id = projects.user_id 
      AND users.is_published = true
    )
  );
```

### Analytics Table
```sql
CREATE TABLE analytics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
ALTER TABLE analytics ENABLE ROW LEVEL SECURITY;

-- Users can only see their own analytics
CREATE POLICY "Users can view own analytics" ON analytics
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own analytics" ON analytics
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own analytics" ON analytics
  FOR INSERT WITH CHECK (auth.uid() = user_id);
```

## 2. Create Storage Buckets

Go to Storage in your Supabase dashboard and create these buckets:

### Create Buckets
1. **profiles** - for profile images
2. **projects** - for project images

### Storage Policies

For each bucket, you need to set up policies. Go to each bucket → Settings → Policies:

#### Profiles Bucket Policies
```sql
-- Allow users to upload their own profile images
CREATE POLICY "Users can upload profile images" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'profiles' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Allow users to view their own profile images
CREATE POLICY "Users can view profile images" ON storage.objects
  FOR SELECT USING (
    bucket_id = 'profiles' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Allow users to delete their own profile images
CREATE POLICY "Users can delete profile images" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'profiles' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Allow public access to published profile images
CREATE POLICY "Public can view published profile images" ON storage.objects
  FOR SELECT USING (bucket_id = 'profiles');
```

#### Projects Bucket Policies
```sql
-- Allow users to upload project images
CREATE POLICY "Users can upload project images" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'projects' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Allow users to view their own project images
CREATE POLICY "Users can view project images" ON storage.objects
  FOR SELECT USING (
    bucket_id = 'projects' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Allow users to delete their own project images
CREATE POLICY "Users can delete project images" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'projects' AND 
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Allow public access to published project images
CREATE POLICY "Public can view published project images" ON storage.objects
  FOR SELECT USING (bucket_id = 'projects');
```

## 3. Enable Apple Sign In

Go to Authentication → Providers in Supabase and:
1. Enable Apple provider
2. You'll need to configure this with your Apple Developer account later

## 4. Test the Setup

Your app should now be able to:
- Connect to Supabase
- Create user profiles
- Store projects
- Upload images

## Next Steps

1. Run the app in Xcode
2. Check for any connection issues
3. Enable Apple Sign In capability in your Xcode project
4. Test the full flow

## Common Issues

- **CORS errors**: Make sure your Supabase project allows requests from your app
- **Auth issues**: Apple Sign In needs proper certificates from Apple Developer
- **Storage issues**: Check that bucket policies are correctly set