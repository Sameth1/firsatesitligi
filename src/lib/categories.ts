/**
 * Fırsat türleri — TEK DOĞRULUK KAYNAĞI.
 *
 * Arama formu, öneri formu, admin ekranı, API ve yedek liste buradan okur;
 * Python ajanları da bu dosyadaki `slug` değerlerini kullanır
 * (discovery_gate.py · load_category_slugs). Yeni tür eklerken ayrıca:
 *   1. public/icons/<slug>.webp
 *   2. docs/sql/ altında `categories` tablosuna satır (bkz. 131)
 */
export type Category = { slug: string; label: string; blurb: string; accent: string }

export const CATEGORIES: Category[] = [
  { slug: 'scholarship',      label: 'Burs',              blurb: 'Öğrenim ücreti + yaşam gideri', accent: '#7C5CFF' },
  { slug: 'volunteering',     label: 'Gönüllülük',        blurb: 'Masrafların karşılanır',        accent: '#FF5FA2' },
  { slug: 'youth_project',    label: 'Gençlik Projesi',   blurb: 'Kısa süreli, tam fonlu',        accent: '#9B6BFF' },
  { slug: 'internship',       label: 'Staj',              blurb: 'Şirket / kurum deneyimi',       accent: '#5C9EFF' },
  { slug: 'summer_school',    label: 'Yaz Okulu',         blurb: '2–6 haftalık programlar',       accent: '#FFB547' },
  { slug: 'exchange',         label: 'Değişim',           blurb: 'Bir–iki dönem yurt dışı',       accent: '#2BE0C8' },
  { slug: 'research',         label: 'Araştırma',         blurb: 'Laboratuvarda ücretli staj',    accent: '#4CC9F0' },
  { slug: 'competition',      label: 'Yarışma',           blurb: 'Ödüllü, katılım ücretsiz',      accent: '#FF9466' },
  { slug: 'entrepreneurship', label: 'Girişimcilik',      blurb: 'Hızlandırma ve hibe',           accent: '#9BE15D' },
  { slug: 'conference',       label: 'Konferans',         blurb: 'Forum, sempozyum, yol desteği', accent: '#FF6B8A' },
  { slug: 'fellowship',       label: 'Fellowship',        blurb: 'Mezunlara ödenekli program',    accent: '#5AD1A0' },
  { slug: 'residency',        label: 'Sanatçı Konukluğu', blurb: 'Atölye + konaklama',            accent: '#E07CFF' },
]

export const CATEGORY_SLUGS = new Set(CATEGORIES.map(c => c.slug))

export const CATEGORY_LABELS: Record<string, string> =
  Object.fromEntries(CATEGORIES.map(c => [c.slug, c.label]))
