import { deadlineCalendar } from '@/lib/calendar'
import { getPublished, isOpen } from '@/lib/opportunity-pages'
import { SITE_URL } from '@/lib/site-url'
import { opportunityPath } from '@/lib/slug'

export async function GET(_request: Request, { params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params
  const { live, items } = await getPublished()
  const opp = items.find(o => o.id.slice(0, 8) === slug.slice(-8))
  if (!opp?.deadline || !isOpen(opp)) {
    return new Response('Bu fırsat için takvim kaydı yok.', { status: opp || live ? 404 : 503 })
  }
  return new Response(
    deadlineCalendar({ ...opp, deadline: opp.deadline }, SITE_URL + opportunityPath(opp), new Date()),
    { headers: {
      'Content-Type': 'text/calendar; charset=utf-8',
      'Content-Disposition': 'attachment; filename="son-basvuru.ics"',
    } },
  )
}
