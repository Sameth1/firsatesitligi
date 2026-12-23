'use client'
import { useState, useEffect, useRef } from 'react'
import { searchOpportunities } from '@/lib/search-opportunities'
import { Opportunity, MatchParams } from '@/types'
import OpportunityCard from '@/components/OpportunityCard'
import EmailCapture from '@/components/EmailCapture'
import AppHeader from '@/components/AppHeader'
import Hero from '@/components/hero/Hero'
import SearchScene from '@/components/scene/SearchScene'
import { pulseScene, hexToRgb01 } from '@/components/scene/sceneBus'
import { CATEGORY_ICON_SRC, CATEGORY_ACCENT } from '@/lib/category-assets'
import Flag from '@/components/Flag'
import { ALL_COUNTRIES, POPULAR_CITIZENSHIP_CODES, countryNameTr } from '@/lib/countries'
import { CATEGORIES } from '@/lib/categories'
import { FIELDS, FIELD_LABELS } from '@/lib/fields'
import { formatDateTr } from '@/lib/format-date'
import gsap from 'gsap'
import { ScrollTrigger } from 'gsap/ScrollTrigger'
import RangeSlider from '@/components/form/RangeSlider'
import ChoiceGrid from '@/components/form/ChoiceGrid'
import ChipSelect from '@/components/form/ChipSelect'
import AnyButton, { ANY } from '@/components/form/AnyButton'

const COUNTRIES: { code: string; label: string; language: string | null }[] = [
  { code: 'DE', label: 'Almanya',     language: 'Almanca' },
  { code: 'TR', label: 'Türkiye',     language: 'Yurt İçi' },
  { code: 'FR', label: 'Fransa',      language: 'Fransızca' },
  { code: 'GB', label: 'İngiltere',   language: 'İngilizce' },
  { code: 'US', label: 'ABD',         language: 'İngilizce' },
  { code: 'CH', label: 'İsviçre',     language: 'Almanca / Fransızca' },
  { code: 'IT', label: 'İtalya',      language: 'İtalyanca' },
  { code: 'ES', label: 'İspanya',     language: 'İspanyolca' },
  { code: 'NL', label: 'Hollanda',    language: 'Felemenkçe' },
  { code: 'BE', label: 'Belçika',     language: 'Fransızca' },
  { code: 'AT', label: 'Avusturya',   language: 'Almanca' },
  { code: 'SE', label: 'İsveç',       language: 'İsveççe' },
  { code: 'PL', label: 'Polonya',     language: 'Lehçe' },
  { code: 'CZ', label: 'Çekya',       language: 'Çekçe' },
  { code: 'RO', label: 'Romanya',     language: 'Rumence' },
  { code: 'PT', label: 'Portekiz',    language: 'Portekizce' },
  { code: 'HU', label: 'Macaristan',  language: 'Macarca' },
  { code: 'FI', label: 'Finlandiya',  language: 'Fince' },
  { code: 'GR', label: 'Yunanistan',  language: 'Yunanca' },
  { code: 'JP', label: 'Japonya',     language: 'Japonca' },
]

/** Bütün arama (gevşetmeler dâhil) bu sürede bitmezse yedek listeye geçilir. */
const SEARCH_TIMEOUT_MS = 4000

// Form bileşenleri için görünüm listeleri. Değerler (value) yukarıdaki
// listelerle birebir aynı — yalnız sunum katmanı zenginleşiyor,
// match_opportunities'e giden parametreler değişmiyor.
// Emoji bayrak (🇩🇪) Windows'ta render olmuyor — kullanıcı sadece "DE" görüyor.
// Bu yüzden her yerde yerel SVG bayraklar (public/flags) kullanılıyor.
const COUNTRY_OPTIONS = COUNTRIES.map(c => ({
  value: c.code,
  label: countryNameTr(c.code),
  iconNode: <Flag code={c.code} size={28} />,
  note: c.language ?? undefined,
}))
const TILE_COUNTRY_CODES = new Set(COUNTRIES.map(c => c.code))

// 5. Vatandaşlık: ISO kodu yazdırmak yerine bayraklı, aranabilir ülke listesi.
// Sık seçilenler en üstte; seçilen ülkenin ISO kodu sisteme aynen gidiyor.
const CITIZENSHIP_OPTIONS = [
  ...POPULAR_CITIZENSHIP_CODES.map(code => ({
    value: code, label: countryNameTr(code), group: 'Sık seçilenler',
  })),
  ...ALL_COUNTRIES.map(c => ({
    value: c.code, label: c.nameTr, group: 'Tüm ülkeler',
  })),
]

// Kategoriler altışarlı iki showpiece satırında duruyor: Higgsfield ile üretilmiş cam 3B
// ikonlar + her kartın kendi vurgu rengi.
const CATEGORY_OPTIONS = CATEGORIES.map(c => ({
  value: c.slug,
  label: c.label,
  iconSrc: CATEGORY_ICON_SRC[c.slug],
  accent: c.accent,
  note: c.blurb,
}))

const STUDY_LEVEL_OPTIONS = [
  { value: 'high_school', label: 'Lise',          icon: '🏫' },
  { value: 'bachelor', label: 'Lisans',        icon: '📘' },
  { value: 'master',   label: 'Yüksek Lisans', icon: '📗' },
  { value: 'phd',      label: 'Doktora',       icon: '🔬' },
  { value: 'graduate', label: 'Mezun',         icon: '🎓' },
]

const LANGUAGE_OPTIONS = [
  { value: 'en', label: 'İngilizce' },
  { value: 'de', label: 'Almanca' },
  { value: 'fr', label: 'Fransızca' },
  { value: 'es', label: 'İspanyolca' },
  { value: 'it', label: 'İtalyanca' },
  { value: 'nl', label: 'Felemenkçe' },
  { value: 'tr', label: 'Türkçe' },
  { value: 'none', label: 'Yabancı dil bilmiyorum' },
]

// Bölüm sözlüğü src/lib/fields.ts'te — ajan (validate_submissions.py) da
// aynı dosyayı okuyor, böylece form ile ajanın kabul ettiği slug kümesi
// asla ayrı düşmüyor. 59 → 135 slug.
const FIELD_LOOKUP = FIELD_LABELS

function fieldLabel(slug: string) {
  return FIELD_LOOKUP[slug] ?? slug.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase())
}

/** Yaş barının altındaki teşvik metni — hangi programlar açık? */
function ageBlurb(age: number) {
  if (age < 18) return 'Lise programları ve gençlik değişimleri sana açık.'
  if (age <= 30) return 'En geniş aralık — Erasmus+, ESC ve çoğu burs bu yaşta açık.'
  if (age <= 35) return 'Yüksek lisans ve araştırma bursları hâlâ açık.'
  return 'Araştırma, uzman değişimi ve mesleki programlara odaklanalım.'
}

type Step = 'form' | 'results'

/**
 * Birden çok ülke seçilince her ülke için ayrı arama yapılır; sonuçlar
 * tekilleştirilip match_opportunities'in kendi sırasıyla birleştirilir
 * (öne çıkanlar, sonra son tarihi en yakın olan, son tarihsizler en sonda).
 * Birden çok ülkede geçen fırsat (ör. iki ülkeli değişim) bir kez görünür.
 */
function mergeMatches(lists: Opportunity[][]): Opportunity[] {
  const byId = new Map<string, Opportunity>()
  for (const list of lists) {
    for (const opp of list) {
      if (!byId.has(opp.id)) byId.set(opp.id, opp)
    }
  }
  return [...byId.values()].sort((a, b) => {
    if (a.is_featured !== b.is_featured) return a.is_featured ? -1 : 1
    if (!a.deadline || !b.deadline) {
      if (a.deadline === b.deadline) return 0
      return a.deadline ? -1 : 1
    }
    return a.deadline.localeCompare(b.deadline)
  })
}

export default function Home() {
  const [step, setStep] = useState<Step>('form')
  const [results, setResults] = useState<Opportunity[]>([])
  const [loading, setLoading] = useState(false)
  const [activeCategory, setActiveCategory] = useState<string | null>(null)
  const [searchSnapshot, setSearchSnapshot] = useState<Record<string, unknown>>({})
  const [searchError, setSearchError] = useState<string | null>(null)
  /** Doluysa sonuçlar yedek listeden geldi; değer listenin kontrol tarihi. */
  const [fallbackDate, setFallbackDate] = useState<string | null>(null)
  /** Sonuç 0 çıkınca gevşetilen filtrelerin adları — kullanıcıya söylüyoruz. */
  const [relaxedFilters, setRelaxedFilters] = useState<string[]>([])

  // Form state
  const [countries, setCountries] = useState<string[]>([])
  const [category, setCategory] = useState<string | null>(null)
  const [citizenship, setCitizenship] = useState('TR')
  const [age, setAge] = useState('')
  const [studyLevel, setStudyLevel] = useState<string | null>(null)
  const [field, setField] = useState<string | null>(null)
  const [languages, setLanguages] = useState<string[]>([])

  const formRef = useRef<HTMLElement>(null)
  const prevStepRef = useRef<Step | null>(null)

  function scrollToForm() {
    formRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' })
  }

  // Adım değişiminde kaydırma konumu. Hero tam ekran olduğu için form,
  // sayfanın 1 ekran altında duruyor: arama sonrası kullanıcı listenin
  // ortasında açılmasın diye başa alınır; sonuçtan forma dönüşte de hero'ya
  // değil doğrudan forma inilir. İlk yüklemede hiç dokunulmaz (hero görünür).
  useEffect(() => {
    const prev = prevStepRef.current
    prevStepRef.current = step
    if (prev === null || prev === step) return

    if (step === 'results') {
      window.scrollTo({ top: 0, behavior: 'auto' })
    } else {
      formRef.current?.scrollIntoView({ behavior: 'auto', block: 'start' })
    }
  }, [step])

  // Form ve sonuç ekranlarının giriş koreografisi. Adım değiştiğinde (ya da
  // sonuç listesi yenilendiğinde) yeniden kurulur; gsap.context sayesinde
  // önceki tween'ler ve ScrollTrigger'lar temizlenir.
  useEffect(() => {
    gsap.registerPlugin(ScrollTrigger)
    const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches

    const ctx = gsap.context(() => {
      if (reduced) {
        gsap.set('[data-anim], .opp-card, [data-anim="card"] > *', { opacity: 1, y: 0 })
        return
      }

      // Ekranın üst bloğu: başlık, adım rozetleri, ilerleme göstergesi
      gsap.fromTo('[data-anim="head"] > *',
        { opacity: 0, y: 16 },
        { opacity: 1, y: 0, duration: 0.6, stagger: 0.07, ease: 'power3.out' })

      // Paneller ve içlerindeki alan grupları
      gsap.fromTo('[data-anim="card"]',
        { opacity: 0, y: 30 },
        { opacity: 1, y: 0, duration: 0.75, delay: 0.1, stagger: 0.09, ease: 'power3.out' })

      gsap.fromTo('[data-anim="card"] > *',
        { opacity: 0, y: 12 },
        { opacity: 1, y: 0, duration: 0.5, delay: 0.28, stagger: 0.05, ease: 'power2.out' })

      // Kategori kartları sırayla "iner" — ekranın showpiece'i
      gsap.fromTo('[data-anim="showpiece"] .choice-card',
        { opacity: 0, y: 26, scale: 0.94 },
        { opacity: 1, y: 0, scale: 1, duration: 0.6, delay: 0.3, stagger: 0.06, ease: 'back.out(1.6)' })

      // Sonuç kartları: görünüm alanına girdikçe teker teker belirir
      ScrollTrigger.batch('.opp-card', {
        start: 'top 92%',
        onEnter: batch => gsap.fromTo(batch,
          { opacity: 0, y: 24, scale: 0.98 },
          { opacity: 1, y: 0, scale: 1, duration: 0.5, stagger: 0.06, ease: 'power3.out', overwrite: true }),
      })
      ScrollTrigger.refresh()
    })

    return () => ctx.revert()
  }, [step, results])

  // İlerleme göstergesi: kaç anlamlı alan dolduruldu?
  const filledFlags = [
    category, countries.length ? countries : null, age === '' ? null : age, studyLevel, field,
    languages.length ? languages : null,
  ]
  const filledCount = filledFlags.filter(Boolean).length
  // "Fark etmez" cevap sayılır ama eleme yapmaz.
  const activeFilterCount = filledFlags.filter(v => v && ![v].flat().includes(ANY)).length
  const progress = Math.round((filledCount / filledFlags.length) * 100)

  // Yedek liste aramadan ÖNCE belleğe alınır. Yalnız hata anında çekilseydi,
  // ağ koptuğunda ya da yeni yayın eski dosyayı kaldırdığında o da gelmez,
  // kullanıcı sonuç yerine hata görürdü.
  useEffect(() => {
    const id = window.setTimeout(() => {
      import('@/lib/verified-fallback').catch(() => undefined)
    }, 3000)
    return () => window.clearTimeout(id)
  }, [])

  async function handleSearch() {
    setLoading(true)
    setSearchError(null)
    pulseScene({ color: hexToRgb01('#2BE0C8'), strength: 1.2 })

    // "Fark etmez" ile boş bırakmak aramada aynı şey: o alan eleme yapmaz.
    const chosen = (v: string | null) => (v && v !== ANY ? v : null)
    const hostCountries = countries.filter(c => c !== ANY)
    // Yabancı dil bilmeyen yalnız Türkçe isteyen ya da dil şartı olmayanları görür.
    const knownLanguages = languages.filter(l => l !== ANY).map(l => (l === 'none' ? 'tr' : l))

    const baseParams: MatchParams = {
      p_host_country:  null,             // run() her seçili ülke için doldurur
      p_category_slug: chosen(category),
      p_citizenship:   chosen(citizenship),
      p_age:           chosen(age) ? parseInt(age) : null,
      p_study_level:   chosen(studyLevel),
      p_highest_edu:   null,
      p_field:         chosen(field),
      p_language:      knownLanguages.join(',') || null,
    }

    const signal = AbortSignal.timeout(SEARCH_TIMEOUT_MS)
    const fetchLive = async (p: MatchParams) => {
      try {
        const rows = (await searchOpportunities(p, signal)).filter(opp => {
          if (opp.application_route_status === 'verified') {
            return Boolean(opp.official_url) && Boolean(opp.application_url_verified_at)
          }
          return opp.application_route_status === 'guided' && Boolean(opp.details_url)
        })
        return { ok: true as const, rows }
      } catch (error) {
        const message = error instanceof Error ? error.message : 'Beklenmeyen bağlantı hatası.'
        return { ok: false as const, error: message, rows: [] as Opportunity[] }
      }
    }

    // Canlı arama bir kez düşerse bu aramanın kalanı yedek listeden yapılır;
    // iki kaynak aynı sonuç ekranında karışmaz.
    const loadFallback = () => Promise.race([
      import('@/lib/verified-fallback'),
      new Promise<never>((_, reject) => setTimeout(() => reject(new Error('Yedek liste gelmedi.')), 5000)),
    ])
    let fallback: typeof import('@/lib/verified-fallback') | null = null
    const fetchOne = async (p: MatchParams) => (
      fallback ? { ok: true as const, rows: fallback.matchFallback(p) } : fetchLive(p)
    )

    // Ülke seçilmediyse tek arama (bütün ülkeler); seçildiyse her ülke için
    // bir arama, sonuçlar birleşik. Gevşetme aşağıda ülkeye hiç dokunmaz.
    const run = async (p: MatchParams) => {
      if (hostCountries.length <= 1) {
        return fetchOne({ ...p, p_host_country: hostCountries[0] ?? null })
      }
      const parts = await Promise.all(
        hostCountries.map(code => fetchOne({ ...p, p_host_country: code })),
      )
      const failed = parts.find(part => !part.ok)
      if (failed) return failed
      return { ok: true as const, rows: mergeMatches(parts.map(part => part.rows)) }
    }

    /**
     * SINIRLI GEVŞETME.
     *
     * Kayıtta bir şart YAZMIYORSA o boyut zaten elemez — bunu SQL hallediyor
     * (bkz. 128). Buradaki gevşetme başka bir şey: kayıt şartı AÇIKÇA yazmış
     * ama kullanıcının girdisiyle uyuşmuyorsa, sonuç boş kalmasın diye o
     * girdiden vazgeçiyoruz.
     *
     * Ülke, vatandaşlık ve yaş bu listede YOK ve olmayacak. Onlar kullanıcının
     * kim olduğu ve nereye gitmek istediği; gevşetilirse başvuramayacağı bir
     * fırsat gösterilmiş olur. Sonuç 0 kalsa bile 0 kalır.
     */
    const relaxOrder: { key: keyof MatchParams; label: string }[] = [
      { key: 'p_field',       label: 'Bölüm' },
      { key: 'p_study_level', label: 'Eğitim kademesi' },
      { key: 'p_language',    label: 'Dil' },
    ]

    const params: MatchParams = { ...baseParams }
    const relaxed: string[] = []

    let res = await run(params)
    if (!res.ok) {
      console.error('match_opportunities:', res.error)
      try {
        fallback = await loadFallback()
        res = await run(params)
      } catch {
        // Yedek liste de yüklenemedi (ör. çevrimdışı): aşağıda hata gösterilir.
      }
    }
    if (!res.ok) {
      setSearchError('İnternet bağlantını kontrol edip tekrar dene.')
      setResults([])
      setRelaxedFilters([])
      setLoading(false)
      return
    }

    for (const f of relaxOrder) {
      if (res.rows.length > 0) break
      if (params[f.key] == null) continue
      ;(params as Record<string, unknown>)[f.key as string] = null
      relaxed.push(f.label)
      const next = await run(params)
      if (next.ok) { res = next; continue }
      // Süre gevşetme sırasında dolduysa aynı soru yedek listeye sorulur.
      try { fallback = await loadFallback() } catch { break }
      res = await run(params)
    }

    setResults(res.rows)
    setRelaxedFilters(res.rows.length > 0 ? relaxed : [])
    setFallbackDate(fallback?.FALLBACK_CHECKED_ON ?? null)
    setActiveCategory(null)
    // `country` ilk seçim: öneri formu tek ev sahibi ülkeyi önceden dolduruyor.
    setSearchSnapshot({
      country: hostCountries[0] ?? null, countries: hostCountries,
      category: chosen(category), citizenship: chosen(citizenship),
      studyLevel: chosen(studyLevel), field: chosen(field), languages: knownLanguages,
    })
    setStep('results')
    setLoading(false)
  }

  const filtered = activeCategory
    ? results.filter(r => r.category_slug === activeCategory)
    : results

  const categoryCounts = CATEGORIES.reduce((acc, cat) => {
    acc[cat.slug] = results.filter(r => r.category_slug === cat.slug).length
    return acc
  }, {} as Record<string, number>)

  // ─── FORM ───────────────────────────────────────────────
  if (step === 'form') return (
    <>
    <Hero onStart={scrollToForm} />
    <main ref={formRef} style={{
      position: 'relative',
      minHeight: '100vh',
      padding: '68px 22px 72px',
      scrollMarginTop: 0,
    }}>
      <SearchScene />
      <div key="form" className="page-layer" style={{ maxWidth: 1240, margin: '0 auto' }}>

        {/* Header */}
        <div data-anim="head">
          <AppHeader />
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 14 }}>
            <StepPill label="1 · Profil" active />
            <span style={{ color: 'var(--text-low)', fontSize: 12 }}>›</span>
            <StepPill label="2 · Sonuçlar" />
          </div>

          <h2 style={{
            fontSize: 'clamp(30px, 5vw, 54px)', fontWeight: 600, letterSpacing: '-0.04em',
            color: 'var(--text-hi)', margin: '10px 0 12px', lineHeight: 1.04,
            textWrap: 'balance',
          }}>
            Sana uyan fırsatı{' '}
            <span style={{
              background: 'var(--grad-brand)',
              WebkitBackgroundClip: 'text', backgroundClip: 'text', color: 'transparent',
            }}>
              bulalım.
            </span>
          </h2>
          <p style={{
            fontSize: 14.5, color: 'var(--text-mid)', maxWidth: 620,
            lineHeight: 1.6, marginBottom: 24,
          }}>
            Hiçbir alan zorunlu değil — ne kadarını doldurursan eşleşme o kadar isabetli olur.
            Sonuç çıkmazsa bölüm, kademe ve dil filtrelerini gevşetiriz; ülke,
            vatandaşlık ve yaş asla gevşemez.
          </p>

          <ProgressMeter progress={progress} filled={filledCount} total={filledFlags.length} />
        </div>

        {searchError && (
          <div
            className="fx-fade-in-up"
            style={{
              margin: '22px 0 0',
              padding: '14px 16px',
              borderRadius: 14,
              background: 'rgba(255, 107, 107, 0.12)',
              border: '1px solid rgba(255, 107, 107, 0.4)',
              fontSize: 13,
              color: '#FFB4B4',
              lineHeight: 1.5,
            }}
          >
            <strong>Arama yapılamadı.</strong> {searchError}
          </div>
        )}

        {/* ── 01 · NE ARIYORSUN — tam genişlik showpiece ─────────────────── */}
        <section
          data-anim="card"
          className="glass-panel"
          style={{ padding: '28px 26px', marginTop: 26 }}
        >
          <PanelTitle
            badge="01"
            title="Ne arıyorsun?"
            subtitle="Bir tür seç — ya da boş bırak, hepsini getirelim"
          />
          <div data-anim="showpiece">
            <ChoiceGrid
              label="Fırsat türü"
              hint="opsiyonel"
              options={CATEGORY_OPTIONS}
              value={category}
              onChange={setCategory}
              columns={6}
              accent="#7C5CFF"
              allowAny
            />
          </div>
        </section>

        {/* ── 02 · SEN | 03 · HEDEFİN ────────────────────────────────────── */}
        <div style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(min(430px, 100%), 1fr))',
          gap: 22,
          alignItems: 'start',
          marginTop: 22,
        }}>

          <section data-anim="card" className="glass-panel" style={{ padding: '28px 26px' }}>
            <PanelTitle badge="02" title="Sen" subtitle="Kim olduğun" />

            <div style={{ display: 'grid', gap: 30 }}>
              <RangeSlider
                label="Yaşın"
                value={age === '' || age === ANY ? null : Number(age)}
                any={age === ANY}
                onAnyChange={any => setAge(any ? ANY : '')}
                onChange={v => setAge(v === null ? '' : String(v))}
                describe={ageBlurb}
              />

              <div>
                <FieldTitle label="Bölümün" hint="opsiyonel" any={field === ANY} onAny={() => setField(field === ANY ? null : ANY)} />
                <Picker
                  placeholder="Bölüm seç"
                  value={field === ANY ? null : field}
                  valueLabel={field && field !== ANY ? fieldLabel(field) : null}
                  options={FIELDS.map(f => ({ value: f.value, label: f.label, group: f.group }))}
                  onChange={setField}
                  emptyHint="Sonuç yok"
                />
              </div>

              <div>
                <FieldTitle label="Bildiğin diller" hint="birden çok seçebilirsin" any={languages.includes(ANY)} onAny={() => setLanguages(languages.includes(ANY) ? [] : [ANY])} />
                <ChipSelect
                  label="Bildiğin diller"
                  options={LANGUAGE_OPTIONS}
                  value={languages}
                  onChange={setLanguages}
                  exclusive={[ANY, 'none']}
                />
              </div>

              <div>
                <FieldTitle label="Vatandaşlığın" any={citizenship === ANY} onAny={() => setCitizenship(citizenship === ANY ? 'TR' : ANY)} />
                <Picker
                  placeholder="Ülke seç"
                  value={citizenship === ANY ? null : citizenship}
                  valueLabel={citizenship === ANY ? null : countryNameTr(citizenship)}
                  options={CITIZENSHIP_OPTIONS}
                  onChange={v => setCitizenship(v ?? 'TR')}
                  renderIcon={code => <Flag code={code} size={20} />}
                  clearable={false}
                  searchPlaceholder="Ülke ara…"
                  emptyHint="Ülke bulunamadı"
                />
                {citizenship === ANY && (
                  <div style={{ fontSize: 11.5, color: 'var(--text-low)', marginTop: 8, lineHeight: 1.5 }}>
                    Vatandaşlığın yüzünden başvuramayacağın fırsatlar da listelenebilir.
                  </div>
                )}
              </div>
            </div>
          </section>

          <section data-anim="card" className="glass-panel" style={{ padding: '28px 26px' }}>
            <PanelTitle badge="03" title="Hedefin" subtitle="Nereye, ne için" />

            <div style={{ display: 'grid', gap: 30 }}>
              <div>
                <ChoiceGrid
                  multiple
                  label="Nereye gitmek istiyorsun?"
                  hint="opsiyonel · birden çok seçebilirsin"
                  options={[
                    ...COUNTRY_OPTIONS,
                    ...countries.filter(code => code !== ANY && !TILE_COUNTRY_CODES.has(code)).map(code => ({
                      value: code,
                      label: countryNameTr(code),
                      iconNode: <Flag code={code} size={28} />,
                    })),
                  ]}
                  value={countries}
                  onChange={setCountries}
                  columns={4}
                  accent="#9B6BFF"
                  allowAny
                />
                <div style={{ marginTop: 10 }}>
                  <Picker
                    placeholder="Başka ülke ekle"
                    value={null}
                    valueLabel={null}
                    options={ALL_COUNTRIES
                      .filter(c => !TILE_COUNTRY_CODES.has(c.code) && !countries.includes(c.code))
                      .map(c => ({ value: c.code, label: c.nameTr }))}
                    onChange={code => { if (code) setCountries(prev => [...prev.filter(c => c !== ANY), code]) }}
                    renderIcon={code => <Flag code={code} size={20} />}
                    searchPlaceholder="Ülke ara…"
                    emptyHint="Ülke bulunamadı"
                  />
                </div>
                <div style={{ fontSize: 11.5, color: 'var(--text-low)', marginTop: 8, lineHeight: 1.5 }}>
                  Seçim yapmazsan bütün ülkeler taranır.
                </div>
              </div>

              <ChoiceGrid
                label="Başvurmak istediğin eğitim kademesi"
                hint="opsiyonel"
                options={STUDY_LEVEL_OPTIONS}
                value={studyLevel}
                onChange={setStudyLevel}
                columns={5}
                accent="#FF5FA2"
                allowAny
              />
            </div>
          </section>
        </div>

        {/* Aksiyon çubuğu — birincil aksiyon sağ altta */}
        <div data-anim="card" className="glass-panel" style={{
          marginTop: 22, padding: '20px 24px',
          display: 'flex', alignItems: 'center', justifyContent: 'space-between',
          gap: 18, flexWrap: 'wrap',
        }}>
          <div style={{ fontSize: 13, color: 'var(--text-mid)', lineHeight: 1.55 }}>
            {activeFilterCount === 0
              ? 'Hiç filtre seçmedin — tüm açık fırsatları getireceğiz.'
              : `${activeFilterCount} filtre seçili.`}
          </div>
          <button
            onClick={handleSearch}
            disabled={loading}
            className="btn-primary"
            style={{
              padding: '16px 36px', borderRadius: 999,
              color: '#150F35', border: 'none', fontSize: 15.5,
              fontWeight: 700, letterSpacing: '-0.01em',
              cursor: loading ? 'not-allowed' : 'pointer',
              opacity: loading ? 0.65 : 1,
              boxShadow: '0 20px 40px -18px rgba(124, 92, 255, 0.9)',
              display: 'inline-flex', alignItems: 'center', justifyContent: 'center', gap: 10,
              whiteSpace: 'nowrap',
            }}
          >
            {loading && <Spinner />}
            {loading ? 'Aranıyor…' : 'Fırsatları göster →'}
          </button>
        </div>
      </div>
    </main>
    </>
  )


  // ─── RESULTS ────────────────────────────────────────────
  return (
    <main style={{
      position: 'relative',
      minHeight: '100vh',
      padding: '48px 22px 64px',
    }}>
      <SearchScene density={0.7} />
      <div key="results" className="page-layer" style={{ maxWidth: 1180, margin: '0 auto' }}>

        {/* Header */}
        <div data-anim="head">
        <AppHeader
          searchSnapshot={searchSnapshot}
          rightSlot={
            <button
              onClick={() => setStep('form')}
              className="ghost-btn"
              style={{
                fontSize: 12, fontWeight: 600, color: 'var(--text-mid)',
                background: 'rgba(255,255,255,0.05)',
                border: '1px solid rgba(255,255,255,0.14)', borderRadius: 999,
                padding: '8px 16px', cursor: 'pointer', whiteSpace: 'nowrap',
              }}
            >
              ← Aramayı düzenle
            </button>
          }
        />

        {fallbackDate && (
          <div
            role="status"
            className="fx-fade-in-up"
            style={{
              margin: '0 0 18px', padding: '12px 15px', borderRadius: 13,
              background: 'rgba(92, 158, 255, 0.10)',
              border: '1px solid rgba(92, 158, 255, 0.34)',
              fontSize: 13, lineHeight: 1.55, color: '#C5DAFF',
            }}
          >
            <strong>Canlı listeye şu an ulaşamıyoruz.</strong>{' '}
            Bunun yerine {formatDateTr(fallbackDate)} tarihinde kontrol ettiğimiz
            listeyi gösteriyoruz.
          </div>
        )}

        {/* Gevşetilen filtreler — sessizce yapılırsa kullanıcı sonuçların
            neden istediğinden geniş olduğunu anlamaz. Ülke/vatandaşlık/yaş
            bu listede asla görünmez; onlar gevşetilmiyor. */}
        {relaxedFilters.length > 0 && (
          <div
            className="fx-fade-in-up"
            style={{
              margin: '0 0 18px', padding: '12px 15px', borderRadius: 13,
              background: 'rgba(255, 181, 71, 0.10)',
              border: '1px solid rgba(255, 181, 71, 0.32)',
              fontSize: 13, lineHeight: 1.55, color: '#FFD79A',
            }}
          >
            Tam eşleşme çıkmadı; <strong>{relaxedFilters.join(', ')}</strong>{' '}
            {relaxedFilters.length > 1 ? 'filtrelerini' : 'filtresini'} gevşettik.
            Ülke, vatandaşlık ve yaş aynen uygulandı.
          </div>
        )}

        {/* Step pills */}
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 22 }}>
          <StepPill label="1 · Profil ✓" done />
          <span style={{ color: 'var(--text-low)', fontSize: 12 }}>›</span>
          <StepPill label="2 · Sonuçlar" active />
        </div>

        {/* Result count */}
        <div style={{ display: 'flex', alignItems: 'baseline', gap: 12, marginBottom: 8 }}>
          <span
            data-count
            style={{
              fontSize: 'clamp(44px, 8vw, 76px)', fontWeight: 700, letterSpacing: '-0.05em',
              lineHeight: 1, fontVariantNumeric: 'tabular-nums',
              background: 'var(--grad-brand)',
              WebkitBackgroundClip: 'text', backgroundClip: 'text', color: 'transparent',
            }}
          >
            {filtered.length}
          </span>
          <span style={{ fontSize: 16, fontWeight: 600, color: 'var(--text-hi)' }}>
            {activeCategory
              ? `${CATEGORIES.find(c => c.slug === activeCategory)?.label ?? ''} fırsatı bulundu`
              : 'fırsat bulundu'}
          </span>
        </div>
        <div style={{
          display: 'flex', alignItems: 'center', gap: 6, flexWrap: 'wrap',
          fontSize: 12.5, color: 'var(--text-low)', marginBottom: 20,
        }}>
          {countries.filter(code => code !== ANY).map((code, i) => (
            <span key={code} style={{ display: 'inline-flex', alignItems: 'center', gap: 6 }}>
              {i > 0 && <span aria-hidden="true">·</span>}
              <Flag code={code} size={16} />
              {countryNameTr(code)}
            </span>
          ))}
          {category && category !== ANY && <span>· {CATEGORIES.find(c => c.slug === category)?.label}</span>}
        </div>

        {/* Filter chips */}
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginBottom: 22 }}>
          <FilterChip
            label={`Tümü (${results.length})`}
            active={activeCategory === null}
            onClick={() => setActiveCategory(null)}
          />
          {CATEGORIES.filter(c => categoryCounts[c.slug] > 0).map(c => (
            <FilterChip
              key={c.slug}
              label={`${c.label} (${categoryCounts[c.slug]})`}
              iconSrc={CATEGORY_ICON_SRC[c.slug]}
              accent={CATEGORY_ACCENT[c.slug]}
              active={activeCategory === c.slug}
              onClick={() => {
                setActiveCategory(c.slug)
                pulseScene({ color: hexToRgb01(CATEGORY_ACCENT[c.slug]), strength: 0.8 })
              }}
            />
          ))}
        </div>

        </div>

        {/* Cards */}
        {filtered.length === 0 ? (
          <div className="glass-panel fx-fade-in" style={{
            textAlign: 'center', padding: '70px 24px',
            color: 'var(--text-mid)', fontSize: 14.5,
          }}>
            Bu kriterlere uygun fırsat bulunamadı.
            <br />
            {activeCategory ? (
              <button
                onClick={() => setActiveCategory(null)}
                className="ghost-btn"
                style={{
                  marginTop: 16, color: '#fff', background: 'rgba(124, 92, 255, 0.22)',
                  border: '1px solid rgba(124, 92, 255, 0.55)', borderRadius: 999,
                  padding: '10px 20px', cursor: 'pointer', fontSize: 13, fontWeight: 600,
                }}
              >
                Tüm kategorileri göster ({results.length}) →
              </button>
            ) : (
              <button
                onClick={() => setStep('form')}
                className="ghost-btn"
                style={{
                  marginTop: 16, color: '#fff', background: 'rgba(124, 92, 255, 0.22)',
                  border: '1px solid rgba(124, 92, 255, 0.55)', borderRadius: 999,
                  padding: '10px 20px', cursor: 'pointer', fontSize: 13, fontWeight: 600,
                }}
              >
                Filtreleri genişlet →
              </button>
            )}
          </div>
        ) : (
          // Tek sütunlu katı liste yerine ızgara — geniş ekranda iki kart yan yana
          <div style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fill, minmax(min(440px, 100%), 1fr))',
            gap: 18,
            marginBottom: 30,
            alignItems: 'stretch',
          }}>
            {filtered.map(opp => (
              <OpportunityCard key={opp.id} opp={opp} />
            ))}
          </div>
        )}

        {/* Email capture */}
        <div style={{ maxWidth: 680, margin: '0 auto' }}>
          {/* Hatırlatma kaydı da aynı veritabanına yazıyor; o kapalıyken form çalışmaz. */}
          {!fallbackDate && <EmailCapture searchSnapshot={searchSnapshot} />}

          {/* Disclaimer */}
          <p style={{
            fontSize: 10.5, color: 'var(--text-low)', textAlign: 'center',
            marginTop: 20, lineHeight: 1.6,
          }}>
            Son tarih ve şartlar değişebilir. Başvurmadan önce resmî sayfayı mutlaka kontrol et.
          </p>
        </div>
      </div>
    </main>
  )
}

// ─── KÜÇÜK BİLEŞENLER ───────────────────────────────────

/**
 * Profil doluluk göstergesi. Zorunlu alan yok — ama "ne kadar doldurursan o
 * kadar isabetli" mesajını somutlaştırmak eşleşme kalitesini yükseltiyor.
 */
function ProgressMeter({ progress, filled, total }: {
  progress: number; filled: number; total: number
}) {
  const message =
    filled === 0 ? 'Başlamak için bir kart seç' :
    filled < 3   ? 'İyi gidiyor — birkaç alan daha eşleşmeyi keskinleştirir' :
    filled < 5   ? 'Güzel profil — sonuçlar isabetli olacak' :
                   'Harika, profilin neredeyse tam'

  return (
    <div style={{
      display: 'flex', alignItems: 'center', gap: 16, flexWrap: 'wrap',
      padding: '14px 18px', borderRadius: 18,
      background: 'rgba(255,255,255,0.04)',
      border: '1px solid rgba(255,255,255,0.09)',
      maxWidth: 560,
    }}>
      <div
        role="progressbar"
        aria-valuenow={progress}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-label="Profil doluluğu"
        style={{
          position: 'relative', width: 46, height: 46, flexShrink: 0,
          borderRadius: '50%',
          background: `conic-gradient(#7C5CFF ${progress * 3.6}deg, rgba(255,255,255,0.09) 0deg)`,
          display: 'grid', placeItems: 'center',
          transition: 'background 0.4s ease',
        }}
      >
        <div style={{
          width: 37, height: 37, borderRadius: '50%',
          background: '#0D0A26', display: 'grid', placeItems: 'center',
        }}>
          <span style={{
            fontSize: 11.5, fontWeight: 700, color: 'var(--text-hi)',
            fontVariantNumeric: 'tabular-nums',
          }}>
            {progress}%
          </span>
        </div>
      </div>

      <div style={{ minWidth: 0 }}>
        <div style={{ fontSize: 13, fontWeight: 600, color: 'var(--text-hi)', marginBottom: 2 }}>
          {message}
        </div>
        <div style={{ fontSize: 11.5, color: 'var(--text-low)' }}>
          {filled}/{total} alan dolu · hepsi opsiyonel
        </div>
      </div>
    </div>
  )
}

function FieldTitle({ label, hint, any, onAny }: {
  label: string; hint?: string; any: boolean; onAny: () => void
}) {
  return (
    <div style={{
      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      gap: 12, marginBottom: 10,
    }}>
      <span style={{ fontSize: 12.5, fontWeight: 600, color: 'var(--text-hi)' }}>
        {label}
        {hint && <span style={{ fontWeight: 400, color: 'var(--text-low)' }}> · {hint}</span>}
      </span>
      <AnyButton active={any} onClick={onAny} fieldLabel={label} />
    </div>
  )
}

type PickerOption = { value: string; label: string; group?: string }

function Picker({
  placeholder, value, valueLabel, options, onChange, emptyHint,
  renderIcon, clearable = true, searchPlaceholder = 'Ara...',
}: {
  placeholder: string
  value: string | null
  valueLabel: string | null
  options: PickerOption[]
  onChange: (v: string | null) => void
  emptyHint?: string
  /** Satır başına konacak görsel (ör. ülke bayrağı). Verilmezse ikonsuz. */
  renderIcon?: (value: string) => React.ReactNode
  /** Vatandaşlık gibi hep bir değeri olması gereken alanlarda kapatılır. */
  clearable?: boolean
  searchPlaceholder?: string
}) {
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const ref = useRef<HTMLDivElement>(null)

  useEffect(() => {
    function handler(e: MouseEvent) {
      if (ref.current && !ref.current.contains(e.target as Node)) {
        setOpen(false)
        setQuery('')
      }
    }
    if (open) document.addEventListener('mousedown', handler)
    return () => document.removeEventListener('mousedown', handler)
  }, [open])

  const normalized = query.trim().toLocaleLowerCase('tr')
  // Aranırken aynı değer birden çok grupta görünmesin: vatandaşlık listesinde
  // "Almanya" hem "Sık seçilenler" hem "Tüm ülkeler" altında duruyor ve arama
  // sonucunda iki kez çıkıyordu. Son kaydı tutuyoruz (kanonik/tam liste girdisi);
  // değerleri zaten tekil olan listelerde (bölümler) bu bir şey değiştirmez.
  const filtered = normalized
    ? [...new Map(
        options
          .filter(o => o.label.toLocaleLowerCase('tr').includes(normalized))
          .map(o => [o.value, o]),
      ).values()]
    : options

  const hasGroups = filtered.some(o => o.group)
  const grouped: Record<string, PickerOption[]> = {}
  if (hasGroups) {
    for (const o of filtered) {
      const g = o.group ?? 'Diğer'
      if (!grouped[g]) grouped[g] = []
      grouped[g].push(o)
    }
  }

  return (
    <div ref={ref} className={open ? 'picker-open' : undefined} style={{ position: 'relative' }}>
      <button
        type="button"
        onClick={() => setOpen(!open)}
        style={{
          width: '100%', padding: '13px 15px', borderRadius: 14,
          border: `1px solid ${open ? 'rgba(124, 92, 255, 0.6)' : 'rgba(255,255,255,0.14)'}`,
          background: 'rgba(255,255,255,0.05)',
          fontSize: 13.5, color: value ? 'var(--text-hi)' : 'var(--text-low)',
          cursor: 'pointer', textAlign: 'left',
          display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 10,
        }}
      >
        <span style={{
          display: 'flex', alignItems: 'center', gap: 10, minWidth: 0,
        }}>
          {renderIcon && value && renderIcon(value)}
          <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
            {valueLabel ?? placeholder}
          </span>
        </span>
        <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
          {value && clearable && (
            <span
              onClick={(e) => { e.stopPropagation(); onChange(null) }}
              style={{ color: 'var(--text-low)', fontSize: 15, padding: '0 4px' }}
              role="button"
              aria-label="Temizle"
            >
              ×
            </span>
          )}
          <span style={{ color: 'var(--text-low)', fontSize: 10 }}>{open ? '▲' : '▼'}</span>
        </span>
      </button>

      {open && (
        <div className="fx-scale-in" style={{
          position: 'absolute', top: 'calc(100% + 6px)', left: 0, right: 0,
          background: 'rgba(16, 12, 44, 0.97)',
          backdropFilter: 'blur(24px)',
          border: '1px solid rgba(255,255,255,0.14)', borderRadius: 16,
          boxShadow: '0 30px 60px -20px rgba(0,0,0,0.9)',
          maxHeight: 320, overflowY: 'auto', zIndex: 20,
          padding: 6,
          transformOrigin: 'top',
        }}>
          {options.length > 8 && (
            <input
              autoFocus
              value={query}
              onChange={e => setQuery(e.target.value)}
              placeholder={searchPlaceholder}
              style={{
                width: '100%', padding: '10px 12px', borderRadius: 10,
                border: '1px solid rgba(255,255,255,0.12)', fontSize: 12.5,
                outline: 'none', marginBottom: 6,
                background: 'rgba(255,255,255,0.05)', color: 'var(--text-hi)',
              }}
            />
          )}
          {filtered.length === 0 ? (
            <div style={{ padding: 14, fontSize: 12.5, color: 'var(--text-low)', textAlign: 'center' }}>
              {emptyHint ?? 'Seçenek bulunamadı'}
            </div>
          ) : hasGroups ? (
            Object.entries(grouped).map(([g, opts]) => (
              <div key={g}>
                <div style={{
                  fontSize: 10, fontWeight: 700, color: 'var(--text-low)',
                  textTransform: 'uppercase', letterSpacing: '0.08em',
                  padding: '10px 10px 5px',
                }}>
                  {g}
                </div>
                {opts.map(o => (
                  <PickerItem
                    key={o.value}
                    option={o}
                    icon={renderIcon?.(o.value)}
                    selected={value === o.value}
                    onClick={() => { onChange(o.value); setOpen(false); setQuery('') }}
                  />
                ))}
              </div>
            ))
          ) : (
            filtered.map(o => (
              <PickerItem
                key={o.value}
                option={o}
                icon={renderIcon?.(o.value)}
                selected={value === o.value}
                onClick={() => { onChange(o.value); setOpen(false); setQuery('') }}
              />
            ))
          )}
        </div>
      )}
    </div>
  )
}

function PickerItem({ option, selected, onClick, icon }: {
  option: PickerOption; selected: boolean; onClick: () => void
  icon?: React.ReactNode
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      style={{
        display: 'flex', alignItems: 'center', gap: 10,
        width: '100%', textAlign: 'left',
        padding: '10px 11px', borderRadius: 10,
        background: selected ? 'rgba(124, 92, 255, 0.28)' : 'transparent',
        color: selected ? '#fff' : 'var(--text-mid)',
        fontWeight: selected ? 600 : 400,
        border: 'none', fontSize: 13, cursor: 'pointer',
      }}
      onMouseEnter={(e) => {
        if (!selected) e.currentTarget.style.background = 'rgba(255,255,255,0.07)'
      }}
      onMouseLeave={(e) => {
        if (!selected) e.currentTarget.style.background = 'transparent'
      }}
    >
      {icon}
      <span style={{ minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis' }}>
        {option.label}
      </span>
    </button>
  )
}

function PanelTitle({ badge, title, subtitle }: { badge: string; title: string; subtitle: string }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 14, marginBottom: 26 }}>
      <span style={{
        fontSize: 11.5, fontWeight: 800, letterSpacing: '0.06em',
        color: '#150F35', background: 'var(--grad-brand)',
        padding: '7px 11px', borderRadius: 12,
        boxShadow: '0 10px 22px -12px rgba(124, 92, 255, 1)',
      }}>
        {badge}
      </span>
      <span style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        <span style={{
          fontSize: 19, fontWeight: 600, color: 'var(--text-hi)', letterSpacing: '-0.025em',
        }}>
          {title}
        </span>
        <span style={{ fontSize: 12, color: 'var(--text-low)' }}>{subtitle}</span>
      </span>
    </div>
  )
}

function StepPill({ label, active, done }: { label: string; active?: boolean; done?: boolean }) {
  return (
    <span style={{
      fontSize: 11.5, fontWeight: 600, padding: '6px 13px', borderRadius: 999,
      background: done
        ? 'rgba(43, 224, 200, 0.16)'
        : active ? 'var(--grad-brand)' : 'rgba(255,255,255,0.05)',
      border: `1px solid ${done ? 'rgba(43, 224, 200, 0.42)' : active ? 'transparent' : 'rgba(255,255,255,0.1)'}`,
      color: done ? '#7BF0DC' : active ? '#150F35' : 'var(--text-low)',
      transition: 'background 0.25s ease, color 0.25s ease',
    }}>
      {label}
    </span>
  )
}

function FilterChip({ label, active, onClick, iconSrc, accent = '#7C5CFF' }: {
  label: string; active: boolean; onClick: () => void
  iconSrc?: string; accent?: string
}) {
  return (
    <button
      onClick={onClick}
      className="pill-btn"
      style={{
        display: 'inline-flex', alignItems: 'center', gap: 7,
        fontSize: 12, fontWeight: 600, padding: '7px 14px 7px 10px', borderRadius: 999,
        background: active ? `${accent}2E` : 'rgba(255,255,255,0.04)',
        color: active ? '#fff' : 'var(--text-mid)',
        border: `1px solid ${active ? `${accent}AA` : 'rgba(255,255,255,0.1)'}`,
        boxShadow: active ? `0 10px 24px -14px ${accent}` : 'none',
        cursor: 'pointer',
      }}
    >
      {iconSrc && (
        // eslint-disable-next-line @next/next/no-img-element -- bkz. ChoiceGrid
        <img src={iconSrc} alt="" width={18} height={18} style={{ objectFit: 'contain' }} />
      )}
      {label}
    </button>
  )
}

function Spinner() {
  return (
    <span
      className="fx-spin"
      style={{
        display: 'inline-block', width: 14, height: 14, borderRadius: '50%',
        border: '2px solid rgba(21, 15, 53, 0.35)', borderTopColor: '#150F35',
      }}
    />
  )
}
