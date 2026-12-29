export type Category = {
  id: string
  slug: string
  label_tr: string
  label_en: string
  color: string
}

export type Document = {
  name: string
  is_required: boolean
  notes: string | null
}

export type Opportunity = {
  id: string
  title: string
  official_url: string
  deadline: string | null
  deadline_notes: string | null
  host_countries: string[]
  funding_type: string
  funding_notes: string | null
  eligibility_notes: string | null
  language_requirement: string | null
  age_min: number | null
  age_max: number | null
  category_slug: string
  category_label_tr: string
  category_color: string
  documents: Document[]
  is_featured: boolean
  days_until_deadline: number | null
  submitted_by_nickname: string | null
  /** 090 SQL sonrası: son sunucu tarafı URL kontrolü (yoksa null) */
  last_url_check_at?: string | null
  last_url_check_status?: number | null
  /** 101 SQL sonrası: Türkçe kısa özet (migration çalışmadıysa undefined) */
  summary_tr?: string | null
  eligibility_notes_tr?: string | null
  /** 113 SQL: bilgi sayfası ve doğrulanmış gerçek başvuru adımı ayrımı */
  details_url?: string | null
  application_route_status?: 'verified' | 'guided' | 'unverified' | 'missing' | null
  application_method?: 'online_form' | 'portal' | 'email' | 'document' | null
  application_url_verified_at?: string | null
}

/** Sonuçlardan çıkarılacaklar (bkz. docs/sql/133). */
export type MatchExclude = {
  countries?: string[]
  categories?: string[]
  study_levels?: string[]
  fields?: string[]
  languages?: string[]
}

/**
 * Ülke, tür, kademe, bölüm ve dil virgülle ayrılmış birden çok değer alabilir
 * ("DE,FR"); biri uyuyorsa kayıt eşleşir.
 */
export type MatchParams = {
  p_host_country?: string | null
  p_category_slug?: string | null
  /** null: vatandaşlık şartına bakılmaz */
  p_citizenship?: string | null
  p_age?: number | null
  p_study_level?: string | null
  p_highest_edu?: string | null
  p_field?: string | null
  p_language?: string | null
  p_exclude?: MatchExclude | null
}

export type FilterOptions = {
  fields: string[]
  languages: string[]
}
