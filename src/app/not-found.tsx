import type { Metadata } from 'next'
import Link from 'next/link'
import SiteShell from '@/components/site/SiteShell'

export const metadata: Metadata = { title: 'Sayfa bulunamadı | fırsateşitliği', robots: { index: false } }

export default function NotFound() {
  return (
    <SiteShell maxWidth={860} crumbs={[{ label: 'Fırsatlar', href: '/firsatlar' }, { label: 'Bulunamadı' }]}>
      <h1 className="site-h1">Bu sayfa artık yok</h1>
      <p className="site-lead">Fırsatın başvurusu kapanmış ya da adres yanlış olabilir.</p>
      <Link href="/firsatlar" className="text-link">Açık olan bütün fırsatlara bak →</Link>
    </SiteShell>
  )
}
