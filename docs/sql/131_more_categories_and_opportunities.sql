-- ============================================================
-- 131 · Altı yeni fırsat türü + 63 yeni kayıt + doğrudan başvuru bağlantıları
-- Önkoşul: 000 (ya da 001–129)
-- ============================================================
-- Çalıştırma:  npm run db:131   (ya da Dashboard → SQL Editor)
--
-- 1. categories: araştırma, yarışma, girişimcilik, konferans, fellowship,
--    sanatçı konukluğu.
-- 2. Eski kayıtlardan bilgi sayfasına gidenler, form/portal adresi bulunduysa
--    doğrudan oraya yönlendirilir.
-- 3. Listenin tamamı (130'daki 50 kayıt dahil) aşağıda; yalnız eksik olanlar
--    eklenir. Son tarihi geçmiş olanlar eklenmez.
--
-- IDEMPOTENT: evet.
-- ============================================================

begin;

insert into public.categories (slug, label_tr, label_en, color) values
  ('research',         'Araştırma',         'Research',         '#4CC9F0'),
  ('competition',      'Yarışma',           'Competition',      '#FF9466'),
  ('entrepreneurship', 'Girişimcilik',      'Entrepreneurship', '#9BE15D'),
  ('conference',       'Konferans',         'Conference',       '#FF6B8A'),
  ('fellowship',       'Fellowship',        'Fellowship',       '#5AD1A0'),
  ('residency',        'Sanatçı Konukluğu', 'Residency',        '#E07CFF')
on conflict (slug) do nothing;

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
  "official_url": "https://apply.stipendiumhungaricum.hu/",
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
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "afa404cb-8afd-5aea-89a9-036f9636c05a",
  "title": "KTH Scholarship — İsveç Kraliyet Teknoloji Enstitüsü",
  "category_slug": "scholarship",
  "host_countries": [
   "SE"
  ],
  "summary_tr": "KTH’de bir veya iki yıllık yüksek lisans programının öğrenim ücretinin tamamını karşılar. Yaşam gideri dahil değildir.",
  "eligibility_notes_tr": "AB dışından, öğrenim ücreti ödeyen adaylar. KTH programını universityadmissions.se’de birinci tercih yapman ve başvuru ücretini ödemen gerekir. Bu form, universityadmissions.se üzerinden yapılan yüksek lisans başvurusuna ektir. Bu form, universityadmissions.se üzerinden yapılan yüksek lisans başvurusuna ektir. Bu form, universityadmissions.se üzerinden yapılan yüksek lisans başvurusuna ektir. Bu form, universityadmissions.se üzerinden yapılan yüksek lisans başvurusuna ektir.",
  "official_url": "https://www.kth.se/form/6accc0d5827b4feebd3a9778",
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
  "application_route_status": "verified",
  "application_method": "online_form"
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
  "eligibility_notes_tr": "AB/AEA dışındaki adaylara açık; Türkiye uygun ülkeler arasında. Önce programa kabul almak gerekir. Form öğrenci numarası ister; numara için önce Studielink’ten programa başvurulur. Form öğrenci numarası ister; numara için önce Studielink’ten programa başvurulur. Form öğrenci numarası ister; numara için önce Studielink’ten programa başvurulur. Form öğrenci numarası ister; numara için önce Studielink’ten programa başvurulur.",
  "official_url": "https://www.utwente.nl/en/education/scholarship-finder/application-forms/preapl-uts/",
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
  "application_route_status": "verified",
  "application_method": "online_form"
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
  "official_url": "https://apply.emle.org/",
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
  "application_route_status": "verified",
  "application_method": "portal"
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
  "official_url": "https://mundusjournalism.com/admissions/application-process",
  "details_url": "https://mundusjournalism.com/admissions/application-process",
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
  "official_url": "https://apply.un-ihe.org/application-process/master-of-science-erasmus",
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
  "application_route_status": "verified",
  "application_method": "portal"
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
  "official_url": "https://ias.desy.de/pls/apex/f?p=1100:1",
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
  "application_route_status": "verified",
  "application_method": "online_form"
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
 },
 {
  "id": "cf1a064b-1a20-5b5c-9360-017c71a5a350",
  "title": "St. Gallen Küresel Fikir Yarışması 2027 — İsviçre",
  "category_slug": "competition",
  "host_countries": [
   "CH"
  ],
  "summary_tr": "Sempozyumun temasına dair cesur bir fikir yazarsın. İlk üç, 20.000 CHF’yi paylaşır; en iyi yazarlar 27–29 Nisan 2027’deki sempozyuma masrafları karşılanarak davet edilir.",
  "eligibility_notes_tr": "Yüksek lisans veya doktora öğrencileri, 1997 veya sonrası doğumlular. Her bölüm başvurabilir. Metin İngilizce.",
  "official_url": "https://webportalapp.com/sp/2027_stgallensymposium_globalideascompetition",
  "details_url": "https://symposium.org/initiatives/global-ideas-competition/",
  "deadline": "2027-02-01",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master",
   "phd"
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
  "funding_notes": "Toplam 20.000 CHF ödül; seçilenlere sempozyum masrafları",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "f64ff23c-e5f5-50d3-99ba-9252b77b16b7",
  "title": "iF Tasarım Öğrenci Ödülü 2027",
  "category_slug": "competition",
  "host_countries": [
   "DE",
   "US"
  ],
  "summary_tr": "Tasarım projeni yüklersin; toplam 50.000 € ödül dağıtılır. Tören 23 Haziran 2027’de New York’ta.",
  "eligibility_notes_tr": "Tasarım öğrencileri ve yeni mezunlar.",
  "official_url": "https://myif.ifdesign.com/login",
  "details_url": "https://ifdesign.com/en/if-design-student-award",
  "deadline": "2027-02-03",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master",
   "phd",
   "graduate"
  ],
  "target_fields": [
   "industrial_design",
   "graphic_design",
   "fashion_design",
   "game_design",
   "animation",
   "interior_architecture",
   "architecture",
   "new_media"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "free",
  "funding_notes": "Kayıt ücretsiz; toplam 50.000 € ödül",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "dff4574c-bdbb-5dca-8df2-eeaa027a9b9d",
  "title": "Sony Dünya Fotoğraf Ödülleri: Gençlik — Londra",
  "category_slug": "competition",
  "host_countries": [
   "GB"
  ],
  "summary_tr": "2026’da çektiğin en fazla üç fotoğrafla yarışırsın. Kazanan Londra’daki törene davet edilir.",
  "eligibility_notes_tr": "19 yaş ve altı, her ülkeden.",
  "official_url": "https://users.worldphoto.org/user/register",
  "details_url": "https://www.worldphoto.org/sony-world-photography-awards/youth",
  "deadline": "2027-01-05",
  "deadline_notes": "Türkiye saatiyle 19.00’da kapanır.",
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": 19,
  "funding_type": "free",
  "funding_notes": "Katılım ücretsiz",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "50ed69db-ee99-5613-a663-b578e00ebe75",
  "title": "Blue Ocean Lise Girişimcilik Yarışması 2027 (çevrim içi)",
  "category_slug": "competition",
  "host_countries": [
   "US"
  ],
  "summary_tr": "Tek başına ya da en fazla beş kişilik takımla iş fikrini anlatırsın. Kaydolana ücretsiz mini kurs açılır; para ödülü var.",
  "eligibility_notes_tr": "Dünyanın her yerinden lise öğrencileri.",
  "official_url": "https://blueoceancompetition.org/register/",
  "details_url": "https://blueoceancompetition.org/register/",
  "deadline": "2027-02-21",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "high_school"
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
  "funding_type": "free",
  "funding_notes": "Katılım ücretsiz; para ödülü",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "abc48418-d816-58ea-b8a6-5b0fb01b5aac",
  "title": "Techstars Founder Catalyst Global — İlkbahar 2027 (çevrim içi)",
  "category_slug": "entrepreneurship",
  "host_countries": [
   "US"
  ],
  "summary_tr": "Erken aşama girişimciler için 30 Mart–4 Haziran 2027 arasında çevrim içi hızlandırma öncesi program.",
  "eligibility_notes_tr": "Uygun topluluklar arasında İstanbul da var. Kâr amaçlı bir girişim fikrin olmalı.",
  "official_url": "https://apply.techstars.com/",
  "details_url": "https://www.techstars.com/techstars-founder-catalyst-global-spring-2027",
  "deadline": "2027-02-12",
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
  "funding_type": "free",
  "funding_notes": "Ücretsiz; karşılığında hisse alınmaz",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "25a33f25-10e0-5182-b50e-9539b2de2a88",
  "title": "South Summit Girişim Yarışması 2027 — Madrid",
  "category_slug": "entrepreneurship",
  "host_countries": [
   "ES"
  ],
  "summary_tr": "Seçilen girişimler Madrid’de yatırımcılara ve şirketlere sunum yapar.",
  "eligibility_notes_tr": "Her ülkeden girişimler.",
  "official_url": "https://www.competition.southsummit.io/access?redirect=/south_summit__madrid_2027/my-projects",
  "details_url": "https://www.southsummit.io/en/content/startup-competition",
  "deadline": "2027-01-31",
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
  "funding_type": "free",
  "funding_notes": "Başvuru ücretsiz; yol ve konaklama girişime ait",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "366626b4-4689-593e-b57e-93411bbe2bbc",
  "title": "Emergent Ventures Hibesi",
  "category_slug": "entrepreneurship",
  "host_countries": [
   "US"
  ],
  "summary_tr": "Topluma fayda sağlayacak iddialı fikirlere verilen hibe. Küçük projeler de başvurabilir.",
  "eligibility_notes_tr": "13 yaş ve üzeri, her ülkeden. Yapay zekâya yazdırılmış başvurular kabul edilmez.",
  "official_url": "https://mercatus.tfaforms.net/5099527",
  "details_url": "https://www.mercatus.org/emergent-ventures",
  "deadline": null,
  "deadline_notes": "Sürekli açık",
  "expires_on": "2027-06-30",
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
  "age_min": 13,
  "age_max": null,
  "funding_type": "stipend",
  "funding_notes": "Projeye göre değişen hibe",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "dda39565-7f18-58ca-9e8e-3761d988858e",
  "title": "ligeti zentrum Konukluğu: Where Sound Shapes Space — Hamburg",
  "category_slug": "residency",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Nisan–Haziran 2027’de ses, mekân ve bilim üzerine çalışırsın.",
  "eligibility_notes_tr": "Sanatçılar ve bilim insanları; yalnız bireysel başvuru.",
  "official_url": "https://forms.cloud.microsoft/pages/responsepage.aspx?id=WUHpb4TxOEeAIz4CaXigbOko5dwDK3pNmSfYI1Tx4jVUQldVT0pKMFdUT1pFSE9TRllEOUdTS1A1SC4u",
  "details_url": "https://ligeti-zentrum.de/residency-2027/",
  "deadline": "2027-01-10",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "music",
   "fine_arts",
   "performing_arts",
   "new_media",
   "architecture"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Ayda 1.200 € net, konaklama ve çalışma alanı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "5bbe6da5-d153-5f75-a1c1-32e64d254054",
  "title": "De Ateliers Sanatçı Programı 2027 — Amsterdam",
  "category_slug": "residency",
  "host_countries": [
   "NL"
  ],
  "summary_tr": "Kariyerinin başındaki görsel sanatçılara atölye ve deneyimli sanatçılarla düzenli görüşmeler.",
  "eligibility_notes_tr": "Her ülkeden görsel sanatçılar. Başvuru ücreti 65 €; DAC listesindeki ülkelerde yaşayan vatandaşlardan alınmaz, durumunu sayfadan kontrol et.",
  "official_url": "https://de-ateliers.nl/en/apply/application-2027",
  "details_url": "https://de-ateliers.nl/en/apply",
  "deadline": "2027-01-13",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "fine_arts",
   "photography",
   "cinema",
   "new_media"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Atölye, aylık ödenek ve çalışma bütçesi",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "a5cab403-dec6-5fbb-a445-f324b9a4d82f",
  "title": "L-AIR Himeji Deri Sanatı Konukluğu — Japonya",
  "category_slug": "residency",
  "host_countries": [
   "JP"
  ],
  "summary_tr": "Deriyle yeni ifade biçimleri denersin. Dönemler: 1 Temmuz–26 Eylül ve 1 Ekim–19 Aralık 2027.",
  "eligibility_notes_tr": "Her ülkeden, her daldan sanatçı ve tasarımcı; yaş sınırı yok. Başvuru formu sayfadan indirilip e-postayla gönderilir.",
  "official_url": "https://l-air.or.jp/artist_apply/",
  "details_url": "https://air-j.info/en/program/%e3%80%90hyogo%e3%80%91l-air-himeji-%ef%bd%9cartist-in-residence-program%ef%bd%9ccall-for-artists-for-2027/",
  "deadline": "2027-05-31",
  "deadline_notes": "Yaz dönemi için 1 Mart, sonbahar dönemi için 31 Mayıs.",
  "expires_on": null,
  "study_level": [
   "any"
  ],
  "target_fields": [
   "fine_arts",
   "fashion_design",
   "industrial_design"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Gidiş dönüş yol, konaklama, atölye, deri ve ayda 150.000 yene kadar destek",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "email"
 },
 {
  "id": "2788948f-829d-5de3-a79f-97f73cfd3011",
  "title": "HZDR Yaz Öğrenci Programı 2027 — Dresden",
  "category_slug": "research",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Helmholtz araştırma merkezinde bir araştırma grubunda yaz boyunca çalışırsın.",
  "eligibility_notes_tr": "Üniversite öğrencileri; doktora öğrencileri başvuramaz.",
  "official_url": "https://www.hzdr.de/db/!Conference.SummerStudents.Registration?pLang=en&pNid=2535",
  "details_url": "https://www.hzdr.de/db/Cms?pNid=2914",
  "deadline": "2027-01-24",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "physics",
   "chemistry",
   "biology",
   "biochemistry",
   "molecular_biology",
   "materials_engineering",
   "nuclear_engineering",
   "computer_science",
   "data_science",
   "geology",
   "mathematics",
   "nanotechnology"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Sekiz hafta için yaklaşık 1.440 €, konaklama ve Türkiye’den 600 €’ya kadar yol desteği",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "93bd54b3-100c-581b-a6ed-176732164978",
  "title": "Vienna BioCenter Yaz Okulu 2027 — Viyana",
  "category_slug": "research",
  "host_countries": [
   "AT"
  ],
  "summary_tr": "Yaşam bilimleri laboratuvarlarında kendi araştırma projeni yürütürsün.",
  "eligibility_notes_tr": "30 Haziran 2027’ye kadar en az iki yılını bitirmiş ve hâlâ kayıtlı lisans ve yüksek lisans öğrencileri.",
  "official_url": "https://training.vbc.ac.at/how-to-apply/",
  "details_url": "https://training.vbc.ac.at/summer-school/",
  "deadline": "2027-01-11",
  "deadline_notes": "Orta Avrupa saatiyle 23.00’te kapanır.",
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "biology",
   "molecular_biology",
   "biochemistry",
   "bioinformatics",
   "biotechnology",
   "bioengineering",
   "neuroscience",
   "chemistry",
   "physics",
   "medicine",
   "computer_science",
   "mathematics",
   "data_science"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Ayda yaklaşık 820 € net, konaklama, yol ve vize",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "10728fc9-bc34-5cf7-8fcf-c88ebf2613c5",
  "title": "OIST Araştırma Stajı — Sonbahar 2027, Okinawa",
  "category_slug": "research",
  "host_countries": [
   "JP"
  ],
  "summary_tr": "Ekim 2027–Mart 2028 arasında 4–6 ay bir araştırma biriminde çalışırsın.",
  "eligibility_notes_tr": "Lisansının son iki yılındaki ya da yüksek lisanstaki öğrenciler. Başvuru ücreti 5.000 yen, iade edilmez.",
  "official_url": "https://www.oist.jp/admissions/research-internship/apply-research-internship",
  "details_url": "https://www.oist.jp/admissions/research-internship/program-description",
  "deadline": "2027-04-15",
  "deadline_notes": "Japonya saatiyle 23.59; takvim değişebilir.",
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master"
  ],
  "target_fields": [
   "physics",
   "chemistry",
   "biology",
   "molecular_biology",
   "neuroscience",
   "marine_science",
   "computer_science",
   "mathematics",
   "environmental_science",
   "bioinformatics",
   "materials_engineering"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "stipend",
  "funding_notes": "İş günü başına 2.400 yen ödenek",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "1c4070de-d853-5c1d-8226-67623930e5dc",
  "title": "Yenching Global Symposium 2027 — Pekin",
  "category_slug": "conference",
  "host_countries": [
   "CN"
  ],
  "summary_tr": "15–18 Nisan 2027’de Çin üzerine disiplinler arası öğrenci sempozyumu.",
  "eligibility_notes_tr": "Mayıs 1996’dan sonra doğan son sınıf lisans öğrencileri ve mezunlar. IELTS 7 / TOEFL 100 düzeyinde İngilizce kanıtı istenir.",
  "official_url": "https://yenchingglobalsymposium.wufoo.com/forms/z19lsmnv1oklp8o/",
  "details_url": "https://www.yenchingglobalsymposium.com/apply27",
  "deadline": "2027-01-11",
  "deadline_notes": "Resmî sayfa tarihi yazmıyor; ilanlarda erken başvuru 28 Aralık, son gün 11 Ocak. Bekletme.",
  "expires_on": null,
  "study_level": [
   "bachelor",
   "graduate",
   "master",
   "phd"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": 30,
  "funding_type": "partial",
  "funding_notes": "Tam destek yalnız Çin’den katılanlara; yurt dışından gelenler desteği organizatöre sormalı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "9ed551ed-9328-5394-b604-8ce0612e73d5",
  "title": "Heidelberg Laureate Forum 2027 — Almanya",
  "category_slug": "conference",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "12–17 Eylül 2027’de matematik ve bilgisayar biliminin ödüllü isimleriyle bir hafta.",
  "eligibility_notes_tr": "Matematik, bilgisayar bilimi ve yakın alanlarda lisans, yüksek lisans, doktora öğrencileri ve doktora sonrası araştırmacılar.",
  "official_url": "https://application.heidelberg-laureate-forum.org/site/index.php",
  "details_url": "https://www.heidelberg-laureate-forum.org/young-researchers/",
  "deadline": "2027-02-11",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master",
   "phd"
  ],
  "target_fields": [
   "mathematics",
   "computer_science",
   "statistics",
   "data_science",
   "artificial_intelligence",
   "software_engineering"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Otel ve kahvaltı karşılanır; yol için ayrıca destek istenebilir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "b2b79fd7-078a-5f87-a548-284e574dd79d",
  "title": "PASC27 Öğrenci Yol Desteği — İsviçre",
  "category_slug": "conference",
  "host_countries": [
   "CH"
  ],
  "summary_tr": "Bilimsel hesaplama konferansına katılmak için yol ve kayıt desteği.",
  "eligibility_notes_tr": "Lisans ve lisansüstü öğrenciler; SIGHPC üyeliği gerekir.",
  "official_url": "https://forms.cloud.microsoft/Pages/ResponsePage.aspx?id=7KY0lmaio0WrFHTEIR_Fgn6IBfzZZj5JkyWF6UhpmaNUNUc3TFNMMzEzU1cySUtRU0dLMlJaQjM2Si4u",
  "details_url": "https://pasc-conference.org/pasc27/about/student-travel-grants/",
  "deadline": "2027-04-02",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "bachelor",
   "master",
   "phd"
  ],
  "target_fields": [
   "computer_science",
   "mathematics",
   "physics",
   "data_science",
   "chemistry",
   "climate_studies",
   "software_engineering",
   "bioinformatics"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "partial",
  "funding_notes": "Kayıt ücreti ve üst sınırlı yol desteği",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "abc3912e-0ecb-5fdc-a859-d37edc723496",
  "title": "FASPE Meslek Etiği Fellowship’i 2027 — Almanya ve Polonya",
  "category_slug": "fellowship",
  "host_countries": [
   "DE",
   "PL"
  ],
  "summary_tr": "Yaz 2027’de iki hafta boyunca tarihî mekânlarda meslek etiği üzerine çalışırsın.",
  "eligibility_notes_tr": "İşletme, hukuk, tasarım ve teknoloji, tıp, gazetecilik ve din alanlarında lisansüstü öğrenciler ve genç meslek sahipleri. Sayfadan kendi alanının formunu seç.",
  "official_url": "https://faspe2.submittable.com/submit",
  "details_url": "https://www.faspe-ethics.org/how-to-apply/",
  "deadline": "2027-01-03",
  "deadline_notes": "Türkiye saatiyle 4 Ocak 07.59’da kapanır.",
  "expires_on": null,
  "study_level": [
   "master",
   "phd",
   "graduate"
  ],
  "target_fields": [
   "law",
   "business",
   "management",
   "medicine",
   "journalism",
   "theology",
   "computer_science",
   "software_engineering",
   "artificial_intelligence",
   "industrial_design"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Yol, otel, yemek ve program giderleri karşılanır",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "639e9be7-8fca-5e9c-a14e-644bf1874b44",
  "title": "Asia House Fellowship 2027/28 (uzaktan)",
  "category_slug": "fellowship",
  "host_countries": [
   "GB"
  ],
  "summary_tr": "Asya, Orta Doğu ve Avrupa ilişkileri üzerine 12 aylık araştırma. İki kişi seçilir.",
  "eligibility_notes_tr": "Her vatandaşlıktan; Ekim 2027’ye kadar yüksek lisans veya doktorasını tamamlamış olanlar.",
  "official_url": "https://apply.workable.com/asia-house/j/267FD33EF8/apply/",
  "details_url": "https://www.asiahouse.org/fellowship-programme/",
  "deadline": "2027-01-31",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master",
   "phd",
   "graduate"
  ],
  "target_fields": [
   "international_relations",
   "political_science",
   "economics",
   "public_policy",
   "area_studies",
   "business",
   "finance",
   "international_trade",
   "development_studies",
   "social_sciences"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "stipend",
  "funding_notes": "12 aya yayılan 24.000 £ ödenek",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "e0c60f7c-1ec4-569b-b87f-e88c583958be",
  "title": "Knight Bilim Gazeteciliği Fellowship’i 2027/28 — MIT",
  "category_slug": "fellowship",
  "host_countries": [
   "US"
  ],
  "summary_tr": "Bir akademik yıl MIT’de bilim ve gazetecilik üzerine çalışırsın.",
  "eligibility_notes_tr": "En az üç yıl aralıksız deneyimi olan tam zamanlı bilim gazetecileri. J-1 vizesi gerekir.",
  "official_url": "https://ksj.submittable.com/submit/d510e3e3-6ffa-47e4-a52f-914ef8c8b44b/view",
  "details_url": "https://ksj.mit.edu/fellowships/academic-year-fellowship/",
  "deadline": "2027-01-09",
  "deadline_notes": "Türkiye saatiyle 10 Ocak 07.59’da kapanır.",
  "expires_on": null,
  "study_level": [
   "graduate"
  ],
  "target_fields": [
   "journalism",
   "communication",
   "new_media"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "stipend",
  "funding_notes": "Fellowship ödeneği; güncel tutar program sayfasında",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "d2c08932-d324-5b22-a6ec-f7b361c30575",
  "title": "Erasmus Mundus: Çevre Ekonomisi (M3EP)",
  "category_slug": "scholarship",
  "host_countries": [
   "DK",
   "DE",
   "CZ",
   "IT",
   "PL"
  ],
  "summary_tr": "Çevre ve kaynak ekonomisi üzerine ortak yüksek lisans.",
  "eligibility_notes_tr": "Lisans mezunları. Türkiye vatandaşları için AB dışı takvim geçerli.",
  "official_url": "https://dans.stads.dk/SelfUserRegistration/faces/WelcomePage.jspx",
  "details_url": "https://m3ep.eu/admission-scholarships/",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "economics",
   "environmental_science",
   "environmental_engineering",
   "public_policy",
   "agriculture",
   "climate_studies"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Erasmus Mundus bursu: öğrenim ücreti muafiyeti + ayda 1.400 €",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "e42be7b1-d70f-5fb3-adbd-903b21ac3dd7",
  "title": "Erasmus Mundus: Dans ve Hareket (Choreomundus)",
  "category_slug": "scholarship",
  "host_countries": [
   "LT",
   "GR",
   "FR",
   "GB"
  ],
  "summary_tr": "Dans antropolojisi ve somut olmayan kültürel miras üzerine iki yıllık ortak yüksek lisans. 2027–28 için 17 burs var.",
  "eligibility_notes_tr": "Lisans mezunları. Burs için ayrıca başvuru gerekmez.",
  "official_url": "https://vytautasmagnus.dreamapply.com/courses/course/175-joint-master-degree-choreomundus---erasmus-mundus-master-dance-and-movement-practical-knowledge-and-heritage",
  "details_url": "https://choreomundus.org/for-applicants/deadlines/",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "performing_arts",
   "anthropology",
   "fine_arts",
   "music",
   "sociology",
   "sports_science"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Erasmus Mundus bursu: öğrenim ücreti muafiyeti + ayda 1.400 €",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "f9102e1d-399b-5e6a-95cb-c4d3af9f8457",
  "title": "Erasmus Mundus: Altyapılarda Risk Yönetimi (NORISK)",
  "category_slug": "scholarship",
  "host_countries": [
   "PT",
   "IT",
   "FR",
   "ES"
  ],
  "summary_tr": "İnşaat altyapılarında risk analizi ve yönetimi üzerine ortak yüksek lisans; ilk başvuru dönemi.",
  "eligibility_notes_tr": "Her vatandaşlıktan lisans mezunları.",
  "official_url": "https://www.cognitoforms.com/Norisk1/_20272028ApplicationFormFirstCall",
  "details_url": "https://msc-norisk.org/applications/",
  "deadline": "2027-01-30",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "civil_engineering",
   "geological_engineering",
   "mechanical_engineering",
   "materials_engineering",
   "disaster_management",
   "environmental_engineering",
   "architecture"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Erasmus Mundus bursu: öğrenim ücreti muafiyeti + ayda 1.400 €",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "7f5aea4c-48e0-5c54-b817-7c962cbcade0",
  "title": "Erasmus Mundus: Avrupa Kültürü ve Toplumu (Euroculture)",
  "category_slug": "scholarship",
  "host_countries": [
   "NL",
   "DE",
   "IT",
   "FR",
   "CZ",
   "PL",
   "SE"
  ],
  "summary_tr": "Avrupa’da kültür, siyaset ve toplum üzerine 2027–2029 ortak yüksek lisans.",
  "eligibility_notes_tr": "Lisans mezunları. 15 Ocak burs için son gün; kendi imkânıyla okuyacaklar için 1 Mayıs.",
  "official_url": "https://fd13.formdesk.com/rug/oat_main",
  "details_url": "https://www.euroculturemaster.eu/application-procedure",
  "deadline": "2027-01-15",
  "deadline_notes": null,
  "expires_on": null,
  "study_level": [
   "master"
  ],
  "target_fields": [
   "international_relations",
   "political_science",
   "sociology",
   "history",
   "area_studies",
   "literature",
   "philosophy",
   "social_sciences",
   "anthropology",
   "communication",
   "law"
  ],
  "required_languages": [
   "en"
  ],
  "language_requirement": "İngilizce",
  "age_min": null,
  "age_max": null,
  "funding_type": "full",
  "funding_notes": "Erasmus Mundus bursu: öğrenim ücreti muafiyeti + ayda 1.400 €",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "395c3ed4-d86b-5db3-a531-b7a64ad13331",
  "title": "Degrowth Games Lab: oyunla öğrenme eğitimi — Polonya",
  "category_slug": "youth_project",
  "host_countries": [
   "PL"
  ],
  "summary_tr": "28 Şubat–6 Mart 2027, Krakov. Lise ve üniversitelerde kullanılacak sürdürülebilirlik oyunlarını dener ve tasarlarsın.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://forms.gle/YDPNgkqcPMY943B89",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/degrowth-games-lab-tc-1-training-course-for-degrowth-educators.15617/",
  "deadline": "2026-12-31",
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
  "funding_notes": "50 € kayıt ücreti; konaklama ve iki öğün karşılanır, yol sonradan ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "ad41f857-2082-5ee9-8b15-12eb105d5a19",
  "title": "The Unsaid: dil ve kültür eğitimi — İtalya",
  "category_slug": "youth_project",
  "host_countries": [
   "IT"
  ],
  "summary_tr": "1–7 Nisan 2027, Trento. Dil ve kültürün iletişimi nasıl biçimlendirdiğini incelersin.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://docs.google.com/forms/d/e/1FAIpQLSfRZ9VrQto-On5ccBhr8B5D1VJ1cfBC9ASlAzOXGhDQQrBkyA/viewform",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/the-unsaid-on-language-and-culture.15636/",
  "deadline": "2027-01-31",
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
  "id": "4bd26de9-f93a-5fe3-baca-fcc07cbc9273",
  "title": "Trials of Gaia: ritüel temelli öğrenme — Polonya",
  "category_slug": "youth_project",
  "host_countries": [
   "PL"
  ],
  "summary_tr": "9–15 Mayıs 2027, Rabka-Zdrój. Doğayla bağ kuran deneyimsel öğrenme yöntemleri.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://bit.ly/3WbkNGW",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/trials-of-gaia-1-ritual-based-learning-methods.15618/",
  "deadline": "2027-01-31",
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
  "funding_notes": "50 € kayıt ücreti; konaklama karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "ffbfae65-39ac-5a85-913d-09d481999981",
  "title": "Doğada Eğitmen Eğitimi (Outdoor ToT) — Macaristan",
  "category_slug": "youth_project",
  "host_countries": [
   "HU"
  ],
  "summary_tr": "Királyrét’te on gün. Grup oyunları, doğa yürüyüşü ve ip parkuruyla deneyimsel eğitim.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://forms.gle/4D12jWMKt9BqwAYV9",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/outdoor-training-of-trainers-tot-2027.15648/",
  "deadline": "2027-02-01",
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
  "funding_notes": "30 € katılım ücreti (istersen muafiyet); konaklama ve yemek karşılanır, yol Erasmus+ limitine kadar ödenir",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "8709fdef-fda2-56e7-bf3e-34bb156c2a9a",
  "title": "Inherited Stories: beden, yazı ve tiyatro eğitimi — Fransa",
  "category_slug": "youth_project",
  "host_countries": [
   "FR"
  ],
  "summary_tr": "Bize kalan hikâyeleri tiyatro, yazı ve görselle yeniden kurarsın.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü kadınlar ve toplumsal cinsiyet azınlıkları; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://framaforms.org/sy-application-form-inherited-stories-receive-refuse-reinvent-training-course-1797154768",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/inherited-stories-receive-refuse-reinvent.15664/",
  "deadline": "2027-02-02",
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
  "id": "a3ad1998-704e-539b-ad3d-e0707ab185cc",
  "title": "Takım gönüllülüğü için ortak bulma buluşması — Tunus",
  "category_slug": "youth_project",
  "host_countries": [
   "TN"
  ],
  "summary_tr": "Kapsayıcı gönüllülük takımları kurmak isteyen kuruluşlar ortak ve fikir bulur.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://tcanetplatform.com/form/application-form-pba-team-volunt?source_entity_type=group&source_entity_id=1214",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/pba-team-volunteering-a-tool-to-support-social-inclusion.15606/",
  "deadline": "2027-02-05",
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
  "id": "7f17b76e-4e34-5f81-b280-67435f6d3f72",
  "title": "TIC TAC meets Q!App: Erasmus+ projesi hazırlama — Belçika",
  "category_slug": "youth_project",
  "host_countries": [
   "BE"
  ],
  "summary_tr": "Avrupa’dan gençlik kuruluşlarıyla tanışıp gençlik çalışanı hareketliliği projesi geliştirirsin.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://tcanetplatform.com/form/tictac-meets-q-app-call-for-part?source_entity_type=group&source_entity_id=1231",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/tic-tac-meets-q-app-training-course-partnership-building-activity-mobility-of-youth-workers.15652/",
  "deadline": "2027-02-05",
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
  "id": "fb5d82a7-1acc-5ce6-82ab-0e459d0c5b81",
  "title": "Draw your Voice: çizerek anlatma eğitimi — Polonya",
  "category_slug": "youth_project",
  "host_countries": [
   "PL"
  ],
  "summary_tr": "16–22 Mart 2027, Smyczyna. Basit çizim teknikleriyle gençlerin katılımını artırmayı öğrenirsin; çizim bilmek gerekmez.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://forms.gle/TPAq7ZBuyPQembQw8",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/draw-your-voice.15615/",
  "deadline": "2027-02-10",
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
  "id": "2d6277e3-f76b-50b2-baba-128b7d3b2eb5",
  "title": "From Uncertainty to Action II: krizlere hazırlık — Belçika",
  "category_slug": "youth_project",
  "host_countries": [
   "BE"
  ],
  "summary_tr": "Belirsizlik ve kriz yorgunluğu karşısında gençlerin harekete geçmesini sağlayan yöntemler.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://tcanetplatform.com/form/application-form-from-uncertaint?source_entity_type=group&source_entity_id=1220",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/from-uncertainty-to-action-ii.15628/",
  "deadline": "2027-02-17",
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
  "id": "8e983dbf-766a-5713-b51b-a920acd549a9",
  "title": "ROOTS: kırsalda kapsayıcı gençlik çalışması — Portekiz",
  "category_slug": "youth_project",
  "host_countries": [
   "PT"
  ],
  "summary_tr": "29 Nisan–5 Mayıs 2027, Fafe. Kırsaldaki gençleri yaygın eğitimle topluma katma yolları.",
  "eligibility_notes_tr": "Gençlik alanında çalışan veya gönüllü olanlar; Türkiye’den katılım açık. Çalışma dili İngilizce.",
  "official_url": "https://forms.gle/rLqFuodr1gAXQsa67",
  "details_url": "https://www.salto-youth.net/tools/european-training-calendar/training/roots-growing-inclusion-through-non-formal-learning.15554/",
  "deadline": "2027-03-15",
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
  "id": "af9773ed-0887-56a4-a93e-6aa4f5f1dd6e",
  "title": "Moravya Karstı’nda doğa merkezi gönüllülüğü — Çekya",
  "category_slug": "volunteering",
  "host_countries": [
   "CZ"
  ],
  "summary_tr": "Brno yakınındaki izci çevre eğitim merkezinin günlük işlerine ve doğa etkinliklerine destek olursun.",
  "eligibility_notes_tr": "İletişim kuracak kadar İngilizce. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/44621_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/44621_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-04-01",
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
  "id": "70da6a8c-f372-5bb2-ac84-01a34f871929",
  "title": "Divočina ekomerkezinde sürdürülebilir yaşam — Çekya",
  "category_slug": "volunteering",
  "host_countries": [
   "CZ"
  ],
  "summary_tr": "Nisan–Ekim 2027, Malešov. Topluluk bahçesi, permakültür ve doğal yapı işlerinde çalışırsın.",
  "eligibility_notes_tr": "Deneyim gerekmez. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55338_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55338_en",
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
  "id": "17d2ab19-c4fa-5912-83f6-b103be00e7ac",
  "title": "Sporla dayanışma gönüllülüğü — Romanya",
  "category_slug": "volunteering",
  "host_countries": [
   "RO"
  ],
  "summary_tr": "1 Mart 2027’den itibaren bir yıl, Drăgășani. Gençlere spor ve açık hava etkinlikleri düzenlersin.",
  "eligibility_notes_tr": "Sporla ilgilenenler. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/41648_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/41648_en",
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
  "id": "26b59752-7ab6-5959-918a-1bdaac37897c",
  "title": "Kırsalda sürdürülebilir topluluklar — Romanya",
  "category_slug": "volunteering",
  "host_countries": [
   "RO"
  ],
  "summary_tr": "Tăuții-Măgherăuș’ta okullarda ve köylerde dijital denge, çevre ve gönüllülük atölyeleri. Faaliyet Ağustos 2027’ye kadar.",
  "eligibility_notes_tr": "Konuşma düzeyinde İngilizce. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/48155_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/48155_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-03-01",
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
  "id": "eaa14fe8-18c9-5b7f-b6fa-6c116d2b9b79",
  "title": "Özel eğitim merkezinde gönüllülük — Malta",
  "category_slug": "volunteering",
  "host_countries": [
   "MT"
  ],
  "summary_tr": "Inspire Vakfı’nda engelli çocuk ve gençlerin eğitim ve terapi programlarına destek olursun.",
  "eligibility_notes_tr": "Günlük iletişim için iyi İngilizce. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54640_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54640_en",
  "deadline": "2027-09-30",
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
  "id": "c67ba8f6-35e5-5eb7-988b-266f84450f35",
  "title": "Sürdürülebilir çiftlik yaşamı — Slovenya",
  "category_slug": "volunteering",
  "host_countries": [
   "SI"
  ],
  "summary_tr": "Nisan–Kasım 2027 arasında 20 hafta, Šentjanž. Tarım, doğal yapı ve basit yaşam.",
  "eligibility_notes_tr": "Doğada çalışmayı seven, İngilizce konuşabilenler. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55103_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55103_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-04-01",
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
  "id": "c148e256-c4f9-5cba-b732-a10ae6491a3c",
  "title": "Göçmen kadınlara destek gönüllülüğü — Witten, Almanya",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Haziran 2027’den itibaren bir yıl. nouranour projesinde kültürler arası buluşmalar ve mesleki uyum desteği.",
  "eligibility_notes_tr": "Temel Almanca gerekir. Yalnız bu formdan yapılan başvurular değerlendirilir; Google hesabı ister. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://forms.gle/amjDUZuzuFyticUf6",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55442_en",
  "deadline": "2027-02-20",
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
  "language_requirement": "Almanca",
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "2e4154fa-601b-5a59-8420-60aa98cd8658",
  "title": "Gençlik eğitim merkezinde yönetim desteği — Berlin",
  "category_slug": "volunteering",
  "host_countries": [
   "DE"
  ],
  "summary_tr": "Temmuz 2027–Haziran 2028. Demokrasi ve ayrımcılık karşıtı eğitim veren merkezin ofis işlerine destek olursun.",
  "eligibility_notes_tr": "En az B2 Almanca ve B2 İngilizce. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/52242_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/52242_en",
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
   "de",
   "en"
  ],
  "language_requirement": "Almanca ve İngilizce",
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
  "id": "f352ddc0-2689-5a74-9c67-91601ada00eb",
  "title": "Engelli çocuklar için gündüz merkezi — Kaunas, Litvanya",
  "category_slug": "volunteering",
  "host_countries": [
   "LT"
  ],
  "summary_tr": "7–18 yaş arası çocukların spor, sanat, müzik ve günlük yaşam etkinliklerine eşlik edersin. Faaliyet Temmuz 2027’ye kadar.",
  "eligibility_notes_tr": "18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/53270_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/53270_en",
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
  "id": "01e84bcd-9fc3-5c65-a752-f91759c0f2e2",
  "title": "Çocuk kampı takımı — Letonya",
  "category_slug": "volunteering",
  "host_countries": [
   "LV"
  ],
  "summary_tr": "1–30 Temmuz 2027, Ēvele. Takımla kamp, doğa yürüyüşü ve atölye hazırlarsın.",
  "eligibility_notes_tr": "Uygun ülkeler arasında Türkiye açıkça sayılıyor. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/49450_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/49450_en",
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
  "id": "d13dc98c-db95-5335-bf07-3315ebfdbf00",
  "title": "Catfarm’da ekolojik topluluk yaşamı — Fransa",
  "category_slug": "volunteering",
  "host_countries": [
   "FR"
  ],
  "summary_tr": "3 Mart–15 Aralık 2027, Poussan. Şebekeden bağımsız toplulukta eğitim ve yaratıcı projeler.",
  "eligibility_notes_tr": "B2+ İngilizce; topluluk et, alkol ve uyuşturucu kullanmıyor. Yalnız formdan gelen başvurular yanıtlanır. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://docs.google.com/forms/d/e/1FAIpQLScrwOGWCiVztk7XndiyJRCFRqfjJfgJp3z5pVPWqPuo5ii0Sg/viewform",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55571_en",
  "deadline": "2027-03-03",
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
  "age_min": 18,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "7c7c74c8-2780-5211-b552-7132ffc01d02",
  "title": "Avrupa vatandaşlığı elçisi — Metz, Fransa",
  "category_slug": "volunteering",
  "host_countries": [
   "FR"
  ],
  "summary_tr": "Yarışma, dil kafesi ve festival stantları düzenler, video ve podcast hazırlarsın. Faaliyet Ağustos 2027’ye kadar.",
  "eligibility_notes_tr": "Deneyim gerekmez. 18–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54729_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54729_en",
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
  "id": "4d10f341-4b05-5d75-a9f1-f8bab6ba0b88",
  "title": "Orange Youth Hub gençlik merkezi — Napoli",
  "category_slug": "volunteering",
  "host_countries": [
   "IT"
  ],
  "summary_tr": "Gençlik merkezinin gönüllülerle birlikte yönetilmesine katılırsın. Faaliyet Aralık 2027’ye kadar.",
  "eligibility_notes_tr": "Deneyim gerekmez. 18–29 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55653_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55653_en",
  "deadline": "2027-01-10",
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
  "id": "c9ac3d6a-9eeb-5b94-9983-ca0f4d3c7854",
  "title": "Sosyal kapsayıcılık gönüllülüğü — Blagoevgrad, Bulgaristan",
  "category_slug": "volunteering",
  "host_countries": [
   "BG"
  ],
  "summary_tr": "23 Nisan 2027–7 Şubat 2028. Okul ve sosyal hizmet merkezlerinde özel gereksinimli gençlere destek.",
  "eligibility_notes_tr": "Psikoloji, sosyal hizmet veya yaygın eğitim geçmişi öncelikli. İlan metnini sonuna kadar oku: başvuruda anahtar kelime isteniyor. 21–30 yaş arası gençler. Türkiye’den bir destek kuruluşu gerekebilir.",
  "official_url": "https://forms.gle/1EJLBmtVRd1xsJp48",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55638_en",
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
  "age_min": 21,
  "age_max": 30,
  "funding_type": "full",
  "funding_notes": "ESC: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "1c363c04-2c03-5390-aa6f-ab8e30b29c78",
  "title": "Demokratik katılım ve sosyal destek — Tiran, Arnavutluk",
  "category_slug": "volunteering",
  "host_countries": [
   "AL"
  ],
  "summary_tr": "NCCS Albania’nın kırılgan gruplarla yürüttüğü sosyal programlara 40 hafta destek. Faaliyet Kasım 2027’ye kadar.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55095_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55095_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "b374e612-2c54-5ba0-a72a-76842c930fd8",
  "title": "Mültecilerle sosyal uyum — Saraybosna",
  "category_slug": "volunteering",
  "host_countries": [
   "BA"
  ],
  "summary_tr": "Mülteciler ve göçmenler için yaygın eğitim ve kültürler arası etkinlikler hazırlarsın. Faaliyet 2027 sonuna kadar.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54980_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54980_en",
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
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "c68d7dac-1316-5ffb-89c7-cd79688ca598",
  "title": "Yaşlılara evde destek ve topluluk çalışması — Ruma, Sırbistan",
  "category_slug": "volunteering",
  "host_countries": [
   "RS"
  ],
  "summary_tr": "Yaşlılarla atölyeler, bilgisayar dersleri ve yardım dağıtımı; dokuz ay.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55509_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55509_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-06-30",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "06028852-135b-5a1a-962c-6f8109cb06c1",
  "title": "Proje yönetimi ve kaynak bulma — Gümrü, Ermenistan",
  "category_slug": "volunteering",
  "host_countries": [
   "AM"
  ],
  "summary_tr": "Gençlik merkezlerinin projelerine ve kaynak arayışına 40 hafta destek olursun.",
  "eligibility_notes_tr": "İyi düzeyde İngilizce. 18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55093_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55093_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "f5431134-6d66-59aa-9bf6-d3fde2498774",
  "title": "Deprem bölgesinde çocuklarla çalışma — Fas",
  "category_slug": "volunteering",
  "host_countries": [
   "MA"
  ],
  "summary_tr": "Jerada ve Agadir–Al Haouz’da 10 ay eğitim ve psikososyal destek etkinlikleri.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55404_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55404_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-01-31",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "0abf0785-c633-5a54-a475-0d89f925fe88",
  "title": "Assalam Topluluğu’nda gönüllülük — Zanzibar, Tanzanya",
  "category_slug": "volunteering",
  "host_countries": [
   "TZ"
  ],
  "summary_tr": "Çocuk, genç ve kadınlara yönelik eğitim ve topluluk programlarına 40 hafta destek.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54017_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54017_en",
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
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "514e372f-e385-5671-a50b-080db86d3ec6",
  "title": "It Takes a Village: köy takımı — Gongo, Tanzanya",
  "category_slug": "volunteering",
  "host_countries": [
   "TZ"
  ],
  "summary_tr": "1 Temmuz–14 Ağustos 2027. Köyde takım hâlinde inşa ve topluluk çalışmaları.",
  "eligibility_notes_tr": "Başvurunun geçerli olması için bu form doldurulmalı. 18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://hi.switchy.io/13Z_k",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55269_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-06-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "online_form"
 },
 {
  "id": "e45e3d23-6fb7-58d1-b9ff-a322ef74c747",
  "title": "İzleme ve değerlendirme gönüllüsü — Tamale, Gana",
  "category_slug": "volunteering",
  "host_countries": [
   "GH"
  ],
  "summary_tr": "28 Şubat 2027’den itibaren 24 hafta. GDCA’nın ölçme ve raporlama sistemini güçlendirirsin.",
  "eligibility_notes_tr": "İzleme-değerlendirme deneyimi ve B2 üstü İngilizce. 18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54598_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54598_en",
  "deadline": "2027-01-13",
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
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "0777cbc6-0487-5956-8f53-2b5887b8a702",
  "title": "Kadın ve gençlik merkezi gönüllülüğü — Nepal",
  "category_slug": "volunteering",
  "host_countries": [
   "NP"
  ],
  "summary_tr": "Şubat–Temmuz 2027, Okhaldhunga. Sel sonrası toparlanma ve öğrenme merkezi çalışmaları.",
  "eligibility_notes_tr": "Yaşam koşulları basit. 18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54111_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54111_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "d3d680cd-871a-50d2-87a5-6efdabd3da7d",
  "title": "Çevre eğitimi ve iklim farkındalığı — Hanoi, Vietnam",
  "category_slug": "volunteering",
  "host_countries": [
   "VN"
  ],
  "summary_tr": "1 Eylül 2027’den itibaren 26 hafta. Okullarda çevre eğitimi etkinlikleri hazırlarsın.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54914_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54914_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-09-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "b300669b-32ad-513e-8775-fae6072da92a",
  "title": "Göçmenlerle proje yönetimi — San José, Kosta Rika",
  "category_slug": "volunteering",
  "host_countries": [
   "CR"
  ],
  "summary_tr": "11 Ocak–22 Kasım 2027. Cizvit göçmen hizmetinin projelerine ve kaynak arayışına destek.",
  "eligibility_notes_tr": "Çalışacak düzeyde İspanyolca. 18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55287_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55287_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-01-11",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "es"
  ],
  "language_requirement": "İspanyolca",
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "75222921-85a7-5bef-ad52-b31dfe46f2b1",
  "title": "Geçici barınma merkezlerinde destek — Buenos Aires",
  "category_slug": "volunteering",
  "host_countries": [
   "AR"
  ],
  "summary_tr": "15 Ocak–16 Kasım 2027. Dört merkezde kalan göçmen ailelerin karşılanmasına ve takibine yardım.",
  "eligibility_notes_tr": "En az B1 İspanyolca; sosyal hizmet veya psikoloji geçmişi tercih edilir. 18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/55285_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/55285_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-01-15",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "es"
  ],
  "language_requirement": "İspanyolca",
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "671854cd-49b1-572b-85d8-a6f563cf5f1b",
  "title": "Biyoçeşitlilik izleme — Quito, Ekvador",
  "category_slug": "volunteering",
  "host_countries": [
   "EC"
  ],
  "summary_tr": "Şubat–Ağustos 2027. Doğa yürüyüşlerinde bitki ve hayvanları kaydeder, verileri düzenlersin.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/52699_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/52699_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-02-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "f0b7ee8f-a8f3-59fb-a907-3990853d4b3b",
  "title": "Médicos del Mundo iletişim gönüllüsü — La Paz, Bolivya",
  "category_slug": "volunteering",
  "host_countries": [
   "BO"
  ],
  "summary_tr": "14 Ocak–12 Temmuz 2027. Sağlık projelerinin iletişim çalışmalarına destek.",
  "eligibility_notes_tr": "Akıcı İspanyolca. 18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54683_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54683_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-01-14",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [
   "es"
  ],
  "language_requirement": "İspanyolca",
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "6a471c24-97e7-55a0-8aee-503c95ab3676",
  "title": "And Dağları’nda sürdürülebilir kalkınma — Peru",
  "category_slug": "volunteering",
  "host_countries": [
   "PE"
  ],
  "summary_tr": "Cusco yakınında CCAIJO’nun köy topluluklarıyla yürüttüğü araştırmalara 43 hafta destek. Faaliyet 2027 sonuna kadar.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/53501_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/53501_en",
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
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 },
 {
  "id": "4e3d8307-0457-59b2-9152-701b75994ee8",
  "title": "Umbúntu topluluk ve bahçe projesi — Brezilya",
  "category_slug": "volunteering",
  "host_countries": [
   "BR"
  ],
  "summary_tr": "1 Eylül 2027’den itibaren 26 hafta, Alvorada. Kent bahçesi, el işi ve çocuk atölyeleri.",
  "eligibility_notes_tr": "18–35 yaş arası, Türkiye’de yaşayanlar. AB’nin zorunlu insani yardım gönüllüsü eğitimini tamamlamış olmak gerekir.",
  "official_url": "https://youth.europa.eu/solidarity/opportunity/54913_en",
  "details_url": "https://youth.europa.eu/solidarity/opportunity/54913_en",
  "deadline": null,
  "deadline_notes": "Son tarih yok; yer dolunca kapanır",
  "expires_on": "2027-09-01",
  "study_level": [
   "any"
  ],
  "target_fields": [
   "all"
  ],
  "required_languages": [],
  "language_requirement": null,
  "age_min": 18,
  "age_max": 35,
  "funding_type": "full",
  "funding_notes": "ESC insani yardım: konaklama, yemek, yol desteği ve cep harçlığı",
  "eligible_citizenships": [
   "all"
  ],
  "application_route_status": "verified",
  "application_method": "portal"
 }
]$kayit$::jsonb);
-- </kayitlar>

-- ── 2. Doğrudan başvuru bağlantıları ──────────────────────────────────────
-- Yalnız 130'dan bu yana elle değiştirilmemiş kayıtlara dokunur.
update public.opportunities o
set official_url = y.official_url,
    details_url = y.details_url,
    source_url = y.details_url,
    application_route_status = y.application_route_status,
    application_method = y.application_method,
    application_url_final = case when y.application_route_status = 'verified' then y.official_url end,
    application_url_verified_at = case when y.application_route_status = 'verified' then timestamptz '2026-12-22 12:00+00' end,
    eligibility_notes = y.eligibility_notes_tr,
    eligibility_notes_tr = y.eligibility_notes_tr,
    last_verified_at = timestamptz '2026-12-22 12:00+00'
from yeni_kayitlar y
where o.id = y.id
  and o.official_url is distinct from y.official_url
  and o.application_url_evidence = 'Elle kontrol, 22 Aralık 2026';

-- ── 3. Yeni kayıtlar ──────────────────────────────────────────────────────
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
