import type { MatchParams, Opportunity } from '@/types'

/**
 * match_opportunities çağrısı — supabase-js YERİNE düz fetch.
 *
 * supabase-js her istekten önce oturum kilidini bekliyor. Kilit takılı kalırsa
 * (ör. donmuş başka bir sekme) istek hiç gönderilmiyor, `abortSignal` de o
 * beklemeyi kesmiyor: arama sonsuza kadar "Aranıyor…"da kalıyordu. Arama
 * herkese açık, oturuma ihtiyacı yok.
 */
export async function searchOpportunities(
  params: MatchParams, signal: AbortSignal,
): Promise<Opportunity[]> {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
  if (!url || !key) throw new Error('Supabase adresi veya anahtarı tanımlı değil.')

  const res = await fetch(`${url}/rest/v1/rpc/match_opportunities`, {
    method: 'POST',
    headers: { apikey: key, 'Content-Type': 'application/json' },
    body: JSON.stringify(params),
    signal,
  })
  if (!res.ok) throw new Error(`match_opportunities ${res.status}`)
  return await res.json() as Opportunity[]
}
