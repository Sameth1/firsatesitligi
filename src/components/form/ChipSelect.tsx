'use client'

/**
 * Kısa listeler için birden çok seçilebilen haplar (ör. bilinen diller).
 * `exclusive` değerler (ör. "Bilmiyorum") tek başına durur: seçilince
 * diğerleri kalkar, başka bir şey seçilince o kalkar.
 */
export default function ChipSelect({ options, value, onChange, exclusive = [], excluding = false, label }: {
  options: { value: string; label: string }[]
  value: string[]
  onChange: (v: string[]) => void
  exclusive?: string[]
  /** Seçilenler sonuçlardan çıkarılıyor mu (kırmızı görünür). */
  excluding?: boolean
  label: string
}) {
  function toggle(v: string) {
    if (value.includes(v)) onChange(value.filter(x => x !== v))
    else if (exclusive.includes(v)) onChange([v])
    else onChange([...value.filter(x => !exclusive.includes(x)), v])
  }

  return (
    <div role="group" aria-label={label} style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
      {options.map(o => (
        <button
          key={o.value}
          type="button"
          className="chip-btn"
          data-excluding={excluding || undefined}
          aria-pressed={value.includes(o.value)}
          onClick={() => toggle(o.value)}
        >
          {o.label}
        </button>
      ))}
    </div>
  )
}
