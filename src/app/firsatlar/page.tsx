import type { Metadata } from 'next'
import Link from 'next/link'
import SiteShell from '@/components/site/SiteShell'
import TopicLinks from '@/components/site/TopicLinks'
import { CATEGORIES } from '@/lib/categories'
import { formatDateTr } from '@/lib/format-date'
import { getOpenOpportunities, todayInTurkey } from '@/lib/opportunity-pages'
import { SITE_URL } from '@/lib/site-url'
import { opportunityPath, slugify } from '@/lib/slug'
import { activeTopics, type Topic } from '@/lib/topics'

export const revalidate = 3600

const title = 'Türkiye’den Başvurulabilecek Yurt Dışı Fırsatları'
const description = 'Açık burs, staj, gönüllülük, gençlik projesi ve yaz okullarının Türkçe listesi. Ülkeye, türe ve son başvuru ayına göre göz at.'

export const metadata: Metadata = {
  title: `${title} | fırsateşitliği`,
  description,
  alternates: { canonical: `${SITE_URL}/firsatlar` },
  openGraph: { title, description, url: `${SITE_URL}/firsatlar`, siteName: 'fırsateşitliği', locale: 'tr_TR', type: 'website' },
  twitter: { card: 'summary', title, description },
}

export default async function OpportunitiesIndex() {
  const items = await getOpenOpportunities()
  const topics = activeTopics(items)
  const links = (...kinds: Topic['kind'][]) => topics
    .filter(({ topic }) => kinds.includes(topic.kind))
    .map(({ topic, count }) => ({ slug: topic.slug, label: topic.title, count }))

  return (
    <SiteShell crumbs={[{ label: 'Fırsatlar' }]}>
      <h1 className="site-h1">{title}</h1>
      <p className="site-lead">
        {formatDateTr(todayInTurkey())} itibarıyla {items.length} açık fırsat var.
        Liste her saat yenilenir; başvurular programların kendi sayfalarında yapılır.
      </p>

      <TopicLinks title="Türe göre" links={links('category', 'funding')} />
      <TopicLinks title="Son başvuru ayına göre" links={links('month')} />
      <TopicLinks title="Ülkeye göre" links={links('country').map(l => ({ ...l, label: l.label.replace(' Burs, Staj ve Gönüllülük Fırsatları', '') }))} />
      <TopicLinks title="Ülke ve türe göre" links={links('combo')} />

      {CATEGORIES.map(c => {
        const list = items.filter(o => o.category_slug === c.slug)
        return list.length > 0 && (
          <section key={c.slug} style={{ marginTop: 36 }}>
            <h2 style={{ fontSize: 19, fontWeight: 600, margin: '0 0 12px' }}>
              <Link href={`/firsatlar/${slugify(c.label)}`} className="text-link">{c.label}</Link>
              <span style={{ color: 'var(--text-low)', fontWeight: 400 }}> {list.length}</span>
            </h2>
            <ul className="plain-list">
              {list.map(o => (
                <li key={o.id}>
                  <Link href={opportunityPath(o)} prefetch={false} className="text-link">{o.title}</Link>
                  {o.deadline && <span style={{ color: 'var(--text-low)' }}> · {formatDateTr(o.deadline)}</span>}
                </li>
              ))}
            </ul>
          </section>
        )
      })}
    </SiteShell>
  )
}
