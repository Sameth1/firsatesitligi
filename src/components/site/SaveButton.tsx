'use client'

import { toggleSaved, useSaved } from '@/lib/saved'

export default function SaveButton({ opp, className = 'save-btn' }: {
  opp: { id: string; title: string }
  className?: string
}) {
  const saved = useSaved().some(e => e.id === opp.id)
  return (
    <button type="button" className={className} aria-pressed={saved}
      aria-label={`${opp.title}: ${saved ? 'kaydedildi, listeden çıkar' : 'kaydet'}`}
      onClick={() => toggleSaved(opp)}>
      {saved ? '★ Kaydedildi' : '☆ Kaydet'}
    </button>
  )
}
