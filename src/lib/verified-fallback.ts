import type { MatchParams, Opportunity } from '@/types'
import data from '@/data/verified-opportunities.json'
import { CATEGORY_LABELS } from '@/lib/categories'
import { CATEGORY_ACCENT } from '@/lib/category-assets'

/**
 * Canlı veritabanı cevap vermediğinde kullanılan yedek liste.
 *
 * Kayıtlar resmî sayfalarından elle kontrol edildi (`checked_on`). Aynı dosya
 * docs/sql/131'in da kaynağı; ikisini scripts/render_verified_sql.py eşitler.
 * Eşleştirme kuralı docs/sql/133 ile birebir aynı olmak zorunda: kural orada
 * değişirse burada da değişmeli.
 */

type Entry = (typeof data)['opportunities'][number]

export const FALLBACK_CHECKED_ON: string = data.checked_on

/** Türkiye takvimine göre bugün (YYYY-MM-DD). */
function todayInTurkey(): string {
  return new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Istanbul' }).format(new Date())
}

/** Virgülle ayrılmış parametre → liste. */
function split(value: string | null | undefined): string[] {
  return value ? value.split(',') : []
}

/** Kayıt şart yazmamışsa ya da herkese açıksa elemez (bkz. 128). */
function allows(list: string[], wildcard: string, wanted: string[]): boolean {
  return wanted.length === 0 || list.length === 0 || list.includes(wildcard)
    || wanted.some(v => list.includes(v))
}

/** Kaydın istediği her şey hariç tutulanların içindeyse kayıt elenir. */
function onlyExcluded(list: string[], excluded: string[] | undefined): boolean {
  return list.length > 0 && list.every(v => excluded?.includes(v))
}

function matches(e: Entry, p: MatchParams, today: string): boolean {
  // Son tarihi olmayan kayıt da sonsuza dek "açık" sayılmaz: `expires_on`
  // geçince elle yeniden kontrol edilene kadar gösterilmez.
  const lastDay = e.deadline ?? e.expires_on
  if (lastDay && lastDay < today) return false

  const hosts = split(p.p_host_country)
  if (hosts.length && !hosts.some(c => e.host_countries.includes(c))) return false
  const categories = split(p.p_category_slug)
  if (categories.length && !categories.includes(e.category_slug)) return false
  if (!allows(e.eligible_citizenships, 'all', split(p.p_citizenship))) return false
  if (p.p_age != null && e.age_min != null && p.p_age < e.age_min) return false
  if (p.p_age != null && e.age_max != null && p.p_age > e.age_max) return false

  const levels = split(p.p_study_level)
  if (!levels.includes('any') && !allows(e.study_level, 'any', levels)) return false
  if (!allows(e.target_fields, 'all', split(p.p_field))) return false
  if (!allows(e.required_languages, 'all', split(p.p_language?.toLowerCase()))) return false

  // Hariç tutma (bkz. 133): bir ülkesi hariç olan kayıt tümüyle elenir; bölüm,
  // dil ve kademede başka seçenek bırakan kayıt kalır.
  const x = p.p_exclude
  if (!x) return true
  return !x.countries?.some(c => e.host_countries.includes(c))
    && !x.categories?.includes(e.category_slug)
    && !onlyExcluded(e.study_level, x.study_levels)
    && !onlyExcluded(e.target_fields, x.fields)
    && !onlyExcluded(e.required_languages, x.languages)
}

function toOpportunity(e: Entry, today: string): Opportunity {
  return {
    id: e.id,
    title: e.title,
    official_url: e.official_url,
    details_url: e.details_url,
    deadline: e.deadline,
    deadline_notes: e.deadline_notes,
    host_countries: e.host_countries,
    funding_type: e.funding_type,
    funding_notes: e.funding_notes,
    eligibility_notes: null,
    eligibility_notes_tr: e.eligibility_notes_tr,
    summary_tr: e.summary_tr,
    language_requirement: e.language_requirement,
    age_min: e.age_min,
    age_max: e.age_max,
    category_slug: e.category_slug,
    category_label_tr: CATEGORY_LABELS[e.category_slug] ?? e.category_slug,
    category_color: CATEGORY_ACCENT[e.category_slug] ?? '#7C5CFF',
    documents: [],
    is_featured: false,
    submitted_by_nickname: null,
    days_until_deadline: e.deadline
      ? Math.round((Date.parse(e.deadline) - Date.parse(today)) / 86_400_000)
      : null,
    application_route_status: e.application_route_status as Opportunity['application_route_status'],
    application_method: e.application_method as Opportunity['application_method'],
    application_url_verified_at: e.application_route_status === 'verified' ? data.checked_on : null,
  }
}

export function matchFallback(params: MatchParams, today = todayInTurkey()): Opportunity[] {
  return data.opportunities
    .filter(e => matches(e, params, today))
    .map(e => toOpportunity(e, today))
    .sort((a, b) => (a.deadline ?? '9999').localeCompare(b.deadline ?? '9999'))
}
