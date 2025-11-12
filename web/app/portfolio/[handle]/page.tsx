import { notFound } from 'next/navigation'
import Image from 'next/image'
import Link from 'next/link'
import { getPortfolioByHandle, trackPortfolioView } from '../../lib/supabase'
import { ExternalLink, Github, Linkedin, Twitter, Instagram, Globe, ArrowUpRight } from 'lucide-react'
import type { SocialLink } from '../../lib/supabase'

interface Props {
  params: {
    handle: string
  }
}

const socialIcons: Record<SocialLink['platform'], React.ComponentType<{ size?: number; className?: string }>> = {
  github: Github,
  linkedin: Linkedin,
  twitter: Twitter,
  instagram: Instagram,
  website: Globe,
  dribbble: Globe,
  behance: Globe,
}

export default async function PortfolioPage({ params }: Props) {
  const portfolio = await getPortfolioByHandle(params.handle)
  
  if (!portfolio) {
    notFound()
  }

  const { user, projects } = portfolio

  // Track the portfolio view
  await trackPortfolioView(user.id)

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-900 via-purple-900/20 to-slate-900">
      {/* Header */}
      <header className="relative z-10 border-b border-white/10 backdrop-blur-sm">
        <div className="max-w-4xl mx-auto px-6 py-4">
          <Link 
            href="/" 
            className="inline-flex items-center gap-2 text-white/60 hover:text-white transition-colors text-sm"
          >
            ← Back to ClearFolio
          </Link>
        </div>
      </header>

      <div className="max-w-4xl mx-auto px-6 py-12">
        {/* Profile Header */}
        <div className="text-center mb-16 animate-fade-in">
          {user.profile_image_url && (
            <div className="relative w-32 h-32 mx-auto mb-8">
              <Image
                src={user.profile_image_url}
                alt={user.name}
                fill
                className="rounded-full object-cover ring-4 ring-white/10"
              />
            </div>
          )}
          
          <h1 className="text-4xl md:text-5xl font-light text-white mb-4 tracking-tight">
            {user.name}
          </h1>
          
          {user.title && (
            <p className="text-xl text-white/70 mb-6 font-light">
              {user.title}
            </p>
          )}
          
          {user.bio && (
            <p className="text-lg text-white/60 max-w-2xl mx-auto leading-relaxed">
              {user.bio}
            </p>
          )}

          {/* Social Links */}
          {user.social_links && user.social_links.length > 0 && (
            <div className="flex items-center justify-center gap-4 mt-8">
              {user.social_links.map((link, index) => {
                const Icon = socialIcons[link.platform]
                return (
                  <Link
                    key={index}
                    href={link.url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="w-12 h-12 glass rounded-full flex items-center justify-center text-white/70 hover:text-white hover:bg-white/20 transition-all hover:scale-110"
                  >
                    <Icon size={20} />
                  </Link>
                )
              })}
            </div>
          )}
        </div>

        {/* Projects Grid */}
        {projects && projects.length > 0 && (
          <div className="space-y-16 animate-slide-up">
            <div className="text-center">
              <h2 className="text-2xl font-light text-white mb-2">Featured Work</h2>
              <div className="w-12 h-px bg-gradient-to-r from-transparent via-white/30 to-transparent mx-auto"></div>
            </div>

            <div className="grid gap-12">
              {projects.map((project, index) => (
                <div 
                  key={project.id} 
                  className="glass p-8 rounded-3xl hover:bg-white/[0.15] transition-all duration-300 group"
                >
                  <div className="grid md:grid-cols-2 gap-8 items-center">
                    <div className={`${index % 2 === 1 ? 'md:order-2' : ''}`}>
                      {project.cover_image_url && (
                        <div className="relative aspect-video rounded-2xl overflow-hidden bg-black/20">
                          <Image
                            src={project.cover_image_url}
                            alt={project.title}
                            fill
                            className="object-cover group-hover:scale-105 transition-transform duration-500"
                          />
                        </div>
                      )}
                    </div>
                    
                    <div className={`${index % 2 === 1 ? 'md:order-1' : ''}`}>
                      <h3 className="text-2xl font-semibold text-white mb-4">
                        {project.title}
                      </h3>
                      
                      <p className="text-white/70 leading-relaxed mb-6">
                        {project.description}
                      </p>

                      {project.project_url && (
                        <Link
                          href={project.project_url}
                          target="_blank"
                          rel="noopener noreferrer"
                          className="inline-flex items-center gap-2 text-white bg-white/10 hover:bg-white/20 px-6 py-3 rounded-xl transition-all hover:scale-105"
                        >
                          View Project
                          <ArrowUpRight size={16} />
                        </Link>
                      )}

                      {/* Gallery Images */}
                      {project.gallery_image_urls && project.gallery_image_urls.length > 0 && (
                        <div className="grid grid-cols-3 gap-2 mt-6">
                          {project.gallery_image_urls.slice(0, 3).map((imageUrl, imgIndex) => (
                            <div key={imgIndex} className="relative aspect-square rounded-lg overflow-hidden">
                              <Image
                                src={imageUrl}
                                alt={`${project.title} gallery ${imgIndex + 1}`}
                                fill
                                className="object-cover hover:scale-110 transition-transform duration-300"
                              />
                            </div>
                          ))}
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Footer CTA */}
        <div className="text-center mt-20 pt-12 border-t border-white/10">
          <p className="text-white/60 mb-6">
            Create your own beautiful portfolio
          </p>
          <Link 
            href="/"
            className="inline-flex items-center gap-3 bg-white text-black px-8 py-4 rounded-2xl font-medium hover:bg-white/90 transition-all hover:scale-105"
          >
            Get ClearFolio
            <ExternalLink size={20} />
          </Link>
        </div>
      </div>
    </div>
  )
}

export async function generateMetadata({ params }: Props) {
  const portfolio = await getPortfolioByHandle(params.handle)
  
  if (!portfolio) {
    return {
      title: 'Portfolio Not Found - ClearFolio',
    }
  }

  const { user } = portfolio

  return {
    title: `${user.name} - ${user.title || 'Portfolio'} | ClearFolio`,
    description: user.bio || `Check out ${user.name}'s beautiful portfolio on ClearFolio`,
    openGraph: {
      title: `${user.name} - Portfolio`,
      description: user.bio || `Check out ${user.name}'s beautiful portfolio`,
      images: user.profile_image_url ? [user.profile_image_url] : [],
    },
  }
}