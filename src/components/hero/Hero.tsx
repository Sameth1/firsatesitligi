'use client'

/**
 * Açılış sahnesi — WebGL arka plan + GSAP ile koreografi.
 * İçerik metni DOM'da düz metin olarak durur (SEO/GEO için önemli) ve HİÇ
 * gizlenmez: sayfa açılır açılmaz okunur ve tıklanır. 3B sahne sayfa boşa
 * çıkınca indirilir; kağıt uçak hazır metnin üstünden bir kez geçer.
 */

import { useEffect, useRef, useState } from 'react'
import dynamic from 'next/dynamic'
import gsap from 'gsap'
import { ScrollTrigger } from 'gsap/ScrollTrigger'
import {
  claimFlight,
  releaseFlight,
  setFlightActive,
  setFlightProgress,
  whenFlightSceneReady,
} from './flightBus'
import { sceneAllowed, whenPageIdle } from '@/lib/scene-budget'

// WebGL yalnız istemcide — SSR'da canvas oluşturulmaz.
const HeroCanvas = dynamic(() => import('./HeroCanvas'), { ssr: false })

// Başlık marka kilidinin kendisi. Header'daki logo iki tonlu (mor + siyah)
// ama o beyaz zeminde duruyor; burada zemin zaten mor, o yüzden vurgu rengi
// denendi ve okunmuyordu — başlığın tamamı beyaz kalıyor.
// İki parçanın arasında boşluk YOK; dar ekranda taşmak yerine alt satıra
// kayabilsinler diye ayrı inline-block'lar.
// Büyük harf Türkçe kurallarına göre ELLE yazılıyor: CSS text-transform
// uppercase, tarayıcı diline göre 'ı'yı 'I' yerine 'I' ama 'i'yi de 'I'
// yapabiliyor (tr-TR yerelinde doğrusu 'İ'). Sabit metin bu riski kaldırıyor.
const HEADLINE = ['FIRSAT', 'EŞİTLİĞİ']

export default function Hero({ onStart }: { onStart: () => void }) {
  const rootRef = useRef<HTMLElement>(null)
  const [sceneReady, setSceneReady] = useState(false)

  useEffect(() => {
    if (!sceneAllowed()) return
    return whenPageIdle(() => setSceneReady(true))
  }, [])

  useEffect(() => {
    gsap.registerPlugin(ScrollTrigger)

    let cancelWaitForScene: (() => void) | null = null
    let intro: gsap.core.Timeline | null = null

    const ctx = gsap.context(() => {
      const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches

      if (reduced) return

      // Uçuş yalnız ilk açılışta ve yalnız sahne gerçekten açıldıysa oynar.
      if (claimFlight()) {
        const flight = { t: 0 }
        intro = gsap.timeline({ paused: true, onComplete: () => setFlightActive(false) })
        intro.to(flight, {
          t: 1,
          duration: 2.4,
          ease: 'none', // eğri yay-uzunluğuna göre örneklendiği için sabit hız
          onStart: () => { setFlightProgress(0); setFlightActive(true) },
          onUpdate: () => setFlightProgress(flight.t),
        })
        cancelWaitForScene = whenFlightSceneReady(() => intro?.play(0))
      }

      // kaydırınca içerik yukarı süzülür — hero ile form arasında derinlik
      gsap.to('[data-fx="stack"]', {
        yPercent: -14,
        opacity: 0.15,
        ease: 'none',
        scrollTrigger: {
          trigger: rootRef.current,
          start: 'top top',
          end: 'bottom top',
          scrub: 0.4,
        },
      })

      // aşağı ok sürekli nefes alsın
      gsap.to('[data-fx="cue"] span', {
        y: 7,
        repeat: -1,
        yoyo: true,
        duration: 1.1,
        ease: 'sine.inOut',
      })
    }, rootRef)

    return () => {
      cancelWaitForScene?.()
      // Uçuş bitmeden söküldüyse (StrictMode çift-mount, hızlı route geçişi)
      // hakkı geri ver; bittiyse bir daha oynamasın.
      if (intro && intro.progress() < 1) releaseFlight()
      else setFlightActive(false)
      ctx.revert()
    }
  }, [])

  return (
    <section
      ref={rootRef}
      onClick={onStart}
      style={{
        position: 'relative',
        minHeight: '100svh',
        cursor: 'pointer',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        overflow: 'hidden',
        isolation: 'isolate',
      }}
    >
      {/* Sahne gelene kadar (ya da hiç gelmezse) görünen zemin */}
      <div aria-hidden="true" style={{
        position: 'absolute', inset: 0, zIndex: 0,
        background: 'linear-gradient(165deg, #352D8A 0%, #534AB7 34%, #2B2270 68%, #070616 100%)',
      }} />
      {sceneReady && <HeroCanvas />}

      <div
        data-fx="stack"
        style={{
          position: 'relative', zIndex: 1,
          width: '100%', maxWidth: 860,
          padding: '0 24px',
          textAlign: 'center',
          color: '#fff',
        }}
      >
        <div
          style={{
            display: 'inline-flex', alignItems: 'center', gap: 8,
            fontSize: 11, letterSpacing: '0.14em', textTransform: 'uppercase',
            fontWeight: 600, color: 'rgba(255,255,255,0.92)',
            background: 'rgba(255,255,255,0.14)',
            border: '1px solid rgba(255,255,255,0.28)',
            backdropFilter: 'blur(8px)',
            padding: '7px 16px', borderRadius: 999, marginBottom: 26,
          }}
        >
          <span className="fx-pulse-dot" style={{
            width: 6, height: 6, borderRadius: '50%',
            background: '#5BE8C8', display: 'inline-block',
          }} />
          Ücretsiz · Hesap gerektirmez
        </div>

        <h1 style={{
          fontSize: 'clamp(34px, 7.2vw, 76px)',
          lineHeight: 1.02,
          fontWeight: 600,
          letterSpacing: '-0.035em',
          margin: '0 0 22px',
          color: '#fff',
          textWrap: 'balance',
          textShadow: '0 2px 30px rgba(24, 16, 74, 0.35)',
        }}>
          {HEADLINE.map((part, i) => (
            <span key={i} style={{ display: 'inline-block' }}>
              {part}
            </span>
          ))}
        </h1>

        <p
          style={{
            fontSize: 'clamp(15px, 2.1vw, 19px)',
            lineHeight: 1.55,
            color: 'rgba(255,255,255,0.88)',
            maxWidth: 620, margin: '0 auto 34px',
          }}
        >
          <span style={{ display: 'block' }}>
            Burs, staj, gönüllülük, yaz okulu ve değişim programları
          </span>
          <span style={{ display: 'block' }}>
            — profilini gir, sana uyanları saniyeler içinde gör.
          </span>
        </p>

        <div>
          <button
            onClick={onStart}
            className="hero-cta"
            style={{
              fontSize: 15, fontWeight: 600,
              padding: '15px 34px', borderRadius: 999,
              border: 'none', cursor: 'pointer',
              color: '#2A2470',
              background: 'linear-gradient(120deg, #FFFFFF 0%, #E6E2FF 100%)',
              boxShadow: '0 18px 38px -18px rgba(10, 6, 45, 0.75)',
            }}
          >
            Fırsatları keşfet →
          </button>
        </div>

        <div
          style={{
            display: 'flex', gap: 10, flexWrap: 'wrap', justifyContent: 'center',
            marginTop: 30,
          }}
        >
          {['Erasmus+ & ESC', 'DAAD bursları', 'Gönüllülük', 'Yaz okulları'].map(label => (
            <span key={label} style={{
              fontSize: 11.5, fontWeight: 500,
              color: 'rgba(255,255,255,0.9)',
              background: 'rgba(255,255,255,0.12)',
              border: '1px solid rgba(255,255,255,0.22)',
              backdropFilter: 'blur(6px)',
              padding: '6px 13px', borderRadius: 999,
            }}>
              {label}
            </span>
          ))}
        </div>
      </div>

      <button
        data-fx="cue"
        onClick={onStart}
        aria-label="Arama bölümüne in"
        className="hero-cue"
        style={{
          position: 'absolute', bottom: 30, left: '50%', transform: 'translateX(-50%)',
          zIndex: 1, cursor: 'pointer',
          display: 'inline-flex', alignItems: 'center', gap: 10,
          fontSize: 15, fontWeight: 600, letterSpacing: '-0.01em',
          color: '#2A2470',
          background: 'rgba(255, 255, 255, 0.82)',
          border: '1px solid rgba(83, 74, 183, 0.22)',
          backdropFilter: 'blur(10px)',
          padding: '13px 26px', borderRadius: 999,
          boxShadow: '0 14px 30px -16px rgba(24, 16, 74, 0.5)',
          whiteSpace: 'nowrap',
        }}
      >
        Aşağı kaydır
        <span style={{ display: 'inline-block', fontSize: 19, lineHeight: 1 }}>↓</span>
      </button>
    </section>
  )
}
