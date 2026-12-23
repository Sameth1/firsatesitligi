'use client'

/**
 * Arama ve sonuç ekranlarının zemini. Renk geçişi hemen CSS ile gelir; 3B
 * katman (three.js dâhil) ancak bölüm ekrana yaklaşınca ve sayfa boşa çıkınca
 * indirilir. Böylece ilk açılışı ve form düğmelerini bekletmez.
 */

import { useEffect, useRef, useState } from 'react'
import dynamic from 'next/dynamic'
import { sceneAllowed, whenPageIdle } from '@/lib/scene-budget'

const SearchCanvas = dynamic(() => import('./SearchCanvas'), { ssr: false })

export default function SearchScene({ density = 1 }: { density?: number }) {
  const rootRef = useRef<HTMLDivElement>(null)
  const [ready, setReady] = useState(false)

  useEffect(() => {
    const root = rootRef.current
    if (!root || !sceneAllowed()) return
    let cancelIdle: (() => void) | null = null
    const io = new IntersectionObserver(entries => {
      if (!entries[0]?.isIntersecting) return
      io.disconnect()
      cancelIdle = whenPageIdle(() => setReady(true))
    }, { rootMargin: '200px' })
    io.observe(root)
    return () => { io.disconnect(); cancelIdle?.() }
  }, [])

  return (
    <div
      ref={rootRef}
      aria-hidden="true"
      style={{
        position: 'absolute', inset: 0, zIndex: 0,
        pointerEvents: 'none', overflow: 'hidden',
        background: 'radial-gradient(120% 90% at 50% 0%, #241C5C 0%, #120E33 45%, #070616 100%)',
      }}
    >
      {ready && <SearchCanvas density={density} />}
    </div>
  )
}
