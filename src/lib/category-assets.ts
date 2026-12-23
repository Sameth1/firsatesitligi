import { CATEGORIES } from '@/lib/categories'

/**
 * Kategori görselleri — Higgsfield ile üretilmiş cam/iridesan 3B ikonlar.
 *
 * Dosyalar `public/icons/*.webp` altında, siyah zemin alfaya çevrilmiş olarak
 * duruyor; bu yüzden hem koyu hem açık yüzeylerde halesiyle birlikte çalışıyor.
 * Hem form ekranındaki seçim kartları hem sonuç kartları buradan okur ki
 * ikon–kategori eşlemesi tek yerde kalsın.
 */

export const CATEGORY_ICON_SRC: Record<string, string> =
  Object.fromEntries(CATEGORIES.map(c => [c.slug, `/icons/${c.slug}.webp`]))

/** Kartların vurgu rengi — sahneye gönderilen darbe de bu rengi kullanır. */
export const CATEGORY_ACCENT: Record<string, string> =
  Object.fromEntries(CATEGORIES.map(c => [c.slug, c.accent]))
