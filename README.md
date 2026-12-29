# fırsateşitliği

> Türkiye'deki gençler için ücretsiz yurt dışı fırsat arama platformu.

🌐 **Canlı site:** [firsatesitligi.vercel.app](https://firsatesitligi.vercel.app)
📦 **Depo:** [github.com/Sameth1/firsatesitligi](https://github.com/Sameth1/firsatesitligi)

---

## İçindekiler

- [Nedir?](#nedir)
- [Özellikler](#özellikler)
- [Mimari](#mimari)
- [Kullanılan Teknolojiler](#kullanılan-teknolojiler)
- [Submission Pipeline — Topluluk Kaynaklı Fırsat Akışı](#submission-pipeline--topluluk-kaynaklı-fırsat-akışı)
- [Otomasyon Scriptleri](#otomasyon-scriptleri)
- [Veritabanı](#veritabanı)
- [GEO & SEO Çalışmaları](#geo--seo-çalışmaları)
- [Yol Haritası](#yol-haritası)
- [Kurulum](#kurulum)
- [Katkı](#katkı)
- [Lisans](#lisans)

---

## Nedir?

fırsateşitliği, Türkiye'deki gençlerin yurt dışı burs, staj, gönüllülük, yaz okulu ve değişim programlarına kolayca ulaşmasını sağlayan açık kaynaklı bir web uygulamasıdır.

Kullanıcılar yaş, eğitim seviyesi, bölüm, hedef ülke ve dil bilgisi gibi kişisel parametrelerini girerek kendilerine uygun fırsatları filtreler. Tam eşleşme bulunamadığında filtreler otomatik olarak gevşetilerek her zaman sonuç döndürülür.

Proje, bir lisans tezi kapsamında **GEO (Generative Engine Optimization)** uygulamalarının pratik örneği olarak geliştirilmektedir.

---

## Özellikler

- 🎓 Burs, staj, gönüllülük, yaz okulu, gençlik projesi, değişim programı
- 🔍 Kişiselleştirilmiş eşleştirme (yaş, eğitim seviyesi, bölüm, ülke, dil)
- 🧠 Akıllı fallback: filtreler kademeli gevşetilerek her zaman sonuç gösterilir
- 🆓 Tamamen ücretsiz, hesap gerektirmez
- 🇹🇷 Türkçe arayüz, mobil uyumlu
- 🤝 Topluluk katkısı: kullanıcılar fırsat önerebilir (submission sistemi)
- 🤖 Yapay zeka destekli otomasyon: fırsat keşfi, scraping ve doğrulama

---

## Mimari

Proje üç katmandan oluşur:

```
┌─────────────────────────────────────────────────────────────┐
│  WEB UYGULAMASI  (Next.js 16 · Vercel)                        │
│  Kullanıcı filtre formu → eşleştirme → fırsat sonuçları       │
└───────────────────────────┬───────────────────────────────────┘
                            │  Supabase JS / RPC
┌───────────────────────────▼───────────────────────────────────┐
│  VERİTABANI  (Supabase · PostgreSQL)                          │
│  opportunities · submissions · categories · admins · documents │
│  RPC fonksiyonları · Row Level Security (RLS)                  │
└───────────────────────────▲───────────────────────────────────┘
                            │  REST / service-role key
┌───────────────────────────┴───────────────────────────────────┐
│  OTOMASYON KATMANI  (Python scriptleri)                        │
│  keşif → scraping → doğrulama → otomatik onay                  │
└─────────────────────────────────────────────────────────────────┘
```

- **Web uygulaması** son kullanıcıya yöneliktir; yalnızca yayında (`opportunities`) olan fırsatları gösterir.
- **Veritabanı** tek doğruluk kaynağıdır; iş mantığının kritik kısmı RPC fonksiyonlarında ve RLS politikalarında yaşar.
- **Otomasyon katmanı** içerik hattını besler: web'i tarayıp aday fırsatları bulur, `submissions` tablosuna öneri olarak yazar, doğrular ve uygun olanları yayına taşır.

---

## Kullanılan Teknolojiler

### Web Uygulaması

| Bileşen | Teknoloji |
|---|---|
| Framework | Next.js 16.2.4 (App Router) |
| UI | React 19.2.4, TypeScript 5 |
| Stil | Tailwind CSS 4 |
| Backend / DB | Supabase (PostgreSQL + RPC + RLS + Auth) |
| Supabase istemcileri | `@supabase/ssr`, `@supabase/supabase-js` |
| Deploy | Vercel |
| Lint | ESLint 9 (`eslint-config-next`) |

### Otomasyon Katmanı (Python 3)

| Bileşen | Teknoloji | Kullanım |
|---|---|---|
| HTTP & parsing | `requests`, `BeautifulSoup4` | Sayfa çekme ve HTML ayrıştırma |
| Konfigürasyon | `python-dotenv` | `.env` ortam değişkenleri |
| Keşif LLM'i | Groq API (Llama 4) | Arama sorgusu üretimi, sayfa analizi |
| Doğrulama LLM'i | NVIDIA NIM API (`nvidia/nemotron-3.5-super-vl-120b-a12b`, kaldırılırsa yedek modellere kendiliğinden geçer; OpenAI-uyumlu, ücretsiz tier) | Submission açık/kapalı & kategori doğrulaması |
| Genel scraping | Scrapling (`Fetcher` → `StealthyFetcher`) | Herhangi bir URL → sayfa metni; bot koruması ya da JS ile gelen içerik varsa gizli tarayıcıya düşer |
| Web arama | DuckDuckGo (`ddgs`) | API anahtarı gerektirmeyen arama |

---

## Submission Pipeline — Topluluk Kaynaklı Fırsat Akışı

Fırsatlar doğrudan yayına girmez; bir **inceleme hattından** geçer. Bu, hem kullanıcı önerilerini hem de otomatik scraping çıktısını tek bir denetlenebilir akışta toplar.

```
  KAYNAKLAR                      İNCELEME                       YAYIN
  ─────────                      ────────                       ─────

  Kullanıcı önerisi  ┐
  nasilgitmis.com    │
  DAAD               ├──►  submissions tablosu  ──►  validate_     ──►  opportunities
  SALTO-YOUTH, ESC   │     (status = 'pending')      submissions.py     (canlı site)
  Genel URL          ┘                                    │
                                                          │
                            ┌─────────────────────────────┤
                            │                             │
                       Katman 1                       Katman 2
                       Heuristik (LLM'siz)             NVIDIA NIM LLM
                       • kopya URL                     • durum: açık/kapalı?
                       • süresi geçmiş                 • kategori uygun mu?
                       • ölü bağlantı (404/410)        • güven: yüksek/orta/düşük
                            │                             │
                            ▼                             ▼
                       otomatik RED              iki turda kanıtlandı → OTOMATİK ONAY
                                                 kapalı/uygunsuz/liste/din → RED
                                                 doğrulanamayan alan → insan incelemesi
```

### Karar mantığı (`validate_submissions.py`)

**Tek ölçüt doğruluk.** Ajan bir kaydı, kullanıcıya gösterilecek her bilginin sayfaya göre doğru olduğunu kanıtlayabildiğinde yayınlar.

1. **Katman 1 — Heuristikler (ücretsiz, LLM'siz).** Kopya URL, kesin ISO olup geçmiş son tarih veya 404/410 dönen bağlantı → otomatik **RED**. Serbest metin son tarihe göre LLM'siz karar verilmez (ilk tarih yanlış olabilir).
2. **Başvuru rotası.** Bilgi sayfasından gerçek form/portal/e-posta en fazla iki adımda aranır (`verified`). Bulunamazsa kurumun kendi program sayfası kullanılabilir (`guided`, kartta "Koşullar ve Başvuru"); derleme sitesi, blog, sosyal medya ve ana sayfalar asla `guided` olamaz.
3. **Katman 2 — NVIDIA NIM LLM, iki bağımsız tur.** Model durum, kategori, tek fırsat, rota, son tarih, finansman, ülke ve uygunluğu sayfadan birebir alıntıyla doğrular; kod her alıntının sayfa metninde gerçekten geçtiğini denetler (tırnak/tire/boşluk farkları normalize edilir).
4. **Kullanıcı filtreleri** (uyruk, yaş, eğitim kademesi, dil, bölüm):
   - Sayfa bir **kısıt** koyuyorsa değer + birebir alıntı zorunlu.
   - Sayfa bahsetmiyorsa **kısıt yoktur**; kısıtsız değer yazılır, alıntı gerekmez.
   - **Uyruk ve yaşta** (ve dil sertifikasında) bu "kısıt yok" kararı ayrıca sayfanın *tamamında* koşul ifadesi taramasıyla sınanır ("nationals of", "aged 18-30", "IELTS"…). Model kısıtı kaçırdıysa kayıt yayınlanmaz, insana kalır. Gerçek sayfalarda ölçüldü: taramanın yakaladığı ifadelerin büyük çoğunluğu gerçek şartlardı.
   - Erasmus+/ESC etkinliklerinde "participants from <ülkeler>" ikamet şartıdır; Türkiye listede değilse fırsat platforma uygun sayılmaz.
5. **Son tarih:** model tarihi `YYYY-MM-DD` olarak beyan eder; aynı tarih alıntıda gün-ay-yıl olarak geçmeli. Yalnız ay/yıl veya "üniversiteye göre değişir" kabul edilmez. Sayfa açıkça "rolling basis / no deadline" diyorsa ve iki tur uzlaşırsa son tarih boş kalır (kartta "Sürekli açık").
6. **Karar:**
   - din şartı/ifadesi, `kapalı`, platforma uygun değil, tek fırsat değil (liste sayfası) → **RED**
   - iki turda bütün kanıtlar doğrulandı ve filtre değerlerinde uzlaşıldı → **OTOMATİK ONAY**
   - bir alan doğrulanamadı, iki tur uzlaşmadı veya tarama şüphe buldu → **insan incelemesi** (red kalıcıdır; scraper'lar reddedilen URL'yi bir daha eklemez, bu yüzden şüphe redde değil insana gider)
   - ağ/LLM hatası `agent_queue` içinde otomatik yeniden denenir

Otomatik onay yapılan kayıtlarda `reviewed_by` alanı `NULL` bırakılır — "insan değil otomasyon onayladı" denetim sinyali.

### `agent_approve_submission` RPC'si

Standart `approve_submission()` RPC'si insan admin içindir. Agent'ın kullandığı RPC'nin temel kapısı migration 099'dadır; migration 105 ikinci olumlu denetimi zorunlu kılar. Migration 129 yukarıdaki sözleşmeyi veritabanında da uygular: yayın kanıtları için alıntı her zaman, kullanıcı filtreleri için yalnız kısıt yazıldığında zorunlu; `guided` rota için `resmi_kaynak`, boş son tarih için iki turda `surekli_basvuru` gerekir ve kayıtlı son tarih kanıtlanan tarihle aynı olmalıdır. Çağırma yetkisi yalnız `service_role`'dadır. Eksik bilgiyi varsayımla doldurmaz; hata verip kaydı pending bırakır.

---

## Otomasyon Scriptleri

Scriptler kök dizinde (biri `scripts/` altında) yer alır; `.env` dosyasından `SUPABASE_URL` + `SUPABASE_SERVICE_ROLE_KEY` (service-role RLS'i bypass eder) okur.

| Script | Görev | Hedef |
|---|---|---|
| `site_bulucu.py` | Groq + DuckDuckGo ile fırsat barındıran web sayfalarını keşfeder | `siteler.txt` |
| `say_firsatlari.py` | Bulunan sitelerdeki tahmini fırsat sayısını sayar | `siteler_sayili.txt` |
| `nasilgitmis_scraper.py` | nasilgitmis.com'dan Erasmus+/ESC/burs/staj fırsatlarını çeker | `submissions` (pending) |
| `idealist_scraper.py` | idealist.org gönüllülük fırsatlarını çeker | `opportunities` |
| `daad_scraper.py` | DAAD burs veritabanından Türkiye'ye açık programları çeker | `submissions` (pending) |
| `esc_scraper.py` | Avrupa Gençlik Portalı'nın resmî API'sinden Türkiye'den gönüllü kabul eden, yurt dışındaki açık ESC gönüllülük ve insani yardım ilanlarını çeker | `submissions` (pending) |
| `salto_scraper.py` | SALTO-YOUTH Avrupa Eğitim Takvimi'nden Türkiye'den katılıma açık, yurt dışında yapılan Erasmus+/ESC eğitim ve seminerlerini çeker | `submissions` (pending) |
| `youthop_scraper.py` | youthop.com fırsatlarını çeker | `submissions` (pending) |
| `agent_reach_url_scraper.py` | Herhangi bir fırsat URL'sini Scrapling ile çekip alan çıkarımı yapar | `submissions` (pending) |
| `validate_submissions.py` | İki katmanlı doğrulama ajanı (heuristik + NVIDIA NIM LLM), uygun önerileri otomatik onaylar | `submissions` → `opportunities` |
| `link_audit_runner.py` | Aktif fırsatların `official_url`'lerine GET atıp sağlık durumunu kaydeder | `opportunities.last_url_check_*` |
| `scripts/audit_opportunities.py` | Zamanlanmış link denetimi: ölü/kapanmış kayıtları pasifleştirir | `opportunities.is_active` |
| `backfill_apply_links.py` | Bilgi sayfasından gerçek form/portal/e-posta/belgeyi en fazla iki adımda bulur; varsayılan salt-okunur rapor üretir | `opportunities` (yalnız `--apply`) |
| `fix_broken_links.py` | Bozuk URL'leri aday URL'lerle değiştirir; hiçbiri çalışmazsa `is_active=false` yapar | `opportunities` |

### Otonom Fırsat Keşif Ajanı (`site_bulucu.py` + `say_firsatlari.py`)

Web'i otonom tarayan yapay zeka ajanı; arama sorguları üretmek, sayfaları analiz etmek ve fırsat içeren kaynakları tespit etmek için LLM'lerden yararlanır:

```
1. LLM → Arama sorguları üretir ("scholarships for Turkish students apply 2025" vb.)
2. DuckDuckGo → Sorgularla web'de arama yapılır
3. Her sayfa LLM ile analiz edilir: "Türklerin başvurabileceği fırsat var mı? Kaç tane?"
4. Fırsat içeren sayfalar siteler_sayili.txt'e fırsat sayısına göre sıralı kaydedilir
```

Tek çalıştırma örneği (5 tur, ~140 URL): 31 sayfa, ~184 tahmini fırsat tespit edildi.

### Zamanlanmış İşler (GitHub Actions)

Hattın tamamı `.github/workflows/` altında cron ile dönüyor; hepsi ayrıca
`workflow_dispatch` ile elle tetiklenebiliyor. Saatler UTC — Türkiye saati +3.

| Workflow | Cron (UTC) | Türkiye saati | Çalıştırdığı script | Yaptığı iş |
|---|---|---|---|---|
| `agent-triage.yml` | `0 */4 * * *` | her 4 saatte bir | `esc_scraper.py --sync` + `validate_submissions.py` | Önce portalda kapanan ya da faaliyeti biten ESC ilanlarını reddeder/yayından kaldırır ve yayındakilerin başvuru linkini doğrudan hedefe (kurumun formu ya da ilanın Apply butonu) çeker; sonra bekleyen submission'ları doğrular, uygun olanları yayına alır. 12:00 UTC koşusu insana bırakılmış kayıtları da yeniden denetler |
| `audit-opportunities.yml` | `0 3 * * *` | her gün 06:00 | `scripts/audit_opportunities.py` | Aktif fırsatların bağlantılarını yoklar, ölmüş olanları pasifleştirir |
| `opportunity-discovery.yml` | `20 3 * * 1` | Pazartesi 06:20 | `nasilgitmis_scraper.py` + `daad_scraper.py` + `salto_scraper.py` + `esc_scraper.py` | Kaynak siteleri tarar, yeni fırsatları `submissions`'a pending olarak yazar; her kaynak bağımsız çalışır |
| `direct-application-links.yml` | `40 4 * * 0` | Pazar 07:40 | `backfill_apply_links.py` | Bilgi sayfası kayıtlarının gerçek başvuru bağlantısını bulup doldurur |

Keşif haftalık: kaynaklar günlük yenilenmediği için daha sık çalıştırmak aynı
URL'leri tekrar tekrar eliyor, yeni kayıt getirmiyordu. Her kaynak bağımsız
çalışır; biri çökerse diğerleri yine taranır ve koşu sonunda kırmızıya döner.
Bir kaynağa geçici olarak erişilemezse (ör. DAAD güvenlik duvarının 403'ü)
koşu düşmez, özetinde `::warning::` görünür.

Not: `schedule` olayında `workflow_dispatch` girdileri boş gelir, dolayısıyla
elle çalıştırmadaki varsayılanlar zamanlanmış koşuya uygulanmaz — script'lerin
kendi varsayılanları geçerlidir.

---

## Veritabanı

PostgreSQL şeması Supabase üzerinde barınır. Migration'lar `docs/sql/` altında numaralı SQL dosyaları olarak tutulur ve idempotenttir (tekrar çalıştırılabilir).

| Migration | İçerik |
|---|---|
| `004_language_and_filter_options.sql` | Dil ve filtre seçenekleri |
| `005_smart_language_filter.sql` | Akıllı dil filtresi |
| `006_submissions_v2.sql` | Topluluk katkısı: `submissions` tablosu, `admins`, `approve/reject/request_revision` RPC'leri, RLS, IP rate-limit |
| `007_opportunity_url_health.sql` | URL sağlık kontrolü kolonları |
| `090_one_shot_after_006.sql` | 006 sonrası tek seferlik düzeltmeler |
| `091_admin_rpc_grants.sql` | Admin RPC çalıştırma yetkileri |
| `092_approve_submission_funding_default.sql` | `approve_submission` için funding varsayılanı |
| `093_match_filter_is_active.sql` | Eşleştirme filtresine `is_active` koşulu |
| `094_agent_approve_submission.sql` | Service-role otomatik onay RPC'si (admin guard'sız) |
| `095_submission_study_level.sql` | `submissions.study_level` kolonu + `agent_approve_submission` RPC'sinin çıkarılan kademeyi (`coalesce(sub.study_level, 'any')`) yayına yansıtması |
| `096_reject_reason_required.sql` | İnsan admin reddinde boş/null gerekçeyi DB katmanında engeller |
| `097_submission_review_memory.sql` | Kullanıcı/agent kuyrukları, kalıcı karar geçmişi, red hafızası ve tek kullanımlık revize bağlantıları |
| `098_remove_manual_improvement_queue.sql` | Ayrı script/PR öneri kuyruğunu kaldırır; hafıza doğrudan agent kararında kullanılır |
| `099_strict_agent_approval_gate.sql` | Eksik/kanıtsız agent kaydının yayına çıkmasını Python ve DB katmanında engeller |
| `100_submission_source_url.sql` | Kanıtın alındığı `source_url` ile doğrudan başvuru/resmî hedef olan `url` alanını ayırır |
| `105_agent_two_pass_evidence_gate.sql` | Agent otomatik onayında iki olumlu denetim ve iki tur birebir sayfa kanıtını DB katmanında zorunlu kılar |
| `106_agent_accuracy_evaluation.sql` | 30–50 kayıtlık kör insan etiketli agent doğruluk testi, metrikler ve admin RPC'leri |
| `107_secure_submission_route.sql` | Aynı-IP paralel istek yarışını kilitler ve rate limit'i atlayan doğrudan anon INSERT yolunu kapatır |
| `108_agent_revision_flow.sql` | İnsan gönderisindeki admin revize notunu agenta yollar; agent yalnız boş alanları kanıtla doldurup insan onayına döndürür |
| `109`–`112` | Uyruk/bölüm/kademe/yaş filtrelerini kanıtlı veriye taşır; sahte yaş varsayılanını kaldırır |
| `114_direct_application_routes.sql` | Kaynak, resmî koşul sayfası ve doğrulanmış başvuru aksiyonunu ayırır; doğrulanmamış yeni kaydı yayından engeller |

Migration'lar `npm run db:0XX` script'leriyle bağlı Supabase projesine uygulanır (bkz. `package.json`).

Ana tablolar:
- **`opportunities`** — yayındaki fırsatlar; web uygulamasının gösterdiği veri.
- **`submissions`** — inceleme bekleyen öneriler (`status`: pending / approved / needs_revision / rejected).
- **`submission_review_events`** — insan, agent ve revize kararlarının değiştirilemez geçmişi.
- **`agent_memories`** — insan redlerinden kaynak+kategori+neden bazında öğrenilen karar hafızası (1 örnek, 3 uyarı, 5 güçlü); agent bunu sonraki kararında doğrudan kullanır.
- **`agent_evaluation_batches/cases`** — üretim kayıtlarını değiştirmeyen kör doğruluk testleri ve insan etiketleri.
- **`categories`** — fırsat kategorileri (burs, staj, gönüllülük, ...).
- **`admins`** — panel erişimi olan kullanıcılar.
- **`documents`** — fırsata bağlı başvuru belgeleri.

---

## GEO & SEO Çalışmaları

Proje, **GEO (Generative Engine Optimization)** — web sitelerinin ChatGPT, Claude, Gemini gibi yapay zeka sistemleri tarafından daha iyi anlaşılması ve önerilmesi — üzerine bir tez çalışmasının pratik uygulama ayağıdır.

### Yapılan teknik optimizasyonlar

| Optimizasyon | Açıklama |
|---|---|
| `src/app/llms.txt/route.ts` | Yapay zekalara site tanıtımı ve açık fırsatların güncel listesi |
| `src/app/firsat/[slug]`, `src/app/firsatlar/[konu]` | Her fırsata ve konuya ayrı, saatte bir yenilenen sayfa |
| `src/app/robots.ts` | GPTBot, ClaudeBot gibi AI tarayıcılara erişim izni |
| Schema.org JSON-LD | İçeriğin yapılandırılmış (WebApplication) okunması |
| OpenGraph / Twitter Card | Sosyal medya paylaşım önizlemeleri |
| `sitemap.xml` | Otomatik site haritası üretimi |
| Google Search Console | İndeksleme kaydı ve doğrulaması |
| Keywords & Canonical URL | Temel SEO meta etiketleri |

### Legitimizasyon çalışmaları
- LinkedIn paylaşımı · ProductHunt lansmanı · GitHub açık kaynak katkısı

---

## Yol Haritası

### ✅ Tamamlananlar

- Next.js tabanlı web platformu ve kişiselleştirilmiş eşleştirme (kademeli fallback)
- Supabase şeması: `opportunities`, `submissions`, `categories`, `admins`, `documents`
- RPC + RLS tabanlı güvenlik modeli
- Topluluk katkısı sistemi: submission formu, admin paneli, onay/red RPC'leri
- GEO & SEO optimizasyonları (`llms.txt`, JSON-LD, sitemap, robots.txt)
- Otonom fırsat keşif ajanı (`site_bulucu.py` + `say_firsatlari.py`)
- Site-spesifik scraper'lar (`nasilgitmis_scraper.py`, `idealist_scraper.py`)
- Genel amaçlı URL scraper'ı (`agent_reach_url_scraper.py`, Scrapling)
- Link sağlığı otomasyonu (`link_audit_runner.py`, `fix_broken_links.py`)
- Fail-closed `agent_approve_submission` RPC'si; migration 099'un bağlı Supabase projesinde doğrulanması
- Kaynak kanıt sayfası ile doğrudan başvuru hedefinin ayrılması (migration 100)
- İki katmanlı doğrulama ajanı + kararlı onay/red mantığı (`validate_submissions.py`); NVIDIA NIM canlı API doğrulaması
- `nasilgitmis_scraper.py` ile toplanan pending submission'ların doğrulama hattından geçirilmesi
- Scraping + doğrulama hattının GitHub Actions cron'larıyla zamanlanması (triage, link denetimi, keşif, başvuru bağlantısı)

### 🗺️ Planlananlar

- Scraper hata sayaçlarının ayrıştırılması (süresi geçmiş / ulaşılamadı / gerçek hata)
- Kaynak site havuzunun genişletilmesi
- Tez için GEO/SEO etki ölçümlerinin raporlanması

---

## Kurulum

### Web Uygulaması

```bash
git clone https://github.com/Sameth1/firsatesitligi.git
cd firsatesitligi
npm install
```

`.env.local` dosyası oluştur:

```
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key
SUPABASE_SERVICE_ROLE_KEY=eyJ...        # sunucu tarafı — NEXT_PUBLIC_ ÖNEKİ YOK
```

> **`SUPABASE_SERVICE_ROLE_KEY` neden Next tarafında da gerekiyor?**
> `/api/submit-opportunity` route'u öneri formunu rate-limit'liyor. Rate limit
> ancak istemcinin IP'si bilinirse çalışır ve IP'yi yalnız sunucu güvenilir
> biçimde okuyabilir (tarayıcı kendi IP'sini bilmez, bildirse de yalan
> söyleyebilir). Route IP'yi okuyup `submit_human_opportunity` RPC'sine
> veriyor; RPC'nin EXECUTE yetkisi yalnız `service_role`'da olduğu için route
> atlanarak sahte IP ile limit aşılamıyor.
>
> Anahtar **kesinlikle** `NEXT_PUBLIC_` öneki almamalı — aksi hâlde tarayıcı
> bundle'ına gömülür ve RLS'i bypass eden anahtar herkese açılır.
>
> Dağıtımda (Vercel): Project → Settings → Environment Variables → **Production**
> kapsamına ekle, sonra yeniden dağıt. Preview için canlı service-role anahtarını
> paylaşma; ayrı bir test Supabase projesi kullan. Anahtar tanımlı değilse route
> sessizce başarısız olmaz; 503 ve açık bir hata mesajı döner.

```bash
npm run dev
```

### Otomasyon Scriptleri (Python)

```bash
pip install -r requirements.txt
pip install groq ddgs
```

`agent_reach_url_scraper.py` ve `daad_scraper.py` ayrıca Scrapling istiyor
(DAAD engellerse gerçek tarayıcı parmak iziyle yeniden dener). Tarayıcı
indirdiği için ağır; yalnız bu script'leri çalıştıracaksan kur:

```bash
pip install "scrapling[fetchers]==0.4.8" && scrapling install
```

Kök dizinde `.env` dosyası oluştur (bu dosya `.gitignore`'dadır — gizli kalır):

```
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_SERVICE_ROLE_KEY=eyJ...        # RLS'i bypass eder, gizli tut
NVIDIA_API_KEY=nvapi-...                # validate_submissions.py için (build.nvidia.com, ücretsiz)
LLM_REASONING_EFFORT=none              # sınıflandırmada uzun thinking'i kapatır
LLM_TIMEOUT=90                         # geçici NVIDIA yavaşlıkları için saniye
GROQ_API_KEY=gsk_...                    # site_bulucu.py için
```

Örnek çalıştırma:

```bash
# Yeni fırsat siteleri keşfet
python site_bulucu.py --rounds 5
python say_firsatlari.py

# nasilgitmis.com'dan fırsatları submissions'a çek
python nasilgitmis_scraper.py

# Bekleyen submission'ları doğrula (DB'ye yazmadan önizleme)
python validate_submissions.py --dry-run
python validate_submissions.py --limit 10     # ilk 10 kaydı işle
python validate_submissions.py --recheck --dry-run --limit 10
# Daha önce [ajan] notu alan pending kayıtları yeniden değerlendir

# İnsan adminlerin red nedenlerini kaynak/neden bazında raporla (veri değiştirmez)
python validate_submissions.py --feedback-report

# Eski serbest metin redlerinden yalnızca anlamı kesin olanları hafızaya al
python validate_submissions.py --backfill-rejection-memory --dry-run
python validate_submissions.py --backfill-rejection-memory

# Eski gerçek agent onaylarını yeni sıkı kapıya göre raporla (veri değiştirmez)
python validate_submissions.py --reaudit-agent-approvals --output agent-reaudit.json

# İnceleme/hafıza/revize şemasını bir kez uygula
npm run db:097

# Eksik/kanıtsız agent kaydını DB katmanında da engelle
npm run db:099

# Kaynak kanıt sayfası ile doğrudan başvuru hedefini ayır
npm run db:100

# İki turlu agent kanıt kapısı
npm run db:105

# Kör doğruluk testi şeması ve 40 kayıtlık test kümesi
npm run db:106
python validate_submissions.py --create-eval-batch --limit 40

# Yalnız production route'u 201/400 ile doğrulandıktan sonra uygula
npm run db:107

# Admin → agent → admin revize durum makinesi
npm run db:108
```

> ⚠️ `SUPABASE_SERVICE_ROLE_KEY` ve `NVIDIA_API_KEY`/`GROQ_API_KEY` hassas anahtarlardır. `.env` dosyası asla commit'lenmemelidir.

---

## Katkı

PR ve issue'lar hoş karşılanır. Yeni fırsat eklemek için canlı sitedeki "fırsat öner" formunu ya da GitHub Issues'u kullanabilirsiniz.

---

## Lisans

MIT

---

*Bu proje bir lisans tezi kapsamında geliştirilmektedir. GEO (Generative Engine Optimization) ve SEO uygulamalarının pratik örneği olarak akademik literatüre katkı sağlamayı hedeflemektedir.*
