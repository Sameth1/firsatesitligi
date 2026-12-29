'use client'
import { useRef } from 'react'
import { Opportunity } from '@/types'
import { CATEGORY_ICON_SRC } from '@/lib/category-assets'
import Flag from '@/components/Flag'
import { countryNameTr } from '@/lib/countries'
import { formatDateTr } from '@/lib/format-date'
import { turkishPageUrl } from '@/lib/turkish-page'

const FUNDING_LABELS: Record<string, string> = {
  full: 'Tam Burs',
  partial: 'Kısmi Burs',
  free: 'Ücretsiz',
  stipend: 'Harçlık',
}

// "Burs" sözü yalnız burs kategorisinde doğru; gönüllülük ya da projede
// karşılanan şey masraflar.
const COVERAGE_LABELS: Record<string, string> = {
  full: 'Masraflar karşılanır',
  partial: 'Kısmi destek',
}

const APPLICATION_LABELS: Record<string, string> = {
  online_form: 'Hemen Başvur',
  portal: 'Başvuruyu Başlat',
  email: 'E-posta ile Başvur',
  document: 'Formu İndir',
}

// Fon türü rozetleri — koyu zeminde okunur kalsın diye dolgu düşük opaklıkta,
// metin ve kenarlık aynı renk ailesinden.
const FUNDING_STYLE: Record<string, { tint: string; fg: string; icon: string }> = {
  full:    { tint: '43, 224, 200', fg: '#7BF0DC', icon: '💎' },
  partial: { tint: '255, 181, 71', fg: '#FFD08A', icon: '◐' },
  free:    { tint: '92, 158, 255', fg: '#A8C8FF', icon: '🎁' },
  stipend: { tint: '124, 92, 255', fg: '#C4B2FF', icon: '💸' },
}

/** Son başvuruya kalan süreyi halka olarak gösterir — sayı + görsel aciliyet. */
function DeadlineRing({ days }: { days: number }) {
  const span = 90                                  // 90 günlük pencere
  const pct = Math.max(0.04, Math.min(1, days / span))
  const urgent = days <= 14
  const soon = days <= 30
  const color = urgent ? '#FF6B6B' : soon ? '#FFB547' : '#2BE0C8'

  return (
    <div
      title={`Son başvuruya ${days} gün`}
      style={{
        position: 'relative', width: 58, height: 58, flexShrink: 0,
        borderRadius: '50%',
        background: `conic-gradient(${color} ${pct * 360}deg, rgba(255,255,255,0.10) 0deg)`,
        display: 'grid', placeItems: 'center',
        boxShadow: `0 0 22px -6px ${color}`,
      }}
    >
      <div style={{
        width: 47, height: 47, borderRadius: '50%',
        background: 'rgba(13, 10, 38, 0.92)',
        display: 'grid', placeItems: 'center', lineHeight: 1,
      }}>
        <span style={{ fontSize: 16, fontWeight: 700, color, fontVariantNumeric: 'tabular-nums' }}>
          {days}
        </span>
        <span style={{ fontSize: 8, color: 'var(--text-low)', fontWeight: 700, letterSpacing: '0.06em' }}>
          GÜN
        </span>
      </div>
    </div>
  )
}

export default function OpportunityCard({ opp }: { opp: Opportunity }) {
  const cardRef = useRef<HTMLElement>(null)
  const days = opp.days_until_deadline
  const urgent = days !== null && days <= 30
  const funding = FUNDING_STYLE[opp.funding_type] ?? FUNDING_STYLE.free
  const iconSrc = CATEGORY_ICON_SRC[opp.category_slug]
  const hasDirectApplication = opp.application_route_status === 'verified'
  const primaryUrl = hasDirectApplication
    ? opp.official_url
    : (opp.details_url || opp.official_url)
  const turkishUrl = turkishPageUrl(opp.details_url || opp.official_url)
  const applicationLabel = APPLICATION_LABELS[opp.application_method || ''] || 'Hemen Başvur'

  const fundingLabel = (opp.category_slug !== 'scholarship' && COVERAGE_LABELS[opp.funding_type])
    || FUNDING_LABELS[opp.funding_type] || opp.funding_type

  // Tarihin boş olması "sürekli açık" demek değil; çoğu kayıtta yalnızca bilinmiyor.
  const deadlineText = opp.deadline
    ? `Son başvuru: ${formatDateTr(opp.deadline)}`
    : (opp.deadline_notes?.trim() || 'Son tarih için resmî sayfaya bak')

  // İmleci takip eden ışık — CSS ::after gradyanının merkezini besler.
  function handleMove(e: React.MouseEvent<HTMLElement>) {
    const el = cardRef.current
    if (!el) return
    const rect = el.getBoundingClientRect()
    el.style.setProperty('--mx', `${e.clientX - rect.left}px`)
    el.style.setProperty('--my', `${e.clientY - rect.top}px`)
  }

  return (
    <article
      ref={cardRef}
      onMouseMove={handleMove}
      className="opp-card glass-panel"
      style={{
        padding: '22px 24px',
        display: 'flex',
        flexDirection: 'column',
        gap: 15,
        borderRadius: 22,
      }}
    >
      {/* kategori rengiyle üst şerit */}
      <span aria-hidden="true" style={{
        position: 'absolute', top: 0, left: 0, right: 0, height: 3,
        background: `linear-gradient(90deg, ${opp.category_color}, ${urgent ? '#FF6B6B' : '#2BE0C8'})`,
        opacity: 0.9,
      }} />

      <div style={{ display: 'flex', gap: 16, alignItems: 'flex-start', position: 'relative' }}>
        <span aria-hidden="true" className="opp-icon" style={{
          flexShrink: 0,
          width: 52, height: 52, borderRadius: 16,
          display: 'grid', placeItems: 'center',
          background: `${opp.category_color}1F`,
          border: `1px solid ${opp.category_color}44`,
        }}>
          {iconSrc
            // eslint-disable-next-line @next/next/no-img-element -- bkz. ChoiceGrid
            ? <img src={iconSrc} alt="" width={34} height={34} loading="lazy" decoding="async" style={{ objectFit: 'contain' }} />
            : <span style={{ fontSize: 22, lineHeight: 1 }}>✨</span>}
        </span>

        <div style={{ flex: 1, minWidth: 0 }}>
          <h3 style={{
            fontSize: 16.5, fontWeight: 600, color: 'var(--text-hi)', lineHeight: 1.35,
            margin: '2px 0 9px', letterSpacing: '-0.015em',
          }}>
            {opp.title}
          </h3>
          <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
            <span style={{
              fontSize: 10.5, fontWeight: 600, padding: '4px 10px', borderRadius: 999,
              background: `${opp.category_color}26`,
              border: `1px solid ${opp.category_color}55`,
              color: '#fff',
            }}>
              {opp.category_label_tr}
            </span>
            <span style={{
              fontSize: 10.5, fontWeight: 600, padding: '4px 10px', borderRadius: 999,
              background: `rgba(${funding.tint}, 0.16)`,
              border: `1px solid rgba(${funding.tint}, 0.42)`,
              color: funding.fg,
            }}>
              {funding.icon} {fundingLabel}
            </span>
            {/* Kullanıcı "DE, FR" gibi ISO kodlarını anlamıyor — bayrak + Türkçe ad.
                '*' ve 'all' aynı anlama geliyor (kaynağa göre ikisi de yazılabiliyor). */}
            {opp.host_countries.some(c => c === '*' || c.toLowerCase() === 'all') ? (
              <span className="opp-meta-chip">🌍 Tüm ülkeler</span>
            ) : opp.host_countries.length > 0 && (
              <span
                className="opp-meta-chip"
                style={{ display: 'inline-flex', alignItems: 'center', gap: 8 }}
                title={opp.host_countries.map(countryNameTr).join(', ')}
              >
                {opp.host_countries.slice(0, 3).map(code => (
                  <span key={code} style={{ display: 'inline-flex', alignItems: 'center', gap: 4 }}>
                    <Flag code={code} size={14} />
                    {countryNameTr(code)}
                  </span>
                ))}
                {opp.host_countries.length > 3 && (
                  <span>+{opp.host_countries.length - 3}</span>
                )}
              </span>
            )}
            {opp.last_url_check_status != null &&
              (opp.last_url_check_status < 200 || opp.last_url_check_status >= 400) && (
              <span
                title={opp.last_url_check_at
                  ? `Son kontrol: ${new Date(opp.last_url_check_at).toLocaleString('tr-TR')}`
                  : undefined}
                style={{
                  fontSize: 10.5, fontWeight: 600, padding: '4px 10px', borderRadius: 999,
                  background: 'rgba(255, 181, 71, 0.14)',
                  border: '1px solid rgba(255, 181, 71, 0.4)',
                  color: '#FFD08A',
                }}
              >
                ⚠ Link sorunlu olabilir
              </span>
            )}
          </div>
        </div>

        {days !== null && <DeadlineRing days={days} />}
      </div>

      {/* 101 SQL'i çalıştırılmadıysa summary_tr undefined gelir — kart eskisi gibi görünür. */}
      {opp.summary_tr && (
        <p style={{ fontSize: 13, color: 'var(--text-mid)', lineHeight: 1.65, margin: 0 }}>
          {opp.summary_tr}
        </p>
      )}

      {/* Türkçesi varsa onu göster; yoksa orijinal (çoğunlukla İngilizce) metne düş. */}
      {(opp.eligibility_notes_tr || opp.eligibility_notes) && (
        <p style={{ fontSize: 12.5, color: 'var(--text-mid)', lineHeight: 1.6, margin: 0 }}>
          <span style={{ fontWeight: 600, color: 'var(--text-hi)' }}>Kimler başvurabilir: </span>
          {opp.eligibility_notes_tr || opp.eligibility_notes}
        </p>
      )}

      {(opp.funding_notes || (opp.deadline && opp.deadline_notes)) && (
        <div style={{ fontSize: 12.5, color: 'var(--text-mid)', lineHeight: 1.6 }}>
          {opp.funding_notes && (
            <p style={{ margin: 0 }}>
              <span style={{ fontWeight: 600, color: 'var(--text-hi)' }}>Destek: </span>
              {opp.funding_notes}
            </p>
          )}
          {opp.deadline && opp.deadline_notes && (
            <p style={{ margin: 0 }}>
              <span style={{ fontWeight: 600, color: 'var(--text-hi)' }}>Tarih notu: </span>
              {opp.deadline_notes}
            </p>
          )}
        </div>
      )}

      {opp.documents.length > 0 && (
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 5, alignItems: 'center' }}>
          <span style={{ fontSize: 11, color: 'var(--text-low)', fontWeight: 600, marginRight: 2 }}>
            Belgeler:
          </span>
          {opp.documents.map((doc, i) => (
            <span key={i} className="opp-meta-chip" style={{ fontWeight: 500 }}>
              {doc.name}
            </span>
          ))}
        </div>
      )}

      {/* Alt satır: tarih solda, birincil aksiyon sağ altta */}
      <div style={{
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        gap: 12, flexWrap: 'wrap', marginTop: 'auto',
        borderTop: '1px solid rgba(255,255,255,0.08)', paddingTop: 14,
      }}>
        <span style={{
          fontSize: 12, fontWeight: 600,
          color: urgent ? '#FF9B9B' : 'var(--text-mid)',
          display: 'inline-flex', alignItems: 'center', gap: 7,
        }}>
          <span className={urgent ? 'fx-pulse-dot' : undefined} style={{
            width: 7, height: 7, borderRadius: '50%',
            background: urgent ? '#FF6B6B' : '#2BE0C8', display: 'inline-block',
            boxShadow: `0 0 10px ${urgent ? '#FF6B6B' : '#2BE0C8'}`,
          }} />
          {deadlineText}
        </span>

        <div style={{ display: 'flex', alignItems: 'center', gap: 12, flexWrap: 'wrap' }}>
          {turkishUrl && (
            <a
              href={turkishUrl}
              target="_blank"
              rel="noopener noreferrer"
              title="Resmî sayfa Google Çeviri ile Türkçe açılır. Başvuruyu özgün sayfada yap."
              style={{ fontSize: 12, color: 'var(--teal)', textDecoration: 'underline' }}
            >
              Türkçe oku ↗
            </a>
          )}
          {hasDirectApplication && opp.details_url && opp.details_url !== opp.official_url && (
            <a
              href={opp.details_url}
              target="_blank"
              rel="noopener noreferrer"
              style={{ fontSize: 12, color: 'var(--text-mid)', textDecoration: 'underline' }}
            >
              Koşulları Gör ↗
            </a>
          )}
          <a
            href={primaryUrl}
            target={primaryUrl.startsWith('mailto:') ? undefined : '_blank'}
            rel="noopener noreferrer"
            className="apply-link apply-btn"
            style={{
              fontSize: 13, fontWeight: 600,
              color: hasDirectApplication ? '#150F35' : 'var(--text-hi)',
              textDecoration: 'none', padding: '11px 21px', borderRadius: 999,
              background: hasDirectApplication ? 'var(--grad-brand)' : 'rgba(255,255,255,0.10)',
              border: hasDirectApplication ? 'none' : '1px solid rgba(255,255,255,0.18)',
              boxShadow: hasDirectApplication ? '0 14px 28px -14px rgba(124, 92, 255, 0.95)' : 'none',
              display: 'inline-flex', alignItems: 'center', gap: 7, whiteSpace: 'nowrap',
            }}
          >
            {hasDirectApplication ? applicationLabel : 'Koşullar ve Başvuru'}
            <span className="apply-arrow">↗</span>
          </a>
        </div>
      </div>
    </article>
  )
}
