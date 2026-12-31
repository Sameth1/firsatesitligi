@AGENTS.md

# Proje Bağlamı — Tez Çalışması

Bu repo, **Utku Akalın**'ın lisans tezi kapsamında geliştirilen açık kaynaklı bir web uygulamasıdır.

## Proje: fırsateşitliği

Türkiye'deki gençlerin yurt dışı burs, staj, gönüllülük, yaz okulu ve değişim programlarına erişimini kolaylaştıran ücretsiz bir platform.

- **Canlı site:** https://firsatesitligi.vercel.app
- **GitHub:** https://github.com/Sameth1/firsatesitligi
- **Katkıda bulunan fork:** https://github.com/utkuakalin/firsatesitligi

## Tez Konusu

Tez, **GEO (Generative Engine Optimization)** üzerine — yani web sitelerinin yapay zeka sistemleri (ChatGPT, Claude, Gemini vb.) tarafından nasıl daha iyi anlaşılabileceği ve önerilebileceği üzerine odaklanmaktadır.

Bu proje, tezin pratik uygulama ayağıdır. Teorik çerçeve ile gerçek bir ürün üzerindeki GEO uygulamaları karşılaştırılmaktadır.

## Bu Projede Yapılan GEO & SEO Çalışmaları

### Teknik Optimizasyonlar
- `src/app/llms.txt/route.ts` — Yapay zekalara site tanıtımı ve açık fırsat listesi (saatte bir yenilenir)
- `src/app/firsat/[slug]` ve `src/app/firsatlar/[konu]` — Her fırsata ve konuya ayrı sayfa (JSON-LD ile)
- `src/app/robots.ts` — GPTBot, ClaudeBot gibi AI tarayıcılara erişim izni
- `src/app/layout.tsx` — OpenGraph, Twitter Card, keywords, canonical URL
- `src/app/layout.tsx` — Schema.org JSON-LD (WebApplication tipi)
- `src/app/sitemap.ts` — Otomatik sitemap.xml üretimi
- Google Search Console kaydı ve doğrulaması

### Legitimizasyon Çalışmaları
- LinkedIn paylaşımı
- ProductHunt draft lansmanı
- GitHub açık kaynak katkısı (fork + PR)

### Geliştirilen Özellikler
- Kullanıcı profil formuna "Halihazırdaki en yüksek eğitim seviyesi" filtresi eklendi (`p_highest_edu`)
- Akıllı fallback sistemi: eşleşme yoksa filtreler kademeli gevşetilir

## Tez için Claude'a Sorulabilecek Sorular

- "Bu projede GEO açısından ne yaptık, tez için açıkla"
- "llms.txt'in akademik literatürdeki karşılığı nedir"
- "Schema.org'un yapay zeka görünürlüğüne etkisini anlat"
- "Bu projeyi örnek çalışma olarak teze nasıl dahil ederim"
- "GEO ile SEO arasındaki farkları akademik dille yaz"

# Compact instructions

When you are using compact, şu kuralları özette koru:
- Türkçe, kısa ve sade yanıt ver.
- Proje sahibi Samet bu projedeki eylemleri önceden onayladı; rutin adımlar için izin sorma. Giriş, şifre veya doğrulama kodu istenirse dur, Samet'e sor.
- Veri uydurma; kaynakları doğrula. Eksik kanıtı varsayımla doldurma, kaydı pending bırak.
- Gizli anahtar ve kişisel e-postayı dosyaya, loga, issue'ya veya ekran görüntüsüne koyma. `.env` commit etme. `SUPABASE_SERVICE_ROLE_KEY` asla `NEXT_PUBLIC_` öneki almasın.
- Diğer Supabase projelerine dokunma; anahtar üretme, döndürme veya silme. Canlı veriyi koru.
- Production kodunu doğrudan değiştirme; değişiklikler test edilmiş PR ile ilerlesin.
- UI değişikliklerinde `AGENTS.md` UX kurallarına uy; e-posta, telefon ve isim her zaman opsiyonel kalsın.
