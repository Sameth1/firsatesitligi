import Link from 'next/link'
import SavedLink from './SavedLink'

/** Fırsat ve konu sayfalarının ortak çerçevesi: logo solda, birincil aksiyon sağ üstte. */
export default function SiteShell({ crumbs, maxWidth = 1180, children }: {
  crumbs: { label: string; href?: string }[]
  maxWidth?: number
  children: React.ReactNode
}) {
  return (
    <main className="site-main">
      <div style={{ maxWidth, margin: '0 auto' }}>
        <header style={{
          display: 'flex', justifyContent: 'space-between', alignItems: 'center',
          gap: 12, marginBottom: 22, flexWrap: 'wrap',
        }}>
          <Link href="/" aria-label="fırsateşitliği ana sayfa" style={{
            fontSize: 22, fontWeight: 600, letterSpacing: '-0.025em',
            color: 'var(--text-hi)', textDecoration: 'none',
          }}>
            <span className="brand-text">fırsat</span>eşitliği
          </Link>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap', marginLeft: 'auto' }}>
            <SavedLink />
            <Link href="/" className="btn-primary site-cta">Bana uygun olanı bul</Link>
          </div>
        </header>

        <nav aria-label="Konum" style={{ fontSize: 12.5, color: 'var(--text-low)', marginBottom: 18, lineHeight: 1.7 }}>
          {crumbs.map((c, i) => (
            <span key={c.label}>
              {i > 0 && <span aria-hidden="true"> › </span>}
              {c.href ? <Link href={c.href} className="text-link">{c.label}</Link> : c.label}
            </span>
          ))}
        </nav>

        {children}
      </div>
    </main>
  )
}
