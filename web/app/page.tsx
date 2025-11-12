import Link from 'next/link'
import { ArrowRight, Smartphone, Globe, Sparkles, Download } from 'lucide-react'

export default function Home() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-900 via-purple-900 to-slate-900">
      {/* Navigation */}
      <nav className="relative z-10 flex items-center justify-between p-6 lg:px-8">
        <div className="flex items-center">
          <h1 className="text-2xl font-bold text-white">ClearFolio</h1>
        </div>
        <div className="hidden md:flex items-center space-x-8">
          <Link href="/examples" className="text-white/70 hover:text-white transition-colors">
            Examples
          </Link>
          <Link href="/pricing" className="text-white/70 hover:text-white transition-colors">
            Pricing
          </Link>
          <button className="bg-white text-black px-4 py-2 rounded-lg font-medium hover:bg-white/90 transition-colors">
            Download App
          </button>
        </div>
      </nav>

      {/* Hero Section */}
      <div className="relative overflow-hidden">
        {/* Background Effects */}
        <div className="absolute inset-0">
          <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-purple-500/20 rounded-full blur-3xl" />
          <div className="absolute bottom-1/4 right-1/4 w-96 h-96 bg-blue-500/20 rounded-full blur-3xl" />
        </div>

        <div className="relative z-10 max-w-7xl mx-auto px-6 py-20 text-center">
          <div className="animate-fade-in">
            <h1 className="text-5xl md:text-7xl font-extralight text-white mb-6 tracking-tight">
              Create Beautiful
              <br />
              <span className="gradient-text font-medium">Mobile Portfolios</span>
            </h1>
            
            <p className="text-xl md:text-2xl text-white/60 mb-12 max-w-3xl mx-auto font-light">
              Design your entire portfolio on your phone. 
              Share instantly with your own clearfolio.io URL.
            </p>

            <div className="flex flex-col sm:flex-row items-center justify-center gap-4 mb-16">
              <button className="flex items-center gap-3 bg-white text-black px-8 py-4 rounded-2xl font-medium text-lg hover:bg-white/90 transition-all hover:scale-105 shadow-xl">
                <Download size={20} />
                Download for iOS
              </button>
              <Link 
                href="/examples" 
                className="flex items-center gap-3 glass text-white px-8 py-4 rounded-2xl font-medium text-lg hover:bg-white/20 transition-all"
              >
                View Examples
                <ArrowRight size={20} />
              </Link>
            </div>
          </div>

          {/* Features Grid */}
          <div className="grid md:grid-cols-3 gap-8 max-w-4xl mx-auto animate-slide-up">
            <div className="glass p-8 rounded-2xl text-center">
              <div className="w-16 h-16 bg-white/10 rounded-full flex items-center justify-center mx-auto mb-6">
                <Smartphone className="text-white" size={24} />
              </div>
              <h3 className="text-xl font-semibold text-white mb-4">Mobile-First Design</h3>
              <p className="text-white/60">Design your portfolio entirely on your phone with our intuitive mobile interface.</p>
            </div>

            <div className="glass p-8 rounded-2xl text-center">
              <div className="w-16 h-16 bg-white/10 rounded-full flex items-center justify-center mx-auto mb-6">
                <Globe className="text-white" size={24} />
              </div>
              <h3 className="text-xl font-semibold text-white mb-4">Instant Publishing</h3>
              <p className="text-white/60">Get your own clearfolio.io/handle URL and share your work instantly.</p>
            </div>

            <div className="glass p-8 rounded-2xl text-center">
              <div className="w-16 h-16 bg-white/10 rounded-full flex items-center justify-center mx-auto mb-6">
                <Sparkles className="text-white" size={24} />
              </div>
              <h3 className="text-xl font-semibold text-white mb-4">Beautiful Themes</h3>
              <p className="text-white/60">Choose from professionally designed themes that make your work shine.</p>
            </div>
          </div>
        </div>
      </div>

      {/* Footer */}
      <footer className="relative z-10 border-t border-white/10 mt-20">
        <div className="max-w-7xl mx-auto px-6 py-8">
          <div className="flex flex-col md:flex-row justify-between items-center">
            <div className="flex items-center mb-4 md:mb-0">
              <h1 className="text-xl font-bold text-white">ClearFolio</h1>
            </div>
            <div className="flex items-center space-x-6 text-sm text-white/60">
              <Link href="/privacy" className="hover:text-white transition-colors">
                Privacy Policy
              </Link>
              <Link href="/terms" className="hover:text-white transition-colors">
                Terms of Service
              </Link>
              <span>© 2024 ClearFolio</span>
            </div>
          </div>
        </div>
      </footer>
    </div>
  )
}