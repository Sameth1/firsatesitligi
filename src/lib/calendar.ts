/** Son başvuru günü için takvim dosyası (RFC 5545); 7 gün ve 1 gün önce uyarır. */
export function deadlineCalendar(opp: { id: string; title: string; deadline: string }, url: string, now: Date): string {
  const next = new Date(Date.parse(opp.deadline) + 86_400_000)
  const day = (iso: string) => iso.slice(0, 10).replace(/-/g, '')
  const title = `Son başvuru: ${opp.title}`
  const alarm = (trigger: string) => [
    'BEGIN:VALARM', 'ACTION:DISPLAY', `DESCRIPTION:${escapeText(title)}`, `TRIGGER:${trigger}`, 'END:VALARM',
  ]
  return [
    'BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//firsatesitligi//TR', 'CALSCALE:GREGORIAN', 'METHOD:PUBLISH',
    'BEGIN:VEVENT',
    `UID:${opp.id}@firsatesitligi.vercel.app`,
    `DTSTAMP:${now.toISOString().replace(/[-:]|\.\d{3}/g, '')}`,
    `DTSTART;VALUE=DATE:${day(opp.deadline)}`,
    `DTEND;VALUE=DATE:${day(next.toISOString())}`,
    `SUMMARY:${escapeText(title)}`,
    `DESCRIPTION:${escapeText(`Şartlar ve başvuru: ${url}`)}`,
    `URL:${url}`,
    'TRANSP:TRANSPARENT',
    // Tüm gün etkinliği gece yarısı başlar; uyarı sabah 10.00'da gelsin.
    ...alarm('-P6DT14H'), ...alarm('-PT14H'),
    'END:VEVENT', 'END:VCALENDAR',
  ].map(fold).join('\r\n') + '\r\n'
}

function escapeText(text: string): string {
  return text.replace(/([\\;,])/g, '\\$1').replace(/\r?\n/g, '\\n')
}

/** Satır en çok 75 bayt olabilir; harfin ortasından bölünmez. */
function fold(line: string): string {
  const parts: string[] = []
  let part = ''
  for (const char of line) {
    if (Buffer.byteLength(part + char) > 74) {
      parts.push(part)
      part = ''
    }
    part += char
  }
  return [...parts, part].join('\r\n ')
}
