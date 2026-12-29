'use client'

import { useSyncExternalStore } from 'react'

/**
 * Kaydedilen fırsatlar. Hesap olmadığı için yalnız bu tarayıcıda durur;
 * sunucuya hiçbir şey gönderilmez.
 */
export type SavedEntry = {
  id: string
  /** Kayıt siteden kalkarsa listede yine adı görünsün */
  title: string
  applied: boolean
}

const KEY = 'fe-saved-v1'
const EMPTY: SavedEntry[] = []
const listeners = new Set<() => void>()
let cachedRaw: string | null = null
let cached: SavedEntry[] = EMPTY

function read(): SavedEntry[] {
  let raw: string | null = null
  try {
    raw = localStorage.getItem(KEY)
  } catch {
    return cached // depolama kapalı: bu ziyaretteki liste geçerli
  }
  if (raw !== cachedRaw) {
    cachedRaw = raw
    try {
      const parsed: unknown = raw ? JSON.parse(raw) : []
      cached = Array.isArray(parsed) ? parsed.filter(e => typeof e?.id === 'string') : EMPTY
    } catch {
      cached = EMPTY
    }
  }
  return cached
}

function write(entries: SavedEntry[]) {
  const raw = JSON.stringify(entries)
  try {
    localStorage.setItem(KEY, raw)
    cachedRaw = raw
  } catch {
    // Depolama kapalı ya da dolu: liste sekme kapanana kadar durur.
  }
  cached = entries
  listeners.forEach(notify => notify())
}

function subscribe(notify: () => void) {
  listeners.add(notify)
  window.addEventListener('storage', notify) // başka sekmede kaydedilen de görünsün
  return () => {
    listeners.delete(notify)
    window.removeEventListener('storage', notify)
  }
}

export function useSaved(): SavedEntry[] {
  return useSyncExternalStore(subscribe, read, () => EMPTY)
}

export function toggleSaved(opp: { id: string; title: string }) {
  const entries = read()
  write(entries.some(e => e.id === opp.id)
    ? entries.filter(e => e.id !== opp.id)
    : [...entries, { id: opp.id, title: opp.title, applied: false }])
}

export function setApplied(id: string, applied: boolean) {
  write(read().map(e => (e.id === id ? { ...e, applied } : e)))
}
