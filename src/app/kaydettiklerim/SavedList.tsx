'use client'

import Link from 'next/link'
import { formatDateTr } from '@/lib/format-date'
import { setApplied, toggleSaved, useSaved } from '@/lib/saved'

type Published = { id: string; path: string; title: string; deadline: string | null; open: boolean }

/** `complete` yanlışsa liste yedekten geldi: bulunmayan kayda "kaldırıldı" denmez. */
export default function SavedList({ published, complete }: { published: Published[]; complete: boolean }) {
  const byId = new Map(published.map(p => [p.id, p]))
  const rows = useSaved()
    .map(entry => ({ entry, opp: byId.get(entry.id) }))
    // Başvurulacaklar önce, kendi içinde son tarihi yakın olan üstte.
    .sort((a, b) => Number(a.entry.applied) - Number(b.entry.applied)
      || (a.opp?.deadline ?? '9999').localeCompare(b.opp?.deadline ?? '9999'))

  if (rows.length === 0) {
    return (
      <>
        <p className="site-lead">Henüz bir şey kaydetmedin. Beğendiğin fırsatta “☆ Kaydet”e bas, burada son başvuru sırasına göre dizilsin.</p>
        <Link href="/firsatlar" className="text-link">Açık fırsatlara bak →</Link>
      </>
    )
  }

  return (
    <>
      <p className="site-lead">Liste yalnız bu tarayıcıda durur; geçmişi temizlersen silinir.</p>
      <ul className="plain-list" style={{ gap: 14 }}>
        {rows.map(({ entry, opp }) => (
          <li key={entry.id} className="glass-panel saved-row">
            <div style={{ flex: '1 1 260px', minWidth: 0 }}>
              {opp
                ? <Link href={opp.path} prefetch={false} className="text-link">{opp.title}</Link>
                : <span style={{ color: 'var(--text-hi)' }}>{entry.title}</span>}
              <div style={{ fontSize: 12.5, color: 'var(--text-low)', marginTop: 4 }}>
                {!opp ? (complete ? 'Artık listede değil' : 'Ayrıntılar şu an yüklenemedi')
                  : !opp.open ? 'Başvuru kapandı'
                  : opp.deadline ? `Son başvuru: ${formatDateTr(opp.deadline)}`
                  : 'Son tarih için resmî sayfaya bak'}
              </div>
            </div>
            <label style={{ display: 'inline-flex', alignItems: 'center', gap: 8, fontSize: 13, color: 'var(--text-hi)', cursor: 'pointer' }}>
              <input type="checkbox" checked={entry.applied} onChange={e => setApplied(entry.id, e.target.checked)}
                style={{ width: 18, height: 18, accentColor: '#7C5CFF' }} />
              Başvurdum
            </label>
            {opp?.open && opp.deadline && !entry.applied && (
              <a href={`${opp.path}/takvim.ics`} className="text-link" style={{ fontSize: 13 }}>Takvime ekle</a>
            )}
            <button type="button" className="save-btn" onClick={() => toggleSaved(entry)}
              aria-label={`${entry.title}: listeden çıkar`}>Çıkar</button>
          </li>
        ))}
      </ul>
    </>
  )
}
