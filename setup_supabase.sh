#!/bin/bash

# ClearFolio Supabase Setup Script
# This will create all necessary tables and storage buckets

SUPABASE_URL="https://yrnnklsvaridyeynifys.supabase.co"
SERVICE_ROLE_KEY="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlybm5rbHN2YXJpZHlleW5pZnlzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc2Mjg5NjY5NiwiZXhwIjoyMDc4NDcyNjk2fQ.NdMhvlqN9QjnPkC43QyD3-d5dyZRQ9xXILUxMIf7P9Q"

echo "🚀 Setting up ClearFolio Supabase Database..."
echo "=================================================="

# Function to execute SQL
execute_sql() {
    local sql="$1"
    local description="$2"
    
    echo "📝 $description..."
    
    response=$(curl -s -w "%{http_code}" -X POST \
        "$SUPABASE_URL/rest/v1/rpc/query" \
        -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
        -H "Content-Type: application/json" \
        -H "apikey: $SERVICE_ROLE_KEY" \
        -d "{\"query\": \"$sql\"}")
    
    http_code="${response: -3}"
    response_body="${response%???}"
    
    if [[ "$http_code" == "200" || "$http_code" == "201" ]]; then
        echo "✅ $description - Success"
        return 0
    else
        echo "❌ $description - Failed (HTTP $http_code)"
        return 1
    fi
}

# Function to create storage bucket
create_bucket() {
    local bucket_name="$1"
    
    echo "📁 Creating storage bucket: $bucket_name..."
    
    response=$(curl -s -w "%{http_code}" -X POST \
        "$SUPABASE_URL/storage/v1/bucket" \
        -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
        -H "Content-Type: application/json" \
        -H "apikey: $SERVICE_ROLE_KEY" \
        -d "{\"id\": \"$bucket_name\", \"name\": \"$bucket_name\", \"public\": true}")
    
    http_code="${response: -3}"
    
    if [[ "$http_code" == "200" || "$http_code" == "201" ]]; then
        echo "✅ Created bucket: $bucket_name"
        return 0
    elif [[ "$http_code" == "409" ]]; then
        echo "ℹ️ Bucket already exists: $bucket_name"
        return 0
    else
        echo "❌ Failed to create bucket $bucket_name (HTTP $http_code)"
        return 1
    fi
}

# Execute SQL commands
success_count=0

# 1. Enable UUID extension
if execute_sql 'CREATE EXTENSION IF NOT EXISTS "uuid-ossp";' "Enable UUID extension"; then
    ((success_count++))
fi

# 2. Create users table
users_sql='CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    handle TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    title TEXT NOT NULL,
    bio TEXT NOT NULL,
    profile_image_url TEXT,
    social_links JSONB DEFAULT '\''[]'\''::jsonb,
    selected_theme_id TEXT DEFAULT '\''minimal'\'',
    is_published BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);'

if execute_sql "$users_sql" "Create users table"; then
    ((success_count++))
fi

# 3. Create projects table
projects_sql='CREATE TABLE IF NOT EXISTS projects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    cover_image_url TEXT,
    gallery_image_urls TEXT[] DEFAULT '\''{}'\',
    project_url TEXT,
    "order" INTEGER DEFAULT 0,
    is_visible BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);'

if execute_sql "$projects_sql" "Create projects table"; then
    ((success_count++))
fi

# 4. Create analytics table
analytics_sql='CREATE TABLE IF NOT EXISTS analytics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    total_views INTEGER DEFAULT 0,
    unique_visitors INTEGER DEFAULT 0,
    views_this_week INTEGER DEFAULT 0,
    views_this_month INTEGER DEFAULT 0,
    top_projects JSONB DEFAULT '\''[]'\''::jsonb,
    referrers JSONB DEFAULT '\''[]'\''::jsonb,
    last_viewed_at TIMESTAMP WITH TIME ZONE,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);'

if execute_sql "$analytics_sql" "Create analytics table"; then
    ((success_count++))
fi

# Create storage buckets
bucket_success=0
buckets=("profiles" "projects")

for bucket in "${buckets[@]}"; do
    if create_bucket "$bucket"; then
        ((bucket_success++))
    fi
done

echo ""
echo "=================================================="
echo "📊 Database Setup: $success_count/4 tables created"
echo "📁 Storage Setup: $bucket_success/2 buckets created"

if [[ $success_count -eq 4 && $bucket_success -eq 2 ]]; then
    echo "🎉 ClearFolio Supabase setup completed successfully!"
    echo ""
    echo "Next steps:"
    echo "1. In SupabaseService.swift, set: isMockMode = false"
    echo "2. Build and run your app in Xcode"
    echo "3. Test the authentication and data flow"
else
    echo "⚠️ Setup completed with some issues. Check the logs above."
    echo ""
    echo "You can still test with mock mode enabled."
fi

echo ""
echo "🔗 Your Supabase Dashboard: https://app.supabase.com/project/${SUPABASE_URL#https://}"