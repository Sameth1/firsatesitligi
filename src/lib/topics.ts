import { CATEGORIES } from '@/lib/categories'
import { ALL_COUNTRIES } from '@/lib/countries'
import { slugify } from '@/lib/slug'
import type { Opportunity } from '@/types'

/**
 * Konu sayfaları: /firsatlar/burs, /firsatlar/almanya, /firsatlar/almanya-burs,
 * /firsatlar/son-basvuru-ocak-2027, /firsatlar/masraflari-karsilanan
 *
 * Liste veriden süzülür, elle yazılmış içerik yoktur. Adres her zaman açılır;
 * konuda az fırsat kaldığında sayfa arama motorlarına kapatılır (isIndexable).
 */
export type Topic = {
  slug: string
  kind: 'category' | 'country' | 'combo' | 'month' | 'funding'
  title: string
  matches: (opp: Opportunity) => boolean
}

/** [tek başına başlık, ülke adından sonra gelen başlık] */
const HEADINGS: Record<string, [string, string]> = {
  scholarship:      ['Yurt Dışı Bursları', 'Bursları'],
  volunteering:     ['Yurt Dışı Gönüllülük Fırsatları', 'Gönüllülük Fırsatları'],
  youth_project:    ['Uluslararası Gençlik Projeleri', 'Gençlik Projeleri'],
  internship:       ['Yurt Dışı Stajları', 'Stajları'],
  summer_school:    ['Yurt Dışı Yaz Okulları', 'Yaz Okulları'],
  exchange:         ['Değişim Programları', 'Değişim Programları'],
  research:         ['Yurt Dışı Araştırma Programları', 'Araştırma Programları'],
  competition:      ['Uluslararası Yarışmalar', 'Yarışmaları'],
  entrepreneurship: ['Girişimcilik Programları', 'Girişimcilik Programları'],
  conference:       ['Uluslararası Konferans ve Forumlar', 'Konferans ve Forumları'],
  fellowship:       ['Fellowship Programları', 'Fellowship Programları'],
  residency:        ['Sanatçı Konuklukları', 'Sanatçı Konuklukları'],
}

const MONTHS = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık']

export const CATEGORY_TOPICS: Topic[] = CATEGORIES.map(c => ({
  slug: slugify(c.label),
  kind: 'category',
  title: HEADINGS[c.slug]?.[0] ?? c.label,
  matches: opp => opp.category_slug === c.slug,
}))

const COUNTRY_TOPICS = ALL_COUNTRIES.map(c => ({
  slug: slugify(c.nameTr),
  kind: 'country' as const,
  code: c.code,
  name: c.nameTr,
  title: `${c.nameTr} Burs, Staj ve Gönüllülük Fırsatları`,
  matches: (opp: Opportunity) => opp.host_countries.includes(c.code),
}))

const COMBO_TOPICS: Topic[] = COUNTRY_TOPICS.flatMap(country => CATEGORIES.map((c, i) => ({
  slug: `${country.slug}-${CATEGORY_TOPICS[i].slug}`,
  kind: 'combo' as const,
  title: `${country.name} ${HEADINGS[c.slug]?.[1] ?? c.label}`,
  matches: (opp: Opportunity) => opp.category_slug === c.slug && country.matches(opp),
})))

const FUNDING_TOPIC: Topic = {
  slug: 'masraflari-karsilanan',
  kind: 'funding',
  title: 'Masrafları Karşılanan Yurt Dışı Fırsatları',
  matches: opp => opp.funding_type === 'full',
}

const STATIC_TOPICS = new Map<string, Topic>(
  [...COMBO_TOPICS, ...COUNTRY_TOPICS, FUNDING_TOPIC, ...CATEGORY_TOPICS].map(t => [t.slug, t]),
)

function monthTopic(year: string, month: number): Topic {
  const prefix = `${year}-${String(month).padStart(2, '0')}`
  return {
    slug: `son-basvuru-${slugify(MONTHS[month - 1])}-${year}`,
    kind: 'month',
    title: `Son Başvurusu ${MONTHS[month - 1]} ${year} Olan Fırsatlar`,
    matches: opp => opp.deadline?.startsWith(prefix) ?? false,
  }
}

export function findTopic(slug: string): Topic | null {
  const month = slug.match(/^son-basvuru-([a-z]+)-(20\d\d)$/)
  if (month) {
    const index = MONTHS.findIndex(m => slugify(m) === month[1])
    return index < 0 ? null : monthTopic(month[2], index + 1)
  }
  return STATIC_TOPICS.get(slug) ?? null
}

/** Arama motorlarına açılacak en az fırsat sayısı; tek kayıtlık liste sayfası değersizdir. */
const MIN_ITEMS = { category: 1, funding: 1, month: 2, country: 2, combo: 3 }

export function isIndexable(topic: Topic, count: number): boolean {
  return count >= MIN_ITEMS[topic.kind]
}

/** Şu an içeriği yeterli olan konular, fırsat sayılarıyla. */
export function activeTopics(items: Opportunity[]): { topic: Topic; count: number }[] {
  const months = [...new Set(items.flatMap(o => (o.deadline ? [o.deadline.slice(0, 7)] : [])))]
    .sort()
    .map(m => monthTopic(m.slice(0, 4), Number(m.slice(5, 7))))
  return [...CATEGORY_TOPICS, FUNDING_TOPIC, ...months, ...COUNTRY_TOPICS, ...COMBO_TOPICS]
    .map(topic => ({ topic, count: items.filter(topic.matches).length }))
    .filter(({ topic, count }) => isIndexable(topic, count))
}
