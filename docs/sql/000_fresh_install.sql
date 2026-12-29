-- ============================================================
-- 000 · Sıfırdan kurulum (şema + yetkiler + kategoriler)
-- ============================================================
-- Boş bir Supabase projesinde bir kez çalıştırılır; 001–129'un son hâlidir.
-- İlk 001–003 dosyaları repoya hiç girmediği için temel tablolar sonraki
-- geçişlerden ve uygulama kodundan çıkarıldı. Ardından fırsat kayıtları için
-- 131 çalıştırılır. Var olan veritabanında ÇALIŞTIRMA.
-- begin/commit yok: `psql -1 -f` ile ya da SQL Editor'da tek seferde çalıştır.
-- ============================================================

SET LOCAL check_function_bodies = off;

CREATE FUNCTION public.agent_approve_submission(p_id uuid, p_validation jsonb) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $_$
declare
  sub record;
  new_opp_id uuid;
  v_category_id uuid;
  v_deadline date;
  v_filters jsonb;
begin
  select * into sub
  from public.submissions
  where id = p_id
  for update;

  if not found then
    raise exception 'Submission bulunamadı: %', p_id;
  end if;
  if sub.status <> 'pending' then
    raise exception 'Yalnız pending kayıt otomatik onaylanabilir';
  end if;
  if sub.submission_origin is distinct from 'agent' then
    raise exception 'Yalnız agent kaydı otomatik onaylanabilir';
  end if;

  if char_length(btrim(coalesce(sub.title, ''))) < 8 then
    raise exception 'Otomatik onay engellendi: başlık eksik veya çok kısa';
  end if;
  if coalesce(sub.url, '') !~* '^https?://[^[:space:]]+$' then
    raise exception 'Otomatik onay engellendi: geçerli URL yok';
  end if;
  if nullif(btrim(coalesce(sub.category_slug, '')), '') is null then
    raise exception 'Otomatik onay engellendi: kategori eksik';
  end if;
  if coalesce(cardinality(sub.host_countries), 0) = 0 then
    raise exception 'Otomatik onay engellendi: ülke/global bilgisi eksik';
  end if;
  if sub.funding_type is null
     or sub.funding_type not in ('full', 'partial', 'free', 'stipend') then
    raise exception 'Otomatik onay engellendi: finansman türü eksik/geçersiz';
  end if;
  if char_length(btrim(coalesce(sub.eligibility_notes, ''))) < 20 then
    raise exception 'Otomatik onay engellendi: uygunluk koşulları eksik';
  end if;

  if p_validation is null
     or p_validation->>'durum' is distinct from 'acik'
     or p_validation->>'guven' is distinct from 'yuksek'
     or p_validation->'kategori_uygun' is distinct from 'true'::jsonb
     or p_validation->'tek_firsat' is distinct from 'true'::jsonb
     or p_validation->'son_tarih_dogrulandi' is distinct from 'true'::jsonb
     or p_validation->'finansman_dogrulandi' is distinct from 'true'::jsonb
     or p_validation->'ulke_dogrulandi' is distinct from 'true'::jsonb
     or p_validation->'uygunluk_dogrulandi' is distinct from 'true'::jsonb then
    raise exception 'Otomatik onay engellendi: bütün yayın kanıtları doğrulanmadı';
  end if;

  -- Rota: doğrudan form için model hedefi doğrulamalı; resmî program
  -- sayfası için sayfanın kurumun kendi sayfası olduğunu doğrulamalı.
  if sub.application_route_status = 'verified' then
    if p_validation->'dogrudan_firsat_sayfasi' is distinct from 'true'::jsonb then
      raise exception 'Otomatik onay engellendi: doğrudan başvuru sayfası doğrulanmadı';
    end if;
  elsif sub.application_route_status = 'guided' then
    if p_validation->'resmi_kaynak' is distinct from 'true'::jsonb then
      raise exception 'Otomatik onay engellendi: resmî program sayfası doğrulanmadı';
    end if;
  else
    raise exception 'Otomatik onay engellendi: başvuru rotası yok';
  end if;

  -- Son tarih: submission'a yazılan değer kanıtlanan değerle aynı olmalı.
  v_filters := p_validation->'dogrulanmis_filtreler';
  if jsonb_typeof(v_filters) is distinct from 'object' or not (v_filters ? 'deadline') then
    raise exception 'Otomatik onay engellendi: kanıtlanmış son tarih yok';
  end if;
  begin
    v_deadline := nullif(btrim(coalesce(sub.deadline_text, '')), '')::date;
  exception when others then
    raise exception 'Otomatik onay engellendi: tam ve işlenebilir son tarih yok';
  end;
  if v_deadline is null then
    if p_validation->'surekli_basvuru' is distinct from 'true'::jsonb
       or v_filters->'deadline' is distinct from 'null'::jsonb then
      raise exception 'Otomatik onay engellendi: son tarih yok ve sürekli başvuru kanıtlanmadı';
    end if;
  else
    if v_deadline < current_date then
      raise exception 'Otomatik onay engellendi: son tarih geçmiş (%)', v_deadline;
    end if;
    if v_filters->>'deadline' is distinct from v_deadline::text then
      raise exception 'Otomatik onay engellendi: kayıtlı son tarih kanıtlanan tarihle aynı değil';
    end if;
  end if;

  select id into v_category_id
  from public.categories
  where slug = sub.category_slug
  limit 1;
  if v_category_id is null then
    raise exception 'Otomatik onay engellendi: kategori bulunamadı (%)', sub.category_slug;
  end if;

  new_opp_id := gen_random_uuid();
  insert into public.opportunities (
    id, title, official_url, deadline,
    host_countries, target_countries, eligible_citizenships,
    target_fields, study_level,
    funding_type, funding_notes, eligibility_notes,
    language_requirement, age_min, age_max,
    category_id, is_active, is_featured,
    submitted_by_nickname, submitted_by_submission_id
  ) values (
    new_opp_id, sub.title, sub.url, v_deadline,
    sub.host_countries,
    array['all']::text[],
    coalesce(nullif(sub.eligible_citizenships, '{}'), array['all']),
    coalesce(nullif(sub.target_fields, '{}'), array['all']),
    coalesce(nullif(sub.study_level, '{}'), array['any']),
    sub.funding_type, sub.funding_notes, sub.eligibility_notes,
    sub.language_requirement, sub.age_min, sub.age_max,
    v_category_id, true, false,
    sub.submitter_nickname, p_id
  );

  if sub.documents is not null and sub.documents <> '[]'::jsonb then
    insert into public.documents (opportunity_id, name, is_required, notes)
    select
      new_opp_id,
      (doc->>'name')::text,
      coalesce((doc->>'is_required')::boolean, false),
      (doc->>'notes')::text
    from jsonb_array_elements(sub.documents) as doc;
  end if;

  update public.submissions set
    status = 'approved',
    created_opportunity_id = new_opp_id,
    reviewed_at = now(),
    reviewed_by = null,
    review_stage = 'decided',
    agent_validation = p_validation
  where id = p_id;

  return json_build_object(
    'success', true,
    'opportunity_id', new_opp_id,
    'approved_by', 'agent'
  );
end;
$_$;

CREATE FUNCTION public.approve_submission(p_id uuid) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  sub record;
  new_opp_id uuid;
  v_category_id uuid;
begin
  if not exists (select 1 from public.admins where user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  select * into sub from public.submissions where id = p_id;
  if not found then
    raise exception 'Submission bulunamadı: %', p_id;
  end if;
  if sub.status = 'approved' then
    raise exception 'Bu öneri zaten onaylanmış';
  end if;

  if sub.category_slug is not null then
    select id into v_category_id
    from public.categories
    where slug = sub.category_slug
    limit 1;

    if v_category_id is null then
      raise exception 'Kategori bulunamadı: % (önce kategoriyi düzeltin veya null bırakın)', sub.category_slug;
    end if;
  end if;

  new_opp_id := gen_random_uuid();

  insert into public.opportunities (
    id, title, official_url,
    host_countries, target_countries, eligible_citizenships,
    target_fields, study_level,
    funding_type, funding_notes, eligibility_notes,
    language_requirement, age_min, age_max,
    category_id, is_active, is_featured,
    submitted_by_nickname, submitted_by_submission_id
  ) values (
    new_opp_id,
    sub.title,
    sub.url,
    coalesce(sub.host_countries, '{}'::text[]),
    array['all']::text[],                                             -- hedef ülke: submission'da alan yok
    coalesce(nullif(sub.eligible_citizenships, '{}'), array['all']),   -- 110
    coalesce(nullif(sub.target_fields, '{}'), array['all']),           -- 110
    coalesce(nullif(sub.study_level, '{}'), array['any']),             -- 110 (095'in niyeti)
    coalesce(sub.funding_type, 'free'),
    sub.funding_notes,
    sub.eligibility_notes,
    sub.language_requirement,
    sub.age_min,
    sub.age_max,
    v_category_id,
    true,
    false,
    sub.submitter_nickname,
    p_id
  );

  if sub.deadline_text is not null then
    begin
      update public.opportunities
      set deadline = sub.deadline_text::date
      where id = new_opp_id;
    exception when others then
      update public.opportunities
      set deadline_notes = sub.deadline_text
      where id = new_opp_id;
    end;
  end if;

  if sub.documents is not null and sub.documents <> '[]'::jsonb then
    insert into public.documents (opportunity_id, name, is_required, notes)
    select
      new_opp_id,
      (doc->>'name')::text,
      coalesce((doc->>'is_required')::boolean, false),
      (doc->>'notes')::text
    from jsonb_array_elements(sub.documents) as doc;
  end if;

  update public.submissions set
    status = 'approved',
    created_opportunity_id = new_opp_id,
    reviewed_at = now(),
    reviewed_by = auth.uid()
  where id = p_id;

  return json_build_object(
    'success', true,
    'opportunity_id', new_opp_id
  );
end;
$$;

CREATE FUNCTION public.check_submission_rate_limit() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare
  recent_count integer;
begin
  if new.submitter_ip is not null then
    select count(*) into recent_count
    from submissions
    where submitter_ip = new.submitter_ip
      and created_at > now() - interval '1 minute';

    if recent_count >= 3 then
      raise exception 'Çok fazla öneri gönderildi, lütfen biraz bekleyin';
    end if;
  end if;
  return new;
end;
$$;

CREATE FUNCTION public.copy_verified_application_route() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  route record;
begin
  if new.submitted_by_submission_id is null then
    if coalesce(new.is_active, true)
       and new.application_route_status is distinct from 'verified' then
      raise exception 'Yeni aktif fırsat engellendi: doğrulanmış doğrudan başvuru adımı yok';
    end if;
    return new;
  end if;

  select details_url, source_url, application_route_status, application_method,
         application_url_verified_at, application_url_check_status,
         application_url_final, application_url_evidence, url
  into route
  from public.submissions
  where id = new.submitted_by_submission_id;

  if not found then
    raise exception 'Onay engellendi: submission bulunamadı';
  end if;

  if route.application_route_status = 'verified' then
    if route.application_method is null
       or route.application_url_verified_at is null
       or nullif(btrim(coalesce(route.application_url_final, '')), '') is null then
      raise exception 'Onay engellendi: doğrulanmış doğrudan başvuru adımı eksik';
    end if;
  elsif route.application_route_status = 'guided' then
    if nullif(btrim(coalesce(route.details_url, route.url, '')), '') is null then
      raise exception 'Onay engellendi: resmî program sayfası adresi yok';
    end if;
  else
    raise exception 'Onay engellendi: doğrudan başvuru adımı ya da resmî program sayfası yok';
  end if;

  new.official_url := route.url;
  new.details_url := coalesce(route.details_url, route.url);
  new.source_url := route.source_url;
  new.application_route_status := route.application_route_status;
  new.application_method := route.application_method;
  new.application_url_verified_at := route.application_url_verified_at;
  new.application_url_check_status := route.application_url_check_status;
  new.application_url_final := route.application_url_final;
  new.application_url_evidence := route.application_url_evidence;
  return new;
end;
$$;

CREATE FUNCTION public.copy_verified_submission_languages() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
begin
  if new.submitted_by_submission_id is not null then
    select s.required_languages into new.required_languages
    from public.submissions s
    where s.id = new.submitted_by_submission_id;
  end if;
  return new;
end;
$$;

CREATE FUNCTION public.enforce_agent_two_pass_evidence() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare
  v_key text;
  v_second jsonb;
  v_filters jsonb;
  v_second_filters jsonb;
  v_restricted boolean;
begin
  if new.status = 'approved'
     and old.status = 'pending'
     and new.submission_origin = 'agent'
     and new.reviewed_by is null then
    if new.agent_validation is null then
      raise exception 'Agent onayı engellendi: validation nesnesi yok';
    end if;

    v_second := new.agent_validation->'second_pass';
    if jsonb_typeof(v_second) is distinct from 'object'
       or v_second->>'durum' is distinct from 'acik'
       or v_second->>'guven' is distinct from 'yuksek'
       or v_second->'kategori_uygun' is distinct from 'true'::jsonb
       or v_second->'tek_firsat' is distinct from 'true'::jsonb
       or v_second->'son_tarih_dogrulandi' is distinct from 'true'::jsonb
       or v_second->'finansman_dogrulandi' is distinct from 'true'::jsonb
       or v_second->'ulke_dogrulandi' is distinct from 'true'::jsonb
       or v_second->'uygunluk_dogrulandi' is distinct from 'true'::jsonb then
      raise exception 'Agent onayı engellendi: ikinci denetim olumlu değil';
    end if;

    if new.application_route_status = 'verified' then
      if v_second->'dogrudan_firsat_sayfasi' is distinct from 'true'::jsonb then
        raise exception 'Agent onayı engellendi: ikinci tur doğrudan başvuru sayfasını doğrulamadı';
      end if;
    elsif new.application_route_status = 'guided' then
      if new.agent_validation->'resmi_kaynak' is distinct from 'true'::jsonb
         or v_second->'resmi_kaynak' is distinct from 'true'::jsonb then
        raise exception 'Agent onayı engellendi: resmî program sayfası iki turda doğrulanmadı';
      end if;
    else
      raise exception 'Agent onayı engellendi: başvuru rotası yok';
    end if;

    if coalesce(new.agent_validation->'surekli_basvuru', 'false'::jsonb)
       is distinct from coalesce(v_second->'surekli_basvuru', 'false'::jsonb) then
      raise exception 'Agent onayı engellendi: iki tur sürekli başvuruda uzlaşmadı';
    end if;

    foreach v_key in array array[
      'uyruk_dogrulandi', 'yas_dogrulandi', 'egitim_dogrulandi',
      'dil_dogrulandi', 'bolum_dogrulandi'
    ] loop
      if new.agent_validation->v_key is distinct from 'true'::jsonb
         or v_second->v_key is distinct from 'true'::jsonb then
        raise exception 'Agent onayı engellendi: % iki turda doğrulanmadı', v_key;
      end if;
    end loop;

    v_filters := new.agent_validation->'dogrulanmis_filtreler';
    v_second_filters := v_second->'dogrulanmis_filtreler';
    if jsonb_typeof(v_filters) is distinct from 'object'
       or jsonb_typeof(v_second_filters) is distinct from 'object'
       or v_filters is distinct from v_second_filters then
      raise exception 'Agent onayı engellendi: iki tur filtre değerlerinde uzlaşmadı';
    end if;

    foreach v_key in array array[
      'host_countries', 'eligible_citizenships', 'age_min', 'age_max',
      'study_level', 'language_requirement', 'required_languages', 'target_fields',
      'deadline'
    ] loop
      if not (v_filters ? v_key) then
        raise exception 'Agent onayı engellendi: % filtre değeri yok', v_key;
      end if;
    end loop;

    if to_jsonb(new.host_countries) is distinct from v_filters->'host_countries'
       or to_jsonb(new.eligible_citizenships) is distinct from v_filters->'eligible_citizenships'
       or coalesce(to_jsonb(new.age_min), 'null'::jsonb) is distinct from v_filters->'age_min'
       or coalesce(to_jsonb(new.age_max), 'null'::jsonb) is distinct from v_filters->'age_max'
       or to_jsonb(new.study_level) is distinct from v_filters->'study_level'
       or coalesce(to_jsonb(new.language_requirement), 'null'::jsonb) is distinct from v_filters->'language_requirement'
       or to_jsonb(new.required_languages) is distinct from v_filters->'required_languages'
       or to_jsonb(new.target_fields) is distinct from v_filters->'target_fields' then
      raise exception 'Agent onayı engellendi: kayıtlı filtreler kanıtlanan değerlerle aynı değil';
    end if;

    -- Yayın kanıtları her zaman alıntı ister; kullanıcı filtreleri yalnız
    -- bir KISIT yazıldığında. Kısıtsız değer sayfanın sessizliğinden gelir.
    foreach v_key in array array[
      'guncellik', 'son_tarih', 'kategori', 'finansman', 'ulke', 'uygunluk',
      'uyruk', 'yas', 'egitim', 'dil', 'bolum'
    ] loop
      v_restricted := case v_key
        when 'uyruk' then v_filters->'eligible_citizenships' is distinct from '["all"]'::jsonb
        when 'yas' then v_filters->'age_min' is distinct from 'null'::jsonb
                     or v_filters->'age_max' is distinct from 'null'::jsonb
        when 'egitim' then v_filters->'study_level' is distinct from '["any"]'::jsonb
        when 'dil' then v_filters->'required_languages' is distinct from '["all"]'::jsonb
                     or v_filters->'language_requirement' is distinct from 'null'::jsonb
        when 'bolum' then v_filters->'target_fields' is distinct from '["all"]'::jsonb
        else true
      end;
      if not v_restricted then
        continue;
      end if;
      if char_length(btrim(coalesce(
           new.agent_validation->'kanitlar'->>v_key, ''))) < 5 then
        raise exception 'Agent onayı engellendi: ilk tur % kanıtı yok', v_key;
      end if;
      if char_length(btrim(coalesce(
           v_second->'kanitlar'->>v_key, ''))) < 5 then
        raise exception 'Agent onayı engellendi: ikinci tur % kanıtı yok', v_key;
      end if;
    end loop;
  end if;
  return new;
end;
$$;

CREATE FUNCTION public.get_admin_stats() RETURNS json
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  v_subscribers_count integer := 0;
begin
  if not exists (select 1 from public.admins where user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  -- subscribers tablosu opsiyonel; yoksa 0 dön
  begin
    select count(*) into v_subscribers_count from public.subscribers;
  exception when undefined_table then
    v_subscribers_count := 0;
  end;

  return json_build_object(
    'pending_count',        (select count(*) from public.submissions where status = 'pending'),
    'approved_this_week',   (select count(*) from public.submissions
                              where status = 'approved'
                                and reviewed_at >= date_trunc('week', now())),
    'submissions_total',    (select count(*) from public.submissions),
    'opportunities_total',  (select count(*) from public.opportunities where is_active is true),
    'subscribers_total',    v_subscribers_count,
    'never_url_checked',    (select count(*) from public.opportunities
                              where last_url_check_at is null),
    'never_verified',       (select count(*) from public.opportunities
                              where last_verified_at is null)
  );
end;
$$;

CREATE FUNCTION public.get_agent_evaluation_queue(p_batch_id uuid DEFAULT NULL::uuid) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  v_batch public.agent_evaluation_batches%rowtype;
  v_cases jsonb;
  v_total integer;
  v_labeled integer;
  v_auto_decided integer;
  v_comparable integer;
  v_correct integer;
  v_false_approvals integer;
  v_agent_approvals integer;
  v_true_approvals integer;
begin
  if not exists (select 1 from public.admins where user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  if p_batch_id is null then
    select * into v_batch
    from public.agent_evaluation_batches
    where status in ('ready', 'completed')
    order by created_at desc
    limit 1;
  else
    select * into v_batch
    from public.agent_evaluation_batches
    where id = p_batch_id;
  end if;

  if not found then
    return jsonb_build_object('batch', null, 'cases', '[]'::jsonb, 'summary', null);
  end if;

  select
    count(*)::integer,
    count(*) filter (where human_decision is not null)::integer,
    count(*) filter (where agent_decision in ('approve', 'reject'))::integer,
    count(*) filter (
      where human_decision is not null and agent_decision in ('approve', 'reject')
    )::integer,
    count(*) filter (
      where (agent_decision = 'approve' and human_decision = 'approve')
         or (agent_decision = 'reject' and human_decision = 'reject')
    )::integer,
    count(*) filter (
      where agent_decision = 'approve' and human_decision = 'reject'
    )::integer,
    count(*) filter (
      where agent_decision = 'approve' and human_decision is not null
    )::integer,
    count(*) filter (
      where agent_decision = 'approve' and human_decision = 'approve'
    )::integer
  into v_total, v_labeled, v_auto_decided, v_comparable, v_correct,
       v_false_approvals, v_agent_approvals, v_true_approvals
  from public.agent_evaluation_cases
  where batch_id = v_batch.id;

  select coalesce(jsonb_agg(
    jsonb_build_object(
      'id', c.id,
      'snapshot', c.submission_snapshot,
      'source_nickname', c.source_nickname,
      'category_slug', c.category_slug,
      'human_decision', c.human_decision,
      'human_reason_code', c.human_reason_code,
      'human_note', c.human_note,
      'labeled_at', c.labeled_at,
      'agent_decision', case when c.human_decision is null then null else c.agent_decision end,
      'agent_reason', case when c.human_decision is null then null else c.agent_reason end,
      'agent_outcome', case when c.human_decision is null then null else c.agent_outcome end,
      'is_match', case
        when c.human_decision is null or c.agent_decision not in ('approve', 'reject') then null
        else c.agent_decision = c.human_decision
      end
    )
    order by c.labeled_at nulls first, c.evaluated_at
  ), '[]'::jsonb)
  into v_cases
  from public.agent_evaluation_cases c
  where c.batch_id = v_batch.id;

  return jsonb_build_object(
    'batch', jsonb_build_object(
      'id', v_batch.id,
      'name', v_batch.name,
      'status', v_batch.status,
      'model', v_batch.model,
      'created_at', v_batch.created_at
    ),
    'cases', v_cases,
    'summary', jsonb_build_object(
      'total', v_total,
      'labeled', v_labeled,
      'auto_decided', v_auto_decided,
      'comparable', v_comparable,
      'correct', v_correct,
      'false_approvals', v_false_approvals,
      'coverage_percent', case when v_total = 0 then null
        else round(100.0 * v_auto_decided / v_total, 1) end,
      'accuracy_percent', case when v_comparable = 0 then null
        else round(100.0 * v_correct / v_comparable, 1) end,
      'approval_precision_percent', case when v_agent_approvals = 0 then null
        else round(100.0 * v_true_approvals / v_agent_approvals, 1) end
    )
  );
end;
$$;

CREATE FUNCTION public.get_filter_options() RETURNS json
    LANGUAGE sql STABLE
    SET search_path TO 'public'
    AS $$
  select json_build_object(
    'fields', (
      select coalesce(
        array_agg(distinct f order by f),
        array[]::text[]
      )
      from opportunity_cards, unnest(target_fields) as f
      where f <> 'all'
        and (deadline is null or deadline >= current_date)
    ),
    'languages', (
      select coalesce(
        array_agg(distinct language_requirement order by language_requirement),
        array[]::text[]
      )
      from opportunity_cards
      where language_requirement is not null
        and (deadline is null or deadline >= current_date)
    )
  )
$$;

CREATE FUNCTION public.get_opportunity_link_audit() RETURNS TABLE(id uuid, title text, official_url text, is_active boolean, deadline date, last_url_check_at timestamp with time zone, last_url_check_status integer, last_url_check_error text, last_url_check_final_url text, last_verified_at timestamp with time zone)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  return query
  select
    o.id,
    o.title,
    o.official_url,
    o.is_active,
    o.deadline,
    o.last_url_check_at,
    o.last_url_check_status,
    o.last_url_check_error,
    o.last_url_check_final_url,
    o.last_verified_at
  from public.opportunities o
  order by o.last_url_check_at asc nulls first, o.title asc;
end;
$$;

CREATE FUNCTION public.get_opportunity_review_queue() RETURNS TABLE(id uuid, title text, official_url text, is_active boolean, review_flag text, review_note text, review_flagged_at timestamp with time zone, age_min integer, age_max integer, host_countries text[], eligible_citizenships text[], eligibility_notes text)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  return query
  select o.id, o.title, o.official_url, o.is_active,
         o.review_flag, o.review_note, o.review_flagged_at,
         o.age_min, o.age_max, o.host_countries, o.eligible_citizenships,
         o.eligibility_notes
  from public.opportunities o
  where o.review_flag is not null
  order by o.review_flagged_at desc nulls last, o.title asc;
end;
$$;

CREATE FUNCTION public.get_submission_stats() RETURNS json
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select json_build_object(
    'pending_count', (select count(*) from submissions where status = 'pending'),
    'approved_this_week', (
      select count(*) from submissions
      where status = 'approved'
        and reviewed_at >= date_trunc('week', now())
    ),
    'total', (select count(*) from submissions)
  )
$$;

CREATE FUNCTION public.label_agent_evaluation_case(p_id uuid, p_decision text, p_note text DEFAULT NULL::text) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  v_batch_id uuid;
  v_reason_code text;
begin
  if not exists (select 1 from public.admins where user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;
  if p_decision not in ('approve', 'reject') then
    raise exception 'Karar approve veya reject olmalıdır';
  end if;

  if p_decision = 'reject' then
    v_reason_code := substring(coalesce(p_note, '')
      from '^\[insan\][[:space:]]+RED:([a-z0-9_]+)');
    if v_reason_code is null then
      raise exception 'Red nedeni seçilmelidir';
    end if;
  end if;

  update public.agent_evaluation_cases
  set human_decision = p_decision,
      human_reason_code = v_reason_code,
      human_note = nullif(btrim(p_note), ''),
      labeled_by = auth.uid(),
      labeled_at = now()
  where id = p_id and human_decision is null
  returning batch_id into v_batch_id;

  if not found then
    raise exception 'Kayıt bulunamadı veya daha önce etiketlendi';
  end if;

  if not exists (
    select 1 from public.agent_evaluation_cases
    where batch_id = v_batch_id and human_decision is null
  ) then
    update public.agent_evaluation_batches
    set status = 'completed', completed_at = now()
    where id = v_batch_id;
  end if;

  return jsonb_build_object('success', true, 'batch_id', v_batch_id);
end;
$$;

CREATE FUNCTION public.mark_opportunity_verified(p_id uuid) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  n integer;
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  update public.opportunities
  set last_verified_at = now()
  where public.opportunities.id = p_id;

  get diagnostics n = row_count;
  if n = 0 then
    raise exception 'Fırsat bulunamadı: %', p_id;
  end if;

  return json_build_object('success', true, 'verified_at', now());
end;
$$;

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

CREATE FUNCTION public.pick_opportunities_for_url_check(p_limit integer DEFAULT 5) RETURNS TABLE(id uuid, official_url text)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  if p_limit is null or p_limit < 1 then
    p_limit := 5;
  elsif p_limit > 20 then
    p_limit := 20;
  end if;

  return query
  select o.id, o.official_url
  from public.opportunities o
  where coalesce(trim(o.official_url), '') <> ''
  order by o.last_url_check_at asc nulls first, o.title asc
  limit p_limit;
end;
$$;

CREATE FUNCTION public.record_opportunity_url_check(p_id uuid, p_http_status integer, p_error text, p_final_url text) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  n integer;
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  update public.opportunities
  set
    last_url_check_at = now(),
    last_url_check_status = p_http_status,
    last_url_check_error = nullif(trim(p_error), ''),
    last_url_check_final_url = nullif(trim(p_final_url), '')
  where public.opportunities.id = p_id;

  get diagnostics n = row_count;
  if n = 0 then
    raise exception 'Fırsat bulunamadı: %', p_id;
  end if;

  return json_build_object('success', true);
end;
$$;

CREATE FUNCTION public.record_submission_review_event() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  v_decision text;
  v_actor text;
  v_reason_code text;
begin
  if old.status is not distinct from new.status
     and old.review_stage is not distinct from new.review_stage then
    return new;
  end if;

  v_decision := case
    when new.status = 'approved' then 'approved'
    when new.status = 'rejected' then 'rejected'
    when new.review_stage = 'agent_revision'
         and old.review_stage is distinct from 'agent_revision'
      then 'revision_requested'
    when old.review_stage = 'agent_revision'
         and new.review_stage = 'human_review'
      then 'revised'
    when new.status = 'needs_revision' then 'revision_requested'
    when old.status = 'needs_revision' and new.status = 'pending' then 'revised'
    when new.review_stage = 'agent_uncertain' then 'uncertain'
    else null
  end;
  if v_decision is null then return new; end if;

  v_actor := case
    when old.review_stage = 'agent_revision'
         and new.review_stage = 'human_review' then 'agent'
    when old.status = 'needs_revision' and new.status = 'pending' then 'submitter'
    when new.reviewed_by is not null then 'human'
    when new.submission_origin = 'agent' then 'agent'
    else 'system'
  end;

  v_reason_code := substring(coalesce(new.admin_note, '')
    from '^\[insan\][[:space:]]+RED:([a-z0-9_]+)');

  insert into public.submission_review_events (
    submission_id, actor_type, actor_user_id, decision, reason_code, reason_text,
    source_nickname, category_slug, submission_snapshot, created_at
  ) values (
    new.id, v_actor, new.reviewed_by, v_decision, v_reason_code,
    nullif(new.admin_note, ''),
    coalesce(nullif(new.submitter_nickname, ''), 'manual/unknown'),
    coalesce(nullif(new.category_slug, ''), 'unknown'),
    to_jsonb(new), coalesce(new.reviewed_at, now())
  );
  return new;
end;
$$;

CREATE FUNCTION public.reject_submission(p_id uuid, p_note text) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if not exists (select 1 from public.admins where user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  if nullif(btrim(p_note), '') is null then
    raise exception 'Red sebebi zorunludur';
  end if;

  update public.submissions set
    status = 'rejected',
    admin_note = btrim(p_note),
    reviewed_at = now(),
    reviewed_by = auth.uid()
  where id = p_id;

  if not found then
    raise exception 'Submission bulunamadı: %', p_id;
  end if;

  return json_build_object('success', true);
end;
$$;

CREATE FUNCTION public.remember_agent_evaluation_rejection() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if old.human_decision is null
     and new.human_decision = 'reject'
     and new.human_reason_code is not null then
    insert into public.agent_memories (
      source_nickname, category_slug, reason_code, summary,
      evidence_count, weight, first_evidence_at, last_evidence_at, updated_at
    ) values (
      new.source_nickname, new.category_slug, new.human_reason_code,
      coalesce(nullif(new.human_note, ''), new.human_reason_code),
      1, 'example', new.labeled_at, new.labeled_at, now()
    )
    on conflict (source_nickname, category_slug, reason_code) do update set
      evidence_count = public.agent_memories.evidence_count + 1,
      summary = excluded.summary,
      weight = case
        when public.agent_memories.evidence_count + 1 >= 5 then 'strong'
        when public.agent_memories.evidence_count + 1 >= 3 then 'warning'
        else 'example'
      end,
      active = true,
      last_evidence_at = excluded.last_evidence_at,
      updated_at = now();
  end if;
  return new;
end;
$$;

CREATE FUNCTION public.remember_human_rejection() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if new.actor_type = 'human'
     and new.decision = 'rejected'
     and new.reason_code is not null then
    insert into public.agent_memories (
      source_nickname, category_slug, reason_code, summary,
      evidence_count, weight, first_evidence_at, last_evidence_at, updated_at
    ) values (
      new.source_nickname, new.category_slug, new.reason_code,
      coalesce(nullif(new.reason_text, ''), new.reason_code),
      1, 'example', new.created_at, new.created_at, now()
    )
    on conflict (source_nickname, category_slug, reason_code) do update set
      evidence_count = public.agent_memories.evidence_count + 1,
      summary = excluded.summary,
      weight = case
        when public.agent_memories.evidence_count + 1 >= 5 then 'strong'
        when public.agent_memories.evidence_count + 1 >= 3 then 'warning'
        else 'example'
      end,
      active = true,
      last_evidence_at = excluded.last_evidence_at,
      updated_at = now();
  end if;
  return new;
end;
$$;

CREATE FUNCTION public.request_revision(p_id uuid, p_note text) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  v_note text := btrim(coalesce(p_note, ''));
begin
  if not exists (select 1 from public.admins where user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;
  if v_note = '' then
    raise exception 'Agent revize notu zorunludur';
  end if;

  update public.submissions set
    status = 'pending',
    review_stage = 'agent_revision',
    admin_note = '[insan] REVİZE İSTENDİ: ' || v_note,
    reviewed_at = now(),
    reviewed_by = auth.uid()
  where id = p_id
    and submission_origin = 'human'
    and status = 'pending'
    and review_stage = 'human_review';

  if not found then
    raise exception 'Yalnız insan incelemesindeki kullanıcı kaydı agenta gönderilebilir';
  end if;
  return json_build_object('success', true, 'review_stage', 'agent_revision');
end;
$$;

CREATE FUNCTION public.resolve_opportunity_review(p_id uuid) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare
  n integer;
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Yetkisiz: admin değilsiniz';
  end if;

  update public.opportunities
  set review_flag = null,
      review_note = null,
      review_flagged_at = null
  where public.opportunities.id = p_id
    and public.opportunities.review_flag is not null;

  get diagnostics n = row_count;
  if n = 0 then
    raise exception 'İncelemede böyle bir fırsat yok: %', p_id;
  end if;

  return json_build_object('success', true, 'resolved_at', now());
end;
$$;

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
begin
  new.updated_at := now();
  return new;
end;
$$;

CREATE FUNCTION public.submit_human_opportunity(p_ip inet, p_payload jsonb) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $_$
declare
  v_dakika integer;
  v_gun    integer;
  v_id     uuid;
  v_url    text := btrim(coalesce(p_payload->>'url', ''));
  v_title  text := btrim(coalesce(p_payload->>'title', ''));
begin
  if p_ip is null then
    raise exception 'IP belirlenemedi' using errcode = 'check_violation';
  end if;
  if v_title = '' or v_url = '' then
    raise exception 'Başlık ve bağlantı zorunlu' using errcode = 'check_violation';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(host(p_ip), 0));

  select
    count(*) filter (where created_at > now() - interval '1 minute'),
    count(*) filter (where created_at > now() - interval '1 day')
  into v_dakika, v_gun
  from public.submissions
  where submitter_ip = p_ip;

  if v_dakika >= 3 then
    raise exception 'Çok hızlı gönderiyorsun, bir dakika bekle'
      using errcode = '53400';
  end if;
  if v_gun >= 20 then
    raise exception 'Bugünlük gönderim sınırına ulaştın'
      using errcode = '53400';
  end if;

  insert into public.submissions (
    title, url, category_slug, submitter_nickname, submitter_email,
    host_countries, deadline_text, funding_type,
    age_min, age_max, study_level, eligible_citizenships,
    eligibility_notes, language_requirement, description, submitter_ip,
    submission_origin, review_stage
  ) values (
    v_title,
    v_url,
    nullif(btrim(coalesce(p_payload->>'category_slug', '')), ''),
    nullif(btrim(coalesce(p_payload->>'submitter_nickname', '')), ''),
    nullif(btrim(coalesce(p_payload->>'submitter_email', '')), ''),
    coalesce(
      (select array_agg(upper(btrim(x)))
         from jsonb_array_elements_text(
           case when jsonb_typeof(p_payload->'host_countries') = 'array'
                then p_payload->'host_countries' else '[]'::jsonb end) as t(x)
         where btrim(x) <> ''),
      '{}'::text[]),
    nullif(btrim(coalesce(p_payload->>'deadline_text', '')), ''),
    nullif(btrim(coalesce(p_payload->>'funding_type', '')), ''),
    case when p_payload->>'age_min' ~ '^[0-9]+$' then (p_payload->>'age_min')::integer else null end,
    case when p_payload->>'age_max' ~ '^[0-9]+$' then (p_payload->>'age_max')::integer else null end,
    case when jsonb_typeof(p_payload->'study_level') = 'array'
         then (select array_agg(lower(btrim(x)))
                 from jsonb_array_elements_text(p_payload->'study_level') as t(x)
                 where btrim(x) <> '')
         else null end,
    case when jsonb_typeof(p_payload->'eligible_citizenships') = 'array'
         then (select array_agg(upper(btrim(x)))
                 from jsonb_array_elements_text(p_payload->'eligible_citizenships') as t(x)
                 where btrim(x) <> '')
         else null end,
    nullif(btrim(coalesce(p_payload->>'eligibility_notes', '')), ''),
    nullif(btrim(coalesce(p_payload->>'language_requirement', '')), ''),
    nullif(btrim(coalesce(p_payload->>'description', '')), ''),
    p_ip,
    'human',
    'human_review'
  )
  returning id into v_id;

  return json_build_object('success', true, 'id', v_id);
end;
$_$;

CREATE FUNCTION public.subscribe_email(p_ip inet, p_email text, p_snapshot jsonb DEFAULT NULL::jsonb) RETURNS json
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $_$
declare
  v_email   text := lower(btrim(p_email));
  v_minute  int;
  v_day     int;
begin
  if p_ip is null then
    raise exception 'IP belirlenemedi' using errcode = 'check_violation';
  end if;
  -- Kasıtlı olarak basit: amaç doğrulama değil, saçma girdiyi elemek.
  if v_email !~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
     or char_length(v_email) > 254 then
    raise exception 'Geçerli bir e-posta gir' using errcode = 'check_violation';
  end if;

  select
    count(*) filter (where created_at > now() - interval '1 minute'),
    count(*) filter (where created_at > now() - interval '1 day')
  into v_minute, v_day
  from public.subscribers
  where subscriber_ip = p_ip;

  -- 53400 = configuration_limit_exceeded. Route bunu 429'a çeviriyor.
  if v_minute >= 3 then
    raise exception 'Çok hızlı deniyorsun, bir dakika bekle' using errcode = '53400';
  end if;
  if v_day >= 20 then
    raise exception 'Bugünlük kayıt sınırına ulaştın' using errcode = '53400';
  end if;

  insert into public.subscribers (email, search_snapshot, subscriber_ip)
  values (v_email, p_snapshot, p_ip)
  on conflict (email) do update
    set last_seen_at  = now(),
        -- Var olan kaydın snapshot'ı yalnız yenisi doluysa güncellenir.
        search_snapshot = coalesce(excluded.search_snapshot, public.subscribers.search_snapshot);

  return json_build_object('success', true);
end;
$_$;

CREATE FUNCTION public.sync_submission_review_stage() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
begin
  if new.status in ('approved', 'rejected') then
    new.review_stage := 'decided';
  elsif new.status = 'needs_revision' then
    new.review_stage := 'awaiting_revision';
  elsif new.status = 'pending' and new.submission_origin = 'human'
        and new.review_stage not in ('human_review', 'agent_revision') then
    new.review_stage := 'human_review';
  end if;
  return new;
end;
$$;

CREATE TABLE public.admins (
    user_id uuid NOT NULL,
    email text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.agent_evaluation_batches (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    target_size integer NOT NULL,
    status text DEFAULT 'running'::text NOT NULL,
    model text NOT NULL,
    prompt_version text DEFAULT 'two-pass-evidence-v1'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    ready_at timestamp with time zone,
    completed_at timestamp with time zone,
    CONSTRAINT agent_evaluation_batches_status_check CHECK ((status = ANY (ARRAY['running'::text, 'ready'::text, 'completed'::text, 'failed'::text]))),
    CONSTRAINT agent_evaluation_batches_target_size_check CHECK (((target_size >= 1) AND (target_size <= 50)))
);

CREATE TABLE public.agent_evaluation_cases (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    batch_id uuid NOT NULL,
    source_submission_id uuid,
    source_nickname text DEFAULT 'manual/unknown'::text NOT NULL,
    category_slug text DEFAULT 'unknown'::text NOT NULL,
    submission_snapshot jsonb NOT NULL,
    agent_decision text NOT NULL,
    agent_outcome text NOT NULL,
    agent_reason text NOT NULL,
    agent_validation jsonb,
    evaluated_at timestamp with time zone DEFAULT now() NOT NULL,
    human_decision text,
    human_reason_code text,
    human_note text,
    labeled_by uuid,
    labeled_at timestamp with time zone,
    CONSTRAINT agent_evaluation_cases_agent_decision_check CHECK ((agent_decision = ANY (ARRAY['approve'::text, 'reject'::text, 'uncertain'::text, 'retry'::text]))),
    CONSTRAINT agent_evaluation_cases_human_decision_check CHECK ((human_decision = ANY (ARRAY['approve'::text, 'reject'::text])))
);

CREATE TABLE public.agent_memories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    source_nickname text DEFAULT 'manual/unknown'::text NOT NULL,
    category_slug text DEFAULT 'unknown'::text NOT NULL,
    reason_code text NOT NULL,
    summary text NOT NULL,
    evidence_count integer DEFAULT 1 NOT NULL,
    weight text DEFAULT 'example'::text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    first_evidence_at timestamp with time zone DEFAULT now() NOT NULL,
    last_evidence_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT agent_memories_evidence_count_check CHECK ((evidence_count > 0)),
    CONSTRAINT agent_memories_weight_check CHECK ((weight = ANY (ARRAY['example'::text, 'warning'::text, 'strong'::text])))
);

CREATE TABLE public.categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    label_tr text NOT NULL,
    label_en text NOT NULL,
    color text NOT NULL
);

CREATE TABLE public.documents (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    opportunity_id uuid NOT NULL,
    name text NOT NULL,
    is_required boolean DEFAULT true NOT NULL,
    notes text
);

CREATE TABLE public.opportunities (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title text NOT NULL,
    official_url text NOT NULL,
    deadline date,
    deadline_notes text,
    host_countries text[] DEFAULT '{}'::text[] NOT NULL,
    target_countries text[] DEFAULT ARRAY['all'::text] NOT NULL,
    eligible_citizenships text[] DEFAULT ARRAY['all'::text] NOT NULL,
    target_fields text[] DEFAULT ARRAY['all'::text] NOT NULL,
    study_level text[] DEFAULT ARRAY['any'::text] NOT NULL,
    age_min integer,
    age_max integer,
    language_requirement text,
    eligibility_notes text,
    funding_type text NOT NULL,
    funding_notes text,
    category_id uuid,
    is_active boolean DEFAULT true NOT NULL,
    is_featured boolean DEFAULT false NOT NULL,
    is_verified boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    submitted_by_nickname text,
    submitted_by_submission_id uuid,
    last_url_check_at timestamp with time zone,
    last_url_check_status integer,
    last_url_check_error text,
    last_url_check_final_url text,
    last_verified_at timestamp with time zone,
    summary_tr text,
    eligibility_notes_tr text,
    review_flag text,
    review_note text,
    review_flagged_at timestamp with time zone,
    details_url text,
    source_url text,
    application_route_status text DEFAULT 'unverified'::text NOT NULL,
    application_method text,
    application_url_verified_at timestamp with time zone,
    application_url_check_status integer,
    application_url_final text,
    application_url_evidence text,
    required_languages text[],
    CONSTRAINT opportunities_active_requires_category CHECK (((NOT is_active) OR (category_id IS NOT NULL))),
    CONSTRAINT opportunities_application_method_check CHECK (((application_method IS NULL) OR (application_method = ANY (ARRAY['online_form'::text, 'portal'::text, 'email'::text, 'document'::text])))),
    CONSTRAINT opportunities_application_route_status_check CHECK ((application_route_status = ANY (ARRAY['verified'::text, 'guided'::text, 'unverified'::text, 'missing'::text]))),
    CONSTRAINT opportunities_funding_type_check CHECK ((funding_type = ANY (ARRAY['full'::text, 'partial'::text, 'free'::text, 'stipend'::text]))),
    CONSTRAINT opportunities_verified_route_complete_check CHECK (((application_route_status <> 'verified'::text) OR ((application_method IS NOT NULL) AND (application_url_verified_at IS NOT NULL) AND (NULLIF(btrim(application_url_final), ''::text) IS NOT NULL) AND (NULLIF(btrim(official_url), ''::text) IS NOT NULL))))
);

CREATE VIEW public.opportunity_cards WITH (security_invoker='true') AS
 SELECT o.id,
    o.title,
    o.official_url,
    o.deadline,
    o.deadline_notes,
    o.host_countries,
    o.target_countries,
    o.eligible_citizenships,
    o.target_fields,
    o.study_level,
    o.age_min,
    o.age_max,
    o.language_requirement,
    o.eligibility_notes,
    o.funding_type,
    o.funding_notes,
    o.is_featured,
    o.is_active,
    c.slug AS category_slug,
    c.label_tr AS category_label_tr,
    c.color AS category_color,
    COALESCE(( SELECT json_agg(json_build_object('name', d.name, 'is_required', d.is_required, 'notes', d.notes) ORDER BY d.is_required DESC, d.name) AS json_agg
           FROM public.documents d
          WHERE (d.opportunity_id = o.id)), '[]'::json) AS documents
   FROM (public.opportunities o
     LEFT JOIN public.categories c ON ((c.id = o.category_id)))
  WHERE o.is_active;

CREATE TABLE public.submission_review_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    submission_id uuid NOT NULL,
    actor_type text NOT NULL,
    actor_user_id uuid,
    decision text NOT NULL,
    reason_code text,
    reason_text text,
    source_nickname text DEFAULT 'manual/unknown'::text NOT NULL,
    category_slug text DEFAULT 'unknown'::text NOT NULL,
    submission_snapshot jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT submission_review_events_actor_type_check CHECK ((actor_type = ANY (ARRAY['human'::text, 'agent'::text, 'submitter'::text, 'system'::text]))),
    CONSTRAINT submission_review_events_decision_check CHECK ((decision = ANY (ARRAY['approved'::text, 'rejected'::text, 'revision_requested'::text, 'revised'::text, 'uncertain'::text])))
);

CREATE TABLE public.submissions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title text NOT NULL,
    url text NOT NULL,
    category_slug text,
    deadline_text text,
    description text,
    submitter_email text,
    opportunity_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    submitter_nickname text,
    host_countries text[] DEFAULT '{}'::text[],
    funding_type text,
    funding_notes text,
    eligibility_notes text,
    language_requirement text,
    age_min integer,
    age_max integer,
    documents jsonb DEFAULT '[]'::jsonb,
    status text DEFAULT 'pending'::text NOT NULL,
    admin_note text,
    created_opportunity_id uuid,
    reviewed_at timestamp with time zone,
    reviewed_by uuid,
    submitter_ip inet,
    study_level text[],
    submission_origin text DEFAULT 'human'::text NOT NULL,
    review_stage text DEFAULT 'human_review'::text NOT NULL,
    agent_validation jsonb,
    source_url text,
    eligible_citizenships text[],
    target_fields text[],
    details_url text,
    application_route_status text DEFAULT 'unverified'::text NOT NULL,
    application_method text,
    application_url_verified_at timestamp with time zone,
    application_url_check_status integer,
    application_url_final text,
    application_url_evidence text,
    required_languages text[],
    CONSTRAINT submissions_application_method_check CHECK (((application_method IS NULL) OR (application_method = ANY (ARRAY['online_form'::text, 'portal'::text, 'email'::text, 'document'::text])))),
    CONSTRAINT submissions_application_route_status_check CHECK ((application_route_status = ANY (ARRAY['verified'::text, 'guided'::text, 'unverified'::text, 'missing'::text]))),
    CONSTRAINT submissions_origin_check CHECK ((submission_origin = ANY (ARRAY['human'::text, 'agent'::text]))),
    CONSTRAINT submissions_review_stage_check CHECK ((review_stage = ANY (ARRAY['human_review'::text, 'agent_queue'::text, 'agent_revision'::text, 'agent_uncertain'::text, 'awaiting_revision'::text, 'decided'::text]))),
    CONSTRAINT submissions_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'needs_revision'::text, 'rejected'::text]))),
    CONSTRAINT submissions_verified_route_complete_check CHECK (((application_route_status <> 'verified'::text) OR ((application_method IS NOT NULL) AND (application_url_verified_at IS NOT NULL) AND (NULLIF(btrim(application_url_final), ''::text) IS NOT NULL) AND (NULLIF(btrim(url), ''::text) IS NOT NULL))))
);

CREATE TABLE public.subscribers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email text NOT NULL,
    search_snapshot jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    last_seen_at timestamp with time zone DEFAULT now() NOT NULL,
    subscriber_ip inet
);

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_pkey PRIMARY KEY (user_id);

ALTER TABLE ONLY public.agent_evaluation_batches
    ADD CONSTRAINT agent_evaluation_batches_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.agent_evaluation_cases
    ADD CONSTRAINT agent_evaluation_cases_batch_id_source_submission_id_key UNIQUE (batch_id, source_submission_id);

ALTER TABLE ONLY public.agent_evaluation_cases
    ADD CONSTRAINT agent_evaluation_cases_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.agent_memories
    ADD CONSTRAINT agent_memories_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.agent_memories
    ADD CONSTRAINT agent_memories_source_nickname_category_slug_reason_code_key UNIQUE (source_nickname, category_slug, reason_code);

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_slug_key UNIQUE (slug);

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.opportunities
    ADD CONSTRAINT opportunities_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.submission_review_events
    ADD CONSTRAINT submission_review_events_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.submissions
    ADD CONSTRAINT submissions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.subscribers
    ADD CONSTRAINT subscribers_email_key UNIQUE (email);

ALTER TABLE ONLY public.subscribers
    ADD CONSTRAINT subscribers_pkey PRIMARY KEY (id);

CREATE INDEX agent_evaluation_cases_batch_idx ON public.agent_evaluation_cases USING btree (batch_id, labeled_at NULLS FIRST, evaluated_at);

CREATE INDEX documents_opportunity_idx ON public.documents USING btree (opportunity_id);

CREATE INDEX idx_opportunities_last_url_check_at ON public.opportunities USING btree (last_url_check_at NULLS FIRST);

CREATE INDEX idx_review_events_learning ON public.submission_review_events USING btree (actor_type, decision, source_nickname, category_slug, reason_code, created_at DESC);

CREATE INDEX idx_review_events_submission ON public.submission_review_events USING btree (submission_id, created_at DESC);

CREATE INDEX idx_submissions_created_at ON public.submissions USING btree (created_at DESC);

CREATE INDEX idx_submissions_ip_created ON public.submissions USING btree (submitter_ip, created_at DESC) WHERE (submitter_ip IS NOT NULL);

CREATE INDEX idx_submissions_review_queue ON public.submissions USING btree (submission_origin, review_stage, status, created_at);

CREATE INDEX idx_submissions_status ON public.submissions USING btree (status);

CREATE INDEX opportunities_active_deadline_idx ON public.opportunities USING btree (deadline) WHERE is_active;

CREATE INDEX opportunities_category_idx ON public.opportunities USING btree (category_id);

CREATE INDEX opportunities_review_flag_idx ON public.opportunities USING btree (review_flagged_at DESC) WHERE (review_flag IS NOT NULL);

CREATE INDEX subscribers_ip_created_idx ON public.subscribers USING btree (subscriber_ip, created_at DESC) WHERE (subscriber_ip IS NOT NULL);

CREATE TRIGGER trg_agent_two_pass_evidence BEFORE UPDATE OF status, agent_validation ON public.submissions FOR EACH ROW EXECUTE FUNCTION public.enforce_agent_two_pass_evidence();

CREATE TRIGGER trg_copy_verified_application_route BEFORE INSERT ON public.opportunities FOR EACH ROW EXECUTE FUNCTION public.copy_verified_application_route();

CREATE TRIGGER trg_copy_verified_submission_languages BEFORE INSERT ON public.opportunities FOR EACH ROW EXECUTE FUNCTION public.copy_verified_submission_languages();

CREATE TRIGGER trg_opportunities_updated_at BEFORE UPDATE ON public.opportunities FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_record_submission_review_event AFTER UPDATE OF status, review_stage ON public.submissions FOR EACH ROW EXECUTE FUNCTION public.record_submission_review_event();

CREATE TRIGGER trg_remember_agent_evaluation_rejection AFTER UPDATE OF human_decision ON public.agent_evaluation_cases FOR EACH ROW EXECUTE FUNCTION public.remember_agent_evaluation_rejection();

CREATE TRIGGER trg_remember_human_rejection AFTER INSERT ON public.submission_review_events FOR EACH ROW EXECUTE FUNCTION public.remember_human_rejection();

CREATE TRIGGER trg_submission_rate_limit BEFORE INSERT ON public.submissions FOR EACH ROW EXECUTE FUNCTION public.check_submission_rate_limit();

CREATE TRIGGER trg_sync_submission_review_stage BEFORE INSERT OR UPDATE OF status, submission_origin, review_stage ON public.submissions FOR EACH ROW EXECUTE FUNCTION public.sync_submission_review_stage();

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.agent_evaluation_cases
    ADD CONSTRAINT agent_evaluation_cases_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.agent_evaluation_batches(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.agent_evaluation_cases
    ADD CONSTRAINT agent_evaluation_cases_labeled_by_fkey FOREIGN KEY (labeled_by) REFERENCES auth.users(id);

ALTER TABLE ONLY public.agent_evaluation_cases
    ADD CONSTRAINT agent_evaluation_cases_source_submission_id_fkey FOREIGN KEY (source_submission_id) REFERENCES public.submissions(id) ON DELETE SET NULL;

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_opportunity_id_fkey FOREIGN KEY (opportunity_id) REFERENCES public.opportunities(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.opportunities
    ADD CONSTRAINT opportunities_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);

ALTER TABLE ONLY public.submission_review_events
    ADD CONSTRAINT submission_review_events_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES public.submissions(id);

CREATE POLICY "Admins can read agent memories" ON public.agent_memories FOR SELECT USING ((EXISTS ( SELECT 1
   FROM public.admins
  WHERE (admins.user_id = auth.uid()))));

CREATE POLICY "Admins can read own row" ON public.admins FOR SELECT USING ((auth.uid() = user_id));

CREATE POLICY "Admins can read review events" ON public.submission_review_events FOR SELECT USING ((EXISTS ( SELECT 1
   FROM public.admins
  WHERE (admins.user_id = auth.uid()))));

CREATE POLICY "Admins can read submissions" ON public.submissions FOR SELECT USING ((EXISTS ( SELECT 1
   FROM public.admins
  WHERE (admins.user_id = auth.uid()))));

CREATE POLICY "Admins can update submissions" ON public.submissions FOR UPDATE USING ((EXISTS ( SELECT 1
   FROM public.admins
  WHERE (admins.user_id = auth.uid()))));

ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.agent_evaluation_batches ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.agent_evaluation_cases ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.agent_memories ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.opportunities ENABLE ROW LEVEL SECURITY;

CREATE POLICY "public read active opportunities" ON public.opportunities FOR SELECT USING (is_active);

CREATE POLICY "public read categories" ON public.categories FOR SELECT USING (true);

CREATE POLICY "public read documents" ON public.documents FOR SELECT USING ((EXISTS ( SELECT 1
   FROM public.opportunities o
  WHERE ((o.id = documents.opportunity_id) AND o.is_active))));

ALTER TABLE public.submission_review_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.subscribers ENABLE ROW LEVEL SECURITY;

-- ── Yetkiler: Supabase varsayılanlarına güvenmeden, açıkça ────────────────
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM public, anon, authenticated;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM public, anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO service_role;

GRANT SELECT ON public.categories, public.opportunities, public.documents, public.opportunity_cards
  TO anon, authenticated;
GRANT EXECUTE ON FUNCTION
  public.match_opportunities(text,text,text,integer,text,text,text,text,jsonb),
  public.get_filter_options()
  TO anon, authenticated;

-- Admin paneli: satırları RLS, fonksiyonları gövdedeki admin kontrolü sınırlar.
GRANT SELECT ON public.admins, public.submissions, public.submission_review_events, public.agent_memories
  TO authenticated;
GRANT UPDATE ON public.submissions TO authenticated;
GRANT EXECUTE ON FUNCTION
  public.approve_submission(uuid),
  public.reject_submission(uuid,text),
  public.request_revision(uuid,text),
  public.get_admin_stats(),
  public.get_submission_stats(),
  public.get_opportunity_link_audit(),
  public.get_opportunity_review_queue(),
  public.resolve_opportunity_review(uuid),
  public.mark_opportunity_verified(uuid),
  public.pick_opportunities_for_url_check(integer),
  public.record_opportunity_url_check(uuid,integer,text,text),
  public.get_agent_evaluation_queue(uuid),
  public.label_agent_evaluation_case(uuid,text,text)
  TO authenticated;

INSERT INTO public.categories (slug, label_tr, label_en, color) VALUES
  ('scholarship',   'Burs',            'Scholarship',   '#7C5CFF'),
  ('volunteering',  'Gönüllülük',      'Volunteering',  '#FF5FA2'),
  ('youth_project', 'Gençlik Projesi', 'Youth Project', '#9B6BFF'),
  ('internship',    'Staj',            'Internship',    '#5C9EFF'),
  ('summer_school', 'Yaz Okulu',       'Summer School', '#FFB547'),
  ('exchange',      'Değişim',         'Exchange',      '#2BE0C8');
-- Diğer altı tür (araştırma, yarışma, girişimcilik, konferans, fellowship,
-- sanatçı konukluğu) 131'de ekleniyor.
