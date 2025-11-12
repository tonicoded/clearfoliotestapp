/** @type {import('next').NextConfig} */
const nextConfig = {
  images: {
    domains: ['yrnnklsvaridyeynifys.supabase.co'],
  },
  async rewrites() {
    return [
      {
        source: '/:handle',
        destination: '/portfolio/:handle',
      },
    ]
  },
}

module.exports = nextConfig