'use client'

import { useState } from 'react'
import { ANY } from './AnyButton'

/**
 * Birden çok değer alan bir form alanının durumu. Alan ya "bunları göster" ya
 * da "bunları hariç tut" modundadır; "Fark etmez" ikisini de kapatır.
 */
export function useFilter() {
  const [values, setValues] = useState<string[]>([])
  const [excluding, setExcluding] = useState(false)
  const isAny = values.includes(ANY)
  const chosen = isAny ? [] : values

  return {
    values,
    excluding,
    isAny,
    /** "Fark etmez" ayıklanmış seçimler */
    include: excluding ? [] : chosen,
    exclude: excluding ? chosen : [],
    setValues: (next: string[]) => setValues(next.filter(v => v !== ANY)),
    toggleAny: () => { setValues(isAny ? [] : [ANY]); setExcluding(false) },
    /** Eldeki seçimler korunur: "Almanya" seçiliyken basılırsa Almanya hariç olur. */
    toggleExcluding: () => {
      // "Yabancı dil bilmiyorum" gibi seçimler hariç tutulamaz.
      setValues(chosen.filter(v => v !== 'none'))
      setExcluding(!excluding)
    },
  }
}

export type Filter = ReturnType<typeof useFilter>
