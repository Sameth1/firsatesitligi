/**
 * Resmî sayfanın Türkçesi: Google Çeviri bağlantısı. Sayfayı kopyalayıp
 * saklamıyoruz; metin kurumun, üstelik şartlar değişince kopya bayatlar.
 * Çeviri yalnız bilgi sayfası için: başvuru formu özgün adresinde doldurulur.
 */

/** Çeviriyi engelleyen ya da çevrilmeyen siteler (29 Aralık 2026'da denendi). */
const NOT_TRANSLATABLE = new Set([
  'stipendiumhungaricum.hu',
  'ifdesign.com',
  'blueoceancompetition.org',
  'www.mercatus.org',
  'air-j.info',
  'www.heidelberg-laureate-forum.org',
  'choreomundus.org',
])

export function turkishPageUrl(pageUrl: string | null | undefined): string | null {
  if (!pageUrl || !/^https?:/.test(pageUrl)) return null
  try {
    if (NOT_TRANSLATABLE.has(new URL(pageUrl).hostname)) return null
  } catch {
    return null
  }
  return `https://translate.google.com/translate?sl=auto&tl=tr&u=${encodeURIComponent(pageUrl)}`
}
