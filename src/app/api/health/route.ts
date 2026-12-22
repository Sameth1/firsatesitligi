import { createClient } from '@supabase/supabase-js'

/**
 * Günde bir kez Vercel Cron çağırır (vercel.json).
 *
 * NEDEN VAR: Supabase'in ücretsiz planı kullanılmayan projeyi durduruyor.
 * Aralık 2026'da GitHub zamanlanmış görevleri kapatınca veritabanına giden
 * düzenli istek kesildi ve sitenin araması düştü. Bu uç GitHub'dan bağımsız
 * olarak gerçek bir sorgu yapar; cevap 503 ise veritabanı kapalı demektir.
 */

export const dynamic = 'force-dynamic'

export async function GET() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
  if (!url || !key) return Response.json({ database: 'not_configured' }, { status: 503 })

  try {
    const { error } = await createClient(url, key, { auth: { persistSession: false } })
      // Var olmayan ülke kodu: tablo okunur, satır dönmez.
      .rpc('match_opportunities', { p_host_country: '--' })
      .abortSignal(AbortSignal.timeout(8000))
    if (!error) return Response.json({ database: 'ok' })
    console.error('health:', error.message)
  } catch (error) {
    console.error('health:', error)
  }
  return Response.json({ database: 'unavailable' }, { status: 503 })
}
