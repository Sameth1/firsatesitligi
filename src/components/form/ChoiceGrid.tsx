'use client'

/**
 * Seçim kartları — ikonlu, dokunması kolay, hover'da kalkan kartlar.
 * Kartlar ayrı ayrı açılıp kapanır; alan "Hariç tut" modundaysa seçilenler
 * kırmızı görünür ve sonuçlardan çıkarılır (bkz. useFilter).
 *
 * İkon üç biçimde gelebilir: `icon` (emoji), `iconSrc` (public/icons/*.webp)
 * ya da `iconNode` (ör. bayrak). Seçim yapıldığında sahneye kartın vurgu
 * rengiyle bir darbe gönderilir.
 */

import { pulseScene, hexToRgb01 } from '@/components/scene/sceneBus'
import FieldHeader from './FieldHeader'
import type { Filter } from './useFilter'

type Option = {
  value: string; label: string
  /** emoji / metin */
  icon?: string
  /** kare görsel yolu (Higgsfield 3B ikonları) */
  iconSrc?: string
  /** hazır bileşen (ör. <Flag/>) — kare olmayan görseller için */
  iconNode?: React.ReactNode
  note?: string
  /** Kartın kendi vurgu rengi — verilmezse ızgaranın `accent`'i kullanılır. */
  accent?: string
}

const EXCLUDE_TINT = '#FF6B6B'

export default function ChoiceGrid({ options, label, hint, filter, columns = 3, accent = '#7C5CFF' }: {
  options: Option[]
  label: string
  hint?: string
  filter: Filter
  columns?: number
  accent?: string
}) {
  const minWidth = columns >= 4 ? 100 : 128

  /** Karta basıldı; yeni seçildiyse true döner (sahne darbesi için). */
  function toggle(value: string): boolean {
    const isSelected = filter.values.includes(value)
    filter.setValues(isSelected
      ? filter.values.filter(v => v !== value)
      : [...filter.values, value])
    return !isSelected
  }

  return (
    <div>
      <FieldHeader label={label} hint={hint} filter={filter} />

      <div style={{
        display: 'grid',
        // `columns` üst sınır: geniş ekranda son satır yarım kalmasın diye daha
        // fazla sütun açılmaz, dar ekranda ise kart en az `minWidth` kalır.
        gridTemplateColumns: `repeat(auto-fit, minmax(min(max(${minWidth}px, calc((100% - ${(columns - 1) * 10}px) / ${columns})), 100%), 1fr))`,
        gap: 10,
      }}>
        {options.map(o => {
          const selected = filter.values.includes(o.value)
          const tint = filter.excluding ? EXCLUDE_TINT : (o.accent ?? accent)
          return (
            <button
              key={o.value}
              type="button"
              onClick={() => {
                if (toggle(o.value)) pulseScene({ color: hexToRgb01(tint), strength: 0.85 })
              }}
              aria-pressed={selected}
              aria-label={selected && filter.excluding ? `${o.label} (hariç)` : undefined}
              className="choice-card"
              data-selected={selected ? 'true' : 'false'}
              style={{
                display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 8,
                padding: '14px 14px 13px',
                borderRadius: 18,
                cursor: 'pointer',
                textAlign: 'left',
                // `color` seçiliyken halka ve ikon parlamasının rengini besler
                color: selected ? tint : 'var(--text-mid)',
                background: selected
                  ? `linear-gradient(150deg, ${tint}38 0%, ${tint}14 100%)`
                  : 'rgba(255,255,255,0.035)',
                border: `1px solid ${selected ? `${tint}99` : 'rgba(255,255,255,0.09)'}`,
                boxShadow: selected
                  ? `0 18px 34px -18px ${tint}, inset 0 1px 0 rgba(255,255,255,0.14)`
                  : 'inset 0 1px 0 rgba(255,255,255,0.05)',
              }}
            >
              <span
                className="choice-icon"
                aria-hidden="true"
                style={{
                  display: 'grid', placeItems: 'center',
                  // iconNode kendi boyutunu taşır (bayraklar 4:3, kare değil)
                  width: o.iconNode ? 'auto' : o.iconSrc ? 38 : 26,
                  height: o.iconNode ? 'auto' : o.iconSrc ? 38 : 26,
                  fontSize: 22, lineHeight: 1,
                }}
              >
                {o.iconNode
                  ?? (o.iconSrc
                    ? // Düz <img>: 25 KB'lık hazır dosya; görsel dönüştürme servisine
                    // bağlı kalırsa o aksadığında ikonlar kırık görünüyor.
                    // eslint-disable-next-line @next/next/no-img-element
                    <img src={o.iconSrc} alt="" width={38} height={38} decoding="async" style={{ objectFit: 'contain' }} />
                    : o.icon)}
              </span>
              <span style={{
                fontSize: 13, fontWeight: 600, lineHeight: 1.25,
                color: selected ? '#fff' : 'var(--text-hi)',
                textDecoration: selected && filter.excluding ? 'line-through' : undefined,
              }}>
                {o.label}
              </span>
              {o.note && (
                <span style={{
                  fontSize: 11,
                  color: selected ? 'rgba(255,255,255,0.8)' : 'var(--text-mid)',
                }}>
                  {o.note}
                </span>
              )}
            </button>
          )
        })}
      </div>
    </div>
  )
}
