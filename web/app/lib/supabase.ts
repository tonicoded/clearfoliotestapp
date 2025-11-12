import { createClient } from '@supabase/supabase-js'

const supabaseUrl = 'https://yrnnklsvaridyeynifys.supabase.co'
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlybm5rbHN2YXJpZHlleW5pZnlzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI4OTY2OTYsImV4cCI6MjA3ODQ3MjY5Nn0.rPZQROo9_DISXsmfcae0TKosojEDZwRIlEWUSSh9Jbs'

export const supabase = createClient(supabaseUrl, supabaseAnonKey)

// Types matching the iOS app models
export interface User {
  id: string
  handle: string
  name: string
  title: string
  bio: string
  profile_image_url?: string
  social_links: SocialLink[]
  selected_theme_id: string
  is_published: boolean
  created_at: string
  updated_at: string
}

export interface SocialLink {
  platform: 'github' | 'linkedin' | 'twitter' | 'instagram' | 'website' | 'dribbble' | 'behance'
  url: string
}

export interface Project {
  id: string
  user_id: string
  title: string
  description: string
  cover_image_url?: string
  gallery_image_urls: string[]
  project_url?: string
  order: number
  is_visible: boolean
  created_at: string
  updated_at: string
}

export interface PortfolioAnalytics {
  user_id: string
  total_views: number
  unique_visitors: number
  views_this_week: number
  views_this_month: number
  last_viewed_at?: string
  updated_at: string
}

// API functions
export async function getPortfolioByHandle(handle: string) {
  const { data: user, error: userError } = await supabase
    .from('users')
    .select('*')
    .eq('handle', handle)
    .eq('is_published', true)
    .single()

  if (userError || !user) {
    return null
  }

  const { data: projects, error: projectsError } = await supabase
    .from('projects')
    .select('*')
    .eq('user_id', user.id)
    .eq('is_visible', true)
    .order('order', { ascending: true })

  if (projectsError) {
    console.error('Error fetching projects:', projectsError)
    return null
  }

  return {
    user,
    projects: projects || []
  }
}

export async function trackPortfolioView(userId: string) {
  try {
    // Get current analytics
    const { data: analytics, error: fetchError } = await supabase
      .from('analytics')
      .select('*')
      .eq('user_id', userId)
      .single()

    if (fetchError && fetchError.code !== 'PGRST116') {
      console.error('Error fetching analytics:', fetchError)
      return
    }

    const now = new Date().toISOString()
    
    if (!analytics) {
      // Create new analytics record
      await supabase
        .from('analytics')
        .insert({
          user_id: userId,
          total_views: 1,
          unique_visitors: 1,
          views_this_week: 1,
          views_this_month: 1,
          last_viewed_at: now,
          updated_at: now
        })
    } else {
      // Update existing analytics
      await supabase
        .from('analytics')
        .update({
          total_views: analytics.total_views + 1,
          last_viewed_at: now,
          updated_at: now
        })
        .eq('user_id', userId)
    }
  } catch (error) {
    console.error('Error tracking portfolio view:', error)
  }
}