-- ============================================================
-- 135 · ESC ilan adresleri: /placement/ → /opportunity/
-- ============================================================
-- Avrupa Gençlik Portalı eski /placement/ adreslerine 502 veriyor; aynı ilan
-- /opportunity/ altında açık. Bekleyen adaylar bu yüzden hiç
-- değerlendirilemiyordu. Tekrar çalıştırılabilir.
-- ============================================================

update public.submissions
set url = replace(url, '/solidarity/placement/', '/solidarity/opportunity/'),
    details_url = replace(details_url, '/solidarity/placement/', '/solidarity/opportunity/'),
    source_url = replace(source_url, '/solidarity/placement/', '/solidarity/opportunity/'),
    admin_note = case when admin_note like '[ajan] TEKRAR:%' then null else admin_note end
where concat_ws(' ', url, details_url, source_url) like '%youth.europa.eu/solidarity/placement/%';

update public.opportunities
set official_url = replace(official_url, '/solidarity/placement/', '/solidarity/opportunity/'),
    details_url = replace(details_url, '/solidarity/placement/', '/solidarity/opportunity/'),
    source_url = replace(source_url, '/solidarity/placement/', '/solidarity/opportunity/')
where concat_ws(' ', official_url, details_url, source_url) like '%youth.europa.eu/solidarity/placement/%';
