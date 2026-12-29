'use client'

import AnyButton from './AnyButton'
import type { Filter } from './useFilter'

/** Alan başlığı: solda ad, sağ üstte hep aynı sırada "Hariç tut" ve "Fark etmez". */
export default function FieldHeader({ label, hint, filter, any, onAny }: {
  label: string
  hint?: string
  /** Verilirse iki düğme de alanın durumuna bağlanır. */
  filter?: Filter
  /** Hariç tutmanın anlamsız olduğu alanlar (ör. vatandaşlık) için. */
  any?: boolean
  onAny?: () => void
}) {
  return (
    <div style={{ marginBottom: 10 }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 10 }}>
        <span style={{ fontSize: 12.5, fontWeight: 600, color: 'var(--text-hi)' }}>
          {label}
          {hint && <span style={{ fontWeight: 400, color: 'var(--text-low)' }}> · {hint}</span>}
        </span>
        <span style={{ display: 'flex', gap: 6, flexWrap: 'wrap', justifyContent: 'flex-end' }}>
          {filter && (
            <button
              type="button"
              className="any-btn exclude-btn"
              aria-pressed={filter.excluding}
              aria-label={`${label}: seçtiklerimi hariç tut`}
              onClick={filter.toggleExcluding}
            >
              {filter.excluding && <span aria-hidden="true">✕</span>}
              Hariç tut
            </button>
          )}
          <AnyButton
            active={filter ? filter.isAny : Boolean(any)}
            onClick={filter ? filter.toggleAny : () => onAny?.()}
            fieldLabel={label}
          />
        </span>
      </div>
      {filter?.excluding && (
        <div role="status" style={{ fontSize: 11.5, color: '#FFB4B4', marginTop: 6 }}>
          Seçtiklerin sonuçlarda çıkmaz.
        </div>
      )}
    </div>
  )
}
