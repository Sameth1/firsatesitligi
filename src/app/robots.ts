import type { MetadataRoute } from 'next'
import { SITE_URL } from '@/lib/site-url'

/** Bütün tarayıcılara açık; yapay zekâ tarayıcıları bilinçli olarak adıyla sayılıyor. */
export default function robots(): MetadataRoute.Robots {
  return {
    rules: [
      { userAgent: '*', allow: '/', disallow: '/admin' },
      {
        userAgent: ['GPTBot', 'OAI-SearchBot', 'ChatGPT-User', 'ClaudeBot', 'Claude-SearchBot',
          'Claude-User', 'PerplexityBot', 'Google-Extended'],
        allow: '/',
        disallow: '/admin',
      },
    ],
    sitemap: `${SITE_URL}/sitemap.xml`,
  }
}
