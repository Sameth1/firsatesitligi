import { deadlineCalendar } from '@/lib/calendar'
import { findPublished, isOpen } from '@/lib/opportunity-pages'
import { SITE_URL } from '@/lib/site-url'
import { opportunityPath } from '@/lib/slug'

export async function GET(_request: Request, { params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params
  const { opp } = await findPublished(slug)
  if (!opp?.deadline || !isOpen(opp)) {
    return new Response('Bu fırsat için takvim kaydı yok.', { status: 404 })
  }
  return new Response(
    deadlineCalendar({ ...opp, deadline: opp.deadline }, SITE_URL + opportunityPath(opp), new Date()),
    { headers: {
      'Content-Type': 'text/calendar; charset=utf-8',
      'Content-Disposition': 'attachment; filename="son-basvuru.ics"',
    } },
  )
}
