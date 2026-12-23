'use client'

/**
 * "Fark etmez" düğmesi. Her form alanının sağ üstünde aynı yerde durur;
 * basılınca alandaki seçimi kaldırır ve o alan aramada hiç eleme yapmaz.
 */

/** Form durumunda "Fark etmez" seçiminin değeri. Aramaya null olarak gider. */
export const ANY = 'any'

export default function AnyButton({ active, onClick, fieldLabel }: {
  active: boolean
  onClick: () => void
  fieldLabel: string
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className="any-btn"
      aria-pressed={active}
      aria-label={`${fieldLabel}: fark etmez`}
    >
      {active && <span aria-hidden="true">✓</span>}
      Fark etmez
    </button>
  )
}
