import { ImageResponse } from 'next/og'
import { countryNameTr } from '@/lib/countries'
import { formatDateTr } from '@/lib/format-date'
import { getPublished } from '@/lib/opportunity-pages'

export const size = { width: 1200, height: 630 }
export const contentType = 'image/png'
export const alt = 'fırsateşitliği fırsat kartı'
export const revalidate = 3600

/** WhatsApp ve sosyal medyada bağlantının önizleme görseli. */
export default async function Image({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params
  const opp = (await getPublished()).items.find(o => o.id.slice(0, 8) === slug.slice(-8))
  const country = opp && opp.host_countries.length === 1 ? countryNameTr(opp.host_countries[0]) : null

  return new ImageResponse(
    <div style={{
      width: '100%', height: '100%', display: 'flex', flexDirection: 'column',
      justifyContent: 'space-between', padding: 72, color: '#F4F2FF',
      background: 'linear-gradient(135deg, #241C5C 0%, #120E33 50%, #070616 100%)',
    }}>
      <div style={{ display: 'flex', fontSize: 34, color: '#B3ACDE' }}>
        {[opp?.category_label_tr, country].filter(Boolean).join(' · ') || 'Yurt dışı fırsatları'}
      </div>
      <div style={{ display: 'flex', fontSize: 62, lineHeight: 1.15, letterSpacing: -1.5 }}>
        {opp?.title ?? 'fırsateşitliği'}
      </div>
      <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 32 }}>
        <div style={{ display: 'flex', color: '#2BE0C8' }}>
          {opp?.deadline ? `Son başvuru: ${formatDateTr(opp.deadline)}` : ''}
        </div>
        <div style={{ display: 'flex' }}>fırsateşitliği</div>
      </div>
    </div>,
    size,
  )
}
