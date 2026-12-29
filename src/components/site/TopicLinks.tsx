import Link from 'next/link'

/** Konu sayfalarına giden haplar; sayı verilirse yanında gösterilir. */
export default function TopicLinks({ title, links }: {
  title: string
  links: { slug: string; label: string; count?: number }[]
}) {
  if (links.length === 0) return null
  return (
    <section style={{ marginTop: 26 }}>
      <h2 style={{ fontSize: 14, fontWeight: 600, color: 'var(--text-hi)', margin: '0 0 10px' }}>{title}</h2>
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
        {links.map(l => (
          <Link key={l.slug} href={`/firsatlar/${l.slug}`} prefetch={false} className="topic-link">
            {l.label}{l.count != null && <span style={{ opacity: 0.65 }}> {l.count}</span>}
          </Link>
        ))}
      </div>
    </section>
  )
}
