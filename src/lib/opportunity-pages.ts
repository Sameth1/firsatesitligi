import data from '@/data/verified-opportunities.json'
import { CATEGORY_ACCENT } from '@/lib/category-assets'
import { CATEGORY_LABELS } from '@/lib/categories'
import type { Opportunity } from '@/types'

/**
 * Fırsat ve konu sayfalarının verisi (yalnız sunucuda).
 *
 * Sayfalar saatte bir yenilenir. Veritabanı cevap vermezse elle doğrulanmış
 * yedek liste kullanılır; `live: false` ise "bu fırsat yok" denemez, çünkü
 * yedek listede olmayan kayıt veritabanında duruyor olabilir.
 */

export type PageOpportunity = Opportunity & {
  study_level: string[]
  target_fields: string[]
  eligible_citizenships: string[]
  /** Kaydın en son kontrol edildiği gün (YYYY-MM-DD) */
  checked_on: string | null
}

type Row = Omit<PageOpportunity,
  'category_slug' | 'category_label_tr' | 'category_color' | 'documents' | 'days_until_deadline' | 'checked_on'
> & { categories: { slug: string } | null; last_verified_at: string | null; created_at: string }

const COLUMNS = [
  'id', 'title', 'official_url', 'details_url', 'deadline', 'deadline_notes', 'host_countries',
  'eligible_citizenships', 'target_fields', 'study_level', 'age_min', 'age_max',
  'language_requirement', 'eligibility_notes', 'eligibility_notes_tr', 'funding_type',
  'funding_notes', 'summary_tr', 'is_featured', 'application_route_status', 'application_method',
  'application_url_verified_at', 'last_url_check_at', 'last_url_check_status',
  'submitted_by_nickname', 'last_verified_at', 'created_at', 'categories(slug)',
].join(',')

/** Türkiye takvimine göre bugün (YYYY-MM-DD). */
export function todayInTurkey(): string {
  return new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Istanbul' }).format(new Date())
}

function daysUntil(deadline: string | null, today: string): number | null {
  return deadline ? Math.round((Date.parse(deadline) - Date.parse(today)) / 86_400_000) : null
}

function decorate(slug: string) {
  return {
    category_slug: slug,
    category_label_tr: CATEGORY_LABELS[slug] ?? slug,
    category_color: CATEGORY_ACCENT[slug] ?? '#7C5CFF',
    documents: [],
  }
}

async function fetchRows(filter = '', revalidate = 3600): Promise<Row[]> {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
  if (!url || !key) throw new Error('Supabase adresi veya anahtarı tanımlı değil.')
  const res = await fetch(
    `${url}/rest/v1/opportunities?select=${COLUMNS}&is_active=eq.true`
    + '&application_route_status=in.(verified,guided)&order=deadline.asc.nullslast,title.asc' + filter,
    { headers: { apikey: key }, next: { revalidate }, signal: AbortSignal.timeout(8000) },
  )
  if (!res.ok) throw new Error(`opportunities ${res.status}`)
  return await res.json() as Row[]
}

function fallbackRows(): PageOpportunity[] {
  const today = todayInTurkey()
  return data.opportunities
    .filter(e => !e.expires_on || e.expires_on >= today)
    .map(e => ({
      ...e,
      ...decorate(e.category_slug),
      eligibility_notes: null,
      is_featured: false,
      submitted_by_nickname: null,
      days_until_deadline: daysUntil(e.deadline, today),
      application_route_status: e.application_route_status as Opportunity['application_route_status'],
      application_method: e.application_method as Opportunity['application_method'],
      checked_on: data.checked_on,
    }))
    .sort((a, b) => (a.deadline ?? '9999').localeCompare(b.deadline ?? '9999'))
}

function toOpportunity({ categories, last_verified_at, created_at, ...row }: Row): PageOpportunity {
  return {
    ...row,
    ...decorate(categories?.slug ?? ''),
    days_until_deadline: daysUntil(row.deadline, todayInTurkey()),
    checked_on: (last_verified_at ?? created_at)?.slice(0, 10) ?? null,
  }
}

/** Yayındaki bütün kayıtlar; son tarihi geçmiş ama henüz kaldırılmamış olanlar dâhil. */
export async function getPublished(): Promise<{ live: boolean; items: PageOpportunity[] }> {
  try {
    return { live: true, items: (await fetchRows()).map(toOpportunity) }
  } catch (error) {
    console.error('Fırsat sayfaları yedek listeyle üretildi:', error)
    return { live: false, items: fallbackRows() }
  }
}

/**
 * Adresteki kısa kimlikle kayıt. Saatlik listede yoksa veritabanına ayrıca
 * sorulur: yeni yayımlanan kaydın sayfası liste yenilenene kadar 404 kalmasın.
 */
export async function findPublished(slug: string): Promise<{ opp: PageOpportunity | undefined; items: PageOpportunity[] }> {
  const { live, items } = await getPublished()
  const key = slug.slice(-8)
  const opp = items.find(o => o.id.slice(0, 8) === key)
  if (opp || !/^[0-9a-f]{8}$/.test(key)) return { opp, items }
  // Yedek listede olmayan kayıt veritabanında olabilir: hata verilirse son
  // sağlam sayfa yayında kalır, 404 ise önbelleğe girerdi.
  if (!live) throw new Error('Veritabanına ulaşılamadı.')
  const [row] = await fetchRows(
    `&id=gte.${key}-0000-0000-0000-000000000000&id=lte.${key}-ffff-ffff-ffff-ffffffffffff`, 60)
  return { opp: row && toOpportunity(row), items }
}

export function isOpen(opp: Opportunity): boolean {
  return opp.days_until_deadline === null || opp.days_until_deadline >= 0
}

/** Başvurusu hâlâ açık fırsatlar, son tarihi yakın olan önce. */
export async function getOpenOpportunities(): Promise<PageOpportunity[]> {
  return (await getPublished()).items.filter(isOpen)
}
