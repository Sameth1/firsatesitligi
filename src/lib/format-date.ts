/** "2027-01-15" → "15 Ocak 2027". UTC'ye sabit: batıdaki saat dilimlerinde gün kaymasın. */
export function formatDateTr(iso: string): string {
  return new Date(iso).toLocaleDateString('tr-TR', {
    day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC',
  })
}
