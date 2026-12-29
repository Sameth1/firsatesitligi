/** Fırsat alanlarının Türkçe karşılıkları — kart, arama formu ve fırsat sayfası ortak kullanır. */

const FUNDING_LABELS: Record<string, string> = {
  full: 'Tam Burs',
  partial: 'Kısmi Burs',
  free: 'Ücretsiz',
  stipend: 'Harçlık',
}

// "Burs" sözü yalnız burs kategorisinde doğru; gönüllülük ya da projede
// karşılanan şey masraflar.
const COVERAGE_LABELS: Record<string, string> = {
  full: 'Masraflar karşılanır',
  partial: 'Kısmi destek',
}

export function fundingLabel(categorySlug: string, fundingType: string): string {
  return (categorySlug !== 'scholarship' && COVERAGE_LABELS[fundingType])
    || FUNDING_LABELS[fundingType] || fundingType
}

const APPLICATION_LABELS: Record<string, string> = {
  online_form: 'Hemen Başvur',
  portal: 'Başvuruyu Başlat',
  email: 'E-posta ile Başvur',
  document: 'Formu İndir',
}

export function applicationLabel(method: string | null | undefined): string {
  return APPLICATION_LABELS[method || ''] || 'Hemen Başvur'
}

export const STUDY_LEVEL_OPTIONS = [
  { value: 'high_school', label: 'Lise',          icon: '🏫' },
  { value: 'bachelor', label: 'Lisans',        icon: '📘' },
  { value: 'master',   label: 'Yüksek Lisans', icon: '📗' },
  { value: 'phd',      label: 'Doktora',       icon: '🔬' },
  { value: 'graduate', label: 'Mezun',         icon: '🎓' },
]

export const LANGUAGE_OPTIONS = [
  { value: 'en', label: 'İngilizce' },
  { value: 'de', label: 'Almanca' },
  { value: 'fr', label: 'Fransızca' },
  { value: 'es', label: 'İspanyolca' },
  { value: 'it', label: 'İtalyanca' },
  { value: 'nl', label: 'Felemenkçe' },
  { value: 'tr', label: 'Türkçe' },
  { value: 'none', label: 'Yabancı dil bilmiyorum' },
]
