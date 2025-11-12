#!/usr/bin/env python3
"""
ClearFolio Supabase Setup Script
This script will create all necessary tables and storage buckets for ClearFolio
"""

# Using built-in urllib instead of requests for better compatibility

# Your Supabase configuration  
SUPABASE_URL = "https://yrnnklsvaridyeynifys.supabase.co"
SERVICE_ROLE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlybm5rbHN2YXJpZHlleW5pZnlzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2Mjg5NjY5NiwiZXhwIjoyMDc4NDcyNjk2fQ.NdMhvlqN9QjnPkC43QyD3-d5dyZRQ9xXILUxMIf7P9Q"

def execute_sql(query, description="Executing SQL"):
    """Execute SQL query using Supabase REST API"""
    print(f"📝 {description}...")
    
    import urllib.request
    import urllib.parse
    import json
    
    headers = {
        "Authorization": f"Bearer {SERVICE_ROLE_KEY}",
        "Content-Type": "application/json",
        "apikey": SERVICE_ROLE_KEY
    }
    
    # Try multiple endpoints
    endpoints = [
        f"{SUPABASE_URL}/rest/v1/rpc/exec",
        f"{SUPABASE_URL}/rest/v1/rpc/execute_sql", 
        f"{SUPABASE_URL}/sql"
    ]
    
    for url in endpoints:
        try:
            data = json.dumps({"query": query}).encode('utf-8')
            req = urllib.request.Request(url, data=data, headers=headers, method='POST')
            
            with urllib.request.urlopen(req) as response:
                if response.getcode() in [200, 201]:
                    print(f"✅ {description} - Success")
                    return True
                else:
                    print(f"❌ {description} - Failed: {response.getcode()}")
                    continue
                    
        except Exception as e:
            continue
    
    print(f"❌ {description} - All endpoints failed")
    return False

def create_storage_bucket(bucket_name, description="Creating storage bucket"):
    """Create a storage bucket"""
    print(f"📁 {description}: {bucket_name}...")
    
    import urllib.request
    import json
    
    headers = {
        "Authorization": f"Bearer {SERVICE_ROLE_KEY}",
        "Content-Type": "application/json",
        "apikey": SERVICE_ROLE_KEY
    }
    
    url = f"{SUPABASE_URL}/storage/v1/bucket"
    
    payload = {
        "id": bucket_name,
        "name": bucket_name,
        "public": True
    }
    
    try:
        data = json.dumps(payload).encode('utf-8')
        req = urllib.request.Request(url, data=data, headers=headers, method='POST')
        
        with urllib.request.urlopen(req) as response:
            if response.getcode() in [200, 201]:
                print(f"✅ Created bucket: {bucket_name}")
                return True
            elif response.getcode() == 409:
                print(f"ℹ️ Bucket already exists: {bucket_name}")
                return True
            else:
                print(f"❌ Failed to create bucket {bucket_name}: {response.getcode()}")
                return False
    except Exception as e:
        error_msg = str(e)
        if "409" in error_msg:
            print(f"ℹ️ Bucket already exists: {bucket_name}")
            return True
        else:
            print(f"❌ Error creating bucket {bucket_name}: {error_msg}")
            return False

def main():
    print("🚀 Setting up ClearFolio Supabase Database...")
    print("=" * 50)
    
    # SQL queries to create tables
    queries = [
        {
            "name": "Enable UUID extension",
            "sql": 'CREATE EXTENSION IF NOT EXISTS "uuid-ossp";'
        },
        {
            "name": "Create users table",
            "sql": """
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
            """
        },
        {
            "name": "Create projects table",
            "sql": """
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
            """
        },
        {
            "name": "Create analytics table",
            "sql": """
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
            """
        }
    ]
    
    # Execute all SQL queries
    success_count = 0
    for query in queries:
        if execute_sql(query["sql"], query["name"]):
            success_count += 1
    
    print(f"\n📊 Database Setup: {success_count}/{len(queries)} tables created")
    
    # Create storage buckets
    buckets = ["profiles", "projects"]
    bucket_success = 0
    
    for bucket in buckets:
        if create_storage_bucket(bucket):
            bucket_success += 1
    
    print(f"📁 Storage Setup: {bucket_success}/{len(buckets)} buckets created")
    
    print("\n" + "=" * 50)
    if success_count == len(queries) and bucket_success == len(buckets):
        print("🎉 ClearFolio Supabase setup completed successfully!")
        print("\nNext steps:")
        print("1. In SupabaseService.swift, set: isMockMode = false")
        print("2. Build and run your app in Xcode")
        print("3. Test the authentication and data flow")
    else:
        print("⚠️ Setup completed with some issues. Check the logs above.")
        print("\nYou can still test with mock mode enabled.")
    
    print(f"\n🔗 Your Supabase Dashboard: {SUPABASE_URL.replace('https://', 'https://app.supabase.com/project/')}")

if __name__ == "__main__":
    main()