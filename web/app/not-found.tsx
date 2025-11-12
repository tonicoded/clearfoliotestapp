import Link from 'next/link'
import { Home } from 'lucide-react'

export default function NotFound() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-900 via-purple-900 to-slate-900 flex items-center justify-center">
      <div className="text-center max-w-md mx-auto px-6">
        <div className="mb-8">
          <h1 className="text-8xl font-extralight text-white/20 mb-4">404</h1>
          <h2 className="text-2xl font-light text-white mb-4">Portfolio Not Found</h2>
          <p className="text-white/60 leading-relaxed">
            The portfolio you're looking for doesn't exist or has been removed.
          </p>
        </div>
        
        <Link 
          href="/"
          className="inline-flex items-center gap-3 glass text-white px-8 py-4 rounded-2xl font-medium hover:bg-white/20 transition-all hover:scale-105"
        >
          <Home size={20} />
          Back to Home
        </Link>
      </div>
    </div>
  )
}