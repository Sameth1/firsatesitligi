# Duet için: uygulamanın durumu ve kalan işler

Son güncelleme: 22 Aralık 2026. Teknik ayrıntı: [GUNCEL_PROJE_DURUMU.md](GUNCEL_PROJE_DURUMU.md).

## Şu anki durum

| Parça | Durum |
|---|---|
| [Canlı site](https://firsatesitligi.vercel.app) ve arama | Çalışıyor. 50 aktif fırsat yeni veritabanından geliyor |
| [Sağlık kontrolü](https://firsatesitligi.vercel.app/api/health) | `{"database":"ok"}` |
| Supabase projesi | `firsatesitligi` (`xhwwfkosopijlkssqirp`), Frankfurt, ücretsiz plan |
| "Fırsat Öner" ve e-posta kaydı | **Çalışmaz:** Vercel'de yeni projenin gizli anahtarı yok |
| Otomatik taramalar (GitHub Actions) | **Çalışmaz:** GitHub'da yeni projenin adresi ve anahtarı yok |
| Admin paneli | **Girilemez:** yeni projede kullanıcı ve admin kaydı yok |

Eski Supabase projesine erişilemiyor. Oradaki kayıtlar, öneriler ve aboneler taşınmadı.

## Görev 1 — Anahtarları gir

Hesaplara giriş yapılmış bir tarayıcı gerekir.

1. [Supabase anahtar sayfasını](https://supabase.com/dashboard/project/xhwwfkosopijlkssqirp/settings/api-keys) aç, legacy `service_role` anahtarını kopyala. Proje adının `firsatesitligi` olduğunu kontrol et.
2. [Vercel ortam değişkenlerinde](https://vercel.com/sameth1s-projects/firsatesitligi/settings/environment-variables) yalnız `SUPABASE_SERVICE_ROLE_KEY` değerini bununla değiştir. Kapsam Production, tür Sensitive kalsın.
3. [GitHub Actions secret'larını](https://github.com/Sameth1/firsatesitligi/settings/secrets/actions) güncelle, yoksa ekle:

| Secret | Değer |
|---|---|
| `SUPABASE_SERVICE_ROLE_KEY` | 1. adımdaki anahtar |
| `SUPABASE_URL` | `https://xhwwfkosopijlkssqirp.supabase.co` |
| `NVIDIA_API_KEY` | Yalnız var mı diye bak. Yoksa Samet'e bildir; `agent-triage` bunu ister |

## Görev 2 — Admin girişini hazırla

[Supabase Auth → URL Configuration](https://supabase.com/dashboard/project/xhwwfkosopijlkssqirp/auth/url-configuration) sayfasında:

- Site URL: `https://firsatesitligi.vercel.app`
- Redirect URLs: `https://firsatesitligi.vercel.app/auth/callback**`

Admin kullanıcısını ve `admins` tablosundaki satırı Claude Code ekler; hangi e-postanın kullanılacağını Samet söyler. E-postayı bu repoya yazma.

## Kurallar

- Repo herkese açık. Anahtarı repoya, sohbete, issue'ya veya ekran görüntüsüne koyma.
- Yalnız yukarıda adı geçen değerleri değiştir. Diğer Supabase projelerine dokunma.
- Anahtar üretme, döndürme veya silme.
- Giriş, şifre ya da doğrulama kodu istenirse dur, Samet'e sor.

## Bitince

Samet'e hangi değerleri güncellediğini yaz, değerlerin kendisini yazma. Samet Claude Code oturumuna "girdim" der. Claude Code şunları yapar:

1. Siteyi yeniden yayınlar; Vercel'deki yeni değer ancak o zaman geçerli olur.
2. "Fırsat Öner" ve e-posta formunu canlıda dener.
3. Kapalı GitHub görevlerini açar: `agent-triage`, `audit-opportunities`, `direct-application-links`. `opportunity-discovery` zaten açık. İlk çalışmalarını izler.
4. Admin kaydını ekler ve girişi dener.
