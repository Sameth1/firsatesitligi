import type { Metadata } from 'next'
import SiteShell from '@/components/site/SiteShell'
import { getPublished, isOpen } from '@/lib/opportunity-pages'
import { opportunityPath } from '@/lib/slug'
import SavedList from './SavedList'

export const revalidate = 3600

export const metadata: Metadata = {
  title: 'Kaydettiklerim | fırsateşitliği',
  robots: { index: false },
}

export default async function SavedPage() {
  const { live, items } = await getPublished()
  return (
    <SiteShell maxWidth={860} crumbs={[{ label: 'Fırsatlar', href: '/firsatlar' }, { label: 'Kaydettiklerim' }]}>
      <h1 className="site-h1">Kaydettiklerim</h1>
      <SavedList complete={live} published={items.map(o => ({
        id: o.id, path: opportunityPath(o), title: o.title, deadline: o.deadline, open: isOpen(o),
      }))} />
    </SiteShell>
  )
}
