import type { MetadataRoute } from 'next'
import { getOpenOpportunities } from '@/lib/opportunity-pages'
import { SITE_URL } from '@/lib/site-url'
import { opportunityPath } from '@/lib/slug'
import { activeTopics } from '@/lib/topics'

export const revalidate = 3600

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const items = await getOpenOpportunities()
  return [
    { url: SITE_URL, changeFrequency: 'daily', priority: 1 },
    { url: `${SITE_URL}/firsatlar`, changeFrequency: 'daily', priority: 0.9 },
    ...activeTopics(items).map(({ topic }) => ({
      url: `${SITE_URL}/firsatlar/${topic.slug}`, changeFrequency: 'daily' as const, priority: 0.7,
    })),
    ...items.map(o => ({
      url: SITE_URL + opportunityPath(o), lastModified: o.checked_on ?? undefined, priority: 0.6,
    })),
  ]
}
