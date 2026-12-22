-- ============================================================
-- 130 · 22 Aralık 2026 kayıt yenilemesi: 50 yeni kayıt, süresi dolanlar kapalı
-- Önkoşul: 114, 117, 122, 128, 129
-- HENÜZ UYGULANMADI: yazıldığı gün proje kapalıydı (alan adı çözülmüyordu).
-- ============================================================
-- Çalıştırma:  npm run db:130   (ya da Dashboard → SQL Editor)
--
-- Kayıtların hepsi 22 Aralık 2026'da resmî sayfasından kontrol edildi. Geç
-- uygulanırsa son tarihi geçmiş olanlar eklenmez.
--
-- DAAD kayıtlarına bilerek DOKUNULMADI: DAAD siteleri 17 Aralık'taki siber
-- saldırı yüzünden kapalı ve 10 Ocak'tan önceki son tarihler uzatılacak.
-- Bağlantıların bozuk görünmesi programların kapandığını göstermez.
--
-- IDEMPOTENT: evet (aynı adres zaten kayıtlıysa eklenmez).
-- ============================================================

begin;

-- ── 1. Kapanan / süresi dolan kayıtlar ────────────────────────────────────
-- ESC portalında son tarihi geçenler ve biten faaliyet.
update public.opportunities
set is_active = false
where is_active
  and coalesce(details_url, '') || ' ' || coalesce(official_url, '')
      ~ '/solidarity/opportunity/(55107|55189|54453|54454|49024)(_|[^0-9]|$)';

-- Resmî sayfasına göre bu dönem başvuru almayanlar:
--   ETH Excellence      30 Kasım'da kapandı
--   Open Society        yüksek lisans programı sayfası kaldırılmış
--   İsveç Enstitüsü     uygun ülkeler listesinde Türkiye yok
--   Schuman             Mart 2027 dönemi 31 Ekim'de kapandı; sıradaki Mayıs'ta
-- Aşağıda güncel hâliyle yeniden eklenenler:
--   Stipendium Hungaricum (tarih 16 değil 15 Ocak), Holland → NL Scholarship
update public.opportunities
set is_active = false
where is_active
  and submitted_by_nickname is distinct from 'site-kontrol'
  and (title ilike '%ETH%Excellence%'
    or title ilike '%Open Society%'
    or title ilike '%İsveç Enstitüsü%'
    or title ilike '%Swedish Institute%'
    or title ilike '%Schuman%'
    or title ilike '%Stipendium Hungaricum%'
    or title ilike '%Holland Scholarship%');

-- ── 2. Doğrulanamayanlar yayında kalır, admin kuyruğuna düşer ─────────────
update public.opportunities
set review_flag = 'tarih_belirsiz',
    review_note = '22 Aralık 2026: resmî sayfa açılmadı ya da 2027 tarihi henüz yayımlanmadı. Son tarihi elle doğrula.',
    review_flagged_at = now()
where is_active
  and review_flag is null
  and (title ilike '%MEXT%' or title ilike '%GKS%');

-- ── 3. Yeni kayıtlar ──────────────────────────────────────────────────────
create temp table yeni_kayitlar (
  id uuid, title text, category_slug text, host_countries text[],
  summary_tr text, eligibility_notes_tr text, official_url text, details_url text,
  deadline date, deadline_notes text, expires_on date,
  study_level text[], target_fields text[], required_languages text[],
  language_requirement text, age_min integer, age_max integer,
  funding_type text, funding_notes text, eligible_citizenships text[],
  application_route_status text, application_method text
) on commit drop;

-- <kayitlar> (scripts/render_verified_sql.py üretir; elle düzenleme)
insert into yeni_kayitlar
select * from jsonb_populate_recordset(null::yeni_kayitlar, $kayit$[
 {
  "id": "01b5cf91-6a1b-5038-afdb-39d1eec71f5e",
  "title": "Stipendium Hungaricum 2027/28 — Macaristan",
  "category_slug": "scholarship",
  "host_countries": [
   "HU"
  ],
  "summary_tr": "Macaristan devletinin lisans, yüksek lisans ve doktora bursu. Öğrenim ücretsiz; aylık burs, barınma katkısı ve sağlık sigortası var.",
  "eligibility_notes_tr": "Türkiye kontenjanı için iki başvuru gerekir: Macaristan’daki çevrim içi sistem ve MEB’in başvuru sayfası (basvuru.meb.gov.tr).",
  "official_url": "https://stipendiumhungaricum.hu/apply/",
  "details_url": "https://stipendiumhungaricum.hu/partners/?partner=turkiye",
  "deadline": "2027-01-15",
  "deadline_notes": "Türkiye saatiyle 17.00’de kapanır.",
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master",
   "phd"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Öğrenim ücreti + aylık burs + barınma katkısı + sağlık sigortası",
  "eligible_citizenships": [
   "TR"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "afa404cb-8afd-5aea-89a9-036f9636c05a",
  "title": "KTH Scholarship — İsveç Kraliyet Teknoloji Enstitüsü",
  "category_slug": "scholarship",
  "host_countries": [
   "SE"
  ],
  "summary_tr": "KTH’de bir veya iki yıllık yüksek lisans programının öğrenim ücretinin tamamını karşılar. Yaşam gideri dahil değildir.",
  "eligibility_notes_tr": "AB dışından, öğrenim ücreti ödeyen adaylar. KTH programını universityadmissions.se’de birinci tercih yapman ve başvuru ücretini ödemen gerekir.",
  "official_url": "https://www.kth.se/en/studies/master/admissions/scholarships/kth-scholarship-1.72827",
  "details_url": "https://www.kth.se/en/studies/master/admissions/scholarships/kth-scholarship-1.72827",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Öğrenim ücretinin tamamı; yaşam gideri yok",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "700c3553-b947-51a6-8e60-488727a76212",
  "title": "Radboud Scholarship Programme — Hollanda",
  "category_slug": "scholarship",
  "host_countries": [
   "NL"
  ],
  "summary_tr": "Radboud Üniversitesi’nde Eylül 2027’de başlayan İngilizce yüksek lisans programları için kısmi burs.",
  "eligibility_notes_tr": "AB/AEA dışı pasaport ve Hollanda dışında alınmış lisans derecesi gerekir. Bursu OSIRIS’teki program başvurusu sırasında işaretlersin; iki referans mektubu ve CV istenir.",
  "official_url": "https://www.ru.nl/en/education/scholarships/radboud-scholarship-programme",
  "details_url": "https://www.ru.nl/en/education/scholarships/radboud-scholarship-programme",
  "deadline": "2027-01-31",
  "deadline_notes": "Eksik belgeler 14 Şubat 2027’ye kadar tamamlanmalı.",
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Kısmi burs",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "36656426-8043-5af9-87f0-7d5a41bad67a",
  "title": "University of Twente Scholarship — Hollanda",
  "category_slug": "scholarship",
  "host_countries": [
   "NL"
  ],
  "summary_tr": "Twente Üniversitesi’nde yüksek lisans yapacak başarılı öğrencilere 3.000–22.000 € arası burs.",
  "eligibility_notes_tr": "AB/AEA dışındaki adaylara açık; Türkiye uygun ülkeler arasında. Önce programa kabul almak gerekir.",
  "official_url": "https://www.utwente.nl/en/education/scholarship-finder/university-of-twente-scholarship/",
  "details_url": "https://www.utwente.nl/en/education/scholarship-finder/university-of-twente-scholarship/",
  "deadline": "2027-04-01",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "3.000–22.000 €",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "aec07ae7-0f0e-53b8-aedf-e9564b381aac",
  "title": "NL Scholarship — Hollanda",
  "category_slug": "scholarship",
  "host_countries": [
   "NL"
  ],
  "summary_tr": "Eski adıyla Holland Scholarship. Katılan Hollanda üniversitelerinde lisans veya yüksek lisansa başlayanlara 5.000 €.",
  "eligibility_notes_tr": "AB/AEA dışı vatandaşlar. Başvuru gideceğin üniversiteye yapılır.",
  "official_url": "https://www.studyinnl.org/finances/nl-scholarship",
  "details_url": "https://www.studyinnl.org/finances/nl-scholarship",
  "deadline": null,
  "deadline_notes": "Son tarihi üniversite belirler",
  "expires_on": "2027-02-01",
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Tek seferlik 5.000 €",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "0d50a65a-b65c-5742-8fd1-59d2c3dbe138",
  "title": "Émile Boutmy Bursu (Lisans) — Sciences Po, Fransa",
  "category_slug": "scholarship",
  "host_countries": [
   "FR"
  ],
  "summary_tr": "Sciences Po’da lisans okuyacak AB dışı öğrenciler için öğrenim ücreti indirimi.",
  "eligibility_notes_tr": "Hanesi AB dışında vergi veren, Sciences Po’ya ilk kez başvuran AB dışı adaylar. Burs talebi kabul başvurusuyla birlikte yapılır.",
  "official_url": "https://www.sciencespo.fr/students/en/fees-funding/bursaries-financial-aid/emile-boutmy-scholarship/",
  "details_url": "https://www.sciencespo.fr/students/en/fees-funding/bursaries-financial-aid/emile-boutmy-scholarship/",
  "deadline": "2027-01-13",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "bachelor",
   "high_school"
  ],
  "target_fields": [
   "international_relations",
   "political_science",
   "public_policy",
   "public_administration",
   "law",
   "economics",
   "sociology",
   "history",
   "social_sciences"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Tam muafiyet veya 9.500 € indirim",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "829f3395-8360-5768-8c8e-4d596ac9ad09",
  "title": "Erasmus Mundus: Hukuk ve Ekonomi (EMLE)",
  "category_slug": "scholarship",
  "host_countries": [
   "DE",
   "NL",
   "BE",
   "IT",
   "FR",
   "ES",
   "PL"
  ],
  "summary_tr": "Avrupa’da birden çok üniversitede okunan bir yıllık hukuk ve ekonomi yüksek lisansı. En iyi adaylara aylık en fazla 1.400 € burs verilir.",
  "eligibility_notes_tr": "Hukuk veya ekonomi ağırlıklı lisans derecesi. Bu program Türkiye’yi Avrupa grubunda sayıyor; son tarih ona göre 15 Ocak.",
  "official_url": "https://emle.org/application-2/",
  "details_url": "https://emle.org/application-2/",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "law",
   "economics",
   "business",
   "finance",
   "public_policy"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Aylık en fazla 1.400 € (yılda yaklaşık 15 burs)",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "4bf399c1-b029-50b8-bc70-b3ffd5e952ef",
  "title": "Erasmus Mundus: Güvenlik ve İstihbarat (IMSISS)",
  "category_slug": "scholarship",
  "host_countries": [
   "GB",
   "IE",
   "CZ",
   "IT"
  ],
  "summary_tr": "Glasgow Üniversitesi’nin yürüttüğü iki yıllık güvenlik, istihbarat ve strateji yüksek lisansı.",
  "eligibility_notes_tr": "Lisans mezunları ve son sınıf öğrencileri. Bursa aday olmak için bu tarihe kadar başvurmak gerekir.",
  "official_url": "https://www.securityintelligence-erasmusmundus.eu/apply/",
  "details_url": "https://www.securityintelligence-erasmusmundus.eu/apply/",
  "deadline": "2027-01-07",
  "deadline_notes": "Burslu başvuru Birleşik Krallık saatiyle 13.00’te kapanır.",
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "international_relations",
   "political_science",
   "public_policy",
   "law",
   "cybersecurity",
   "history",
   "sociology",
   "area_studies",
   "peace_conflict_studies"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Erasmus Mundus bursu (sınırlı sayıda)",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "bdbf2101-d366-54c5-ac21-ff8543806746",
  "title": "Erasmus Mundus: Gazetecilik (Mundus Journalism)",
  "category_slug": "scholarship",
  "host_countries": [
   "DK"
  ],
  "summary_tr": "Aarhus’ta başlayan iki yıllık gazetecilik, medya ve küreselleşme yüksek lisansı.",
  "eligibility_notes_tr": "Her ülkeden lisans mezunları. Burs sayısı sınırlı; kabul edilenlerin çoğu ücretli okuyor.",
  "official_url": "https://mundusjournalism.com/",
  "details_url": "https://mundusjournalism.com/",
  "deadline": "2027-01-10",
  "deadline_notes": "Orta Avrupa saatiyle 13.00’te kapanır.",
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "journalism",
   "communication",
   "new_media",
   "political_science",
   "international_relations",
   "cinema",
   "public_relations"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Erasmus Mundus bursu (sınırlı sayıda)",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "22e2dba6-6d8f-50e2-85f8-801aeca24c9c",
  "title": "Erasmus Mundus: Taşkın Risk Yönetimi",
  "category_slug": "scholarship",
  "host_countries": [
   "NL",
   "DE",
   "ES",
   "SI"
  ],
  "summary_tr": "Taşkın ve su afetleri üzerine iki yıllık, çok ülkeli yüksek lisans programı.",
  "eligibility_notes_tr": "İnşaat, çevre, hidroloji ve yakın alanlardan lisans mezunları.",
  "official_url": "https://www.floodriskmaster.org/",
  "details_url": "https://www.floodriskmaster.org/",
  "deadline": "2027-01-03",
  "deadline_notes": "Avrupa dışından başvuru tarihi. Avrupa grubu 7 Şubat; hangi gruba girdiğini programa sor.",
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "civil_engineering",
   "environmental_engineering",
   "geological_engineering",
   "geomatics_engineering",
   "geography",
   "meteorology",
   "environmental_science",
   "climate_studies",
   "disaster_management",
   "urban_planning"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Erasmus Mundus bursu (sınırlı sayıda)",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "b9f22432-18c2-538b-974e-bf4e5003d533",
  "title": "CERN Yaz Öğrenci Programı 2027 — Cenevre",
  "category_slug": "summer_school",
  "host_countries": [
   "CH"
  ],
  "summary_tr": "CERN’de yaz boyunca araştırma projesi, dersler ve atölyeler. Günlük 94 İsviçre frangı, sağlık sigortası ve yol desteği verilir.",
  "eligibility_notes_tr": "Yaza kadar en az 3 yıl (6 dönem) fizik, mühendislik, bilgisayar veya matematik okumuş lisans ve yüksek lisans öğrencileri. Tüm uyruklar başvurabilir.",
  "official_url": "https://jobs.smartrecruiters.com/CERN/744000159603499-cern-summer-student-programme-2027-member-and-non-member-state-",
  "details_url": "https://careers.cern/programmes/summer-studentship/",
  "deadline": "2027-01-21",
  "deadline_notes": "Cenevre saatiyle 23.59",
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "computer_science",
   "software_engineering",
   "artificial_intelligence",
   "cybersecurity",
   "information_systems",
   "robotics",
   "electrical_engineering",
   "mechanical_engineering",
   "mechatronics",
   "industrial_engineering",
   "manufacturing_engineering",
   "civil_engineering",
   "chemical_engineering",
   "materials_engineering",
   "environmental_engineering",
   "energy_engineering",
   "nuclear_engineering",
   "aerospace_engineering",
   "biomedical_engineering",
   "mathematics",
   "statistics",
   "data_science",
   "physics"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Günlük 94 CHF + sigorta + yol desteği",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "b2da509e-ef1c-5899-9874-e558256203a7",
  "title": "CERN openlab Yaz Programı 2027 — Cenevre",
  "category_slug": "summer_school",
  "host_countries": [
   "CH"
  ],
  "summary_tr": "CERN’in bilişim odaklı yaz programı: yapay zekâ, yazılım ve ileri hesaplama projeleri.",
  "eligibility_notes_tr": "En az 3 yıl (6 dönem) bilgisayar, mühendislik veya yakın bir alanda okumuş öğrenciler.",
  "official_url": "https://jobs.smartrecruiters.com/CERN/744000159596524-cern-openlab-summer-student-programme-2027",
  "details_url": "https://jobs.smartrecruiters.com/CERN/744000159596524-cern-openlab-summer-student-programme-2027",
  "deadline": "2027-01-21",
  "deadline_notes": "Cenevre saatiyle 23.59",
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "computer_science",
   "software_engineering",
   "artificial_intelligence",
   "cybersecurity",
   "information_systems",
   "robotics",
   "electrical_engineering",
   "mathematics",
   "statistics",
   "data_science",
   "physics"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Günlük 94 CHF + sigorta",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "543e2bcb-94e7-50d9-b2cc-a718327167c1",
  "title": "DESY Yaz Öğrenci Programı 2027 — Almanya",
  "category_slug": "summer_school",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Hamburg ve Zeuthen’de 20 Temmuz–9 Eylül arasında parçacık ve foton bilimi projelerinde çalışma.",
  "eligibility_notes_tr": "Yaza kadar en az üç yıl fizik, yakın bir doğa bilimi veya bilişim okumuş olmak; program boyunca üniversiteye kayıtlı kalmak gerekir. Projelerin çoğu fizikçiler içindir.",
  "official_url": "https://summerstudents.desy.de/application/",
  "details_url": "https://summerstudents.desy.de/conditions/",
  "deadline": "2027-01-31",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "physics",
   "astronomy",
   "chemistry",
   "mathematics",
   "computer_science",
   "materials_engineering",
   "nanotechnology",
   "data_science"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "stipend",
  "funding_notes": "Ücretli staj sayılıyor; tutar için resmî sayfaya bak",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "a6ec0098-3db9-56cc-9bf8-4bccb960ed84",
  "title": "Amgen Scholars Avrupa 2027 — Yaz Araştırması",
  "category_slug": "summer_school",
  "host_countries": [
   "CH",
   "FR",
   "SE",
   "DE",
   "GB"
  ],
  "summary_tr": "ETH Zürih, Institut Pasteur, Karolinska, LMU Münih veya Cambridge’de yaz boyunca biyobilim araştırması.",
  "eligibility_notes_tr": "Türkiye dahil Bologna sürecindeki bir ülkede okuyan lisans öğrencileri: üç yıllık programda 2., dört yıllıkta 2. veya 3. sınıf. Her kuruma ayrı başvurulur.",
  "official_url": "https://amgenscholars.com/europe-programme/",
  "details_url": "https://amgenscholars.com/europe-programme/",
  "deadline": "2027-02-01",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "bachelor"
  ],
  "target_fields": [
   "biology",
   "molecular_biology",
   "biochemistry",
   "biotechnology",
   "bioengineering",
   "biomedical_engineering",
   "chemistry",
   "medicine",
   "pharmacy",
   "neuroscience",
   "bioinformatics"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Araştırma ve katılım desteği; ayrıntı kuruma göre değişir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "20dade0c-9234-542e-976d-bfacceef6667",
  "title": "KAUST Ziyaretçi Öğrenci Stajı (VSRP) — Suudi Arabistan",
  "category_slug": "internship",
  "host_countries": [
   "SA"
  ],
  "summary_tr": "Kral Abdullah Üniversitesi’nde bir hocayla araştırma stajı. Ayda 1.000 dolar, konaklama ve uçak bileti verilir.",
  "eligibility_notes_tr": "3. sınıf ve üstü lisans ile yüksek lisans öğrencileri; 4 üzerinden en az 3,5 ortalama ve IELTS 6,5 (her bölüm en az 6).",
  "official_url": "https://admissions.kaust.edu.sa/study/internships",
  "details_url": "https://admissions.kaust.edu.sa/study/internships",
  "deadline": null,
  "deadline_notes": "Yıl boyunca başvuru alıyor",
  "expires_on": "2027-06-30",
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "computer_science",
   "software_engineering",
   "artificial_intelligence",
   "cybersecurity",
   "information_systems",
   "robotics",
   "electrical_engineering",
   "mechanical_engineering",
   "mechatronics",
   "industrial_engineering",
   "manufacturing_engineering",
   "civil_engineering",
   "chemical_engineering",
   "materials_engineering",
   "environmental_engineering",
   "energy_engineering",
   "nuclear_engineering",
   "aerospace_engineering",
   "biomedical_engineering",
   "mathematics",
   "statistics",
   "data_science",
   "physics",
   "chemistry",
   "biology",
   "biochemistry",
   "bioengineering",
   "marine_science",
   "geology",
   "environmental_science"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce (IELTS 6,5)",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Aylık 1.000 $ + konaklama + uçak bileti",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "33eb37f5-7a3d-5cbd-b121-a4fc1d51bc1a",
  "title": "Avrupa Komisyonu Blue Book Stajı — Ekim 2027",
  "category_slug": "internship",
  "host_countries": [
   "BE",
   "LU"
  ],
  "summary_tr": "Avrupa Komisyonu’nda 1 Ekim 2027–29 Şubat 2028 arasında ücretli staj.",
  "eligibility_notes_tr": "En az üç yıllık üniversite mezunu olmak gerekir. Aday ülke vatandaşları yalnız belirli birimlere ve sınırlı sayıda alınıyor.",
  "official_url": "https://traineeships.ec.europa.eu/about/calendar-sessions_en",
  "details_url": "https://traineeships.ec.europa.eu/about/calendar-sessions_en",
  "deadline": "2027-03-12",
  "deadline_notes": "Başvurular 15 Şubat 2027’de açılır.",
  "expires_on": null,
  "study_level": [
   "graduate",
   "master",
   "phd"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "stipend",
  "funding_notes": "Aylık staj ücreti",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "dd65cf87-4118-592f-b69c-6e65b0dcdb00",
  "title": "Erasmus+ Öğrenci Değişimi",
  "category_slug": "exchange",
  "host_countries": [
   "AT",
   "BE",
   "BG",
   "HR",
   "CY",
   "CZ",
   "DK",
   "EE",
   "FI",
   "FR",
   "DE",
   "GR",
   "HU",
   "IE",
   "IT",
   "LV",
   "LT",
   "LU",
   "MT",
   "NL",
   "PL",
   "PT",
   "RO",
   "SK",
   "SI",
   "ES",
   "SE",
   "NO",
   "IS",
   "LI",
   "MK",
   "RS"
  ],
  "summary_tr": "Üniversiten üzerinden bir veya iki dönem Avrupa’da okursun; karşı üniversiteye öğrenim ücreti ödemezsin ve aylık hibe alabilirsin.",
  "eligibility_notes_tr": "Erasmus anlaşması olan bir üniversitede kayıtlı öğrenciler. Başvuru kendi üniversitenin Erasmus ofisine yapılır.",
  "official_url": "https://erasmus-plus.ec.europa.eu/opportunities/opportunities-for-individuals/students/studying-abroad",
  "details_url": "https://erasmus-plus.ec.europa.eu/opportunities/opportunities-for-individuals/students/studying-abroad",
  "deadline": null,
  "deadline_notes": "Son tarihi üniversiten belirler",
  "expires_on": "2027-06-30",
  "study_level": [
   "bachelor",
   "master",
   "phd"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Aylık hibe; tutar ülkeye göre değişir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "guided",
  "application_method": null
 },
 {
  "id": "50bf1ff7-659e-50cb-bbc0-690c9c9ff8ab",
  "title": "Solektiv’de sanat ve doğa gönüllülüğü — Avusturya",
  "category_slug": "volunteering",
  "host_countries": [
   "AT"
  ],
  "summary_tr": "St. Pölten’deki Sonnenpark’ta festival, sergi, atölye ve park bakımına destek olursun. Dönem 1 Mar 2027–28 Şub 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/28800_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/28800_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-03-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "a80cad4e-c431-5ac8-a0bc-6ce4463af2d9",
  "title": "Yaşlı bakımevinde gönüllülük — Çekya",
  "category_slug": "volunteering",
  "host_countries": [
   "CZ"
  ],
  "summary_tr": "Vsetín’deki Harmony bakımevinde yaşlılarla vakit geçirir, günlük etkinliklere destek olursun. Dönem 17 Ağu 2027–31 Ağu 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55015_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55015_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-03-31",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "5b80f26e-d7e3-547f-8a12-39a0ac3c2aff",
  "title": "Roman gençlerle gönüllülük — Çekya",
  "category_slug": "volunteering",
  "host_countries": [
   "CZ"
  ],
  "summary_tr": "Vsetín’deki Rubicon merkezinde çocuk ve gençlerin serbest zaman etkinliklerine katılırsın. Dönem 17 Ağu 2027–31 Ağu 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55017_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55017_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-03-31",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "b05c200f-d055-5dce-984d-4a9c97a94e93",
  "title": "STUDIO 7 Tiyatrosu’nda bir yıl — Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Schwerte’de küçük bir tiyatroda üretim ve atölyelere destek olursun. Dönem 1 Kas 2026–31 Eki 2027 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası; sahne sanatlarına ilgi duyan veya bu alanda deneyimi olan gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/53695_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/53695_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-28",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "9468a361-47a7-5987-941b-61e0d6c35544",
  "title": "Münih’te sosyal hizmet gönüllülüğü — Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Çocuklar, yaşlılar ve engelli bireyler için çalışan konut ve bakım projelerine destek olursun. Dönem 1 Eki 2027–30 Eyl 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54871_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54871_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-03-31",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "d1432dc8-81e1-5fda-a99d-00be001ccd1d",
  "title": "Weimar’da kültür kafesinde kısa dönem gönüllülük — Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Other Music Academy’nin topluluk ve sanat projelerinde çalışırsın. Dönem 1 Mar 2027–30 Kas 2027 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası. Kuruluş başvuruyu yapay zekâyla yazmamanı istiyor. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54995_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54995_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-03-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "ee60827e-cdab-55a4-bca4-f00f5e163d57",
  "title": "Tek Dünya Evi’nde uluslararası ilişkiler ve etkinlik — Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Magdeburg’da göç ve uluslararası değişim alanında çalışan AGSA’da etkinliklere destek olursun. Dönem 31 Oca 2027–30 Oca 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası; çok iyi İngilizce, tercihen iyi Almanca. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/37646_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/37646_en",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce; Almanca tercih sebebi",
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "f3ce2691-7ad5-5a19-b6e7-bf346b781a40",
  "title": "Tek Dünya Evi’nde halkla ilişkiler — Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Magdeburg’daki AGSA’nın iletişim ve tasarım işlerine destek olursun. Dönem 1 Şub 2027–31 Oca 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası; B2–C1 Almanca ve İngilizce, grafik tasarıma ilgi. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/21396_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/21396_en",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "de"
  ],
  "language_requirement": "Almanca (B2–C1) ve İngilizce",
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "5ca5f3d5-e762-549b-a143-ff542b6610f4",
  "title": "Sosyokültürel merkezde çocuk ve yaşlılarla çalışma — Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Sprockhövel’de spor, müzik ve yaratıcı atölyelere destek olursun. Tarih: 1 Mar 2027–29 Şub 2028.",
  "eligibility_notes_tr": "18–30 yaş arası; sanat, müzik veya çocuklarla çalışmaya yatkın gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/52628_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/52628_en",
  "deadline": "2027-01-20",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "0616a21a-a7d1-5c57-8cc1-f82fb1f807ae",
  "title": "Signal of Solidarity’de medya gönüllülüğü — Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Witten’de kadınların iş hayatına katılımı ve kültürlerarası uyum için içerik üretirsin. Tarih: 1 Nis 2027–31 Mar 2028.",
  "eligibility_notes_tr": "18–30 yaş arası; sosyal medya, grafik tasarım veya video düzenleme becerisi. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55311_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55311_en",
  "deadline": "2027-01-31",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "fdccf705-5e4e-5826-9ad6-e3451e4a59ca",
  "title": "Gençlerle çevre eğitimi — Macaristan",
  "category_slug": "volunteering",
  "host_countries": [
   "HU"
  ],
  "summary_tr": "Hajdúböszörmény’de doğa koruma ve çevre eğitimi programlarında çalışırsın. İki kişi alınacak. Tarih: 20 Nis 2027–20 Eki 2027.",
  "eligibility_notes_tr": "18–30 yaş arası; doğa korumayla eğitimi veya ilgisi olan gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55260_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55260_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-03-31",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "a1a38594-83e6-5e9f-9171-48f5433c42a0",
  "title": "Youth Boost gençlik merkezi — Litvanya",
  "category_slug": "volunteering",
  "host_countries": [
   "LT"
  ],
  "summary_tr": "Vilnius’ta 12–28 yaş arası gençlerle grup etkinlikleri yaparsın. Tarih: 2 Ağu 2027–23 Tem 2028.",
  "eligibility_notes_tr": "18–30 yaş arası; deneyim veya çok iyi İngilizce şart değil. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/49168_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/49168_en",
  "deadline": "2027-03-31",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "7aa4b161-e5cb-53d8-bc21-8a065da64804",
  "title": "Gündüz merkezinde yaşlılarla 7 ay — Letonya",
  "category_slug": "volunteering",
  "host_countries": [
   "LV"
  ],
  "summary_tr": "Rūjiena’da yaşlıların günlük etkinliklerine destek olursun. Tarih: 1 Mar 2027–30 Eyl 2027.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/45716_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/45716_en",
  "deadline": "2027-01-30",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "294ec84d-0537-50c3-8218-d81051eb3954",
  "title": "Gençlik merkezinde 8 ay — Letonya",
  "category_slug": "volunteering",
  "host_countries": [
   "LV"
  ],
  "summary_tr": "Rūjiena’da 11–16 yaş arası gençlerle oyun, atölye ve dil etkinlikleri yaparsın. Tarih: 1 Mar 2027–30 Eki 2027.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/45715_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/45715_en",
  "deadline": "2027-01-31",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "fcb22aca-98cb-5963-ae34-deed8dbf2ee0",
  "title": "Ēvele’de mekân yenileme ekibi — Letonya",
  "category_slug": "volunteering",
  "host_countries": [
   "LV"
  ],
  "summary_tr": "Bir ekiple iç mekânları boyar, bahçe ve dış alanları düzenlersin. Tarih: 5 Nis 2027–25 Nis 2027.",
  "eligibility_notes_tr": "18–30 yaş arası; fiziksel işi ve takım çalışmasını seven gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/49794_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/49794_en",
  "deadline": "2027-01-31",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "35244276-e8b3-5c05-a9a2-eb71d3278385",
  "title": "Bridges of Change: Wrocław’da gönüllülük — Polonya",
  "category_slug": "volunteering",
  "host_countries": [
   "PL"
  ],
  "summary_tr": "Çocuklarla yaratıcı etkinlikler yürütür, yerel kuruluşlara destek olursun. Dönem 1 Eyl 2025–31 Ağu 2027 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/49316_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/49316_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-28",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "5ead3b7b-dec1-5289-aee3-fb47341c9d51",
  "title": "Kültürler Mozaiği: Poznań’da kısa dönem — Polonya",
  "category_slug": "volunteering",
  "host_countries": [
   "PL"
  ],
  "summary_tr": "Altı gönüllüyle birlikte liselilere kendi kültürünü tanıtan atölyeler hazırlarsın. Dönem 8 Şub 2027–27 Şub 2027 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55447_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55447_en",
  "deadline": "2027-01-24",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "f13d85b9-a4f1-5e79-9aac-b7f5e5f82cbb",
  "title": "Madeira’da sürdürülebilirlik gönüllülüğü — Portekiz",
  "category_slug": "volunteering",
  "host_countries": [
   "PT"
  ],
  "summary_tr": "Associação Ramifica’da çevre, yaratıcılık ve topluluk projelerine katılırsın. Dönem 22 Oca 2027–21 Oca 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55536_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55536_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-28",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "fd1b8554-c326-5250-a678-3ecddaf53ec7",
  "title": "Jurassic sahilinde paleontoloji gönüllülüğü — Portekiz",
  "category_slug": "volunteering",
  "host_countries": [
   "PT"
  ],
  "summary_tr": "Torres Vedras’ta arazi belgeleme, koleksiyon ve laboratuvar işlerine destek olursun. Dört yerin ikisi Türkiye’de yaşayanlara ayrıldı. Tarih: 6 Eyl 2027–25 Eyl 2027.",
  "eligibility_notes_tr": "18–30 yaş arası, Türkiye’de yaşayanlar. Jeoloji eğitimi şart değil. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55648_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55648_en",
  "deadline": "2027-06-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "95156817-eee8-53c8-a2bc-887d53d2a94e",
  "title": "Baia Mare’de sürdürülebilir topluluklar — Romanya",
  "category_slug": "volunteering",
  "host_countries": [
   "RO"
  ],
  "summary_tr": "Kırsalda çocuklar ve yerel halkla eğitim etkinlikleri yaparsın. Dönem 1 Kas 2026–31 Ağu 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası; günlük konuşma düzeyinde İngilizce. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54718_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54718_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-28",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce (konuşma düzeyi)",
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "84fbfee3-ebc2-5c54-b010-4bde1a1b18d2",
  "title": "The Green Habit çevre projesi — Romanya",
  "category_slug": "volunteering",
  "host_countries": [
   "RO"
  ],
  "summary_tr": "Târgu Secuiesc’te çevre etkinlikleri düzenlersin; kendi fikirlerini de önerebilirsin. Dönem 19 Ara 2025–30 Eyl 2027 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası; bir yabancı dilde konuşma düzeyi. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/41352_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/41352_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-28",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "4f88c44c-5082-58f1-aebc-9081e4d1149d",
  "title": "Cyber Speak: köyde İngilizce ve dijital beceri — Romanya",
  "category_slug": "volunteering",
  "host_countries": [
   "RO"
  ],
  "summary_tr": "Argeș’in kuzeyindeki kırsal gençlere İngilizce ve dijital beceri dersleri hazırlarsın. Tarih: 1 Şub 2027–29 Mar 2027.",
  "eligibility_notes_tr": "18–29 yaş arası; orta–iyi İngilizce. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55524_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55524_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-01-20",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce (orta–iyi)",
  "age_min": 18,
  "age_max": 29,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "cd7c832f-8fb7-58a7-9f17-061fe7ba56b2",
  "title": "Gençler için film ve medya eğitimi — Slovenya",
  "category_slug": "volunteering",
  "host_countries": [
   "SI"
  ],
  "summary_tr": "Krško’da ayda en az iki kısa video çeker, medya atölyelerine destek olursun. Dönem 20 Şub 2027–19 Şub 2028 arasında esnek.",
  "eligibility_notes_tr": "18–30 yaş arası; film ve medyaya ilgi duyan, girişken gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/28570_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/28570_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-28",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "655791fe-73d2-59a8-8e15-2e9f4537b9bb",
  "title": "Eco-Revive Maamoura ekip gönüllülüğü — Tunus",
  "category_slug": "volunteering",
  "host_countries": [
   "TN"
  ],
  "summary_tr": "12 kişilik uluslararası ekiple terk edilmiş bir alanı sanat ve çevre çalışmasıyla topluluk alanına çevirirsin. Tarih: 15 Mar 2027–5 Nis 2027.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55632_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55632_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-15",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "bc814f47-0e43-5369-9dea-f0e7a40d402f",
  "title": "Grantings & Greetings: Erasmus+ proje yazma eğitimi — İspanya",
  "category_slug": "youth_project",
  "host_countries": [
   "ES"
  ],
  "summary_tr": "Almuñécar’da 24 Şubat–2 Mart 2027. Ortak bulup yeni Erasmus+ projesi tasarlarsın. 15 kişi alınacak.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce. Her kuruluştan en fazla bir kişi.",
  "official_url": "https://forms.gle/o27gqD8SBRtFaCsp7",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/grantings-greetings-capacity-building-training-course-for-youth-workers.15660/",
  "deadline": "2027-01-08",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Katılım ücretsiz; konaklama ve yemek karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "6e3e8145-0723-5c97-9e89-9730088528b8",
  "title": "YouSport çalışma ziyareti — İrlanda",
  "category_slug": "youth_project",
  "host_countries": [
   "IE"
  ],
  "summary_tr": "Sporu gençleri topluma katmak için kullanan projeleri yerinde görürsün.",
  "eligibility_notes_tr": "Gençlik çalışanları, spor antrenörleri ve spor geliştirme uzmanları. Çalışma dili İngilizce.",
  "official_url": "https://tcanetplatform.com/form/application-form-for-yousport-st?source_entity_type=group&source_entity_id=1223",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/yousport-study-visit.15629/",
  "deadline": "2027-01-08",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Konaklama ve yemek ev sahibi ajanstan; katılım ücreti ve yol desteği için Türkiye Ulusal Ajansı’na sor",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "4086c2ad-d901-5aa7-953d-a73e05378ae4",
  "title": "Path to Success: kariyer rehberliği eğitimi — Romanya",
  "category_slug": "youth_project",
  "host_countries": [
   "RO"
  ],
  "summary_tr": "Gençlere kariyer yolu çizmede kullanılacak yöntemler ve yapay zekâ dahil dijital araçlar.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://www.salto-youth.net/tools/european-training-calendar/training/path-to-success.15583/",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/path-to-success.15583/",
  "deadline": "2027-01-08",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Katılım ücretsiz; konaklama ve yemek karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "efdf668b-1fa1-5e84-b760-3260f029aed7",
  "title": "Let’s Dare the Inner Journey: tiyatro temelli eğitim — Fransa",
  "category_slug": "youth_project",
  "host_countries": [
   "FR"
  ],
  "summary_tr": "Ezilenlerin Tiyatrosu ile içe dönük çalışmaları birleştiren 26 kişilik eğitim.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://framaforms.org/sy-application-form-lets-dare-the-inner-journey-from-self-to-us-training-course-1780407694",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/let-s-dare-the-inner-journey-from-self-to-us-training-course.14943/",
  "deadline": "2027-01-10",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Katılım ücretsiz; konaklama ve yemek karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "81605ec6-af91-5569-b3f6-00d429d03162",
  "title": "InclusionPils: kapsayıcı gençlik çalışması ziyareti — Letonya",
  "category_slug": "youth_project",
  "host_countries": [
   "LV"
  ],
  "summary_tr": "Daugavpils’te yedi ülkeden gençlik çalışanlarıyla iyi örnekleri incelersin.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://ej.uz/m4i3",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/inclusionpils.15614/",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Katılım ücretsiz; konaklama ve yemek karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "6aefb508-c6a6-5a29-9dbd-233ff4db373a",
  "title": "Art of Development: beden hareketi ve koçluk eğitimi — Litvanya",
  "category_slug": "youth_project",
  "host_countries": [
   "LT"
  ],
  "summary_tr": "Kişisel gelişim için beden hareketini ve koçluğu kullanmayı öğrenirsin. 30 kişi alınacak.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://forms.gle/KWLnZhrr5sUayKwA6",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/art-of-development.15638/",
  "deadline": "2027-01-17",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Katılım ücretsiz; konaklama ve yemek karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "98b26ed8-9e6e-5345-84eb-a0c210e2cb3a",
  "title": "RISE: ırkçılık ve ayrımcılıkla mücadele eğitimi — Finlandiya",
  "category_slug": "youth_project",
  "host_countries": [
   "FI"
  ],
  "summary_tr": "Gençler için daha güvenli ve kapsayıcı ortamlar kurmayı öğreten 15 kişilik eğitim.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://link.webropolsurveys.com/EP/8B46AFFAA8394B15",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/rise-raising-inclusion-safety-and-equality.15656/",
  "deadline": "2027-01-18",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Katılım ücretsiz; konaklama ve yemek karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "8103e48f-6d98-5147-ac90-e13508b6929c",
  "title": "Future in Focus: gençlerin geleceğe güveni — Finlandiya",
  "category_slug": "youth_project",
  "host_countries": [
   "FI"
  ],
  "summary_tr": "Gençlerin umut ve etki duygusunu güçlendirme üzerine 60 kişilik seminer.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://tcanetplatform.com/form/application-form-future-in-focus?source_entity_type=group&source_entity_id=1228",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/future-in-focus-strengthening-young-people-s-trust-hope-and-agency-for-the-future.15647/",
  "deadline": "2027-01-24",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Konaklama ve yemek ev sahibi ajanstan; katılım ücreti ve yol desteği için Türkiye Ulusal Ajansı’na sor",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "ab6176c1-b6b5-5407-b228-428431ba7a03",
  "title": "Academy Beyond Borders: gençlik iş birliği semineri — Arnavutluk",
  "category_slug": "youth_project",
  "host_countries": [
   "AL"
  ],
  "summary_tr": "AB ile komşu ülkeler arasındaki gençlik çalışmalarının deneyimlerini paylaşan 50 kişilik seminer.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://tcanetplatform.com/form/application-form-academy-beyond?source_entity_type=group&source_entity_id=1245",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/academy-beyond-borders-recognise-rethink-reimagine.15666/",
  "deadline": "2027-01-24",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Konaklama ve yemek ev sahibi ajanstan; katılım ücreti ve yol desteği için Türkiye Ulusal Ajansı’na sor",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 }
]$kayit$::jsonb);
-- </kayitlar>

-- Aynı fırsat zaten varsa ikinci kez eklenmez. Kayıtlar önce pasif eklenir:
-- 114'ün tetikleyicisi 'guided' rotayı yalnız submission üzerinden aktif kabul
-- ediyor, bunlar ise elle doğrulandı. Hemen ardından yayına alınırlar.
create temp table eklenenler (id uuid primary key) on commit drop;

with yeni as (
  insert into public.opportunities (
    id, title, official_url, details_url, source_url, deadline, deadline_notes,
    host_countries, target_countries, eligible_citizenships, target_fields,
    study_level, required_languages, language_requirement, age_min, age_max,
    funding_type, funding_notes, eligibility_notes, eligibility_notes_tr,
    summary_tr, category_id, is_featured, is_active, submitted_by_nickname,
    application_route_status, application_method, application_url_verified_at,
    application_url_final, application_url_evidence, last_verified_at
  )
  select
    y.id, y.title, y.official_url, y.details_url, y.details_url, y.deadline, y.deadline_notes,
    y.host_countries, array['all'], y.eligible_citizenships, y.target_fields,
    y.study_level, nullif(y.required_languages, '{}'), y.language_requirement, y.age_min, y.age_max,
    y.funding_type, y.funding_notes, y.eligibility_notes_tr, y.eligibility_notes_tr,
    y.summary_tr, c.id, false, false,
    -- 'esc-bot' adı, haftalık ESC eşitlemesinin kapanan ilanı yakalaması için.
    case when y.details_url like 'https://youth.europa.eu/solidarity/%' then 'esc-bot' else 'site-kontrol' end,
    y.application_route_status, y.application_method,
    case when y.application_route_status = 'verified' then timestamptz '2026-12-22 12:00+00' end,
    case when y.application_route_status = 'verified' then y.official_url end,
    'Elle kontrol, 22 Aralık 2026',
    timestamptz '2026-12-22 12:00+00'
  from yeni_kayitlar y
  join public.categories c on c.slug = y.category_slug
  where coalesce(y.deadline, y.expires_on) >= current_date
    and not exists (
      select 1 from public.opportunities o
      where o.id = y.id
         or (o.is_active and (o.official_url in (y.official_url, y.details_url)
                           or o.details_url in (y.official_url, y.details_url)))
    )
  returning id
)
insert into eklenenler select id from yeni;

update public.opportunities o
set is_active = true
from eklenenler e
where o.id = e.id;

commit;
