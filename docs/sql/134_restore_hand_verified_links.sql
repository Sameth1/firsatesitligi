-- ============================================================
-- 134 · Elle doğrulanmış başvuru adreslerini geri getir
-- ============================================================
-- 27 Aralık 2026'daki haftalık bağlantı taraması, düğmeyi kendi bulamadığı
-- kayıtlarda elle doğrulanmış adresi geri çekti ya da daha genel bir sayfayla
-- değiştirdi. Betik artık bu kayıtlara dokunmuyor (backfill_apply_links.py).
-- Adresler 29 Aralık 2026'da yeniden yoklandı. Tekrar çalıştırılabilir.
-- ============================================================

update public.opportunities o
set official_url = y.official_url,
    details_url = y.details_url,
    application_route_status = 'verified',
    application_method = y.application_method,
    application_url_final = y.official_url,
    application_url_verified_at = timestamptz '2026-12-29 12:00+00',
    application_url_evidence = 'Elle kontrol, 29 Aralık 2026',
    review_flag = null,
    review_note = null,
    review_flagged_at = null
from (values
  -- Stipendium Hungaricum 2027/28 — Macaristan
  ('01b5cf91-6a1b-5038-afdb-39d1eec71f5e'::uuid, 'https://apply.stipendiumhungaricum.hu/', 'https://stipendiumhungaricum.hu/partners/?partner=turkiye', 'portal'),
  -- KTH Scholarship — İsveç Kraliyet Teknoloji Enstitüsü
  ('afa404cb-8afd-5aea-89a9-036f9636c05a'::uuid, 'https://www.kth.se/form/6accc0d5827b4feebd3a9778', 'https://www.kth.se/en/studies/master/admissions/scholarships/kth-scholarship-1.72827', 'online_form'),
  -- University of Twente Scholarship — Hollanda
  ('36656426-8043-5af9-87f0-7d5a41bad67a'::uuid, 'https://www.utwente.nl/en/education/scholarship-finder/application-forms/preapl-uts/', 'https://www.utwente.nl/en/education/scholarship-finder/university-of-twente-scholarship/', 'online_form'),
  -- Erasmus Mundus: Hukuk ve Ekonomi (EMLE)
  ('829f3395-8360-5768-8c8e-4d596ac9ad09'::uuid, 'https://apply.emle.org/', 'https://emle.org/application-2/', 'portal'),
  -- Erasmus Mundus: Taşkın Risk Yönetimi
  ('22e2dba6-6d8f-50e2-85f8-801aeca24c9c'::uuid, 'https://apply.un-ihe.org/application-process/master-of-science-erasmus', 'https://www.floodriskmaster.org/', 'portal'),
  -- CERN Yaz Öğrenci Programı 2027 — Cenevre
  ('b9f22432-18c2-538b-974e-bf4e5003d533'::uuid, 'https://jobs.smartrecruiters.com/CERN/744000159603499-cern-summer-student-programme-2027-member-and-non-member-state-', 'https://careers.cern/programmes/summer-studentship/', 'online_form'),
  -- CERN openlab Yaz Programı 2027 — Cenevre
  ('b2da509e-ef1c-5899-9874-e558256203a7'::uuid, 'https://jobs.smartrecruiters.com/CERN/744000159596524-cern-openlab-summer-student-programme-2027', 'https://jobs.smartrecruiters.com/CERN/744000159596524-cern-openlab-summer-student-programme-2027', 'online_form'),
  -- DESY Yaz Öğrenci Programı 2027 — Almanya
  ('543e2bcb-94e7-50d9-b2cc-a718327167c1'::uuid, 'https://ias.desy.de/pls/apex/f?p=1100:1', 'https://summerstudents.desy.de/conditions/', 'online_form'),
  -- St. Gallen Küresel Fikir Yarışması 2027 — İsviçre
  ('cf1a064b-1a20-5b5c-9360-017c71a5a350'::uuid, 'https://webportalapp.com/sp/2027_stgallensymposium_globalideascompetition', 'https://symposium.org/initiatives/global-ideas-competition/', 'portal'),
  -- Sony Dünya Fotoğraf Ödülleri: Gençlik — Londra
  ('dff4574c-bdbb-5dca-8df2-eeaa027a9b9d'::uuid, 'https://users.worldphoto.org/user/register', 'https://www.worldphoto.org/sony-world-photography-awards/youth', 'portal'),
  -- Blue Ocean Lise Girişimcilik Yarışması 2027 (çevrim içi)
  ('50ed69db-ee99-5613-a663-b578e00ebe75'::uuid, 'https://blueoceancompetition.org/register/', 'https://blueoceancompetition.org/register/', 'online_form'),
  -- Techstars Founder Catalyst Global — İlkbahar 2027 (çevrim içi)
  ('abc48418-d816-58ea-b8a6-5b0fb01b5aac'::uuid, 'https://apply.techstars.com/', 'https://www.techstars.com/techstars-founder-catalyst-global-spring-2027', 'portal'),
  -- South Summit Girişim Yarışması 2027 — Madrid
  ('25a33f25-10e0-5182-b50e-9539b2de2a88'::uuid, 'https://www.competition.southsummit.io/access?redirect=/south_summit__madrid_2027/my-projects', 'https://www.southsummit.io/en/content/startup-competition', 'portal'),
  -- ligeti zentrum Konukluğu: Where Sound Shapes Space — Hamburg
  ('dda39565-7f18-58ca-9e8e-3761d988858e'::uuid, 'https://forms.cloud.microsoft/pages/responsepage.aspx?id=WUHpb4TxOEeAIz4CaXigbOko5dwDK3pNmSfYI1Tx4jVUQldVT0pKMFdUT1pFSE9TRllEOUdTS1A1SC4u', 'https://ligeti-zentrum.de/residency-2027/', 'online_form'),
  -- De Ateliers Sanatçı Programı 2027 — Amsterdam
  ('5bbe6da5-d153-5f75-a1c1-32e64d254054'::uuid, 'https://de-ateliers.nl/en/apply/application-2027', 'https://de-ateliers.nl/en/apply', 'portal'),
  -- L-AIR Himeji Deri Sanatı Konukluğu — Japonya
  ('a5cab403-dec6-5fbb-a445-f324b9a4d82f'::uuid, 'https://l-air.or.jp/artist_apply/', 'https://air-j.info/en/program/%e3%80%90hyogo%e3%80%91l-air-himeji-%ef%bd%9cartist-in-residence-program%ef%bd%9ccall-for-artists-for-2027/', 'email'),
  -- HZDR Yaz Öğrenci Programı 2027 — Dresden
  ('2788948f-829d-5de3-a79f-97f73cfd3011'::uuid, 'https://www.hzdr.de/db/!Conference.SummerStudents.Registration?pLang=en&pNid=2535', 'https://www.hzdr.de/db/Cms?pNid=2914', 'online_form'),
  -- Vienna BioCenter Yaz Okulu 2027 — Viyana
  ('93bd54b3-100c-581b-a6ed-176732164978'::uuid, 'https://training.vbc.ac.at/how-to-apply/', 'https://training.vbc.ac.at/summer-school/', 'portal'),
  -- OIST Araştırma Stajı — Sonbahar 2027, Okinawa
  ('10728fc9-bc34-5cf7-8fcf-c88ebf2613c5'::uuid, 'https://www.oist.jp/admissions/research-internship/apply-research-internship', 'https://www.oist.jp/admissions/research-internship/program-description', 'portal'),
  -- Heidelberg Laureate Forum 2027 — Almanya
  ('9ed551ed-9328-5394-b604-8ce0612e73d5'::uuid, 'https://application.heidelberg-laureate-forum.org/site/index.php', 'https://www.heidelberg-laureate-forum.org/young-researchers/', 'portal'),
  -- PASC27 Öğrenci Yol Desteği — İsviçre
  ('b2b79fd7-078a-5f87-a548-284e574dd79d'::uuid, 'https://forms.cloud.microsoft/Pages/ResponsePage.aspx?id=7KY0lmaio0WrFHTEIR_Fgn6IBfzZZj5JkyWF6UhpmaNUNUc3TFNMMzEzU1cySUtRU0dLMlJaQjM2Si4u', 'https://pasc-conference.org/pasc27/about/student-travel-grants/', 'online_form'),
  -- FASPE Meslek Etiği Fellowship’i 2027 — Almanya ve Polonya
  ('abc3912e-0ecb-5fdc-a859-d37edc723496'::uuid, 'https://faspe2.submittable.com/submit', 'https://www.faspe-ethics.org/how-to-apply/', 'online_form'),
  -- Asia House Fellowship 2027/28 (uzaktan)
  ('639e9be7-8fca-5e9c-a14e-644bf1874b44'::uuid, 'https://apply.workable.com/asia-house/j/267FD33EF8/apply/', 'https://www.asiahouse.org/fellowship-programme/', 'online_form'),
  -- Knight Bilim Gazeteciliği Fellowship’i 2027/28 — MIT
  ('e0c60f7c-1ec4-569b-b87f-e88c583958be'::uuid, 'https://ksj.submittable.com/submit/d510e3e3-6ffa-47e4-a52f-914ef8c8b44b/view', 'https://ksj.mit.edu/fellowships/academic-year-fellowship/', 'online_form'),
  -- Erasmus Mundus: Çevre Ekonomisi (M3EP)
  ('d2c08932-d324-5b22-a6ec-f7b361c30575'::uuid, 'https://dans.stads.dk/SelfUserRegistration/faces/WelcomePage.jspx', 'https://m3ep.eu/admission-scholarships/', 'portal'),
  -- Erasmus Mundus: Dans ve Hareket (Choreomundus)
  ('e42be7b1-d70f-5fb3-adbd-903b21ac3dd7'::uuid, 'https://vytautasmagnus.dreamapply.com/courses/course/175-joint-master-degree-choreomundus---erasmus-mundus-master-dance-and-movement-practical-knowledge-and-heritage', 'https://choreomundus.org/for-applicants/deadlines/', 'portal'),
  -- Erasmus Mundus: Altyapılarda Risk Yönetimi (NORISK)
  ('f9102e1d-399b-5e6a-95cb-c4d3af9f8457'::uuid, 'https://www.cognitoforms.com/Norisk1/_20272028ApplicationFormFirstCall', 'https://msc-norisk.org/applications/', 'online_form'),
  -- Erasmus Mundus: Avrupa Kültürü ve Toplumu (Euroculture)
  ('7f5aea4c-48e0-5c54-b817-7c962cbcade0'::uuid, 'https://fd13.formdesk.com/rug/oat_main', 'https://www.euroculturemaster.eu/application-procedure', 'online_form')
) as y(id, official_url, details_url, application_method)
where o.id = y.id
  and o.is_active;
