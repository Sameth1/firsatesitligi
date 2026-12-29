const TR: Record<string, string> = { ç: 'c', ğ: 'g', ı: 'i', ö: 'o', ş: 's', ü: 'u' }

/** "Émile Boutmy Bursu — Fransa" → "emile-boutmy-bursu-fransa" */
export function slugify(text: string): string {
  return text
    .toLocaleLowerCase('tr-TR')
    .replace(/[çğıöşü]/g, c => TR[c])
    .normalize('NFD')
    .replace(/[\u0300-\u036f’']/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
}

/** Kısa kimlik sona eklenir: başlık değişse de eski bağlantı aynı fırsatı bulur. */
export function opportunityPath(opp: { id: string; title: string }): string {
  const name = slugify(opp.title).slice(0, 80).replace(/-+$/, '')
  return `/firsat/${name}-${opp.id.slice(0, 8)}`
}
