'use client'

import Link from 'next/link'
import { useSaved } from '@/lib/saved'

/** Sağ üstte; liste boşken yer kaplamaz. */
export default function SavedLink() {
  const count = useSaved().length
  if (count === 0) return null
  return <Link href="/kaydettiklerim" prefetch={false} className="saved-link">★ Kaydettiklerim {count}</Link>
}
