import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'

const inter = Inter({ subsets: ['latin'] })

export const metadata: Metadata = {
  title: 'ClearFolio - Beautiful Mobile Portfolios',
  description: 'Create beautiful one-page portfolios on mobile. Share instantly with your own clearfolio.io URL.',
  keywords: ['portfolio', 'mobile', 'design', 'creative', 'showcase'],
  authors: [{ name: 'ClearFolio' }],
  openGraph: {
    title: 'ClearFolio - Beautiful Mobile Portfolios',
    description: 'Create beautiful one-page portfolios on mobile. Share instantly with your own clearfolio.io URL.',
    type: 'website',
    locale: 'en_US',
  },
  twitter: {
    card: 'summary_large_image',
    title: 'ClearFolio - Beautiful Mobile Portfolios',
    description: 'Create beautiful one-page portfolios on mobile. Share instantly with your own clearfolio.io URL.',
  },
  viewport: {
    width: 'device-width',
    initialScale: 1,
    maximumScale: 1,
  },
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body className={inter.className}>{children}</body>
    </html>
  )
}