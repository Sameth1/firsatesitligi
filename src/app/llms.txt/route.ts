import { CATEGORIES } from '@/lib/categories'
import { formatDateTr } from '@/lib/format-date'
import { countryNameTr } from '@/lib/countries'
import { fundingLabel } from '@/lib/opportunity-labels'
import { getOpenOpportunities, todayInTurkey } from '@/lib/opportunity-pages'
import { SITE_URL } from '@/lib/site-url'
import { opportunityPath, slugify } from '@/lib/slug'

/** Yapay zekâ sistemleri için site tanıtımı (llmstxt.org) ve açık fırsatların güncel listesi. */
export const revalidate = 3600

export async function GET() {
  const items = await getOpenOpportunities()
  const sections = CATEGORIES.map(c => {
    const list = items.filter(o => o.category_slug === c.slug)
    if (list.length === 0) return null
    const lines = list.map(o => {
      const facts = [
        o.host_countries.map(countryNameTr).join(', '),
        fundingLabel(o.category_slug, o.funding_type),
        o.deadline ? `son başvuru ${formatDateTr(o.deadline)}` : o.deadline_notes,
      ].filter(Boolean).join('; ')
      return `- [${o.title}](${SITE_URL}${opportunityPath(o)}): ${facts}`
    })
    return `## ${c.label}\n\nTüm liste: ${SITE_URL}/firsatlar/${slugify(c.label)}\n\n${lines.join('\n')}`
  }).filter(Boolean).join('\n\n')

  const body = `# fırsateşitliği

> Türkiye'deki gençler için ücretsiz yurt dışı fırsat arama platformu. ${formatDateTr(todayInTurkey())} itibarıyla ${items.length} açık fırsat listeleniyor.

fırsateşitliği (${SITE_URL}), Türkiye'den başvurulabilecek yurt dışı burs, staj, gönüllülük, gençlik projesi, yaz okulu, değişim, araştırma, yarışma ve benzeri programları Türkçe özetleyen açık kaynaklı bir web uygulamasıdır.

- Arama yaş, vatandaşlık, eğitim kademesi, bölüm, dil, ülke ve fırsat türüne göre yapılır; istenmeyen ülke ya da türler hariç tutulabilir.
- Hesap gerekmez, ücretsizdir.
- Her fırsatın sayfasında son başvuru tarihi, destek, şartlar ve resmî kaynak bağlantısı bulunur. Başvuru programın kendi sayfasında yapılır.
- Bütün liste: ${SITE_URL}/firsatlar
- Kaynak kod: https://github.com/Sameth1/firsatesitligi

${sections}
`
  return new Response(body, { headers: { 'Content-Type': 'text/plain; charset=utf-8' } })
}
