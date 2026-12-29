'use client'

import { useState } from 'react'

/** Telefonda paylaşım menüsünü açar (WhatsApp vb.); masaüstünde bağlantıyı kopyalar. */
export default function ShareButton({ title, url }: { title: string; url: string }) {
  const [note, setNote] = useState<string | null>(null)

  async function share() {
    if (navigator.share && window.matchMedia('(pointer: coarse)').matches) {
      // Kullanıcı menüyü kapatırsa hata döner; yapılacak bir şey yok.
      await navigator.share({ title, url }).catch(() => undefined)
      return
    }
    try {
      await navigator.clipboard.writeText(url)
      setNote('Bağlantı kopyalandı ✓')
    } catch {
      setNote('Kopyalanamadı')
    }
    window.setTimeout(() => setNote(null), 2500)
  }

  return (
    <button type="button" onClick={share} className="secondary-btn">
      <span aria-live="polite">{note ?? 'Paylaş'}</span>
    </button>
  )
}
