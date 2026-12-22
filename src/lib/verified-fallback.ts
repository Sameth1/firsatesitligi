import type { MatchParams, Opportunity } from '@/types'
import data from '@/data/verified-opportunities.json'
import { CATEGORY_ACCENT } from '@/lib/category-assets'

/**
 * Canlı veritabanı cevap vermediğinde kullanılan yedek liste.
 *
 * Kayıtlar resmî sayfalarından elle kontrol edildi (`checked_on`). Aynı dosya
 * docs/sql/130'un da kaynağı; ikisini scripts/render_verified_sql.py eşitler.
 * Eşleştirme kuralı docs/sql/128 ile birebir aynı olmak zorunda: kural orada
 * değişirse burada da değişmeli.
 */

type Entry = (typeof data)['opportunities'][number]

export const FALLBACK_CHECKED_ON: string = data.checked_on

const CATEGORY_LABELS: Record<string, string> = {
  scholarship: 'Burs',
  volunteering: 'Gönüllülük',
  youth_project: 'Gençlik Projesi',
  internship: 'Staj',
  summer_school: 'Yaz Okulu',
  exchange: 'Değişim',
}

/** Türkiye takvimine göre bugün (YYYY-MM-DD). */
function todayInTurkey(): string {
  return new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Istanbul' }).format(new Date())
}

/** Kayıt şart yazmamışsa ya da herkese açıksa elemez (bkz. 128). */
function allows(list: string[], wildcard: string, value: string | null | undefined): boolean {
  return !value || list.length === 0 || list.includes(wildcard) || list.includes(value)
}

function matches(e: Entry, p: MatchParams, today: string): boolean {
  // Son tarihi olmayan kayıt da sonsuza dek "açık" sayılmaz: `expires_on`
  // geçince elle yeniden kontrol edilene kadar gösterilmez.
  const lastDay = e.deadline ?? e.expires_on
  if (lastDay && lastDay < today) return false

  if (p.p_host_country && !e.host_countries.includes(p.p_host_country)) return false
  if (p.p_category_slug && e.category_slug !== p.p_category_slug) return false
  if (!allows(e.eligible_citizenships, 'all', p.p_citizenship)) return false
  if (p.p_age != null && e.age_min != null && p.p_age < e.age_min) return false
  if (p.p_age != null && e.age_max != null && p.p_age > e.age_max) return false

  if (p.p_study_level !== 'any' && !allows(e.study_level, 'any', p.p_study_level)) return false
  if (!allows(e.target_fields, 'all', p.p_field)) return false
  return allows(e.required_languages, 'all', p.p_language?.toLowerCase())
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
