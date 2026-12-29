import type { Metadata } from 'next'
import Link from 'next/link'
import { notFound } from 'next/navigation'
import OpportunityCard from '@/components/OpportunityCard'
import SiteShell from '@/components/site/SiteShell'
import JsonLd from '@/components/site/JsonLd'
import TopicLinks from '@/components/site/TopicLinks'
import { formatDateTr } from '@/lib/format-date'
import { getOpenOpportunities, todayInTurkey, type PageOpportunity } from '@/lib/opportunity-pages'
import { SITE_URL } from '@/lib/site-url'
import { opportunityPath } from '@/lib/slug'
import { activeTopics, findTopic, isIndexable } from '@/lib/topics'

export const revalidate = 3600

type Props = { params: Promise<{ konu: string }> }

export async function generateStaticParams() {
  return activeTopics(await getOpenOpportunities()).map(({ topic }) => ({ konu: topic.slug }))
}

/** Sayfanın özeti: yalnız listeden sayılan bilgiler. */
function summarize(items: PageOpportunity[]): string {
  const date = formatDateTr(todayInTurkey())
  if (items.length === 0) return `${date} itibarıyla bu konuda açık fırsat yok.`
  const full = items.filter(o => o.funding_type === 'full').length
  const next = items.find(o => o.deadline)
  return [
    `${date} itibarıyla bu listede ${items.length} açık fırsat var.`,
    full > 0 && full < items.length ? `${full} tanesinde masraflar karşılanıyor.` : null,
    full === items.length ? 'Hepsinde masraflar karşılanıyor.' : null,
    next?.deadline ? `En yakın son başvuru: ${formatDateTr(next.deadline)} (${next.title}).` : null,
  ].filter(Boolean).join(' ')
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const topic = findTopic((await params).konu)
  if (!topic) return { title: 'Konu bulunamadı | fırsateşitliği', robots: { index: false } }
  const items = (await getOpenOpportunities()).filter(topic.matches)
  const url = `${SITE_URL}/firsatlar/${topic.slug}`
  const description = `Türkiye'den başvurulabilecek ${items.length} açık fırsat: son başvuru tarihleri, destek ve şartlar Türkçe. Hesap açmadan, ücretsiz.`
  return {
    title: `${topic.title} | fırsateşitliği`,
    description,
    alternates: { canonical: url },
    robots: { index: isIndexable(topic, items.length), follow: true },
    openGraph: { title: topic.title, description, url, siteName: 'fırsateşitliği', locale: 'tr_TR', type: 'website' },
    twitter: { card: 'summary', title: topic.title, description },
  }
}

export default async function TopicPage({ params }: Props) {
  const topic = findTopic((await params).konu)
  if (!topic) notFound()
  const all = await getOpenOpportunities()
  const items = all.filter(topic.matches)
  // Bu listedeki fırsatların da içinde olduğu daha dar ya da komşu konular.
  const related = activeTopics(items).filter(t => t.topic.slug !== topic.slug).slice(0, 14)

  return (
    <SiteShell crumbs={[{ label: 'Fırsatlar', href: '/firsatlar' }, { label: topic.title }]}>
      <JsonLd data={{
        '@context': 'https://schema.org',
        '@type': 'CollectionPage',
        name: topic.title,
        url: `${SITE_URL}/firsatlar/${topic.slug}`,
        inLanguage: 'tr',
        mainEntity: {
          '@type': 'ItemList',
          numberOfItems: items.length,
          itemListElement: items.map((o, i) => ({
            '@type': 'ListItem', position: i + 1, name: o.title, url: SITE_URL + opportunityPath(o),
          })),
        },
      }} />
      <h1 className="site-h1">{topic.title}</h1>
      <p className="site-lead">{summarize(items)}</p>

      {items.length === 0 ? (
        <Link href="/firsatlar" className="text-link">Açık olan bütün fırsatlara bak →</Link>
      ) : (
        <div className="card-grid">
          {items.map(o => <OpportunityCard key={o.id} opp={o} />)}
        </div>
      )}
      <TopicLinks title="Bunlara da bak" links={related.map(({ topic: t }) => ({ slug: t.slug, label: t.title }))} />
    </SiteShell>
  )
}
