import type { Metadata } from 'next'
import Link from 'next/link'
import { notFound, permanentRedirect } from 'next/navigation'
import Flag from '@/components/Flag'
import SiteShell from '@/components/site/SiteShell'
import JsonLd from '@/components/site/JsonLd'
import SaveButton from '@/components/site/SaveButton'
import ShareButton from '@/components/site/ShareButton'
import { countryNameTr } from '@/lib/countries'
import { FIELD_LABELS } from '@/lib/fields'
import { formatDateTr } from '@/lib/format-date'
import { STUDY_LEVEL_OPTIONS, applicationLabel, fundingLabel } from '@/lib/opportunity-labels'
import { getPublished, isOpen, type PageOpportunity } from '@/lib/opportunity-pages'
import { SITE_URL } from '@/lib/site-url'
import { opportunityPath, slugify } from '@/lib/slug'
import { turkishPageUrl } from '@/lib/turkish-page'

export const revalidate = 3600

type Props = { params: Promise<{ slug: string }> }

export async function generateStaticParams() {
  return (await getPublished()).items
    .map(o => ({ slug: opportunityPath(o).replace('/firsat/', '') }))
}

async function load(slug: string) {
  const { live, items } = await getPublished()
  const opp = items.find(o => o.id.slice(0, 8) === slug.slice(-8))
  // Yedek listede olmayan kayıt veritabanında olabilir: hata verilirse son
  // sağlam sayfa yayında kalır, 404 ise önbelleğe girerdi.
  if (!opp && !live) throw new Error('Veritabanına ulaşılamadı.')
  return { opp, items }
}

function describe(opp: PageOpportunity): string {
  return [
    opp.summary_tr,
    opp.deadline ? `Son başvuru: ${formatDateTr(opp.deadline)}.` : null,
  ].filter(Boolean).join(' ')
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { opp } = await load((await params).slug)
  if (!opp) return { title: 'Fırsat bulunamadı | fırsateşitliği', robots: { index: false } }
  const url = SITE_URL + opportunityPath(opp)
  const title = `${opp.title} | fırsateşitliği`
  const description = describe(opp)
  return {
    title,
    description,
    alternates: { canonical: url },
    robots: { index: isOpen(opp), follow: true },
    openGraph: { title: opp.title, description, url, siteName: 'fırsateşitliği', locale: 'tr_TR', type: 'article' },
    twitter: { card: 'summary_large_image', title: opp.title, description },
  }
}

const EDUCATION = new Set(['scholarship', 'summer_school', 'exchange', 'research', 'fellowship'])

function structuredData(opp: PageOpportunity, url: string) {
  const page = {
    '@type': 'WebPage',
    '@id': url,
    url,
    name: opp.title,
    description: describe(opp),
    inLanguage: 'tr',
    ...(opp.checked_on && { lastReviewed: opp.checked_on }),
    isBasedOn: opp.details_url || opp.official_url,
    ...(EDUCATION.has(opp.category_slug) && {
      mainEntity: {
        '@type': 'EducationalOccupationalProgram',
        name: opp.title,
        url: opp.details_url || opp.official_url,
        ...(opp.summary_tr && { description: opp.summary_tr }),
        ...(opp.deadline && { applicationDeadline: opp.deadline }),
      },
    }),
  }
  const crumbs = {
    '@type': 'BreadcrumbList',
    itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'Fırsatlar', item: `${SITE_URL}/firsatlar` },
      { '@type': 'ListItem', position: 2, name: opp.category_label_tr, item: `${SITE_URL}/firsatlar/${slugify(opp.category_label_tr)}` },
      { '@type': 'ListItem', position: 3, name: opp.title, item: url },
    ],
  }
  return { '@context': 'https://schema.org', '@graph': [page, crumbs] }
}

/** Kayıtta yazmayan şart hiç gösterilmez; "yok" demek de bir iddiadır. */
function facts(opp: PageOpportunity): [string, React.ReactNode][] {
  const global = opp.host_countries.some(c => c === '*' || c.toLowerCase() === 'all')
  const levels = opp.study_level?.includes('any') ? [] : (opp.study_level ?? [])
  const fields = opp.target_fields?.includes('all') ? [] : (opp.target_fields ?? [])
  const age = opp.age_min != null && opp.age_max != null ? `${opp.age_min}–${opp.age_max}`
    : opp.age_min != null ? `${opp.age_min} ve üzeri`
    : opp.age_max != null ? `${opp.age_max} ve altı` : null
  const rows: [string, React.ReactNode][] = [
    ['Son başvuru', opp.deadline
      ? <>{formatDateTr(opp.deadline)}{opp.deadline_notes && ` · ${opp.deadline_notes}`}</>
      : (opp.deadline_notes || 'Resmî sayfaya bak')],
    ['Nerede', global ? 'Tüm ülkeler' : (
      <span style={{ display: 'inline-flex', flexWrap: 'wrap', gap: '4px 14px' }}>
        {opp.host_countries.map(code => (
          <span key={code} style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}>
            <Flag code={code} size={16} /> {countryNameTr(code)}
          </span>
        ))}
      </span>
    )],
    ['Destek', [fundingLabel(opp.category_slug, opp.funding_type), opp.funding_notes].filter(Boolean).join(' · ')],
    ['Kimler başvurabilir', opp.eligibility_notes_tr || opp.eligibility_notes],
    ['Yaş', age],
    ['Eğitim kademesi', STUDY_LEVEL_OPTIONS.filter(o => levels.includes(o.value)).map(o => o.label).join(', ')],
    ['Bölüm', fields.map(f => FIELD_LABELS[f] ?? f).join(', ')],
    ['Dil', opp.language_requirement],
  ]
  return rows.filter(([, value]) => value)
}

export default async function OpportunityPage({ params }: Props) {
  const { slug } = await params
  const { opp, items } = await load(slug)
  if (!opp) notFound()
  const path = opportunityPath(opp)
  if (path !== `/firsat/${slug}`) permanentRedirect(path)

  const open = isOpen(opp)
  const direct = opp.application_route_status === 'verified'
  const infoUrl = opp.details_url || opp.official_url
  const turkishUrl = turkishPageUrl(infoUrl)
  const categorySlug = slugify(opp.category_label_tr)
  const similar = items
    .filter(o => o.id !== opp.id && isOpen(o) && o.category_slug === opp.category_slug)
    .sort((a, b) => Number(b.host_countries.some(c => opp.host_countries.includes(c)))
      - Number(a.host_countries.some(c => opp.host_countries.includes(c))))
    .slice(0, 4)

  return (
    <SiteShell maxWidth={860} crumbs={[
      { label: 'Fırsatlar', href: '/firsatlar' },
      { label: opp.category_label_tr, href: `/firsatlar/${categorySlug}` },
      { label: opp.title },
    ]}>
      <JsonLd data={structuredData(opp, SITE_URL + path)} />
      <article className="glass-panel" style={{ padding: 'clamp(20px, 4vw, 34px)' }}>
        <h1 className="site-h1" style={{ fontSize: 'clamp(24px, 4vw, 36px)' }}>{opp.title}</h1>
        {!open && (
          <p role="status" className="site-notice">
            Bu fırsatın son başvuru tarihi geçti.{' '}
            <Link href={`/firsatlar/${categorySlug}`} className="text-link">Açık olanlara bak</Link>
          </p>
        )}
        {opp.summary_tr && <p className="site-lead">{opp.summary_tr}</p>}

        <dl className="fact-list">
          {facts(opp).map(([label, value]) => (
            <div key={label}><dt>{label}</dt><dd>{value}</dd></div>
          ))}
        </dl>

        <p style={{ fontSize: 12.5, color: 'var(--text-low)', lineHeight: 1.65, margin: '18px 0 0' }}>
          Kaynak:{' '}
          <a href={infoUrl} target="_blank" rel="noopener noreferrer" className="text-link">
            {new URL(infoUrl).hostname.replace(/^www\./, '')} ↗
          </a>
          {opp.checked_on && ` · Son kontrol: ${formatDateTr(opp.checked_on)}`}
          {' · '}Şartlar değişebilir, başvurmadan önce resmî sayfayı kontrol et.
        </p>

        <div className="site-actions">
          {turkishUrl && (
            <a href={turkishUrl} target="_blank" rel="noopener noreferrer" className="text-link"
              title="Resmî sayfa Google Çeviri ile Türkçe açılır. Başvuruyu özgün sayfada yap.">
              Türkçe oku ↗
            </a>
          )}
          {open && opp.deadline && <a href={`${path}/takvim.ics`} className="text-link">Takvime ekle</a>}
          <SaveButton opp={{ id: opp.id, title: opp.title }} className="secondary-btn" />
          <ShareButton title={opp.title} url={SITE_URL + path} />
          {open && (
            <a href={direct ? opp.official_url : infoUrl} rel="noopener noreferrer" className="btn-primary site-cta"
              target={direct && opp.official_url.startsWith('mailto:') ? undefined : '_blank'}>
              {direct ? applicationLabel(opp.application_method) : 'Koşullar ve Başvuru'} ↗
            </a>
          )}
        </div>
      </article>

      {similar.length > 0 && (
        <section style={{ marginTop: 30 }}>
          <h2 style={{ fontSize: 17, fontWeight: 600, color: 'var(--text-hi)', margin: '0 0 12px' }}>Benzer fırsatlar</h2>
          <ul className="plain-list">
            {similar.map(o => (
              <li key={o.id}>
                <Link href={opportunityPath(o)} prefetch={false} className="text-link">{o.title}</Link>
                {o.deadline && <span style={{ color: 'var(--text-low)' }}> · {formatDateTr(o.deadline)}</span>}
              </li>
            ))}
          </ul>
        </section>
      )}
    </SiteShell>
  )
}
