-- ============================================================
-- 133 · "Hariç tut" + her alanda birden çok seçim
-- ============================================================
--   • p_exclude: {"countries":[],"categories":[],"study_levels":[],"fields":[],
--     "languages":[]} — bu değerler sonuçlardan çıkarılır, asla gevşetilmez.
--   • Ülke, tür, kademe ve bölüm de dil gibi virgülle ayrılmış liste alır.
-- Yeni parametre eklendiği için fonksiyon silinip yeniden kurulur (iki imza yan
-- yana kalırsa çağrı belirsiz olur). Eski arayüzün 8 parametreli çağrısı çalışmaya
-- devam eder. Aynı kural src/lib/verified-fallback.ts içinde. Tekrar çalıştırılabilir.
-- ============================================================

begin;

drop function if exists public.match_opportunities(text,text,text,integer,text,text,text,text);
drop function if exists public.match_opportunities(text,text,text,integer,text,text,text,text,jsonb);

CREATE FUNCTION public.match_opportunities(p_host_country text DEFAULT NULL::text, p_category_slug text DEFAULT NULL::text, p_citizenship text DEFAULT 'TR'::text, p_age integer DEFAULT NULL::integer, p_study_level text DEFAULT NULL::text, p_highest_edu text DEFAULT NULL::text, p_field text DEFAULT NULL::text, p_language text DEFAULT NULL::text, p_exclude jsonb DEFAULT NULL::jsonb) RETURNS TABLE(id uuid, title text, official_url text, deadline date, deadline_notes text, host_countries text[], funding_type text, funding_notes text, eligibility_notes text, language_requirement text, age_min integer, age_max integer, category_slug text, category_label_tr text, category_color text, documents json, is_featured boolean, days_until_deadline integer, submitted_by_nickname text, last_url_check_at timestamp with time zone, last_url_check_status integer, summary_tr text, eligibility_notes_tr text, details_url text, application_route_status text, application_method text, application_url_verified_at timestamp with time zone)
    LANGUAGE sql STABLE
    SET search_path TO 'public'
    AS $$
  with haric as (
    select
      array(select jsonb_array_elements_text(coalesce(p_exclude->'countries', '[]'))) as countries,
      array(select jsonb_array_elements_text(coalesce(p_exclude->'categories', '[]'))) as categories,
      array(select jsonb_array_elements_text(coalesce(p_exclude->'study_levels', '[]'))) as study_levels,
      array(select jsonb_array_elements_text(coalesce(p_exclude->'fields', '[]'))) as fields,
      array(select jsonb_array_elements_text(coalesce(p_exclude->'languages', '[]'))) as languages
  )
  select
    oc.id, oc.title, oc.official_url, oc.deadline, oc.deadline_notes,
    oc.host_countries, oc.funding_type, oc.funding_notes, oc.eligibility_notes,
    oc.language_requirement, oc.age_min, oc.age_max, oc.category_slug,
    oc.category_label_tr, oc.category_color, oc.documents, oc.is_featured,
    case when oc.deadline is null then null else (oc.deadline - current_date)::int end,
    opp.submitted_by_nickname, opp.last_url_check_at, opp.last_url_check_status,
    opp.summary_tr, opp.eligibility_notes_tr, opp.details_url,
    opp.application_route_status, opp.application_method,
    opp.application_url_verified_at
  from public.opportunity_cards oc
  join public.opportunities opp on opp.id = oc.id
  cross join haric
  where opp.is_active = true
    and (((opp.application_route_status = 'verified'
      and nullif(btrim(opp.official_url), '') is not null
      and nullif(btrim(opp.application_url_final), '') is not null
      and opp.application_url_verified_at is not null))
      or (opp.application_route_status = 'guided'
      and nullif(btrim(opp.details_url), '') is not null))
    and oc.category_slug is not null

    -- ── KATI ────────────────────────────────────────────────────
    and (p_host_country is null or string_to_array(p_host_country, ',') && oc.host_countries)
    and (p_category_slug is null or oc.category_slug = any(string_to_array(p_category_slug, ',')))
    and (p_citizenship is null
      or oc.eligible_citizenships is null
      or oc.eligible_citizenships = '{}'
      or 'all' = any(oc.eligible_citizenships)
      or p_citizenship = any(oc.eligible_citizenships))
    and (p_age is null or oc.age_min is null or oc.age_min <= p_age)
    and (p_age is null or oc.age_max is null or oc.age_max >= p_age)

    -- ── ESNEK: kayıt belirtmemişse elemez ───────────────────────
    and (p_study_level is null or 'any' = any(string_to_array(p_study_level, ','))
      or oc.study_level is null or oc.study_level = '{}'
      or 'any' = any(oc.study_level) or string_to_array(p_study_level, ',') && oc.study_level)

    and (p_highest_edu is null
      or p_highest_edu not in ('lise', 'on_lisans')
      or oc.study_level is null or oc.study_level = '{}'
      or 'any' = any(oc.study_level)
      or 'bachelor' = any(oc.study_level))

    and (p_field is null
      or oc.target_fields is null or oc.target_fields = '{}'
      or 'all' = any(oc.target_fields) or string_to_array(p_field, ',') && oc.target_fields)

    and (p_language is null
      or opp.required_languages is null or opp.required_languages = '{}'
      or 'all' = any(opp.required_languages)
      or opp.required_languages && string_to_array(lower(p_language), ','))

    -- ── HARİÇ TUT ───────────────────────────────────────────────
    -- Bir ülkesi hariç olan kayıt tümüyle elenir. Kademe, bölüm ve dilde kayıt
    -- yalnız hariç tutulanları kabul ediyorsa elenir; şart yazmayan kalır.
    and not (coalesce(oc.host_countries, '{}') && haric.countries)
    and not (oc.category_slug = any(haric.categories))
    and not (cardinality(coalesce(oc.study_level, '{}')) > 0
      and coalesce(oc.study_level, '{}') <@ haric.study_levels)
    and not (cardinality(coalesce(oc.target_fields, '{}')) > 0
      and coalesce(oc.target_fields, '{}') <@ haric.fields)
    and not (cardinality(coalesce(opp.required_languages, '{}')) > 0
      and coalesce(opp.required_languages, '{}') <@ haric.languages)

    and (oc.deadline is null or oc.deadline >= current_date)
  order by oc.is_featured desc,
    case when oc.deadline is null then 1 else 0 end,
    oc.deadline asc
$$;

revoke execute on function public.match_opportunities(text,text,text,integer,text,text,text,text,jsonb) from public;
grant execute on function public.match_opportunities(text,text,text,integer,text,text,text,text,jsonb) to anon, authenticated, service_role;

notify pgrst, 'reload schema';

commit;
